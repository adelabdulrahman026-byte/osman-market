import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models.dart';
import '../../services/supabase_service.dart';
import 'safety_checkin_sheet.dart';
import 'safety_monitor.dart';
import 'speed_nudge.dart';
import 'safety_status.dart';

/// What the server actually did with one safety record. Three separate facts,
/// because the app is not allowed to blur them.
class SafetyPostResult {
  const SafetyPostResult({
    required this.reachedServer,
    required this.recorded,
    required this.notified,
    required this.pushed,
  });

  const SafetyPostResult.none()
      : reachedServer = false,
        recorded = false,
        notified = 0,
        pushed = 0;

  final bool reachedServer;

  /// The row exists on the server.
  final bool recorded;

  /// How many merchant accounts were actually told.
  final int notified;

  /// How many phones a push reached.
  final int pushed;

  bool get merchantNotified => notified > 0;
}

/// Wires the safety state machine to the phone: sensors, location, the
/// check-in sheet and the escalation call.
///
/// Battery rules:
///  * nothing at all is subscribed while no delivery is in progress;
///  * the accelerometer runs at 2 Hz and the GPS at one fix every ~30 s with a
///    25 m distance filter, both only for the length of a delivery;
///  * every subscription is cancelled the moment the order is delivered or
///    reassigned.
class DriverSafetyService extends ChangeNotifier {
  DriverSafetyService._();

  static final DriverSafetyService instance = DriverSafetyService._();

  static const String _outboxKey = 'osman.safety.outbox';

  /// Build-time supervisor number. There is no real one in the tree, so this
  /// stays empty until it is supplied: a safety screen must not dial a number
  /// that answers nobody.
  static const String _definedSupervisor =
      String.fromEnvironment('SAFETY_SUPERVISOR_PHONE');

  final DriverSafetyMonitor monitor = DriverSafetyMonitor();

  /// Records that could not reach the server yet, oldest first. They are shown
  /// on the order and retried until they land.
  final List<Map<String, dynamic>> outbox = [];

  GlobalKey<NavigatorState>? _navigatorKey;
  StreamSubscription<AccelerometerEvent>? _accel;
  StreamSubscription<Position>? _positions;
  Timer? _ticker;
  Timer? _retry;
  String? _orderId;
  bool _checkInOpen = false;
  bool _started = false;
  DateTime? _lastFlush;
  bool _flushing = false;

  SafetyEscalation _escalation = SafetyEscalation.none;
  DateTime? _escalatedAt;
  bool _recorded = false;

  bool get active => _orderId != null;
  String? get orderId => _orderId;

  /// Where the escalation stands. Drives the status line, and it is the only
  /// source of truth for whether the merchant has actually been told.
  SafetyEscalation get escalation => _escalation;
  DateTime? get escalatedAt => _escalatedAt;

  /// Whether the server has the record at all. Separate from whether the
  /// merchant was told: the two are not the same fact.
  bool get recorded => _recorded;

  /// The number behind "اتصل بالمشرف", or null when none is configured.
  ///
  /// Only the build-time value counts. The tree's own support number is a
  /// placeholder (01000000000), and a safety screen must never put a number
  /// behind "call the supervisor" that answers nobody.
  String? get supervisorPhone {
    final defined = _definedSupervisor.trim();
    return defined.isEmpty ? null : defined;
  }

  /// Called once from the delivery entry point.
  Future<void> init() async {
    if (_started) return;
    _started = true;
    monitor.onCheckIn = _onCheckIn;
    monitor.onEscalated = _onEscalated;
    monitor.onAnswered = _onAnswered;
    await _loadOutbox();
    if (outbox.isNotEmpty) _scheduleRetry();
    unawaited(_flush());
  }

  void attachNavigator(GlobalKey<NavigatorState> key) {
    _navigatorKey = key;
  }

  /// Keep the monitor in step with the delivery the app currently shows.
  /// [orderId] is null whenever nothing is in progress.
  void syncActive({required String? orderId, GeoPoint? destination}) {
    if (orderId == null) {
      if (_orderId != null) _stop();
      return;
    }
    if (_orderId == orderId) {
      monitor.setDestination(destination?.lat, destination?.lng);
      return;
    }
    _stop();
    _start(orderId, destination);
  }

