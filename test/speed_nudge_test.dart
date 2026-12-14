import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/safety/road_limits.dart';
import 'package:osman_market/delivery/safety/speed_nudge.dart';

/// The nudge has to stay quiet. Everything here is about the false positives:
/// a parked phone with drifting fixes, a delivery waiting at the shop, slow
/// traffic, and a stop that is not a brake.
const double _deg = 111320.0;

DateTime _t0() => DateTime.utc(2026, 12, 13, 10);

SpeedFix _fix(
  DateTime at,
  double lat,
  double lng, {
  required double speedKmh,
  double speedErrorMps = 1.0,
  double accuracyM = 8,
}) =>
    SpeedFix(
      lat: lat,
      lng: lng,
      at: at,
      speedKmh: speedKmh,
      speedErrorMps: speedErrorMps,
      accuracyM: accuracyM,
    );

/// A straight run north at [speedKmh], one fix every five seconds.
List<SpeedFix> _run({
  required double speedKmh,
  required int count,
  DateTime? from,
  double lat = 31.2,
  double lng = 29.9,
}) {
  final start = from ?? _t0();
  final step = speedKmh / 3.6 * 5; // metres between fixes
  return [
    for (var i = 0; i < count; i++)
      _fix(
        start.add(Duration(seconds: 5 * i)),
        lat + (step * i) / _deg,
        lng,
        speedKmh: speedKmh,
      ),
  ];
}

SpeedNudgeCore _core({
  LimitLookup? limitAt,
  SpeedNudgeConfig config = const SpeedNudgeConfig(),
}) {
  final core = SpeedNudgeCore(config: config, limitAt: limitAt ?? (_, __) => 60);
  core.start(at: _t0());
  return core;
}

List<SpeedNudgeEvent> _feed(SpeedNudgeCore core, List<SpeedFix> fixes) {
  final events = <SpeedNudgeEvent>[];
  for (final fix in fixes) {
    final event = core.addFix(fix);
    if (event != null) events.add(event);
  }
  return events;
}

