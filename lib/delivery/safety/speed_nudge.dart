import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../services/notification_service.dart';
import 'road_limits.dart';
import 'speed_nudge_banner.dart';

/// Every tunable in one place: a retune is one line here.
///
/// The shape is a friendly nudge, not a record: nothing is stored, nothing is
/// sent, and the driver is the only one who ever sees it. So the bar is noise,
/// not evidence, and a stationary phone with drifting fixes must never produce
/// one.
///
/// Two kinds, one budget. Speeding fires when the driver stays [graceKmh] above
/// the road's own limit; braking fires when the phone feels a real deceleration
/// and the GPS agrees the car actually slowed. Both share one cooldown, so a
/// hard stop that also drops the speed does not show two banners.
class SpeedNudgeConfig {
  const SpeedNudgeConfig({
    this.graceKmh = 10,
    this.fallbackLimitKmh = 60,
    this.minSamples = 3,
    this.windowSpan = const Duration(seconds: 10),
    this.maxSpeedErrorMps = 2.0,
    this.maxAccuracyM = 30,
    this.minNetMeters = 120,
    this.maxJumpKmh = 40,
    this.armAfter = const Duration(seconds: 30),
    this.destinationClearMeters = 150,
    this.cooldown = const Duration(minutes: 10),
    this.bannerFor = const Duration(seconds: 6),
    this.brakeAccelMps2 = 3.0,
    this.brakeMinSamples = 2,
    this.brakeSpeedDropKmh = 20,
    this.brakeWindow = const Duration(seconds: 12),
  });

  /// How far above the road's limit counts as too fast. The road supplies the
  /// number; this is the noise dial on top of it.
  final double graceKmh;

  /// The limit used when no mapped road is within reach. Egyptian law: 60 km/h
  /// for a private car inside cities.
  final int fallbackLimitKmh;

  /// Consecutive samples above the threshold before anything is shown.
  final int minSamples;

  /// How long those samples must span.
  final Duration windowSpan;

  /// A fix whose own speed error is worse than this is not trusted, in m/s.
  /// This is the strongest lever against drift: a parked phone reports a speed
  /// with a huge error bar attached.
  final double maxSpeedErrorMps;

  /// Position accuracy ceiling for a sample to be used at all, in metres.
  final double maxAccuracyM;

  /// Ground the window must actually cover, so a stationary phone cannot pass.
  final double minNetMeters;

  /// A jump this large between consecutive samples is a bad fix, not driving.
  final double maxJumpKmh;

  /// Ignore the first seconds of a delivery, while he is leaving the shop.
  final Duration armAfter;

  /// Do not nudge close to the destination: parking is not speeding.
  final double destinationClearMeters;

  /// Quiet period across both kinds, so a long fast road is not a nag.
  final Duration cooldown;

  /// How long the banner stays on screen.
  final Duration bannerFor;

  /// Linear acceleration (gravity removed) that counts as braking, in m/s².
  /// 3.0 is about 0.3 g, the usual floor for what drivers call a hard brake.
  final double brakeAccelMps2;

  /// Samples above [brakeAccelMps2] needed in a row. Two at 500 ms is half a
  /// second: a pothole gives one sample, a real brake gives four to six.
  final int brakeMinSamples;

  /// The GPS has to agree the car actually slowed this much, in km/h.
  final double brakeSpeedDropKmh;

  /// How far apart the two fixes around a brake may be.
  final Duration brakeWindow;
}

/// One position, reduced to what the detector needs.
@immutable
class SpeedFix {
  const SpeedFix({
    required this.lat,
    required this.lng,
    required this.at,
    this.speedKmh,
    this.speedErrorMps,
    this.accuracyM,
  });

  final double lat;
  final double lng;
  final DateTime at;
  final double? speedKmh;
  final double? speedErrorMps;
  final double? accuracyM;

  static SpeedFix fromPosition(Position p) => SpeedFix(
        lat: p.latitude,
        lng: p.longitude,
        at: p.timestamp,
        speedKmh: p.speed.isFinite && p.speed >= 0 ? p.speed * 3.6 : null,
        speedErrorMps: p.speedAccuracy.isFinite && p.speedAccuracy > 0
            ? p.speedAccuracy
            : null,
        accuracyM: p.accuracy.isFinite && p.accuracy >= 0 ? p.accuracy : null,
      );
}

