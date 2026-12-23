import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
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
      this.trail = const [],
      this.stoppedAt});
  final double lat, lng, accuracy;
  final List<LatLng> trail;
  final DateTime updatedAt;

  /// Set when the captain stopped sharing. A stopped row is kept rather than
  /// deleted, so "he stopped" is never confused with "he never shared".
  final DateTime? stoppedAt;

  bool get stopped => stoppedAt != null;

  /// How old the fix is, in whole minutes, for the sentence under the map.
  int ageMinutes(DateTime now) {
    final seconds = now.difference(updatedAt).inSeconds;
    return seconds <= 0 ? 0 : seconds ~/ 60;
  }

  /// A fix older than two minutes is not live: the marker stays where it is
  /// and the screen says how old it is instead of pretending to follow.
  bool isStale(DateTime now) => now.difference(updatedAt).inSeconds > 120;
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
        stoppedAt: DateTime.tryParse(row['stopped_at']?.toString() ?? ''),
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
  DateTime? _retryAfter;
  int _failures = 0;
  DateTime? _firstFailureAt;
  bool _loggedNotYet = false;

  // The assignment itself is the trigger, not a list refresh: a refresh that
  // ran one second before the dispatch and never ran again left a real trip
  // sharing nothing for ten minutes.
  StreamSubscription<List<Map<String, dynamic>>>? _orders;
  String? _watchedDriver;
  List<Map<String, dynamic>> _lastRows = const [];
  AppLifecycleListener? _lifecycle;
  bool _deferredLogged = false;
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

  Future<void> start(String orderId, void Function(String) onError,
          {String reason = 'refresh'}) =>
      _serialize(() => _start(orderId, onError, reason));
  Future<void> _start(String orderId, void Function(String) onError,
      [String reason = 'refresh']) async {
    if (_orderId == orderId && _positions != null) return;
    await _stop();
    final client = SupabaseService.instance.client;
    try {
      if (client == null) {
        throw StateError('التتبع محتاج اتصال بالسيرفر. مش شغال في وضع التجربة');
      }
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('افتح GPS الأول');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('محتاجين إذن الموقع أثناء استخدام التطبيق');
      }
      // Android 13+ will run the foreground service with no visible
      // notification if this is denied, which means his location is broadcast
      // with nothing on screen to tell him and no way to stop it. Refuse
      // instead, loudly.
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final settings =
            await FirebaseMessaging.instance.getNotificationSettings();
        var status = settings.authorizationStatus;
        if (status == AuthorizationStatus.denied ||
            status == AuthorizationStatus.notDetermined) {
          final asked = await FirebaseMessaging.instance.requestPermission();
          status = asked.authorizationStatus;
        }
        if (status != AuthorizationStatus.authorized &&
            status != AuthorizationStatus.provisional) {
          unawaited(_log(orderId, 'notification permission $status', 0,
              stage: 'share_refused_no_notification'));
          throw StateError(
              'عشان العميل يشوف موقعك لازم تسمح بإشعار «توصيل نشط». '
              'فعّل الإشعارات من إعدادات الموبايل.');
        }
      }
    } catch (e) {
      // GPS off, permission denied, no connection: the share never starts and
      // no stream exists, so nothing else would ever record it. Without this
      // row those states and "never opened the app" look identical from outside.
      unawaited(_log(orderId, e.toString().replaceFirst('Bad state: ', ''), 0,
          stage: 'start_failed'));
      rethrow;
    }
    _orderId = orderId;
    // A share that begins and a share that never begins looked identical in the
    // diagnostics, which is exactly how tonight's ten minutes of silence went
    // unexplained. Record the start and what asked for it.
    unawaited(_log(orderId, reason, 0, stage: 'share_started'));
    _lastSend = null;
    _retryAfter = null;
    _failures = 0;
    _firstFailureAt = null;
    _loggedNotYet = false;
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
              DateTime.now().difference(_lastSend!).inSeconds < 5) ||
          (_retryAfter != null && DateTime.now().isBefore(_retryAfter!)))
        return;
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
        _failures = 0;
        _firstFailureAt = null;
        _retryAfter = null;
      } catch (e) {
        // The server says why it refused, and that reason is the only thing
        // that makes this answerable later. Read it instead of discarding it.
        final reason = serverReason(e);
        if (reason == 'order not in transit') {
          // The order has not left the shop yet, or it already ended. That is
          // "not yet", not a fault: keep trying quietly.
          _retryAfter = DateTime.now().add(const Duration(seconds: 10));
          if (!_loggedNotYet) {
            _loggedNotYet = true;
            unawaited(
                _log(orderId, reason, p.accuracy, stage: 'share_not_yet'));
          }
          return;
        }
        // One refused or failed upload must not end the trip's sharing: the
        // customer loses the captain for the rest of the delivery and nobody
        // can tell why. Back off, keep trying, and leave a record.
        _failures += 1;
        _firstFailureAt ??= DateTime.now();
        _retryAfter = DateTime.now().add(retryDelay(_failures));
        unawaited(_log(orderId, reason, p.accuracy));
        if (_failures == 1) {
          onError('مقدرناش نحدّث موقعك دلوقتي. بنحاول تاني.');
        }
        final sustained = _failures >= 6 &&
            DateTime.now().difference(_firstFailureAt!) >=
                const Duration(minutes: 3);
        if (sustained) {
          onError('تحديث الموقع وقف بعد محاولات كتير: $reason');
          await stop(reason: 'sustained_failure: $reason');
        }
      } finally {
        _sending = false;
      }
    }, onError: (Object e) {
      onError('تحديث الموقع وقف. راجع إذن الموقع وGPS');
      unawaited(stop());
    });
  }

  /// Watch this driver's own order rows and start sharing the moment one of
  /// them becomes an active delivery, whichever screen is open.
  ///
  /// The system will not let a background app start a location foreground
  /// service, so when the app is not in the foreground the start is deferred
  /// and recorded as such; the same watch and the lifecycle listener pick it up
  /// on the next resume.
  Future<void> watchDriver(String driverId) async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    if (_watchedDriver == driverId && _orders != null) return;
    await unwatchDriver();
    _watchedDriver = driverId;
    _lifecycle ??= AppLifecycleListener(
      onResume: () => _considerActive(_lastRows),
    );
    _orders = client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('driver_id', driverId)
        .listen(_considerActive, onError: (Object e) {
          debugPrint('order watch stopped: $e');
        });
  }

  Future<void> unwatchDriver() async {
    await _orders?.cancel();
    _orders = null;
    _watchedDriver = null;
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  bool get _inForeground =>
      WidgetsBinding.instance.lifecycleState == null ||
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  /// The order this driver should be sharing right now: dispatched, on the way,
  /// newest first. Pure so it can be tested without a session.
  static String? activeOrderId(List<Map<String, dynamic>> rows) {
    final active = rows
        .where((r) => r['status'] == 'onTheWay' && r['dispatched_at'] != null)
        .toList()
      ..sort((a, b) => (b['created_at'] ?? '')
          .toString()
          .compareTo((a['created_at'] ?? '').toString()));
    return active.isEmpty ? null : active.first['id'].toString();
  }

  void _considerActive(List<Map<String, dynamic>> rows) {
    _lastRows = rows;
    final id = activeOrderId(rows);
    if (id == null) {
      if (_orderId != null) {
        unawaited(stop(reason: 'no_active_order'));
      }
      return;
    }
    if (_orderId == id) return;
    if (!_inForeground) {
      if (!_deferredLogged) {
        _deferredLogged = true;
        unawaited(_log(id, 'app_not_foreground', 0, stage: 'start_deferred'));
      }
      return;
    }
    _deferredLogged = false;
    unawaited(start(id, (String error) {}, reason: 'realtime_assignment')
        .catchError((Object _) {}));
  }

  /// The server's own words for a refusal, so a log line names the cause
  /// instead of saying "something failed".
  static String serverReason(Object error) {
    final text = error.toString();
    for (final known in const [
      'order not in transit',
      'not assigned driver',
      'invalid coordinates',
      'not driver',
      'unauthorized',
    ]) {
      if (text.contains(known)) return known;
    }
    final m = RegExp(r'message:\s*([^,)]+)').firstMatch(text);
    return (m?.group(1) ?? text)
        .replaceFirst(RegExp(r'^Exception: '), '')
        .trim();
  }

  /// Backoff between upload attempts after a failure: 5 s, 15 s, 30 s, then a
  /// minute. Nothing here stops the sharing on its own.
  static Duration retryDelay(int failures) {
    const schedule = [5, 15, 30, 60];
    final i = (failures - 1).clamp(0, schedule.length - 1);
    return Duration(seconds: schedule[i]);
  }

  /// Every state change the app makes about sharing lands here: a start, a
  /// refusal, a failure the server never saw, a stop and why. A share that
  /// begins and a share that never begins must not look identical.
  Future<void> _log(String orderId, String message, double accuracy,
      {String stage = 'upload_failed'}) async {
    try {
      await SupabaseService.instance.client
          ?.from('location_diagnostics')
          .insert({
        'order_id': orderId,
        'driver_id': SupabaseService.instance.userId,
        'stage': stage,
        'detail': message,
        'accuracy_m': accuracy,
      });
    } catch (_) {
      /* Diagnostics must never break the trip. */
    }
  }

  Future<void> stop({String reason = 'app_stop'}) =>
      _serialize(() => _stop(reason));
  Future<void> _stop([String reason = 'app_stop']) async {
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
      // A trip that stops sharing has to leave a record of its own, so
      // "stopped" and "never started" stop looking the same from the outside.
      unawaited(_log(id, reason, 0, stage: 'share_stopped_client'));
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
