import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/safety/safety_monitor.dart';

/// The monitor is pure Dart, so the whole flow is driven with fake timestamps:
/// no timers, no plugins, no waiting.

const double _metersPerDegreeLat = 111320.0;
final DateTime _t0 = DateTime(2026, 12, 13, 10, 0, 0);

/// A fix [northMeters] north of the market.
SafetyFix _fix(
  double northMeters,
  DateTime at, {
  double speed = 0,
  double accuracy = 8,
}) =>
    SafetyFix(
      lat: 31.2 + northMeters / _metersPerDegreeLat,
      lng: 29.9,
      accuracyM: accuracy,
      at: at,
      speedKmh: speed,
    );

SafetyAccelSample _accel(double magnitude, DateTime at) =>
    SafetyAccelSample(magnitude: magnitude, at: at);

/// One minute of the phone lying still on a table.
void _quietAccel(DriverSafetyMonitor monitor, DateTime from, Duration span) {
  for (var ms = 0; ms <= span.inMilliseconds; ms += 500) {
    monitor.addAccel(_accel(9.81, from.add(Duration(milliseconds: ms))));
  }
}

class _Recorder {
  final List<SafetyTrigger> checkIns = [];
  final List<SafetyTrigger> escalations = [];
  final List<SafetyAnswer?> answers = [];

  void attach(DriverSafetyMonitor monitor) {
    monitor.onCheckIn = checkIns.add;
    monitor.onEscalated = escalations.add;
    monitor.onAnswered = (trigger, answer) => answers.add(answer);
  }
}

/// Delivery already moving: dispatch fix at the market, then 250 m out, which
/// arms the stationary trigger the way a real pickup does.
DriverSafetyMonitor _movingDelivery(_Recorder recorder) {
  final monitor = DriverSafetyMonitor();
  recorder.attach(monitor);
  monitor.startDelivery(orderId: 'order-1');
  monitor.addFix(_fix(0, _t0, speed: 18));
  monitor.addFix(_fix(250, _t0.add(const Duration(seconds: 30)), speed: 22));
  expect(monitor.armed, isTrue);
  return monitor;
}