/// Which nudge the driver is getting.
enum NudgeKind { overSpeed, hardBrake }

/// What the driver is told, and nothing more.
@immutable
class SpeedNudgeEvent {
  const SpeedNudgeEvent({
    required this.kind,
    required this.at,
    this.speedKmh,
    this.limitKmh,
  });

  final NudgeKind kind;
  final DateTime at;
  final double? speedKmh;
  final int? limitKmh;
}

/// Resolves the signed limit for a position, or null when nothing is mapped.
typedef LimitLookup = int? Function(double lat, double lng);

/// The filter. No Flutter, no timers, no clock: every decision comes from the
/// samples, so the tests can drive it with recorded sequences.
class SpeedNudgeCore {
  SpeedNudgeCore({this.config = const SpeedNudgeConfig(), this.limitAt});

  final SpeedNudgeConfig config;

  /// Injected: the app passes [RoadLimits.instance.limitAt], the tests pass a
  /// map of streets.
  LimitLookup? limitAt;

  final List<SpeedFix> _window = <SpeedFix>[];
  DateTime? _startedAt;
  DateTime? _lastNudgeAt;
  SpeedFix? _previous;
  DateTime? _burstAt;
  int _burstRun = 0;

  @visibleForTesting
  int get windowLength => _window.length;

  @visibleForTesting
  DateTime? get lastNudgeAt => _lastNudgeAt;

  void start({DateTime? at}) {
    _window.clear();
    _startedAt = at;
    _lastNudgeAt = null;
    _previous = null;
    _burstAt = null;
    _burstRun = 0;
  }

  void stop() {
    _window.clear();
    _startedAt = null;
    _previous = null;
    _burstAt = null;
    _burstRun = 0;
  }

  /// The road's limit under this fix, or null when nothing is mapped there.
  int? limitFor(SpeedFix fix) => limitAt?.call(fix.lat, fix.lng);

  /// The speed at which a nudge becomes worth showing, for a given limit.
  double thresholdFor(int? limitKmh) =>
      (limitKmh ?? config.fallbackLimitKmh) + config.graceKmh;

  /// Feeds one accelerometer sample (magnitude, gravity already removed).
  /// Returns an event only when a brake signature is confirmed by a fix.
  SpeedNudgeEvent? addAccel(double magnitude, DateTime at) {
    if (!magnitude.isFinite || magnitude < 0) return null;
    if (magnitude >= config.brakeAccelMps2) {
      _burstRun += 1;
      if (_burstRun >= config.brakeMinSamples) _burstAt = at;
    } else {
      _burstRun = 0;
    }
    return null;
  }

  /// Feeds one fix. Returns an event only when every gate passes.
  SpeedNudgeEvent? addFix(
    SpeedFix fix, {
    double? destinationLat,
    double? destinationLng,
  }) {
    if (!fix.lat.isFinite ||
        !fix.lng.isFinite ||
        fix.lat.abs() > 90 ||
        fix.lng.abs() > 180) {
      return null;
    }
    _startedAt ??= fix.at;

    // Armed only after the first stretch, so leaving the shop never counts.
    if (fix.at.difference(_startedAt!) < config.armAfter) {
      _previous = fix;
      return null;
    }

    // Approaching the destination is parking, not speeding.
    if (destinationLat != null && destinationLng != null) {
      final toDestination =
          _meters(fix.lat, fix.lng, destinationLat, destinationLng);
      if (toDestination < config.destinationClearMeters) {
        _window.clear();
        _previous = fix;
        return null;
      }
    }

    // One budget for both kinds: a hard stop two minutes after a speeding
    // nudge is the same delivery being told off twice.
    final last = _lastNudgeAt;
    final cooling = last != null && fix.at.difference(last) < config.cooldown;

    final brake = _brakeFor(fix);
    _previous = fix;
    if (brake != null) {
      if (cooling) return null;
      return _emit(brake);
    }
    if (cooling) return null;

    // A fix the device itself does not trust never enters the window.
    final accuracy = fix.accuracyM;
    if (accuracy != null && accuracy > config.maxAccuracyM) return null;
    final speedError = fix.speedErrorMps;
    if (speedError != null && speedError > config.maxSpeedErrorMps) return null;
    final speed = fix.speedKmh;
    if (speed == null || !speed.isFinite || speed < 0) return null;

    _window.add(fix);
    _prune(fix.at);
    return _evaluate();
  }

