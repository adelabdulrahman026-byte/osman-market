import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/order_tracking_service.dart';
import '../services/fix_filter.dart';
import '../services/supabase_service.dart';
import 'map_canvas.dart';

class OrderTrackingMap extends StatefulWidget {
  const OrderTrackingMap(
      {super.key,
      required this.orderId,
      required this.address,
      this.preview,
      this.expandable = true,
      this.expanded = false,
      this.initialCamera,
      this.driverPhone = '',
      this.claimed = false,
      this.followDriver = true});

  final String orderId;
  final Address address;
  final DriverLocation? preview;

  /// The corner button, and a tap on the map, open the same map full screen.
  /// This map has no tap behaviour of its own, so the tap costs nothing.
  final bool expandable;

  /// Set only by the full-screen copy this widget opens itself.
  final bool expanded;

  /// The captain's number, so a missing location can offer a call instead of
  /// leaving the customer with a map and no way to ask where he is.
  final String driverPhone;

  /// Claimed by a captain, not yet handed over by the shop. Nothing is moving,
  /// so the map must not pretend to follow anyone.
  final bool claimed;

  /// False until the shop dispatches the order: the location stream is ignored
  /// so a position written at claim time cannot draw a moving captain who is
  /// still at the counter.
  final bool followDriver;

  /// Where the full-screen copy starts: the camera the panel was showing, so
  /// the map opens exactly where the customer or merchant was looking.
  final CameraPosition? initialCamera;

  @override
  State<OrderTrackingMap> createState() => _TrackingMapState();
}

class _TrackingMapState extends State<OrderTrackingMap> {
  Stream<List<Map<String, dynamic>>>? _stream;
  Timer? _clock;
  MapLibreMapController? _map;
  String? _style;
  bool _ready = false, _follow = true, _drawn = false;
  Circle? _driver;
  Symbol? _home, _bike;
  Line? _trail;
  DriverLocation? _last;

  // bike: the driver is a scooter marker that rotates with his bearing and
  // glides between fixes, instead of a dot that jumps every 5 seconds.
  bool _bikeImages = false;
  bool _flipImages = false;
  LatLng? _shown;
  double _bearing = 0;
  // The marker is a side view, so it never rotates: it faces east as drawn and
  // is mirrored when the driver is heading west. North and south keep whichever
  // side they came from, which is what stops a northbound scooter flickering.
  bool _flip = false;
  Timer? _glide;

  /// Turns the server's fixes into a position worth drawing. See fix_filter.dart
  /// for the rules and the thresholds.
  final FixFilter _filter = FixFilter();

