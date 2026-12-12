import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:maplibre_gl/maplibre_gl.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/order_tracking_service.dart';
import '../services/supabase_service.dart';
import 'map_canvas.dart';

class OrderTrackingMap extends StatefulWidget {
  const OrderTrackingMap(
      {super.key, required this.orderId, required this.address, this.preview});
  final String orderId;
  final Address address;
  final DriverLocation? preview;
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
  Symbol? _home;
  Line? _trail, _toHome;
  DriverLocation? _last;

  @override
  void initState() {
    super.initState();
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
    super.dispose();
  }

  Future<void> _onStyleLoaded() async {
    final c = _map;
    if (c == null) return;
    final pin = await rootBundle.load('assets/map/pin.png');
    await c.addImage('pin', pin.buffer.asUint8List());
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
      if (_toHome != null) await c.removeLine(_toHome!);
      _driver = null;
      _home = null;
      _trail = null;
      _toHome = null;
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
    final trail = [for (final p in location.trail) LatLng(p.latitude, p.longitude)];
    if (trail.length > 1) {
      _trail = await c.addLine(LineOptions(
          geometry: trail, lineColor: '#1F5EFF', lineWidth: 4));
    }
    if (widget.address.hasPin) {
      _toHome = await c.addLine(LineOptions(
          geometry: [here, LatLng(widget.address.lat, widget.address.lng)],
          lineColor: '#0FBE86',
          lineWidth: 2));
    }
    final stale = location.isStale(DateTime.now());
    _driver = await c.addCircle(CircleOptions(
        geometry: here,
        circleRadius: 11,
        circleColor: stale ? '#7B89A6' : '#1F5EFF',
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3));
    _fit(here, trail);
  }

  void _fit(LatLng here, List<LatLng> trail) {
    if (!_follow) return;
    final pts = <LatLng>[
      ...trail,
      here,
      if (widget.address.hasPin)
        LatLng(widget.address.lat, widget.address.lng)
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
            southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng)),
        left: 40,
        top: 40,
        right: 40,
        bottom: 40));
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snapshot) {
        final location = widget.preview ??
            ((snapshot.data?.isNotEmpty ?? false)
                ? DriverLocation.fromRow(snapshot.data!.first)
                : null);
        final stale = location?.isStale(DateTime.now()) ?? true;
        if (location == null && !widget.address.hasPin)
          return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Text(
                  snapshot.hasError
                      ? 'التتبع مش متاح دلوقتي. جرّب تفتح الطلب تاني'
                      : 'في انتظار الكابتن يبدأ مشاركة موقعه أثناء التوصيل',
                  style: const TextStyle(fontSize: 12, color: kMuted)));
        if (location != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && (_last == null || _last != location)) _draw(location);
          });
        }
        return Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                      location == null
                          ? 'مكان الاستلام. في انتظار موقع الكابتن'
                          : stale
                              ? 'آخر موقع معروف للكابتن. التحديث متوقف'
                              : 'موقع الكابتن أثناء التوصيل',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: location == null
                              ? kMuted
                              : stale
                                  ? kAmber
                                  : kInk))),
              SizedBox(
                  height: 260,
                  child: _style == null
                      ? const Center(child: CircularProgressIndicator())
                      : MapLibreMap(
                          styleString: _style!,
                          initialCameraPosition: CameraPosition(
                              target: location != null
                                  ? LatLng(location.lat, location.lng)
                                  : LatLng(widget.address.lat,
                                      widget.address.lng),
                              zoom: 16),
                          minMaxZoomPreference:
                              const MinMaxZoomPreference(4, 19),
                          compassEnabled: false,
                          rotateGesturesEnabled: false,
                          tiltGesturesEnabled: false,
                          onMapCreated: (c) => _map = c,
                          onStyleLoadedCallback: _onStyleLoaded,
                        )),
              mapCreditLine(),
              if (location != null)
                TextButton.icon(
                    onPressed: () {
                      setState(() => _follow = !_follow);
                      if (_follow) {
                        final here = LatLng(location.lat, location.lng);
                        _fit(here, [
                          for (final p in location.trail)
                            LatLng(p.latitude, p.longitude)
                        ]);
                      }
                    },
                    icon: Icon(_follow ? Icons.gps_fixed : Icons.gps_not_fixed,
                        size: 18),
                    label: Text(
                        _follow
                            ? 'متابعة الكابتن والبيت تلقائيًا'
                            : 'عرض مكان الكابتن والبيت',
                        style: const TextStyle(fontSize: 11))),
              if (location != null && widget.address.hasPin)
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                        'المتبقي بخط مستقيم تقريبًا: ${_meters(LatLng(location.lat, location.lng), LatLng(widget.address.lat, widget.address.lng)).round()} متر. مش مسار طرق',
                        style: const TextStyle(fontSize: 11, color: kMuted))),
              if (location != null)
                const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Text(
                        'الأزرق: آخر مواقع فعلية أثناء التوصيلة. المنقّط: اتجاه تقريبي للبيت',
                        style: TextStyle(fontSize: 10, color: kMuted))),
              if (location != null)
                Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Text(
                        'آخر تحديث ${location.updatedAt.toLocal().hour.toString().padLeft(2, '0')}:${location.updatedAt.toLocal().minute.toString().padLeft(2, '0')} • دقة تقريبية ${location.accuracy.round()} متر',
                        style: const TextStyle(fontSize: 11, color: kMuted))),
            ]));
      });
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
