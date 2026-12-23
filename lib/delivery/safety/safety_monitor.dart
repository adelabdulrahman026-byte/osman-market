import 'dart:math' as math;

/// What made the app ask the driver whether they are OK.
enum SafetyTrigger {
  /// A sudden deceleration spike consistent with a fall or an impact.
  impact,

  /// The phone did not move meaningfully for longer than the window.
  stationary,
}

/// What the driver tapped on the check-in screen.
enum SafetyAnswer {
  /// Called the emergency number.
  emergencyCall,

  /// «تعرضتُ لحادث، لكني بخير»
  accidentButFine,

  /// «لم يحدث شيء»
  nothingHappened,
}

/// Where the monitor is.
enum SafetyStage {
  /// No delivery in progress. Nothing is sampled.
  idle,

  /// A delivery is in progress and both triggers are watching.
  watching,

  /// The check-in is on screen and the answer window is running.
  asking,

  /// Nobody answered in time. The merchant was told.
  escalated,
}

/// One GPS fix, already normalised by the caller.
class SafetyFix {
  const SafetyFix({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.at,
    this.speedKmh,
  });

  final double lat;
  final double lng;

  /// Reported horizontal accuracy in metres.
  final double accuracyM;

  /// When the fix was taken (never when it was received).
  final DateTime at;

  /// Ground speed when the platform reports it. Null when unknown.
  final double? speedKmh;
}

/// One accelerometer reading, gravity included.
class SafetyAccelSample {
  const SafetyAccelSample({required this.magnitude, required this.at});

  /// |a| in m/s². At rest this is ~9.81.
  final double magnitude;

  final DateTime at;
}

/// Tuning for [DriverSafetyMonitor]. The defaults are what the delivery app
/// ships with; the tests use them as-is.
class SafetyConfig {
  const SafetyConfig({
    this.stationaryWindow = const Duration(minutes: 5, seconds: 20),
    this.progressNetMeters = 80,
    this.progressPathMeters = 120,
    this.armAfterMeters = 220,
    this.destinationRadiusMeters = 150,
    this.accelMotionLevel = 1.3,
    this.impactPeakG = 3.0,
    this.impactMinSpeedKmh = 12,
    this.impactQuietAfter = const Duration(seconds: 5),
    this.impactQuietLevel = 1.6,
    this.impactCooldown = const Duration(seconds: 120),
    this.maxFixAccuracyMeters = 65,
    this.answerWindow = const Duration(minutes: 2),
    this.rearmCooldown = const Duration(minutes: 3),
    this.fixFreshFor = const Duration(seconds: 90),
    this.speedFreshFor = const Duration(seconds: 40),
    this.motionFreshFor = const Duration(seconds: 20),
  });

  /// The length of the observation. It is not itself the trigger: the trigger
  /// is that no real progress happened inside it.
  final Duration stationaryWindow;

  /// Straight-line distance from where the window started that counts as
  /// progress.
  final double progressNetMeters;

  /// Distance actually covered inside the window that counts as progress. This
  /// is the one that makes a traffic jam quiet: crawling back and forth can end
  /// up near where it started while having covered real ground.
  final double progressPathMeters;

  /// The stationary trigger only arms once the driver has actually left the
  /// market: this many metres away from the first fix of the delivery. Waiting
  /// at the shop can never fire it.
  final double armAfterMeters;

  /// Inside this radius of the delivery pin the driver is at the customer's
  /// door, so the stationary trigger stays off.
  final double destinationRadiusMeters;

  /// |a| - g above this counts as the phone being handled / the vehicle moving.
  final double accelMotionLevel;

  /// Peak |a| in g that can start an impact candidate.
  final double impactPeakG;

  /// The vehicle must have been moving at least this fast before the spike.
  final double impactMinSpeedKmh;

  /// After the spike the phone must go quiet within this window.
  final Duration impactQuietAfter;

  /// |a| - g at or below this is "quiet".
  final double impactQuietLevel;

  /// No second impact check-in inside this window.
  final Duration impactCooldown;

  /// Fixes worse than this are ignored rather than trusted.
  final double maxFixAccuracyMeters;

  /// How long the driver has to answer before the merchant is told.
  final Duration answerWindow;

  /// After a check-in is settled, the stationary trigger waits this long.
  final Duration rearmCooldown;

