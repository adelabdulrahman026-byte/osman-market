import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/theme.dart';
import '../models.dart';
import '../services/location_service.dart';
import '../services/route_service.dart';
import '../widgets/map_canvas.dart';
import '../widgets/ui.dart';

/// The trip screen: the driver rides with this open, the map follows him and
/// the card on top names the next turn and counts down to it.
///
/// Nothing here opens an external map app. The route comes from our own
/// backend function, so there is no map key in this build.
class DeliveryTripPage extends StatefulWidget {
  const DeliveryTripPage({
    super.key,
    required this.destination,
    required this.addressText,
    this.customerPhone = '',
    this.onArrived,
    this.orderCreatedAt,
    this.driverAssignedAt,
    this.market,
  });

  final GeoPoint destination;
  final String addressText;
  final String customerPhone;
  final VoidCallback? onArrived;

  /// orders.created_at, as the driver's order row already carries it.
  final DateTime? orderCreatedAt;

  /// orders.driver_assigned_at: stamped by the trigger on every assignment and
  /// reassignment, and null on an order that was never recorded as assigned.
  final DateTime? driverAssignedAt;

  /// The shop the order is picked up from, from the payload's storeLat/storeLng
  /// when hasStorePoint is true. Null means the merchant has not dropped the
  /// pin yet, and the first leg then starts from the driver's own fix, which
  /// the card says out loud rather than hiding.
  final GeoPoint? market;

  @override
  State<DeliveryTripPage> createState() => _TripState();
}

class _TripState extends State<DeliveryTripPage> {
  MapLibreMapController? _map;
  String? _style;
  bool _ready = false;

  RoutePlan? _plan;
  List<double> _cum = const [];
  double _travelled = 0;

  GeoPoint? _here;
  double _bearing = 0;

  Line? _routeLine;
  Line? _doneLine;
  Circle? _me;
  Symbol? _bike;
  bool _bikeImages = false;
  bool _flipImages = false;
  // Side view, mirrored rather than rotated: never upside down on a southbound
  // road, and the heading line still shows the true bearing.
  bool _flip = false;
  Line? _heading;
  Symbol? _destination;

  String _cardTitle = 'بنحسب المسار';
  String _cardDistance = '';
  String _sheetMeta = '';

  bool _firstRouteStarted = false;
  int _firstAttempts = 0;
  String _originNote = '';

  StreamSubscription<Position>? _fixes;
  Timer? _clock;
  DateTime? _lastReroute;