  @override
  void initState() {
    super.initState();
    // A full-screen copy starts on the camera the panel was showing, so it does
    // not jump; it only follows the driver once the user asks it to.
    _follow = widget.initialCamera == null;
    _stream = SupabaseService.instance.client
        ?.from('order_driver_locations')
        .stream(primaryKey: ['order_id']).eq('order_id', widget.orderId);
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    loadMapStyle().then((v) {
      if (mounted) setState(() => _style = v);
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _glide?.cancel();
    super.dispose();
  }

  Future<void> _onStyleLoaded() async {
    final c = _map;
    if (c == null) return;
    final pin = await rootBundle.load('assets/map/pin.png');
    await c.addImage('pin', pin.buffer.asUint8List());
    // bike: if the two images are not in assets/map the map still works, it
    // just falls back to the old blue dot.
    try {
      final moto = await rootBundle.load('assets/map/moto.png');
      await c.addImage('moto', moto.buffer.asUint8List());
      final motoStale = await rootBundle.load('assets/map/moto_stale.png');
      await c.addImage('moto_stale', motoStale.buffer.asUint8List());
      _bikeImages = true;
    } catch (_) {
      _bikeImages = false;
    }
    // The mirrored pair is loaded separately on purpose: if only these two are
    // missing the marker still draws, facing east, instead of falling back.
    try {
      final flip = await rootBundle.load('assets/map/moto_flip.png');
      await c.addImage('moto_flip', flip.buffer.asUint8List());
      final flipStale = await rootBundle.load('assets/map/moto_stale_flip.png');
      await c.addImage('moto_stale_flip', flipStale.buffer.asUint8List());
      _flipImages = true;
    } catch (_) {
      _flipImages = false;
    }
    _ready = true;
    _drawn = false;
    await _draw(_last);
  }

  Future<void> _draw(DriverLocation? location) async {
    final c = _map;
    if (c == null || !_ready) return;
    _last = location;
    if (_drawn) {
      if (_driver != null) await c.removeCircle(_driver!);
      if (_home != null) await c.removeSymbol(_home!);
      if (_trail != null) await c.removeLine(_trail!);
      _driver = null;
      _home = null;
      _trail = null;
    }
    _drawn = true;
    if (widget.address.hasPin) {
      _home = await c.addSymbol(SymbolOptions(
          geometry: LatLng(widget.address.lat, widget.address.lng),
          iconImage: 'pin',
          iconSize: 0.8,
          iconAnchor: 'bottom'));
    }
    if (location == null) return;
    final here = LatLng(location.lat, location.lng);
    final trail = [
      for (final p in location.trail) LatLng(p.latitude, p.longitude)
    ];
    if (trail.length > 1) {
      _trail = await c.addLine(
          LineOptions(geometry: trail, lineColor: '#1F5EFF', lineWidth: 4));
    }
    // No line is drawn between the driver and the address: on a corniche that
    // straight line crosses the sea and reads as a route. The distance is in
    // the card as text, and the blue trail shows the way he actually came.
    final stale = location.isStale(DateTime.now());
    if (_bikeImages) {
      // Nothing is drawn until the filter believes the fix. A rejected fix
      // leaves the marker where it is, which is the whole point.
      final filtered = _filter.add(RawFix(
          lat: location.lat,
          lng: location.lng,
          accuracyM: location.accuracy,
          at: location.updatedAt));
      if (filtered != null) {
        final target = LatLng(filtered.lat, filtered.lng);
        final moved = _shown == null ? 0.0 : _meters(_shown!, target);
        final nextBearing =
            moved > 2.0 ? _bearingBetween(_shown!, target) : _bearing;
        if (moved > 2.0) _updateFlip(nextBearing);
        _startGlide(target, nextBearing, stale);
      }
    } else {
      _driver = await c.addCircle(CircleOptions(
          geometry: here,
          circleRadius: 11,
          circleColor: stale ? '#7B89A6' : '#1F5EFF',
          circleStrokeColor: '#FFFFFF',
          circleStrokeWidth: 3));
    }
    _fit(_shown ?? here, trail);
  }

  // bike: move the marker from where it is drawn now to the new fix over about
  // a second, so on a 5 s fix interval it glides instead of stuttering.
  void _startGlide(LatLng to, double toBearing, bool stale) {
    _glide?.cancel();
    final from = _shown ?? to;
    final fromBearing = _bearing;
    final started = DateTime.now();
    const span = Duration(milliseconds: 900);
    void step() {
      final ms = DateTime.now().difference(started).inMilliseconds;
      final k = ms >= span.inMilliseconds ? 1.0 : ms / span.inMilliseconds;
      final pos = LatLng(from.latitude + (to.latitude - from.latitude) * k,
          from.longitude + (to.longitude - from.longitude) * k);
      _shown = pos;
      _bearing = _lerpBearing(fromBearing, toBearing, k);
      _paintBike(pos, stale);
    }

    step();
    if (from == to) return;
    _glide = Timer.periodic(const Duration(milliseconds: 60), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      step();
      if (t.tick * 60 >= span.inMilliseconds) t.cancel();
    });
  }

  /// Which way the drawing faces. It flips only once the heading is more than
  /// 20 degrees past due east or west, and does not flip back until the heading
  /// is back within 70 degrees of east: a 40 degree band of hysteresis either
  /// side of north and south, so a scooter on a northbound road cannot flicker.
  void _updateFlip(double bearing) {
    final eastness = math.cos(bearing * math.pi / 180);
    if (!_flip && eastness < -0.34) {
      _flip = true;
    } else if (_flip && eastness > 0.34) {
      _flip = false;
    }
  }

  Future<void> _paintBike(LatLng pos, bool stale) async {
    final c = _map;
    if (c == null) return;
    final west = _flip && _flipImages;
    final options = SymbolOptions(
      geometry: pos,
      iconImage: stale
          ? (west ? 'moto_stale_flip' : 'moto_stale')
          : (west ? 'moto_flip' : 'moto'),
      iconSize: 0.94,
      iconAnchor: 'center',
    );
    if (_bike == null) {
      _bike = await c.addSymbol(options);
      return;
    }
    try {
      await c.updateSymbol(_bike!, options);
    } catch (_) {
      // Older maplibre builds without updateSymbol: replace it instead.
      await c.removeSymbol(_bike!);
      _bike = await c.addSymbol(options);
    }
  }

  void _fit(LatLng here, List<LatLng> trail) {
    if (!_follow) return;
    final pts = <LatLng>[
      ...trail,
      here,
      if (widget.address.hasPin) LatLng(widget.address.lat, widget.address.lng)
    ];
    if (pts.length < 2) return;
    var minLat = pts.first.latitude, maxLat = pts.first.latitude;
    var minLng = pts.first.longitude, maxLng = pts.first.longitude;
    for (final p in pts) {
      minLat = p.latitude < minLat ? p.latitude : minLat;
      maxLat = p.latitude > maxLat ? p.latitude : maxLat;
      minLng = p.longitude < minLng ? p.longitude : minLng;
      maxLng = p.longitude > maxLng ? p.longitude : maxLng;
    }
    if (maxLat - minLat < 0.0002 && maxLng - minLng < 0.0002) return;
    _map?.animateCamera(CameraUpdate.newLatLngBounds(
        LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng)),
        left: 40,
        top: 40,
        right: 40,
        bottom: 40));
  }

  // expand: open this same widget again, full screen, on the camera the panel
  // is showing. The panel stays mounted underneath, so nothing behind it
  // reloads, and the copy draws the same pin, trail and home line from the same
  // stream.
  Future<void> _openFullScreen(LatLng start) async {
    final camera = _map?.cameraPosition;
    await Navigator.of(context).push(PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 180),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (context, animation, secondaryAnimation) => OrderTrackingMap(
        orderId: widget.orderId,
        address: widget.address,
        preview: widget.preview,
        expandable: false,
        expanded: true,
        initialCamera: camera ?? CameraPosition(target: start, zoom: 16),
      ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    ));
  }

  Widget _mapWidget(LatLng start) => MapLibreMap(
        styleString: _style!,
        initialCameraPosition:
            widget.initialCamera ?? CameraPosition(target: start, zoom: 16),
        minMaxZoomPreference: const MinMaxZoomPreference(4, 19),
        compassEnabled: false,
        rotateGesturesEnabled: false,
        tiltGesturesEnabled: false,
        // The library's own puck and its heading cone are off for good: the
        // scooter is the driver, and a cone under it would read as a
        // searchlight. Explicit, so a wrapper above cannot switch it back on.
        myLocationEnabled: false,
        myLocationRenderMode: MyLocationRenderMode.normal,
        myLocationTrackingMode: MyLocationTrackingMode.none,
        onMapCreated: (c) => _map = c,
        onStyleLoadedCallback: _onStyleLoaded,
        // expand: the map's own tap callback, so panning and zooming are
        // untouched and nothing sits over the map stealing gestures.
        onMapClick: widget.expandable && !widget.expanded
            ? (point, latLng) => _openFullScreen(latLng)
            : null,
      );

  Widget _mapOrSpinner(LatLng start) => _style == null
      ? const Center(child: CircularProgressIndicator())
      : _mapWidget(start);

  Widget _roundButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) =>
      Material(
        color: const Color(0xCC1A1A1A),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Tooltip(
              message: tooltip,
              child: Icon(icon, size: 20, color: Colors.white),
            ),
          ),
        ),
      );

  Widget _followButton(DriverLocation location) => TextButton.icon(
      onPressed: () {
        setState(() => _follow = !_follow);
        if (_follow) {
          final here = LatLng(location.lat, location.lng);
          _fit(here, [
            for (final p in location.trail) LatLng(p.latitude, p.longitude)
          ]);
        }
      },
      icon: Icon(_follow ? Icons.gps_fixed : Icons.gps_not_fixed, size: 18),
      label: Text(_follow ? tr('track.followAuto') : tr('track.showBoth'),
          style: const TextStyle(fontSize: 11)));

  // The full-screen copy: map edge to edge, the credit line kept at the bottom
  // and the controls inside the safe area.
  Widget _expandedView(LatLng start, DriverLocation? location) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          top: false,
          child: Column(children: [
            Expanded(
                child: Stack(children: [
              Positioned.fill(child: _mapOrSpinner(start)),
              Positioned(
                top: 8,
                left: 8,
                child: _roundButton(
                  icon: Icons.close,
                  tooltip: tr('track.close'),
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
              if (location != null)
                Positioned(
                  bottom: 10,
                  left: 8,
                  child: Material(
                    color: const Color(0xE6FFFFFF),
                    borderRadius: BorderRadius.circular(18),
                    child: _followButton(location),
                  ),
                ),
            ])),
            Container(
              width: double.infinity,
              color: Colors.white,
              child: mapCreditLine(),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => StreamBuilder<
          List<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        final location = !widget.followDriver
            ? null
            : widget.preview ??
                ((snapshot.data?.isNotEmpty ?? false)
                    ? DriverLocation.fromRow(snapshot.data!.first)
                    : null);
        final stale = location?.isStale(DateTime.now()) ?? true;
        if (location == null && !widget.address.hasPin)
          return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: snapshot.hasError
                  ? Text(tr('track.unavailable'),
                      style: TextStyle(fontSize: 12, color: kMuted))
                  // Same words as the card's header: one place decides what the
                  // customer is told about the captain's whereabouts.
                  : TrackingHeader(
                      hasLocation: false,
                      stale: true,
                      claimed: widget.claimed,
                      stopped: location?.stopped ?? false,
                      ageMinutes: location?.ageMinutes(DateTime.now()) ?? 0,
                      driverPhone: widget.driverPhone,
                    ));
        if (location != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && (_last == null || _last != location))
              _draw(location);
          });
        }
        final start = location != null
            ? LatLng(location.lat, location.lng)
            : LatLng(widget.address.lat, widget.address.lng);
        if (widget.expanded) return _expandedView(start, location);
        return Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              TrackingHeader(
                  hasLocation: location != null,
                  stale: stale,
                  claimed: widget.claimed,
                  stopped: location?.stopped ?? false,
                  ageMinutes: location?.ageMinutes(DateTime.now()) ?? 0,
                  driverPhone: widget.driverPhone),
              // The ETA number is the order's own estimate; once the fix is old
              // or stopped, say what it is based on instead of implying live.
              if (location != null && (stale || location.stopped))
                const EtaCaveatLine(),
              SizedBox(
                  // The browser has no native map surface for this widget, so
                  // a tall block there is a white rectangle: keep it short on
                  // the web and full height on the phone.
                  height: kIsWeb ? 120 : 260,
                  child: Stack(children: [
                    Positioned.fill(child: _mapOrSpinner(start)),
                    // expand: the corner button is the explicit way in; the
                    // map's own onMapClick above is the quick way.
                    if (widget.expandable)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: _roundButton(
                          icon: Icons.fullscreen,
                          tooltip: tr('track.zoom'),
                          onTap: () => _openFullScreen(start),
                        ),
                      ),
                  ])),
              mapCreditLine(),
              if (location != null) _followButton(location),
              if (location != null && widget.address.hasPin)
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                        tr('track.straightLine', vars: {
                          'meters': toArabicDigits(_meters(
                                  LatLng(location.lat, location.lng),
                                  LatLng(
                                      widget.address.lat, widget.address.lng))
                              .round()
                              .toString()),
                        }),
                        style: const TextStyle(fontSize: 11, color: kMuted))),
              if (location != null)
                Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Text(tr('track.legend'),
                        style: const TextStyle(fontSize: 10, color: kMuted))),
              if (location != null)
                Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Text(
                        tr('track.lastUpdate', vars: {
                          'time':
                              '${location.updatedAt.toLocal().hour.toString().padLeft(2, '0')}:${location.updatedAt.toLocal().minute.toString().padLeft(2, '0')}',
                          'meters': toArabicDigits(
                              location.accuracy.round().toString()),
                        }),
                        style: const TextStyle(fontSize: 11, color: kMuted))),
            ]));
      });
}