  /// How recent the last accepted fix must be for the GPS itself to count as
  /// evidence that the phone has not moved. Older than this, the only way a
  /// stationary check-in can still fire is if the last thing the GPS said was
  /// that the vehicle had already stopped (see [DriverSafetyMonitor.tick]).
  final Duration fixFreshFor;

  /// A speed reading older than this cannot arm the impact trigger.
  final Duration speedFreshFor;

  /// Sensor motion within this window counts as "was moving" when GPS speed is
  /// missing.
  final Duration motionFreshFor;
}

/// Decides whether the driver needs a safety check-in, and what happens when
/// nobody answers. Pure Dart: no plugins, no clocks, no timers. Every input
/// carries its own timestamp so the whole flow is testable.
///
/// Two independent triggers, both live only while a delivery is in progress:
///
///  * [SafetyTrigger.stationary] — the phone has not moved meaningfully for
///    [SafetyConfig.stationaryWindow]. It only arms after the driver has
///    travelled [SafetyConfig.armAfterMeters] away from the first fix of the
///    delivery (so waiting at the market cannot fire it), it is off inside
///    [SafetyConfig.destinationRadiusMeters] of the delivery pin (so waiting at
///    the customer's door cannot fire it), and it needs a quiet accelerometer
///    as well as a still GPS, which slow traffic never produces.
///
///  * [SafetyTrigger.impact] — a deceleration spike above
///    [SafetyConfig.impactPeakG] while the vehicle was actually moving, that
///    the phone then stays quiet after. Braking, potholes and a phone dropped
///    in a parked car all fail one of those three conditions.
class DriverSafetyMonitor {
  DriverSafetyMonitor({this.config = const SafetyConfig()});

  final SafetyConfig config;

  static const double _gravity = 9.80665;

  /// Raised when the check-in must be shown.
  void Function(SafetyTrigger trigger)? onCheckIn;

  /// Raised when the answer window closed with no answer.
  void Function(SafetyTrigger trigger)? onEscalated;

  /// Raised when the driver answered, or when a check-in was settled.
  void Function(SafetyTrigger trigger, SafetyAnswer? answer)? onAnswered;

  SafetyStage _stage = SafetyStage.idle;
  SafetyStage get stage => _stage;

  SafetyTrigger? _trigger;
  SafetyTrigger? get trigger => _trigger;

  String? _orderId;
  String? get orderId => _orderId;

  /// Latest instant the monitor has seen, from any input.
  DateTime? _now;

  // Stationary.
  bool _armed = false;
  SafetyFix? _dispatchFix;
  DateTime? _stillSince;
  SafetyFix? _pathStart;
  double _pathMeters = 0;
  bool _usedTimerFallback = false;
  SafetyFix? _lastFix;
  bool _nearDestination = false;
  DateTime? _nextStationaryAt;
  double? _destLat;
  double? _destLng;

  // Impact.
  DateTime? _impactAt;
  DateTime? _impactQuietUntil;
  int _quietRun = 0;
  DateTime? _impactCooldownUntil;
  double? _lastSpeedKmh;
  DateTime? _lastSpeedAt;
  DateTime? _lastMotionAt;

  // Answer window.
  DateTime? _askedAt;

  bool get armed => _armed;
  bool get nearDestination => _nearDestination;

  /// True when the check-in on screen was raised on elapsed time because the
  /// location was missing or stale, not on movement. The sheet says so.
  bool get usedTimerFallback => _usedTimerFallback;

  /// Last accepted fix, for the record written on escalation.
  SafetyFix? get lastFix => _lastFix;

  /// Seconds left to answer, or null when no check-in is waiting.
  int? get answerSecondsLeft {
    final asked = _askedAt;
    if (_stage != SafetyStage.asking || asked == null || _now == null)
      return null;
    final left = config.answerWindow - _now!.difference(asked);
    return left.isNegative ? 0 : left.inSeconds;
  }

  /// Begin watching a delivery. [destination] is the customer's pin when the
  /// order has one; it only ever suppresses the stationary trigger.
  void startDelivery({
    required String orderId,
    double? destinationLat,
    double? destinationLng,
  }) {
    _reset();
    _orderId = orderId;
    _destLat = destinationLat;
    _destLng = destinationLng;
    _stage = SafetyStage.watching;
  }