void main() {
  group('stays quiet', () {
    test('a parked phone with drifting fixes never nudges', () {
      final core = _core();
      final events = <SpeedNudgeEvent>[];
      // Six minutes parked: position wanders up to 20 m, the GPS reports a
      // noisy speed of 0 to 6 km/h, which is what a stationary receiver does.
      for (var i = 0; i < 72; i++) {
        final at = _t0().add(Duration(seconds: 5 * i));
        final drift = 20 * math.sin(i / 3.0);
        final noise = 3 + 3 * math.sin(i / 2.0);
        final event = core.addFix(_fix(
          at,
          31.2 + drift / _deg,
          29.9 + drift / _deg,
          speedKmh: noise,
          speedErrorMps: 1.6,
        ));
        if (event != null) events.add(event);
      }
      expect(events, isEmpty);
    });

    test('a fix the device does not trust is thrown away', () {
      final core = _core();
      final events = <SpeedNudgeEvent>[];
      for (final fix in _run(speedKmh: 90, count: 6)) {
        final event = core.addFix(_fix(
          fix.at,
          fix.lat,
          fix.lng,
          speedKmh: 90,
          speedErrorMps: 4.0, // a parked receiver's error bar
        ));
        if (event != null) events.add(event);
      }
      expect(events, isEmpty);
    });

    test('leaving the shop in the first thirty seconds does not count', () {
      final core = _core();
      final events = _feed(core, _run(speedKmh: 85, count: 5));
      expect(events, isEmpty);
    });

    test('slow traffic on a 60 road never nudges', () {
      final core = _core();
      final events = _feed(
        core,
        _run(speedKmh: 35, count: 24, from: _t0().add(const Duration(seconds: 40))),
      );
      expect(events, isEmpty);
    });

    test('cruising at the limit plus nothing does not nudge', () {
      final core = _core();
      final events = _feed(
        core,
        _run(speedKmh: 68, count: 12, from: _t0().add(const Duration(seconds: 40))),
      );
      expect(events, isEmpty);
    });

    test('approaching the destination is parking, not speeding', () {
      final core = _core();
      final fixes = _run(
        speedKmh: 90,
        count: 8,
        from: _t0().add(const Duration(seconds: 40)),
      );
      final events = <SpeedNudgeEvent>[];
      for (final fix in fixes) {
        final event = core.addFix(fix,
            destinationLat: fix.lat, destinationLng: fix.lng);
        if (event != null) events.add(event);
      }
      expect(events, isEmpty);
    });
  });

  group('fires when it should', () {
    test('ten seconds above the road limit plus the grace nudges once', () {
      final core = _core();
      final events = _feed(
        core,
        _run(speedKmh: 75, count: 8, from: _t0().add(const Duration(seconds: 40))),
      );
      expect(events, hasLength(1));
      expect(events.single.kind, NudgeKind.overSpeed);
      expect(events.single.limitKmh, 60);
      expect(events.single.speedKmh, greaterThanOrEqualTo(70));
    });

    test('the threshold follows the road, not a fixed number', () {
      // A 100 km/h road: 105 is fine, 115 is not.
      final core = _core(limitAt: (_, __) => 100);
      final slow = _feed(
        core,
        _run(speedKmh: 105, count: 10, from: _t0().add(const Duration(seconds: 40))),
      );
      expect(slow, isEmpty);

      final fast = _core(limitAt: (_, __) => 100);
      final events = _feed(
        fast,
        _run(speedKmh: 115, count: 10, from: _t0().add(const Duration(seconds: 40))),
      );
      expect(events, hasLength(1));
      expect(events.single.limitKmh, 100);
    });

    test('nothing mapped falls back to the 60 km/h city default', () {
      final core = _core(limitAt: (_, __) => null);
      final events = _feed(
        core,
        _run(speedKmh: 75, count: 8, from: _t0().add(const Duration(seconds: 40))),
      );
      expect(events, hasLength(1));
      expect(events.single.limitKmh, isNull);
    });
  });

  group('hard braking', () {
    SpeedNudgeCore armed() => _core();

    test('a felt brake plus a real speed drop fires', () {
      final core = armed();
      final start = _t0().add(const Duration(seconds: 40));
      final events = <SpeedNudgeEvent>[];

      // Cruising at 60, then the phone feels 0.35 g for half a second and the
      // next fix is 25 km/h slower.
      var event = core.addFix(_fix(start, 31.2, 29.9, speedKmh: 60));
      if (event != null) events.add(event);
      core.addAccel(3.5, start.add(const Duration(seconds: 1)));
      core.addAccel(3.6, start.add(const Duration(seconds: 2)));
      core.addAccel(1.0, start.add(const Duration(seconds: 3)));
      event = core.addFix(
        _fix(start.add(const Duration(seconds: 5)), 31.2 + 60 / _deg, 29.9,
            speedKmh: 25),
      );
      if (event != null) events.add(event);

      expect(events, hasLength(1));
      expect(events.single.kind, NudgeKind.hardBrake);
    });

    test('a speed drop with no brake signature is just traffic', () {
      final core = armed();
      final start = _t0().add(const Duration(seconds: 40));
      final events = <SpeedNudgeEvent>[];

      var event = core.addFix(_fix(start, 31.2, 29.9, speedKmh: 60));
      if (event != null) events.add(event);
      core.addAccel(1.2, start.add(const Duration(seconds: 2)));
      event = core.addFix(
        _fix(start.add(const Duration(seconds: 5)), 31.2 + 60 / _deg, 29.9,
            speedKmh: 30),
      );
      if (event != null) events.add(event);

      expect(events, isEmpty);
    });

    test('a pothole with no speed drop is not a brake', () {
      final core = armed();
      final start = _t0().add(const Duration(seconds: 40));
      final events = <SpeedNudgeEvent>[];

      var event = core.addFix(_fix(start, 31.2, 29.9, speedKmh: 60));
      if (event != null) events.add(event);
      // One sample only: a pothole, not a brake.
      core.addAccel(4.2, start.add(const Duration(seconds: 2)));
      event = core.addFix(
        _fix(start.add(const Duration(seconds: 5)), 31.2 + 83 / _deg, 29.9,
            speedKmh: 58),
      );
      if (event != null) events.add(event);

      expect(events, isEmpty);
    });
  });

  group('one budget for both kinds', () {
    test('a brake two minutes after a speeding nudge stays quiet', () {
      final core = _core();
      final speeding = _feed(
        core,
        _run(speedKmh: 75, count: 8, from: _t0().add(const Duration(seconds: 40))),
      );
      expect(speeding, hasLength(1));

      final later = _t0().add(const Duration(minutes: 2));
      var event = core.addFix(_fix(later, 31.3, 29.9, speedKmh: 60));
      expect(event, isNull);
      core.addAccel(3.8, later.add(const Duration(seconds: 1)));
      core.addAccel(3.9, later.add(const Duration(seconds: 2)));
      event = core.addFix(
        _fix(later.add(const Duration(seconds: 5)), 31.3 + 60 / _deg, 29.9,
            speedKmh: 30),
      );
      expect(event, isNull, reason: 'the cooldown is shared');
    });

    test('after the ten minutes it can speak again', () {
      final core = _core();
      final speeding = _feed(
        core,
        _run(speedKmh: 75, count: 8, from: _t0().add(const Duration(seconds: 40))),
      );
      expect(speeding, hasLength(1));

      final later = _t0().add(const Duration(minutes: 11));
      core.addFix(_fix(later, 31.3, 29.9, speedKmh: 60));
      core.addAccel(3.8, later.add(const Duration(seconds: 1)));
      core.addAccel(3.9, later.add(const Duration(seconds: 2)));
      final event = core.addFix(
        _fix(later.add(const Duration(seconds: 5)), 31.3 + 60 / _deg, 29.9,
            speedKmh: 30),
      );
      expect(event, isNotNull);
      expect(event!.kind, NudgeKind.hardBrake);
    });
  });

  group('never on top of a call or the emergency sheet', () {
    testWidgets('the banner is held back while the app is not in front',
        (tester) async {
      final nudge = SpeedNudge.instance;
      expect(nudge.quiet, isFalse);

      // The safety sheet is on screen: the driver is answering one question.
      nudge.setSuppressed(true);
      expect(nudge.quiet, isTrue);
      nudge.setSuppressed(false);
      expect(nudge.quiet, isFalse);

      // A call: the dialer took the screen, or he is on a call.
      nudge.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(nudge.quiet, isTrue);

      // Back in the app: twenty seconds of grace before anything appears.
      nudge.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(nudge.quiet, isTrue);
    });
  });

  group('the bundled asset', () {
    testWidgets('loads and answers with the road it was built from',
        (tester) async {
      await tester.runAsync(() => RoadLimits.instance.ensureLoaded());
      expect(RoadLimits.instance.ready, isTrue);
      expect(RoadLimits.instance.segmentCount, greaterThan(8000));

      // A point far from any mapped road has no answer, so the caller falls
      // back instead of inventing a limit.
      expect(RoadLimits.instance.limitAt(0, 0), isNull);

      // A point in the middle of Alexandria: whatever it returns, it is one of
      // the limits this city is signed with.
      final limit = RoadLimits.instance.limitAt(31.2001, 29.9187);
      expect(limit, anyOf([isNull, 20, 30, 40, 50, 60, 70, 80, 90, 100, 120]));
    });
  });
}