/// A missing row means the location is absent, not that the captain has not
/// started: the order can be on its way with his name, number and ETA on the
/// same screen, so this line never speaks for him.
/// The ETA number is the order's own estimate, not a live countdown from the
/// map. Once the fix is old, or the captain stopped, this says what the number
/// is based on instead of letting the customer read it as live.
class EtaCaveatLine extends StatelessWidget {
  const EtaCaveatLine({super.key});

  static String get text => tr('track.etaNote');

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Align(
          alignment: AlignmentDirectional.centerStart,
          child:
              Text(text, style: const TextStyle(fontSize: 11, color: kMuted))));
}

class TrackingHeader extends StatelessWidget {
  const TrackingHeader({
    super.key,
    required this.hasLocation,
    required this.stale,
    this.claimed = false,
    this.stopped = false,
    this.ageMinutes = 0,
    this.driverPhone = '',
  });

  final bool hasLocation;
  final bool stale;

  /// Claimed, not yet dispatched: the captain is at the counter, so the map has
  /// nothing to show yet and says so instead of claiming there is no signal.
  final bool claimed;

  /// He was sharing and stopped. A different sentence from never having shared.
  final bool stopped;

  /// How old the fix is, in minutes, for the stale sentence.
  final int ageMinutes;
  final String driverPhone;