  /// A brake needs both signals: the phone felt it, and the car actually slowed.
  SpeedNudgeEvent? _brakeFor(SpeedFix fix) {
    final previous = _previous;
    final after = fix.speedKmh;
    final before = previous?.speedKmh;
    if (previous == null || after == null || before == null) return null;
    if (fix.at.difference(previous.at) > config.brakeWindow) return null;
    if (before - after < config.brakeSpeedDropKmh) return null;
    final burst = _burstAt;
    if (burst == null) return null;
    if (burst.isBefore(previous.at.subtract(const Duration(seconds: 1))) ||
        burst.isAfter(fix.at)) {
      return null;
    }
    _burstAt = null;
    return SpeedNudgeEvent(
      kind: NudgeKind.hardBrake,
      at: fix.at,
      speedKmh: after,
      limitKmh: limitFor(fix),
    );
  }

  void _prune(DateTime now) {
    final keep = config.windowSpan + const Duration(seconds: 30);
    while (_window.isNotEmpty && now.difference(_window.first.at) > keep) {
      _window.removeAt(0);
    }
  }

  /// The longest run of consecutive samples over the threshold, checked for
  /// length, span, a bad jump, and ground actually covered.
  SpeedNudgeEvent? _evaluate() {
    var runStart = -1;
    var best = <SpeedFix>[];

    for (var i = 0; i < _window.length; i++) {
      final fix = _window[i];
      final fast = fix.speedKmh! >= thresholdFor(limitFor(fix));
      if (fast && runStart < 0) runStart = i;
      if ((!fast || i == _window.length - 1) && runStart >= 0) {
        final end = fast ? i : i - 1;
        final run = _window.sublist(runStart, end + 1);
        if (run.length > best.length) best = run;
        runStart = -1;
      }
    }

    if (best.length < config.minSamples) return null;
    final span = best.last.at.difference(best.first.at);
    if (span < config.windowSpan) return null;

    for (var i = 1; i < best.length; i++) {
      final jump = (best[i].speedKmh! - best[i - 1].speedKmh!).abs();
      if (jump > config.maxJumpKmh) return null;
    }

    final covered = _meters(
      best.first.lat,
      best.first.lng,
      best.last.lat,
      best.last.lng,
    );
    if (covered < config.minNetMeters) return null;

    return _emit(SpeedNudgeEvent(
      kind: NudgeKind.overSpeed,
      at: best.last.at,
      speedKmh: best.last.speedKmh!,
      limitKmh: limitFor(best.last),
    ));
  }

  SpeedNudgeEvent _emit(SpeedNudgeEvent event) {
    _lastNudgeAt = event.at;
    _window.clear();
    return event;
  }