  /// The last time the route line, the driver dot and the camera were moved,
  /// and where he was when they were. A fix every few metres must not become a
  /// map write every few metres: at motorbike speed that is several a second
  /// for the length of a shift.
  DateTime? _lastDraw;
  GeoPoint? _lastDrawnAt;
  int _offRouteFixes = 0;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    loadMapStyle().then((s) {
      if (mounted) setState(() => _style = s);
    });
    _startFixes();
    final market = widget.market;
    if (market != null) {
      // The first leg starts at the shop, not at the phone, so it does not wait
      // for a fix at all. The map draws it as soon as the style is ready.
      _firstRouteStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadRoute(market, first: true);
      });
    }
    _clock = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _fixes?.cancel();
    _clock?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  void _startFixes() {
    _fixes = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15,
      ),
    ).listen((p) {
      final point = GeoPoint(p.latitude, p.longitude);
      final previous = _here;
      if (previous != null && _distance(previous, point) > 2) {
        _bearing = _bearingTo(previous, point);
      }
      setState(() => _here = point);
      _onFix(point);
    }, onError: (Object error) {
      debugPrint('GPS stream error: $error');
    });
    LocationService.instance.getCurrentPosition().then((result) {
      if (!mounted) return;
      final point = result.point;
      if (point != null && _here == null) {
        setState(() => _here = point);
        _onFix(point);
      }
    });
  }

  Future<void> _onFix(GeoPoint point) async {
    if (_plan == null) {
      // Still no route. Start it from the shop when we have one, from his fix
      // otherwise, and give up after two tries rather than one per fix.
      if (_firstRouteStarted || _firstAttempts >= 2) return;
      _firstRouteStarted = true;
      await _loadRoute(widget.market ?? point, first: true);
      return;
    }
    _updateProgress(point);
    if (_offRouteFixes >= 2) {
      final last = _lastReroute;
      final now = DateTime.now();
      if (last == null || now.difference(last) > const Duration(seconds: 30)) {
        _lastReroute = now;
        _offRouteFixes = 0;
        await _loadRoute(point, first: false);
      }
    }
  }

  Future<void> _loadRoute(GeoPoint origin, {required bool first}) async {
    if (first) _firstAttempts++;
    final plan = await RouteService.instance
        .plan(origin, widget.destination, force: !first);
    if (!mounted) return;
    if (plan == null) {
      setState(() {
        _cardTitle = 'المسار مش متاح دلوقتي';
        _cardDistance = '';
        _sheetMeta = '';
      });
      // Let a later fix try again, up to the attempt limit above.
      _firstRouteStarted = false;
      await _drawStraightFallback(origin);
      return;
    }
    setState(() {
      _plan = plan;
      _cum = plan.cumulative;
      // Say where the line starts when it cannot start at the shop.
      _originNote = widget.market == null
          ? 'نقطة المحل مش متحددة — المسار بيبدأ من مكانك'
          : '';
    });
    await _drawRoute();
    final here = _here;
    if (here != null) {
      _updateProgress(here);
    } else {
      // No fix yet: fill the card from the plan, draw nothing at the shop.
      _updateProgress(origin, draw: false);
    }
  }

  Future<void> _drawRoute() async {
    final c = _map;
    final plan = _plan;
    if (c == null || !_ready || plan == null) return;
    if (_routeLine != null) {
      await c.removeLine(_routeLine!);
      _routeLine = null;
    }
    _routeLine = await c.addLine(LineOptions(
      geometry: [for (final p in plan.geometry) LatLng(p.lat, p.lng)],
      lineColor: '#1F5EFF',
      lineWidth: 8,
    ));
    await _ensureDestinationPin();
  }

  Future<void> _drawStraightFallback(GeoPoint from) async {
    final c = _map;
    if (c == null || !_ready) return;
    if (_routeLine != null) await c.removeLine(_routeLine!);
    _routeLine = await c.addLine(LineOptions(
      geometry: [
        LatLng(from.lat, from.lng),
        LatLng(widget.destination.lat, widget.destination.lng),
      ],
      lineColor: '#7B89A6',
      lineWidth: 5,
    ));
    await _ensureDestinationPin();
  }

  Future<void> _ensureDestinationPin() async {
    final c = _map;
    if (c == null || !_ready || _destination != null) return;
    try {
      final pin = await rootBundle.load('assets/map/pin.png');
      await c.addImage('pin', pin.buffer.asUint8List());
    } catch (error) {
      debugPrint('pin asset missing: $error');
    }
    // The scooter, the same two images the order tracking map uses. Missing
    // images leave the blue dot in place instead of failing the trip screen.
    try {
      final moto = await rootBundle.load('assets/map/moto.png');
      await c.addImage('moto', moto.buffer.asUint8List());
      final motoStale = await rootBundle.load('assets/map/moto_stale.png');
      await c.addImage('moto_stale', motoStale.buffer.asUint8List());
      _bikeImages = true;
    } catch (error) {
      debugPrint('moto asset missing: $error');
    }
    try {
      final flip = await rootBundle.load('assets/map/moto_flip.png');
      await c.addImage('moto_flip', flip.buffer.asUint8List());
      final flipStale = await rootBundle.load('assets/map/moto_stale_flip.png');
      await c.addImage('moto_stale_flip', flipStale.buffer.asUint8List());
      _flipImages = true;
    } catch (error) {
      debugPrint('moto flip asset missing: $error');
    }
    _destination = await c.addSymbol(SymbolOptions(
      geometry: LatLng(widget.destination.lat, widget.destination.lng),
      iconImage: 'pin',
      iconSize: 0.85,
      iconAnchor: 'bottom',
    ));
  }

  Future<void> _drawDriver(GeoPoint here) async {
    final c = _map;
    if (c == null || !_ready) return;
    if (_heading != null) await c.removeLine(_heading!);
    final centre = LatLng(here.lat, here.lng);
    final ahead = _ahead(here, _bearing, 16);
    if (_bikeImages) {
      _updateFlip(_bearing);
      final options = SymbolOptions(
        geometry: centre,
        iconImage: _flip && _flipImages ? 'moto_flip' : 'moto',
        iconSize: 0.94,
        iconAnchor: 'center',
      );
      if (_bike == null) {
        _bike = await c.addSymbol(options);
      } else {
        try {
          await c.updateSymbol(_bike!, options);
        } catch (_) {
          await c.removeSymbol(_bike!);
          _bike = await c.addSymbol(options);
        }
      }
    } else {
      if (_me != null) await c.removeCircle(_me!);
      _me = await c.addCircle(CircleOptions(
        geometry: centre,
        circleRadius: 9,
        circleColor: '#1F5EFF',
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ));
    }
    // The heading line stays: it is what tells the driver which way he faces
    // at a glance, even with the scooter there.
    _heading = await c.addLine(LineOptions(
      geometry: [centre, LatLng(ahead.lat, ahead.lng)],
      lineColor: '#1F5EFF',
      lineWidth: 5,
    ));
  }

  /// Mirror, do not rotate. Flips only once the heading is more than 20 degrees
  /// past due east or west, and back only within 70 degrees of east, so a
  /// northbound or southbound road keeps one side instead of flickering.
  void _updateFlip(double bearing) {
    final eastness = math.cos(bearing * math.pi / 180);
    if (!_flip && eastness < -0.34) {
      _flip = true;
    } else if (_flip && eastness > 0.34) {
      _flip = false;
    }
  }

  Future<void> _drawTravelled(GeoPoint here) async {
    final c = _map;
    final plan = _plan;
    if (c == null || !_ready || plan == null) return;
    final done = <LatLng>[
      for (var i = 0; i < plan.geometry.length; i++)
        if (_cum[i] <= _travelled)
          LatLng(plan.geometry[i].lat, plan.geometry[i].lng),
      LatLng(here.lat, here.lng),
    ];
    if (_doneLine != null) await c.removeLine(_doneLine!);
    _doneLine = null;
    if (done.length < 2) return;
    _doneLine = await c.addLine(LineOptions(
      geometry: done,
      lineColor: '#9AA6B8',
      lineWidth: 8,
    ));
  }

  /// [draw] is false when the only position we have is the shop the trip starts
  /// from: the card is filled in from the plan, but nothing is drawn at the
  /// shop as if the driver were there.
  void _updateProgress(GeoPoint here, {bool draw = true}) {
    final plan = _plan;
    if (plan == null) return;

    var nearest = double.infinity;
    var nearestDistance = 0.0;
    for (var i = 0; i < plan.geometry.length; i++) {
      final d = _distance(plan.geometry[i], here);
      if (d < nearest) {
        nearest = d;
        nearestDistance = _cum[i];
      }
    }
    if (draw) {
      if (nearest > 50) {
        _offRouteFixes++;
      } else {
        _offRouteFixes = 0;
      }
      if (nearest < 80) _travelled = nearestDistance;
    }

    final index = _stepIndex();
    final current = plan.steps[index];
    final next = plan.steps[math.min(index + 1, plan.steps.length - 1)];
    final stepEnd = _cum[_clampIndex(current.toIndex)];
    final toNext = math.max(0.0, stepEnd - _travelled);
    final remainingM = math.max(0.0, plan.distanceM - _travelled);
    final remainingS = _remainingSeconds(plan, index, toNext);

    final title = next.isArrival ? 'وصلت للنقطة' : next.arabicInstruction;
    final distance = _formatDistance(toNext);
    final meta = '${math.max(1, (remainingS / 60).round())} دقيقة '
        '(${(remainingM / 1000).toStringAsFixed(1)} كم)';
    // Rebuild only when something on the card would actually change, not once
    // per position fix.
    if (title != _cardTitle ||
        distance != _cardDistance ||
        meta != _sheetMeta) {
      setState(() {
        _cardTitle = title;
        _cardDistance = distance;
        _sheetMeta = meta;
      });
    }

    if (!draw) return;
    final now = DateTime.now();
    final last = _lastDraw;
    final from = _lastDrawnAt;
    final moved = from == null ? double.infinity : _distance(from, here);
    if (last != null &&
        now.difference(last) < const Duration(milliseconds: 1200) &&
        moved < 25) {
      return;
    }
    _lastDraw = now;
    _lastDrawnAt = here;
    _drawDriver(here);
    _drawTravelled(here);
    _followCamera(here);
  }

  int _stepIndex() {
    final plan = _plan;
    if (plan == null) return 0;
    var index = 0;
    for (var i = 0; i < plan.steps.length; i++) {
      if (_travelled >= _cum[_clampIndex(plan.steps[i].fromIndex)]) index = i;
    }
    return index;
  }

  double _remainingSeconds(RoutePlan plan, int index, double toNext) {
    var seconds = 0.0;
    for (var i = index; i < plan.steps.length; i++) {
      final step = plan.steps[i];
      if (i == index) {
        final span = math.max(1, step.distanceM).toDouble();
        seconds += step.timeS * (toNext / span).clamp(0.0, 1.0);
      } else {
        seconds += step.timeS;
      }
    }
    return seconds;
  }

  void _followCamera(GeoPoint here) {
    final c = _map;
    if (c == null) return;
    final ahead = _ahead(here, _bearing, 140);
    c.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(ahead.lat, ahead.lng), 17.0));
  }

  int _clampIndex(int i) => i.clamp(0, _cum.length - 1);

  Future<void> _onStyleLoaded() async {
    if (_ready) return;
    _ready = true;
    await _ensureDestinationPin();
    if (_plan != null) {
      await _drawRoute();
    } else {
      final from = widget.market ?? _here;
      if (from != null) await _drawStraightFallback(from);
    }
    final here = _here;
    if (here != null) {
      await _drawDriver(here);
      _followCamera(here);
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = _here ?? widget.destination;
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(children: [
        _style == null
            ? const Center(child: CircularProgressIndicator())
            : MapLibreMap(
                styleString: _style!,
                initialCameraPosition: CameraPosition(
                  target: LatLng(target.lat, target.lng),
                  zoom: 17,
                ),
                minMaxZoomPreference: const MinMaxZoomPreference(4, 19),
                compassEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
                trackCameraPosition: false,
                // Off entirely: the scooter is the driver. No puck, no heading
                // cone from the library under it.
                myLocationEnabled: false,
                myLocationRenderMode: MyLocationRenderMode.normal,
                myLocationTrackingMode: MyLocationTrackingMode.none,
                onMapCreated: (c) => _map = c,
                onStyleLoadedCallback: _onStyleLoaded,
              ),
        SafeArea(
          child: Column(children: [
            _card(),
            // The clock sits in its own widget: only its own text rebuilds on
            // the tick, so the map and the card are never touched by it.
            _TripClock(
                createdAt: widget.orderCreatedAt,
                assignedAt: widget.driverAssignedAt),
            const Spacer(),
            if (_plan == null) _errorBanner(),
            _sheet(),
          ]),
        ),
      ]),
    );
  }

  Widget _card() => Container(
        margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF15181D),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
                color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 10))
          ],
        ),
        child: Row(children: [
          _manoeuvreIcon(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _cardTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                if (_cardDistance.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      _cardDistance,
                      style: const TextStyle(
                          color: Color(0xFFAAB4C6),
                          fontSize: 15,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                if (_originNote.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _originNote,
                      style: const TextStyle(
                          color: Color(0xFFFFC46B),
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
        ]),
      );

  Widget _manoeuvreIcon() {
    final plan = _plan;
    if (plan == null) {
      return const Icon(Icons.straight, color: Colors.white, size: 46);
    }
    final next =
        plan.steps[math.min(_stepIndex() + 1, plan.steps.length - 1)].type;
    IconData icon = Icons.straight;
    if (next.contains('Roundabout')) {
      icon = Icons.roundabout_left;
    } else if (next == 'UTurn') {
      icon = Icons.u_turn_left;
    } else if (next.contains('Slight') && next.contains('Right')) {
      icon = Icons.turn_slight_right;
    } else if (next.contains('Slight') && next.contains('Left')) {
      icon = Icons.turn_slight_left;
    } else if (next.contains('Sharp') && next.contains('Right')) {
      icon = Icons.turn_sharp_right;
    } else if (next.contains('Sharp') && next.contains('Left')) {
      icon = Icons.turn_sharp_left;
    } else if (next.contains('Right')) {
      icon = Icons.turn_right;
    } else if (next.contains('Left')) {
      icon = Icons.turn_left;
    } else if (next == 'Finish' || next == 'Arrive') {
      icon = Icons.place;
    }
    return Icon(icon, color: Colors.white, size: 46);
  }

  Widget _errorBanner() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3F3),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(children: [
          Icon(Icons.wifi_off_rounded, color: kRose, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'المسار مش متاح دلوقتي. بنوريك مكان التسليم على الخريطة.',
              style: TextStyle(fontSize: 12, color: kInk),
            ),
          ),
        ]),
      );

  Widget _sheet() => Container(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 24)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 44,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFD7DCE5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.addressText.isEmpty
                        ? 'مكان التسليم'
                        : widget.addressText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900, color: kInk),
                  ),
                  if (_sheetMeta.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(_sheetMeta,
                          style: const TextStyle(fontSize: 13, color: kMuted)),
                    ),
                ],
              ),
            ),
            if (widget.customerPhone.isNotEmpty)
              IconButton(
                onPressed: () =>
                    launchUrl(Uri.parse('tel:${widget.customerPhone}')),
                icon: const Icon(Icons.call_rounded, color: kMint),
                tooltip: 'اتصل بالعميل',
              ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: PrimaryButton(
                label: 'وصلت',
                onTap: () {
                  widget.onArrived?.call();
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
            ),
          ]),
        ]),
      );

  static double _distance(GeoPoint a, GeoPoint b) {
    const r = 6371000.0;
    final dLat = (b.lat - a.lat) * math.pi / 180;
    final dLng = (b.lng - a.lng) * math.pi / 180;
    final s = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(a.lat * math.pi / 180) *
            math.cos(b.lat * math.pi / 180) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return 2 * r * math.asin(math.sqrt(s));
  }

  static double _bearingTo(GeoPoint a, GeoPoint b) {
    final lat1 = a.lat * math.pi / 180;
    final lat2 = b.lat * math.pi / 180;
    final dLng = (b.lng - a.lng) * math.pi / 180;
    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    return math.atan2(y, x) * 180 / math.pi;
  }

  static GeoPoint _ahead(GeoPoint from, double bearingDeg, double metres) {
    const r = 6371000.0;
    final br = bearingDeg * math.pi / 180;
    final lat1 = from.lat * math.pi / 180;
    final lng1 = from.lng * math.pi / 180;
    final lat2 = math.asin(math.sin(lat1) * math.cos(metres / r) +
        math.cos(lat1) * math.sin(metres / r) * math.cos(br));
    final lng2 = lng1 +
        math.atan2(math.sin(br) * math.sin(metres / r) * math.cos(lat1),
            math.cos(metres / r) - math.sin(lat1) * math.sin(lat2));
    return GeoPoint(lat2 * 180 / math.pi, lng2 * 180 / math.pi);
  }

  static String _formatDistance(double metres) {
    if (metres < 20) return 'الآن';
    if (metres < 1000) return '${(metres / 10).round() * 10} م';
    return '${(metres / 1000).toStringAsFixed(1)} كم';
  }
}