  /// Update the delivery pin when the order is refreshed mid-delivery.
  void setDestination(double? lat, double? lng) {
    _destLat = lat;
    _destLng = lng;
    final fix = _lastFix;
    if (fix != null) _updateNearDestination(fix);
  }

  /// Stop watching. Called as soon as no delivery is in progress, so the
  /// phone stops sampling sensors entirely.
  void stopDelivery() {
    _reset();
    _stage = SafetyStage.idle;
  }

  void _reset() {
    _orderId = null;
    _trigger = null;
    _now = null;
    _armed = false;
    _dispatchFix = null;
    _stillSince = null;
    _pathStart = null;
    _pathMeters = 0;
    _usedTimerFallback = false;
    _lastFix = null;
    _nearDestination = false;
    _nextStationaryAt = null;
    _destLat = null;
    _destLng = null;
    _impactAt = null;
    _impactQuietUntil = null;
    _quietRun = 0;
    _impactCooldownUntil = null;
    _lastSpeedKmh = null;
    _lastSpeedAt = null;
    _lastMotionAt = null;
    _askedAt = null;
    _stage = SafetyStage.idle;
  }

  void addFix(SafetyFix fix) {
    if (_stage == SafetyStage.idle) return;
    if (!fix.lat.isFinite || !fix.lng.isFinite) return;
    if (!fix.accuracyM.isFinite ||
        fix.accuracyM < 0 ||
        fix.accuracyM > config.maxFixAccuracyMeters) {
      return;
    }
    _advance(fix.at);
    final previous = _lastFix;
    _lastFix = fix;
    final speed = fix.speedKmh;
    if (speed != null && speed.isFinite) {
      _lastSpeedKmh = speed;
      _lastSpeedAt = fix.at;
    }
    _dispatchFix ??= fix;
    _updateNearDestination(fix);
    if (!_armed) {
      final from = _dispatchFix!;
      if (_distance(fix.lat, fix.lng, from.lat, from.lng) >=
          config.armAfterMeters) {
        _armed = true;
        _stillSince = fix.at;
        _pathStart = fix;
        _pathMeters = 0;
      }
      return;
    }
    // Progress is what the window measures, not speed. Ground covered counts
    // even when it ends up back where it started.
    if (previous != null) {
      _pathMeters += _distance(previous.lat, previous.lng, fix.lat, fix.lng);
    }
    final start = _pathStart;
    final net =
        start == null ? 0.0 : _distance(start.lat, start.lng, fix.lat, fix.lng);
    if (start == null ||
        net > config.progressNetMeters ||
        _pathMeters > config.progressPathMeters) {
      // Real progress inside the window: it restarts from here.
      _pathStart = fix;
      _pathMeters = 0;
      _stillSince = fix.at;
    }
  }

  void addAccel(SafetyAccelSample sample) {
    if (_stage == SafetyStage.idle) return;
    final magnitude = sample.magnitude;
    if (!magnitude.isFinite) return;
    _advance(sample.at);

    final deviation = (magnitude - _gravity).abs();
    final motionBefore = _lastMotionAt;
    if (deviation > config.accelMotionLevel) {
      _lastMotionAt = sample.at;
      if (_armed && (_stillSince == null || sample.at.isAfter(_stillSince!))) {
        // The phone itself is moving: that is progress for this purpose.
        _stillSince = sample.at;
        _pathStart = _lastFix;
        _pathMeters = 0;
      }
    }

    final peak = config.impactPeakG * _gravity;
    if (magnitude >= peak && _stage == SafetyStage.watching) {
      if (_canConsiderImpact(sample.at, motionBefore)) {
        _impactAt = sample.at;
        _impactQuietUntil = sample.at.add(config.impactQuietAfter);
        _quietRun = 0;
      }
      return;
    }

    final impactAt = _impactAt;
    if (impactAt == null) return;
    if (sample.at.isAfter(_impactQuietUntil!)) {
      // Still shaking well after the spike: a pothole or rough road, not a stop.
      _impactAt = null;
      _quietRun = 0;
      return;
    }
    if (sample.at.difference(impactAt).inMilliseconds < 600) return;
    if (deviation <= config.impactQuietLevel) {
      _quietRun++;
      if (_quietRun >= 2) {
        _impactAt = null;
        _quietRun = 0;
        _impactCooldownUntil = sample.at.add(config.impactCooldown);
        _ask(SafetyTrigger.impact, sample.at);
      }
    } else {
      _quietRun = 0;
    }
  }

