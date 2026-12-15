import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/delivery/safety/safety_checkin_sheet.dart';
import 'package:osman_market/delivery/safety/safety_monitor.dart';

/// The restyle is visual only, so this test exists to prove the four actions
/// still fire and still report the same answers.

const double _metersPerDegreeLat = 111320.0;

DriverSafetyMonitor _firedMonitor() {
  final monitor = DriverSafetyMonitor();
  final start = DateTime(2026, 12, 13, 10);
  monitor.startDelivery(orderId: 'order-1');
  monitor.addFix(SafetyFix(
      lat: 31.2, lng: 29.9, accuracyM: 8, at: start, speedKmh: 20));
  monitor.addFix(SafetyFix(
      lat: 31.2 + 250 / _metersPerDegreeLat,
      lng: 29.9,
      accuracyM: 8,
      at: start.add(const Duration(seconds: 30)),
      speedKmh: 20));
  var at = start.add(const Duration(seconds: 30));
  for (var i = 0; i < 14 && monitor.stage != SafetyStage.asking; i++) {
    at = at.add(const Duration(seconds: 30));
    monitor.addFix(SafetyFix(
        lat: 31.2 + 250 / _metersPerDegreeLat,
        lng: 29.9,
        accuracyM: 8,
        at: at,
        speedKmh: 0));
    monitor.tick(at);
  }
  return monitor;
}

void main() {
  testWidgets('each of the four actions still fires', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final answers = <SafetyAnswer>[];
    var emergencyCalls = 0;
    var trafficPoliceCalls = 0;
    var trafficTaps = 0;
    final monitor = _firedMonitor();
    expect(monitor.stage, SafetyStage.asking);

    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: SafetyCheckInSheet(
          monitor: monitor,
          trigger: SafetyTrigger.stationary,
          onAnswer: answers.add,
          onEmergencyCall: () async => emergencyCalls++,
          onTrafficPoliceCall: () async => trafficPoliceCalls++,
          onCallSupervisor: () async {},
          onRetry: () {},
          onTraffic: () => trafficTaps++,
        ),
      ),
    ));
    await tester.pump();

    await tester.tap(find.text('لم يحدث شيء'));
    await tester.pump();
    expect(answers, [SafetyAnswer.nothingHappened]);

    await tester.tap(find.text('تعرضتُ لحادث، لكني بخير'));
    await tester.pump();
    expect(answers.last, SafetyAnswer.accidentButFine);

    // Before the ambulance tap: that one leaves the sheet in its calling
    // state, which disables the secondary line on purpose.
    await tester.tap(find.text('شرطة المرور $kDriverTrafficPoliceNumber'));
    await tester.pump();
    expect(trafficPoliceCalls, 1);

    await tester.tap(find.text('اتصل بالإسعاف $kDriverAmbulanceNumber'));
    await tester.pump();
    expect(emergencyCalls, 1);
    expect(answers.last, SafetyAnswer.emergencyCall);

    await tester.tap(find.text('في زحمة'));
    await tester.pump();
    expect(trafficTaps, 1);

    // Let the sheet's countdown timer go before teardown.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });
}