/// How long the order has been in play, and how long it has been with this
/// driver, ticking every second in its own widget.
///
/// It reads the phone's own clock against two timestamps the order row already
/// carries, so it never calls the network and never drifts: each tick is a
/// fresh difference, not an incremented counter.
class _TripClock extends StatefulWidget {
  const _TripClock({this.createdAt, this.assignedAt});

  final DateTime? createdAt;
  final DateTime? assignedAt;

  @override
  State<_TripClock> createState() => _TripClockState();
}

class _TripClockState extends State<_TripClock> {
  Timer? _tick;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  /// 12-hour clock with ص/م: the driver reads the same shape everywhere.
  static String _hhmm(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'ص' : 'م'}';
  }

  static String _elapsed(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final created = widget.createdAt?.toLocal();
    final assigned = widget.assignedAt?.toLocal();
    final from = assigned ?? created;
    // Nothing recorded, nothing claimed: no strip rather than a made-up clock.
    if (from == null) return const SizedBox.shrink();

    final raw = _now.difference(from);
    final elapsed = raw.isNegative ? Duration.zero : raw;
    final warn = elapsed >= const Duration(minutes: 30);
    final parts = <String>[
      if (created != null) 'اتعملت الساعة ${_hhmm(created)}',
      if (assigned != null)
        'معاك من ${_hhmm(assigned)} • ${_elapsed(elapsed)}'
      else
        'مدة الطلب من الساعة ${_hhmm(from)} • ${_elapsed(elapsed)}',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
            color: const Color(0xF2FFFFFF),
            borderRadius: BorderRadius.circular(14)),
        child: Text(
          parts.join('   ·   '),
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: warn ? kAmber : kInk),
        ),
      ),
    );
  }
}