  /// Drive the two deadlines. Call about once a second while watching.
  void tick(DateTime now) {
    if (_stage == SafetyStage.idle) return;
    _advance(now);
    if (_stage == SafetyStage.asking) {
      final asked = _askedAt;
      if (asked != null && now.difference(asked) >= config.answerWindow) {
        _stage = SafetyStage.escalated;
        onEscalated?.call(_trigger ?? SafetyTrigger.stationary);
      }
      return;
    }
    if (_stage != SafetyStage.watching) return;
    if (!_armed || _nearDestination) return;
    final next = _nextStationaryAt;
    if (next != null && now.isBefore(next)) return;
    final fix = _lastFix;
    if (fix == null) return;
    final since = _stillSince;
    if (since == null) return;
    if (now.difference(since) < config.stationaryWindow) return;
    // With a fresh fix the window itself is the evidence: addFix restarts it on
    // any real progress, so reaching here means the driver has not moved. With
    // no usable fix the only thing left is elapsed time, and the sheet says so.
    _usedTimerFallback = now.difference(fix.at) > config.fixFreshFor;
    _ask(SafetyTrigger.stationary, now);
  }

  /// The driver tapped one of the three actions.
  void answer(SafetyAnswer answer) {
    if (_stage != SafetyStage.asking && _stage != SafetyStage.escalated) return;
    final trigger = _trigger ?? SafetyTrigger.stationary;
    final at = _now ?? DateTime.now();
    _settle(at);
    onAnswered?.call(trigger, answer);
  }

  /// «في زحمة»: the driver is stopped in traffic, not in trouble. Do not ask
  /// about movement again for [howLong]. Each call buys another window.
  void postponeStationary(Duration howLong) {
    final at = _now ?? DateTime.now();
    _nextStationaryAt = at.add(howLong);
    _stillSince = at;
    _pathStart = _lastFix;
    _pathMeters = 0;
    _usedTimerFallback = false;
  }

  /// Hide the check-in without answering. The answer window keeps running, so
  /// an unanswered check-in still escalates.
  void dismiss() {
    // Nothing to change in the state machine: dismissal is a UI concern. Kept
    // as an explicit method so the service and the page cannot disagree.
  }

  void _ask(SafetyTrigger trigger, DateTime at) {
    if (_stage != SafetyStage.watching) return;
    _stage = SafetyStage.asking;
    _trigger = trigger;
    _askedAt = at;
    onCheckIn?.call(trigger);
  }

  void _settle(DateTime at) {
    _stage = SafetyStage.watching;
    _trigger = null;
    _askedAt = null;
    _impactAt = null;
    _quietRun = 0;
    _stillSince = at;
    _pathStart = _lastFix;
    _pathMeters = 0;
    _usedTimerFallback = false;
    _nextStationaryAt = at.add(config.rearmCooldown);
  }

  bool _canConsiderImpact(DateTime at, DateTime? motionBefore) {
    final cooldown = _impactCooldownUntil;
    if (cooldown != null && at.isBefore(cooldown)) return false;
    final speed = _lastSpeedKmh;
    final speedAt = _lastSpeedAt;
    if (speed != null &&
        speedAt != null &&
        at.difference(speedAt) <= config.speedFreshFor) {
      return speed >= config.impactMinSpeedKmh;
    }
    // No fresh GPS speed: accept recent sensor motion instead, but never the
    // spike we are looking at.
    return motionBefore != null &&
        at.difference(motionBefore) <= config.motionFreshFor;
  }

  void _updateNearDestination(SafetyFix fix) {
    final lat = _destLat;
    final lng = _destLng;
    if (lat == null || lng == null) {
      _nearDestination = false;
      return;
    }
    _nearDestination =
        _distance(fix.lat, fix.lng, lat, lng) <= config.destinationRadiusMeters;
  }

  void _advance(DateTime at) {
    final now = _now;
    if (now == null || at.isAfter(now)) _now = at;
  }

  /// Haversine distance in metres.
  static double _distance(double lat1, double lng1, double lat2, double lng2) {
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

  static double _rad(double degrees) => degrees * math.pi / 180;
}