void main() {
  group('stationary trigger', () {
    test('fires after more than five minutes of no movement mid-route', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      var at = _t0.add(const Duration(seconds: 30));

      // Six minutes parked in the same spot, phone quiet.
      for (var i = 0; i < 12; i++) {
        at = at.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, at, speed: 0));
        _quietAccel(monitor, at, const Duration(seconds: 30));
        monitor.tick(at);
      }

      expect(recorder.checkIns, [SafetyTrigger.stationary]);
      expect(monitor.stage, SafetyStage.asking);
    });

    test('does not fire while the driver is still waiting at the market', () {
      final recorder = _Recorder();
      final monitor = DriverSafetyMonitor();
      recorder.attach(monitor);
      monitor.startDelivery(orderId: 'order-1');

      var at = _t0;
      // Ten minutes at the pickup, never leaving the 220 m arming radius.
      for (var i = 0; i < 20; i++) {
        monitor.addFix(_fix(0, at, speed: 0));
        _quietAccel(monitor, at, const Duration(seconds: 30));
        monitor.tick(at);
        at = at.add(const Duration(seconds: 30));
      }

      expect(monitor.armed, isFalse);
      expect(recorder.checkIns, isEmpty);
    });

    test('does not fire while the driver waits at the customer door', () {
      final recorder = _Recorder();
      final monitor = DriverSafetyMonitor();
      recorder.attach(monitor);
      // Delivery pin 300 m north of the market.
      monitor.startDelivery(
        orderId: 'order-1',
        destinationLat: 31.2 + 300 / _metersPerDegreeLat,
        destinationLng: 29.9,
      );
      monitor.addFix(_fix(0, _t0, speed: 18));
      monitor.addFix(_fix(250, _t0.add(const Duration(seconds: 30)), speed: 9));
      expect(monitor.armed, isTrue);
      expect(monitor.nearDestination, isTrue);

      var at = _t0.add(const Duration(seconds: 30));
      for (var i = 0; i < 20; i++) {
        at = at.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, at, speed: 0));
        _quietAccel(monitor, at, const Duration(seconds: 30));
        monitor.tick(at);
      }

      expect(recorder.checkIns, isEmpty);
    });

    test('does not fire in slow traffic', () {
      final recorder = _Recorder();
      final monitor = DriverSafetyMonitor();
      recorder.attach(monitor);
      monitor.startDelivery(orderId: 'order-1');

      var at = _t0;
      var north = 0.0;
      // ~5 km/h: 42 m every 30 s for twelve minutes.
      for (var i = 0; i < 24; i++) {
        monitor.addFix(_fix(north, at, speed: 5));
        monitor.tick(at);
        at = at.add(const Duration(seconds: 30));
        north += 42;
      }

      expect(recorder.checkIns, isEmpty);
    });

    test('a driver who is really stopped is asked, with no sensor help', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      var at = _t0.add(const Duration(seconds: 30));
      for (var i = 0; i < 12; i++) {
        at = at.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, at, speed: 0));
        monitor.tick(at);
      }
      expect(recorder.checkIns, [SafetyTrigger.stationary]);
      expect(monitor.usedTimerFallback, isFalse);
    });

    test('a slow crawl in traffic never asks', () {
      final recorder = _Recorder();
      final monitor = DriverSafetyMonitor();
      recorder.attach(monitor);
      monitor.startDelivery(orderId: 'order-1');

      var at = _t0;
      var north = 0.0;
      // 10 m every 20 s for twelve minutes: about 1.8 km/h.
      for (var i = 0; i < 36; i++) {
        monitor.addFix(_fix(north, at, speed: 2));
        monitor.tick(at);
        at = at.add(const Duration(seconds: 20));
        north += 10;
      }
      expect(recorder.checkIns, isEmpty);
    });

    test('creeping back and forth in a jam never asks', () {
      final recorder = _Recorder();
      final monitor = DriverSafetyMonitor();
      recorder.attach(monitor);
      monitor.startDelivery(orderId: 'order-1');

      var at = _t0;
      // Ten metres forward, ten back, for fourteen minutes. Net distance from
      // the window start stays tiny; ground covered does not.
      for (var i = 0; i < 42; i++) {
        monitor.addFix(_fix(i.isEven ? 10 : 0, at, speed: 1));
        monitor.tick(at);
        at = at.add(const Duration(seconds: 20));
      }
      expect(recorder.checkIns, isEmpty);
    });

    test('with no usable location the timer asks and says it is on time', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      var at = _t0.add(const Duration(seconds: 30));

      for (var i = 0; i < 14; i++) {
        at = at.add(const Duration(seconds: 30));
        // 140 m of reported jump with 200 m accuracy: ignored outright, so the
        // last good fix keeps getting older.
        monitor.addFix(_fix(250 + (i.isEven ? 140 : 0), at, accuracy: 200));
        monitor.tick(at);
      }

      expect(recorder.checkIns, [SafetyTrigger.stationary]);
      expect(monitor.usedTimerFallback, isTrue);
    });

    test('«في زحمة» buys ten more minutes before the next ask', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      var at = _t0.add(const Duration(seconds: 30));
      while (recorder.checkIns.isEmpty) {
        at = at.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, at));
        monitor.tick(at);
      }
      final firedAt = at;
      monitor.answer(SafetyAnswer.nothingHappened);
      monitor.postponeStationary(const Duration(minutes: 10));
      expect(recorder.checkIns.length, 1);

      var t = firedAt;
      for (var i = 0; i < 18; i++) {
        t = t.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, t));
        monitor.tick(t);
      }
      expect(recorder.checkIns.length, 1);

      for (var i = 0; i < 6; i++) {
        t = t.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, t));
        monitor.tick(t);
      }
      expect(recorder.checkIns.length, 2);
    });

    test('a second check-in never opens while one is unanswered', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      var at = _t0.add(const Duration(seconds: 30));
      while (recorder.checkIns.isEmpty) {
        at = at.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, at));
        monitor.tick(at);
      }
      expect(recorder.checkIns.length, 1);

      // A crash while the sheet is already up must not open a second one.
      monitor.addFix(_fix(300, at, speed: 40));
      monitor.addAccel(_accel(42, at.add(const Duration(seconds: 1))));
      for (var ms = 1700; ms <= 5000; ms += 500) {
        monitor.addAccel(_accel(9.9, at.add(Duration(milliseconds: ms))));
      }
      expect(recorder.checkIns.length, 1);

      monitor.tick(at.add(const Duration(minutes: 3)));
      expect(recorder.escalations.length, 1);
    });
  });

  group('impact trigger', () {
    test('fires on a crash: spike while moving, then the phone goes quiet', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      final at = _t0.add(const Duration(seconds: 35));
      monitor.addFix(_fix(400, at, speed: 38));

      for (var ms = 0; ms < 2000; ms += 500) {
        monitor.addAccel(_accel(9.81, at.add(Duration(milliseconds: ms))));
      }
      final hit = at.add(const Duration(seconds: 2));
      monitor.addAccel(_accel(42, hit));
      for (var ms = 700; ms <= 4000; ms += 500) {
        monitor.addAccel(_accel(9.9, hit.add(Duration(milliseconds: ms))));
      }

      expect(recorder.checkIns, [SafetyTrigger.impact]);
    });

    test('does not fire on hard braking', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      final at = _t0.add(const Duration(seconds: 35));
      monitor.addFix(_fix(400, at, speed: 45));

      // Braking: ~1.3 g spike, and the vehicle keeps rolling afterwards.
      monitor.addAccel(_accel(13, at));
      for (var ms = 500; ms <= 3000; ms += 500) {
        monitor.addAccel(_accel(11.5, at.add(Duration(milliseconds: ms))));
      }

      expect(recorder.checkIns, isEmpty);
    });

    test('does not fire on a pothole: spike followed by rough road', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      final at = _t0.add(const Duration(seconds: 35));
      monitor.addFix(_fix(400, at, speed: 40));

      monitor.addAccel(_accel(34, at));
      for (var ms = 700; ms <= 4000; ms += 500) {
        monitor.addAccel(_accel(12.5, at.add(Duration(milliseconds: ms))));
      }

      expect(recorder.checkIns, isEmpty);
    });

    test('does not fire when a parked driver drops the phone', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      final at = _t0.add(const Duration(seconds: 40));
      monitor.addFix(_fix(250, at, speed: 0));
      _quietAccel(monitor, at, const Duration(seconds: 2));

      final drop = at.add(const Duration(seconds: 2));
      monitor.addAccel(_accel(38, drop));
      for (var ms = 700; ms <= 4000; ms += 500) {
        monitor.addAccel(_accel(9.9, drop.add(Duration(milliseconds: ms))));
      }

      expect(recorder.checkIns, isEmpty);
    });
  });

  group('answer and escalation', () {
    test('escalates only after two minutes with no answer', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      var at = _t0.add(const Duration(seconds: 30));
      DateTime? firedAt;
      for (var i = 0; i < 12 && firedAt == null; i++) {
        at = at.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, at));
        monitor.tick(at);
        if (recorder.checkIns.isNotEmpty) firedAt = at;
      }
      expect(monitor.stage, SafetyStage.asking);
      expect(firedAt, isNotNull);

      monitor.tick(firedAt!.add(const Duration(seconds: 110)));
      expect(recorder.escalations, isEmpty);
      expect(monitor.stage, SafetyStage.asking);

      monitor.tick(firedAt.add(const Duration(seconds: 121)));
      expect(recorder.escalations, [SafetyTrigger.stationary]);
      expect(monitor.stage, SafetyStage.escalated);
    });

    test('answering stops the escalation and does not nag again right away', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      var at = _t0.add(const Duration(seconds: 30));
      for (var i = 0; i < 12; i++) {
        at = at.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, at));
        monitor.tick(at);
      }

      monitor.answer(SafetyAnswer.accidentButFine);
      expect(recorder.answers, [SafetyAnswer.accidentButFine]);
      expect(monitor.stage, SafetyStage.watching);

      // Still parked, still quiet: the three minute rearm keeps it silent.
      for (var i = 0; i < 4; i++) {
        at = at.add(const Duration(seconds: 30));
        monitor.addFix(_fix(250, at));
        monitor.tick(at);
      }
      expect(recorder.checkIns.length, 1);
      expect(recorder.escalations, isEmpty);
    });

    test('an answered impact does not fire again inside the cooldown', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      final at = _t0.add(const Duration(seconds: 35));
      monitor.addFix(_fix(400, at, speed: 38));

      void crash(DateTime from) {
        monitor.addAccel(_accel(40, from));
        for (var ms = 700; ms <= 4000; ms += 500) {
          monitor.addAccel(_accel(9.9, from.add(Duration(milliseconds: ms))));
        }
      }

      crash(at);
      expect(recorder.checkIns, [SafetyTrigger.impact]);
      monitor.answer(SafetyAnswer.nothingHappened);

      crash(at.add(const Duration(seconds: 20)));
      expect(recorder.checkIns.length, 1);
    });
  });

  group('lifecycle', () {
    test('nothing fires when no delivery is in progress', () {
      final recorder = _Recorder();
      final monitor = DriverSafetyMonitor();
      recorder.attach(monitor);

      var at = _t0;
      for (var i = 0; i < 40; i++) {
        monitor.addFix(_fix(i * 10.0, at, speed: 40));
        monitor.addAccel(_accel(9.81, at));
        monitor.tick(at);
        at = at.add(const Duration(seconds: 30));
      }
      monitor.addAccel(_accel(48, at));
      monitor.tick(at.add(const Duration(minutes: 5)));

      expect(monitor.stage, SafetyStage.idle);
      expect(recorder.checkIns, isEmpty);
      expect(recorder.escalations, isEmpty);
    });

    test('stopping the delivery clears the armed state', () {
      final recorder = _Recorder();
      final monitor = _movingDelivery(recorder);
      monitor.stopDelivery();

      expect(monitor.stage, SafetyStage.idle);
      expect(monitor.armed, isFalse);
      monitor.tick(_t0.add(const Duration(minutes: 30)));
      expect(recorder.checkIns, isEmpty);
    });
  });
}