  static double _meters(double lat1, double lng1, double lat2, double lng2) {
    const earth = 6371000.0;
    final dLat = _rad(lat2 - lat1);
    final dLng = _rad(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earth * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _rad(double degrees) => degrees * math.pi / 180.0;
}

/// Wires the detector to the app: one order at a time, one banner at a time,
/// a light vibration, and a banner that removes itself. Nothing is stored and
/// nothing leaves the device.
class SpeedNudge with WidgetsBindingObserver {
  SpeedNudge._();

  static final SpeedNudge instance = SpeedNudge._();

  SpeedNudgeCore core = SpeedNudgeCore();

  /// The event currently on screen, or null.
  final ValueNotifier<SpeedNudgeEvent?> current =
      ValueNotifier<SpeedNudgeEvent?>(null);

  GlobalKey<NavigatorState>? _navigatorKey;
  StreamSubscription<UserAccelerometerEvent>? _accel;
  Timer? _hideTimer;
  String? _orderId;
  double? _destinationLat;
  double? _destinationLng;

  /// Set while the emergency sheet is on screen: the driver is being asked a
  /// question and must not get a second card on top of it.
  bool _suppressed = false;

  /// The app is not in front of him (a call, the dialer, the home screen).
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;

  /// Just after coming back, give him a moment before anything appears.
  DateTime? _resumeGraceUntil;

  void attachNavigator(GlobalKey<NavigatorState> key) {
    _navigatorKey = key;
    WidgetsBinding.instance.addObserver(this);
  }

  /// True while nothing may be shown: a call in progress, the emergency sheet,
  /// or the first seconds after the app comes back.
  bool get quiet {
    if (_suppressed) return true;
    if (_lifecycle != AppLifecycleState.resumed) return true;
    final until = _resumeGraceUntil;
    return until != null && DateTime.now().isBefore(until);
  }

  /// The safety sheet tells the nudge when it opens and closes.
  void setSuppressed(bool value) {
    _suppressed = value;
    if (value) _dismiss();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    if (state == AppLifecycleState.resumed) {
      _resumeGraceUntil = DateTime.now().add(const Duration(seconds: 20));
    }
  }

  void start({
    required String orderId,
    double? destinationLat,
    double? destinationLng,
    DateTime? at,
  }) {
    if (_orderId == orderId) {
      _destinationLat = destinationLat;
      _destinationLng = destinationLng;
      return;
    }
    _orderId = orderId;
    _destinationLat = destinationLat;
    _destinationLng = destinationLng;
    unawaited(_loadLimits());
    core.start(at: at);
    _listenAccelerometer();
  }

  Future<void> _loadLimits() async {
    await RoadLimits.instance.ensureLoaded();
    if (core.limitAt == null) core.limitAt = RoadLimits.instance.limitAt;
  }

  void stop() {
    _orderId = null;
    _destinationLat = null;
    _destinationLng = null;
    _accel?.cancel();
    _accel = null;
    core.stop();
    _dismiss();
  }

  /// Called for every position while a delivery is active.
  void onPosition(Position position) => onFix(SpeedFix.fromPosition(position));

  /// The one gate every fix goes through, whether it came off the GPS or off
  /// the temporary speed-test control on the trip screen. There is no second
  /// path, so what that control proves is what a real ride gets.
  void onFix(SpeedFix fix) {
    // A call in progress, the dialer, the emergency sheet: nothing is shown,
    // and nothing is fed to the detector, so no stale nudge pops up later.
    if (_orderId == null || quiet) return;
    final event = core.addFix(
      fix,
      destinationLat: _destinationLat,
      destinationLng: _destinationLng,
    );
    if (event != null) _show(event);
  }

  /// Feeds a fix directly. Used by tests and by anything that already has one.
  @visibleForTesting
  SpeedNudgeEvent? addFix(SpeedFix fix) => core.addFix(
        fix,
        destinationLat: _destinationLat,
        destinationLng: _destinationLng,
      );

  void _listenAccelerometer() {
    _accel?.cancel();
    try {
      _accel = userAccelerometerEventStream(
        samplingPeriod: const Duration(milliseconds: 500),
      ).listen((event) {
        final magnitude = math
            .sqrt(event.x * event.x + event.y * event.y + event.z * event.z);
        core.addAccel(magnitude, DateTime.now());
      }, onError: (Object error) {
        debugPrint('Nudge accelerometer stopped: $error');
      });
    } catch (error) {
      debugPrint('Nudge accelerometer unavailable: $error');
    }
  }

  void _show(SpeedNudgeEvent event) {
    if (quiet) return;
    current.value = event;
    HapticFeedback.lightImpact();
    // The card is the visual; this is the sound, on its own channel.
    unawaited(NotificationService.instance.showNudge(
      title:
          event.kind == NudgeKind.hardBrake ? 'فرملت فجأة' : 'سرعتك كانت عالية',
      body: event.kind == NudgeKind.hardBrake
          ? 'الطلب اللي معاك ممكن يتقلب، خد بالك'
          : 'لسلامتك وعشان تتجنب المخالفات، متعملهاش تاني',
      seconds: core.config.bannerFor.inSeconds,
    ));
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) return;
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 60), () {
      SpeedNudgeBanner.show(
        navigator,
        event: event,
        duration: core.config.bannerFor,
      );
    });
  }

  void _dismiss() {
    _hideTimer?.cancel();
    _hideTimer = null;
    current.value = null;
    SpeedNudgeBanner.dismiss();
  }
}