  void _start(String orderId, GeoPoint? destination) {
    _orderId = orderId;
    _escalation = SafetyEscalation.none;
    _escalatedAt = null;
    _recorded = false;
    monitor.startDelivery(
      orderId: orderId,
      destinationLat: destination?.lat,
      destinationLng: destination?.lng,
    );
    _listenAccelerometer();
    _listenPositions();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      monitor.tick(now);
      final last = _lastFlush;
      if (last == null || now.difference(last) >= const Duration(seconds: 30)) {
        _lastFlush = now;
        unawaited(_flush());
      }
    });
    unawaited(_flush());
    notifyListeners();
  }

  void _stop() {
    _orderId = null;
    _escalation = SafetyEscalation.none;
    _escalatedAt = null;
    _recorded = false;
    monitor.stopDelivery();
    _accel?.cancel();
    _accel = null;
    _positions?.cancel();
    _positions = null;
    _ticker?.cancel();
    _ticker = null;
    notifyListeners();
  }

  void _listenAccelerometer() {
    _accel?.cancel();
    try {
      _accel = accelerometerEventStream(
        samplingPeriod: const Duration(milliseconds: 500),
      ).listen((event) {
        final magnitude = math
            .sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
        monitor.addAccel(
          SafetyAccelSample(magnitude: magnitude, at: event.timestamp),
        );
      }, onError: (Object error) {
        debugPrint('Safety accelerometer stopped: $error');
      });
    } catch (error) {
      debugPrint('Safety accelerometer unavailable: $error');
    }
  }

  void _listenPositions() {
    _positions?.cancel();
    try {
      _positions = Geolocator.getPositionStream(
        locationSettings:
            !kIsWeb && defaultTargetPlatform == TargetPlatform.android
                ? AndroidSettings(
                    accuracy: LocationAccuracy.high,
                    distanceFilter: 25,
                    intervalDuration: const Duration(seconds: 30),
                    maxUpdateAge: const Duration(seconds: 30),
                  )
                : const LocationSettings(
                    accuracy: LocationAccuracy.high,
                    distanceFilter: 25,
                  ),
      ).listen((position) {
        final speed = position.speed;
        monitor.addFix(SafetyFix(
          lat: position.latitude,
          lng: position.longitude,
          accuracyM: position.accuracy,
          at: position.timestamp,
          speedKmh: speed.isFinite && speed > 0 ? speed * 3.6 : null,
        ));
      }, onError: (Object error) {
        debugPrint('Safety location stopped: $error');
      });
    } catch (error) {
      debugPrint('Safety location unavailable: $error');
    }
  }

  // ── Check-in ──────────────────────────────────────────────────────────────

  Future<void> _onCheckIn(SafetyTrigger trigger) async {
    notifyListeners();
    final context = _navigatorKey?.currentState?.context;
    if (context == null || _checkInOpen) return;
    _checkInOpen = true;
    // While this sheet is open the driver is answering one question; a speed
    // or brake card must not land on top of it.
    SpeedNudge.instance.setSuppressed(true);
    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .25),
      builder: (_) => SafetyCheckInSheet(
        monitor: monitor,
        trigger: trigger,
        onAnswer: answerCheckIn,
        onEmergencyCall: callEmergency,
        onTrafficPoliceCall: callTrafficPolice,
        onCallSupervisor: callSupervisor,
        onRetry: retryEscalation,
        onTraffic: postponeForTraffic,
      ),
    );
    _checkInOpen = false;
    SpeedNudge.instance.setSuppressed(false);
  }

  /// One of the three answers. The sheet closes; the delivery never blocks.
  void answerCheckIn(SafetyAnswer answer) {
    monitor.answer(answer);
    notifyListeners();
    final navigator = _navigatorKey?.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }

  /// «في زحمة»: settle the check-in without reporting anything, and do not ask
  /// about movement again for ten minutes. A traffic delay is not a safety
  /// event, so nothing is written to the order.
  void postponeForTraffic() {
    monitor.answer(SafetyAnswer.nothingHappened);
    monitor.postponeStationary(const Duration(minutes: 10));
    notifyListeners();
    final navigator = _navigatorKey?.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
    _snack('تمام، مش هنسأل تاني قبل عشر دقايق');
  }

  void _snack(String message) {
    final context = _navigatorKey?.currentState?.context;
    if (context == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(message)));
    });
  }

  Future<void> callEmergency() => _dial(kDriverAmbulanceNumber);

  Future<void> callTrafficPolice() => _dial(kDriverTrafficPoliceNumber);

  Future<void> callSupervisor() async {
    final phone = supervisorPhone;
    if (phone == null) return;
    await _dial(phone);
  }

  Future<void> _dial(String number) async {
    final uri = Uri.tryParse('tel:$number');
    if (uri == null) return;
    try {
      await launchUrl(uri);
    } catch (error) {
      debugPrint('Safety call failed: $error');
    }
  }

  Future<void> _onAnswered(SafetyTrigger trigger, SafetyAnswer? answer) async {
    notifyListeners();
    if (answer == null || answer == SafetyAnswer.nothingHappened) return;
    // Calling for help and "I had an accident but I'm fine" both matter to the
    // market, so they are recorded on the order too, without escalation.
    await _record(
      trigger: trigger,
      outcome: answer == SafetyAnswer.emergencyCall
          ? 'emergency_call'
          : 'accident_ok',
    );
  }

  Future<void> _onEscalated(SafetyTrigger trigger) async {
    _escalation = SafetyEscalation.sending;
    notifyListeners();
    final result = await _record(trigger: trigger, outcome: 'no_answer');
    _recorded = _recorded || result.recorded;
    // Success means a recipient actually got it. A record that reached the
    // server while nobody was told is a failure, and says so.
    _escalation = result.merchantNotified
        ? SafetyEscalation.sent
        : SafetyEscalation.failed;
    if (result.merchantNotified) _escalatedAt = DateTime.now();
    notifyListeners();
  }

  /// The "حاول تاني" button on the failure line.
  Future<void> retryEscalation() async {
    final orderId = _orderId;
    if (orderId == null) return;
    _escalation = SafetyEscalation.sending;
    notifyListeners();
    await _flush();
    final stillQueued = outbox.any(
      (row) => row['order_id'] == orderId && row['outcome'] == 'no_answer',
    );
    if (!stillQueued) {
      _escalation = SafetyEscalation.sent;
      _escalatedAt = DateTime.now();
    } else {
      _escalation = SafetyEscalation.failed;
    }
    notifyListeners();
  }

  Future<SafetyPostResult> _record({
    required SafetyTrigger trigger,
    required String outcome,
  }) async {
    final orderId = _orderId;
    if (orderId == null) return const SafetyPostResult.none();
    final fix = monitor.lastFix;
    final payload = <String, dynamic>{
      'order_id': orderId,
      'trigger': trigger.name,
      'outcome': outcome,
      'occurred_at': DateTime.now().toUtc().toIso8601String(),
      if (fix != null) 'lat': fix.lat,
      if (fix != null) 'lng': fix.lng,
    };
    final result = await _post(payload);
    if (!result.merchantNotified) {
      outbox.add(payload);
      await _persistOutbox();
      _scheduleRetry();
    }
    notifyListeners();
    return result;
  }

  Future<SafetyPostResult> _post(Map<String, dynamic> payload) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return const SafetyPostResult.none();
    final result = await supabase.invoke('delivery/safety-checkin', payload);
    if (result == null) return const SafetyPostResult.none();
    final notified = (result['notified'] as num?)?.toInt() ?? 0;
    final pushed = (result['pushed'] as num?)?.toInt() ?? 0;
    return SafetyPostResult(
      reachedServer: true,
      recorded: result['recorded'] == true,
      notified: notified,
      pushed: pushed,
    );
  }

  /// Keeps retrying whatever is still queued, whether or not a delivery is
  /// running. Stops on its own once the queue is empty.
  void _scheduleRetry() {
    if (_retry != null) return;
    _retry = Timer.periodic(const Duration(seconds: 20), (_) async {
      if (outbox.isEmpty) {
        _retry?.cancel();
        _retry = null;
        return;
      }
      await _flush();
    });
  }

  Future<void> _flush() async {
    if (_flushing || outbox.isEmpty) return;
    _flushing = true;
    try {
      final pending = List<Map<String, dynamic>>.from(outbox);
      for (final payload in pending) {
        final result = await _post(payload);
        if (result.recorded) _recorded = true;
        if (result.merchantNotified) {
          outbox.remove(payload);
          if (payload['order_id'] == _orderId &&
              payload['outcome'] == 'no_answer' &&
              _escalation != SafetyEscalation.sent) {
            _escalation = SafetyEscalation.sent;
            _escalatedAt = DateTime.now();
          }
        }
      }
      await _persistOutbox();
      notifyListeners();
    } finally {
      _flushing = false;
    }
  }

  /// Safety records this device still holds for [orderId], newest first. They
  /// are shown on the order as "being sent", never as delivered.
  List<Map<String, dynamic>> localRecordsFor(String orderId) => [
        for (final row in outbox.reversed)
          if (row['order_id'] == orderId) row,
      ];

  Future<void> _loadOutbox() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_outboxKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      outbox
        ..clear()
        ..addAll([
          for (final row in decoded)
            if (row is Map) Map<String, dynamic>.from(row),
        ]);
    } catch (error) {
      debugPrint('Safety outbox load failed: $error');
    }
  }

  Future<void> _persistOutbox() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_outboxKey, jsonEncode(outbox));
    } catch (error) {
      debugPrint('Safety outbox save failed: $error');
    }
  }

  @visibleForTesting
  Future<void> flushNow() => _flush();

  @visibleForTesting
  void setEscalationForTest(
    SafetyEscalation state, {
    DateTime? sentAt,
    bool recorded = false,
  }) {
    _escalation = state;
    _escalatedAt = sentAt;
    _recorded = recorded;
    notifyListeners();
  }
}