  /// What the line says, in the cases the map can be in.
  static String textFor({
    required bool hasLocation,
    required bool stale,
    bool claimed = false,
    bool stopped = false,
    int ageMinutes = 0,
  }) {
    if (stopped) {
      // No age here: one clear sentence, not two competing facts.
      return tr('track.stopped');
    }
    if (!hasLocation && claimed) {
      return tr('track.atShop');
    }
    if (!hasLocation) {
      return tr('track.unknown');
    }
    if (stale) return staleLine(ageMinutes);
    return tr('track.duringDelivery');
  }

  /// «آخر تحديث للموقع قبل ٣ دقايق», with the age in Arabic and the right word
  /// for it. Recomputed on every tick, so it grows while the customer watches.
  static String staleLine(int minutes) {
    final age = minutes <= 0 ? 1 : minutes;
    final word = switch (age) {
      1 => tr('track.minute'),
      2 => tr('track.twoMinutes'),
      <= 10 => tr('track.fewMinutes'),
      _ => tr('track.minute'),
    };
    return tr('track.ageMinutes',
        vars: {'age': toArabicDigits('$age'), 'word': word});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              textFor(
                  hasLocation: hasLocation,
                  stale: stale,
                  claimed: claimed,
                  stopped: stopped,
                  ageMinutes: ageMinutes),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: !hasLocation ? kMuted : (stale ? kAmber : kInk),
              ),
            ),
          ),
          // Stale keeps the button too: a customer whose captain has gone
          // quiet is exactly the one who wants to call him.
          if ((!hasLocation || stale || stopped) && driverPhone.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.call_rounded, color: kMint, size: 20),
              tooltip: tr('track.callDriver'),
              visualDensity: VisualDensity.compact,
              onPressed: () async {
                final uri = Uri.tryParse('tel:$driverPhone');
                if (uri != null) await launchUrl(uri);
              },
            ),
        ],
      ),
    );
  }
}

double _bearingBetween(LatLng a, LatLng b) {
  final lat1 = a.latitude * math.pi / 180;
  final lat2 = b.latitude * math.pi / 180;
  final dLng = (b.longitude - a.longitude) * math.pi / 180;
  final y = math.sin(dLng) * math.cos(lat2);
  final x = math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
  return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
}

double _lerpBearing(double from, double to, double k) {
  var delta = (to - from) % 360;
  if (delta > 180) delta -= 360;
  return (from + delta * k + 360) % 360;
}

double _meters(LatLng a, LatLng b) {
  const r = 6371000.0;
  final dLat = (b.latitude - a.latitude) * math.pi / 180;
  final dLng = (b.longitude - a.longitude) * math.pi / 180;
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(a.latitude * math.pi / 180) *
          math.cos(b.latitude * math.pi / 180) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(h.toDouble()));
}
