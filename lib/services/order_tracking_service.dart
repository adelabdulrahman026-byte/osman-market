import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'supabase_service.dart';
import '../delivery/safety/speed_nudge.dart';

class DriverLocation {
  const DriverLocation(
      {required this.lat,
      required this.lng,
      required this.accuracy,
      required this.updatedAt,
      this.trail = const []});
  final double lat, lng, accuracy;
  final List<LatLng> trail;
  final DateTime updatedAt;
  bool isStale(DateTime now) => now.difference(updatedAt).inSeconds > 90;
  static DriverLocation? fromRow(Map<String, dynamic> row) {
    final lat = row['lat'], lng = row['lng'], accuracy = row['accuracy_m'];
    final time = DateTime.tryParse(row['updated_at']?.toString() ?? '');
    if (lat is! num ||
        lng is! num ||
        accuracy is! num ||
        time == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        !accuracy.isFinite ||
        accuracy < 0 ||
        accuracy > 5000 ||
        lat.abs() > 90 ||
        lng.abs() > 180) return null;
    return DriverLocation(
        lat: lat.toDouble(),
        lng: lng.toDouble(),
        accuracy: accuracy.toDouble(),
        updatedAt: time,
        trail: parseTrail(row['trail']));
  }

  static List<LatLng> parseTrail(dynamic value) {
    if (value is! List) return const [];
    final points = value
        .whereType<Map>()
        .where((p) =>
            p['lat'] is num &&
            p['lng'] is num &&
            (p['lat'] as num).isFinite &&
            (p['lng'] as num).isFinite &&
            (p['lat'] as num).abs() <= 90 &&
            (p['lng'] as num).abs() <= 180)
        .map((p) =>
            LatLng((p['lat'] as num).toDouble(), (p['lng'] as num).toDouble()))
        .toList();
    return points.length > 60 ? points.sublist(points.length - 60) : points;
  }
}

/// One assigned delivery at a time. Android uses a visible foreground service.
class OrderTrackingService {
  static final instance = OrderTrackingService();
  StreamSubscription<Position>? _positions;
  String? _orderId;
  bool _sending = false;
  Future<dynamic>? _pending;
  DateTime? _lastSend;
  Timer? _validityCheck;
  Future<void> _operations = Future<void>.value();
  Future<void> _serialize(Future<void> Function() operation) {
    final next = _operations.then((_) => operation());
    _operations = next.catchError((Object _) {});
    return next;
  }

  Future<void> ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled())
      throw StateError('لازم GPS يكون شغال أثناء التوصيل');
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied)
      p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever)
      throw StateError('التوصيل محتاج إذن الموقع. فعّله من إعدادات الموبايل');
  }

  Future<void> start(String orderId, void Function(String) onError) =>
      _serialize(() => _start(orderId, onError));
  Future<void> _start(String orderId, void Function(String) onError) async {
    if (_orderId == orderId && _positions != null) return;
    await _stop();
    final client = SupabaseService.instance.client;
    if (client == null)
      throw StateError('التتبع محتاج اتصال بالسيرفر. مش شغال في وضع التجربة');
    if (!await Geolocator.isLocationServiceEnabled())
      throw StateError('افتح GPS الأول');
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied)
      permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever)
      throw StateError('محتاجين إذن الموقع أثناء استخدام التطبيق');
    _orderId = orderId;
    _lastSend = null;
    _validityCheck = Timer.periodic(const Duration(seconds: 45), (_) async {
      if (_orderId != orderId) return;
      try {
        final row = await client
            .from('orders')
            .select('status,driver_id')
            .eq('id', orderId)
            .maybeSingle()
            .timeout(const Duration(seconds: 15));
        if (row == null ||
            row['status'] != 'onTheWay' ||
            row['driver_id'] != SupabaseService.instance.userId) {
          await stop();
        }
      } catch (_) {
        /* Position writes still check active assignment server-side. */
      }
    });
    _positions = Geolocator.getPositionStream(
            locationSettings: !kIsWeb &&
                    defaultTargetPlatform == TargetPlatform.android
                ? AndroidSettings(
                    accuracy: LocationAccuracy.high,
                    distanceFilter: 0,
                    maxUpdateAge: const Duration(seconds: 15),
                    intervalDuration: const Duration(seconds: 5),
                    foregroundNotificationConfig:
                        const ForegroundNotificationConfig(
                            notificationTitle: 'عثمان ماركت: توصيل نشط',
                            notificationText:
                                'موقعك بيتشارك مع العميل والمتجر أثناء توصيل الطلب',
                            notificationChannelName: 'تتبع التوصيل',
                            setOngoing: true))
                : const LocationSettings(
                    accuracy: LocationAccuracy.high, distanceFilter: 20))
        .listen((p) async {
      // Every fix reaches the speed nudge, not only the ones that get uploaded:
      // the upload throttle below is about the server, the nudge is local.
      SpeedNudge.instance.onPosition(p);
      if (_orderId != orderId ||
          _sending ||
          (_lastSend != null &&
              DateTime.now().difference(_lastSend!).inSeconds < 10)) return;
      _sending = true;
      try {
        _pending = client
            .rpc('share_order_location', params: {
              'p_order_id': orderId,
              'p_lat': p.latitude,
              'p_lng': p.longitude,
              'p_accuracy_m': p.accuracy
            })
            .timeout(const Duration(seconds: 15))
            .then((value) => value);
        await _pending;
        _lastSend = DateTime.now();
      } catch (_) {
        onError(
            'مقدرناش نحدّث موقعك. اتأكد إن الطلب خرج من المتجر وإن الاتصال شغال');
        await stop();
      } finally {
        _sending = false;
      }
    }, onError: (Object e) {
      onError('تحديث الموقع وقف. راجع إذن الموقع وGPS');
      unawaited(stop());
    });
  }

  Future<void> stop() => _serialize(_stop);
  Future<void> _stop() async {
    final id = _orderId;
    _orderId = null;
    _validityCheck?.cancel();
    _validityCheck = null;
    await _positions?.cancel();
    try {
      await _pending;
    } catch (_) {}
    _pending = null;
    _positions = null;
    if (id != null) {
      try {
        await SupabaseService.instance.client?.rpc('share_order_location',
            params: {
              'p_order_id': id,
              'p_lat': 0,
              'p_lng': 0,
              'p_accuracy_m': 0,
              'p_stop': true
            });
      } catch (_) {
        /* Remote pin becomes stale and completion also clears it. */
      }
    }
  }
}
