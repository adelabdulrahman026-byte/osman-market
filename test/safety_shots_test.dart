import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/delivery/safety/order_safety_card.dart';
import 'package:osman_market/delivery/safety/safety_checkin_sheet.dart';
import 'package:osman_market/delivery/safety/safety_monitor.dart';
import 'package:osman_market/delivery/safety/safety_service.dart';
import 'package:osman_market/delivery/safety/safety_status.dart';
import 'package:osman_market/delivery/delivery_order_detail_page.dart';
import 'package:osman_market/delivery/state.dart';

/// Renders the safety screens to /tmp/preview so they can be looked at.
/// Same approach as the other *_shots tests in this tree.

Future<void> _fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final loader = FontLoader('Tajawal');
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    loader.addFont(f('assets/fonts/Tajawal-$weight.ttf'));
  }
  await loader.load();
  final iconPath =
      '${Platform.environment['HOME']}/work/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(iconPath).existsSync()) {
    final icons = FontLoader('MaterialIcons')..addFont(f(iconPath));
    await icons.load();
  }
}

Future<void> _snap(WidgetTester tester, String name) async {
  Directory('/tmp/preview').createSync(recursive: true);
  // Asset images only decode inside runAsync; without this the illustration
  // paints as empty space.
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final widget = element.widget as Image;
      try {
        await precacheImage(widget.image, element);
      } catch (_) {}
    }
  });
  await tester.pump(const Duration(milliseconds: 300));
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final image = await layer.toImage(Offset.zero & size, pixelRatio: 2.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

const double _deg = 111320.0;

DriverSafetyMonitor _firedMonitor() {
  final monitor = DriverSafetyMonitor();
  final start = DateTime(2026, 12, 13, 10);
  monitor.startDelivery(orderId: 'demo-job-3');
  monitor.addFix(SafetyFix(
      lat: 31.2, lng: 29.9, accuracyM: 8, at: start, speedKmh: 20));
  monitor.addFix(SafetyFix(
      lat: 31.2 + 250 / _deg,
      lng: 29.9,
      accuracyM: 8,
      at: start.add(const Duration(seconds: 30)),
      speedKmh: 20));
  var at = start.add(const Duration(seconds: 30));
  for (var i = 0; i < 14 && monitor.stage != SafetyStage.asking; i++) {
    at = at.add(const Duration(seconds: 30));
    monitor.addFix(SafetyFix(
        lat: 31.2 + 250 / _deg, lng: 29.9, accuracyM: 8, at: at, speedKmh: 0));
    monitor.tick(at);
  }
  return monitor;
}

/// A check-in raised on elapsed time because the location went bad.
DriverSafetyMonitor _timerFallbackMonitor() {
  final monitor = DriverSafetyMonitor();
  final start = DateTime(2026, 12, 13, 10);
  monitor.startDelivery(orderId: 'demo-job-3');
  monitor.addFix(SafetyFix(
      lat: 31.2, lng: 29.9, accuracyM: 8, at: start, speedKmh: 20));
  monitor.addFix(SafetyFix(
      lat: 31.2 + 250 / _deg,
      lng: 29.9,
      accuracyM: 8,
      at: start.add(const Duration(seconds: 30)),
      speedKmh: 20));
  var at = start.add(const Duration(seconds: 30));
  for (var i = 0; i < 14 && monitor.stage != SafetyStage.asking; i++) {
    at = at.add(const Duration(seconds: 30));
    monitor.addFix(SafetyFix(
        lat: 31.2 + 250 / _deg + (i.isEven ? 0.0013 : 0),
        lng: 29.9,
        accuracyM: 200,
        at: at,
        speedKmh: 0));
    monitor.tick(at);
  }
  return monitor;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('safety screens', (tester) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    Widget app(Widget home) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(isMerchant: true),
          builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink()),
          home: home,
        );

    // The sheet comes up over the map, so every shot sits on a map-ish
    // background with the sheet pinned to the bottom.
    Widget overMap(Widget sheet) => Scaffold(
          body: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFDDE7D6), Color(0xFFCBD8C2), Color(0xFFE6E2D2)],
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.map_rounded, size: 120, color: Color(0x33FFFFFF)),
                ),
              ),
              Align(alignment: Alignment.bottomCenter, child: sheet),
            ],
          ),
        );

    Widget sheet(DriverSafetyMonitor monitor, SafetyTrigger trigger) =>
        SafetyCheckInSheet(
          monitor: monitor,
          trigger: trigger,
          onAnswer: (_) {},
          onEmergencyCall: () async {},
          onCallSupervisor: () async {},
          onRetry: () {},
          onTraffic: () {},
        );

    // 1. As it first comes up, the two minute window running.
    final monitor = _firedMonitor();
    DriverSafetyService.instance.setEscalationForTest(SafetyEscalation.none);
    await tester.pumpWidget(app(overMap(sheet(monitor, SafetyTrigger.stationary))));
    await tester.pump(const Duration(milliseconds: 300));
    await _snap(tester, 'safety-sheet-asking');

    // 2. The escalation is in flight: "جاري إبلاغ المتجر...".
    DriverSafetyService.instance.setEscalationForTest(SafetyEscalation.sending);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 200));
    await _snap(tester, 'safety-sheet-sending');

    // 3. The server answered: only now may it say the merchant was told.
    DriverSafetyService.instance.setEscalationForTest(
      SafetyEscalation.sent,
      sentAt: DateTime(2026, 12, 13, 10, 42),
      recorded: true,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 200));
    await _snap(tester, 'safety-sheet-sent');

    // 4. The call failed: plain failure line, retry, and the emergency call.
    DriverSafetyService.instance
        .setEscalationForTest(SafetyEscalation.failed, recorded: true);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 200));
    await _snap(tester, 'safety-sheet-failed');

    // 5. The same sheet on a small phone, to prove nothing has to scroll.
    tester.view.physicalSize = const Size(360, 640);
    DriverSafetyService.instance.setEscalationForTest(SafetyEscalation.none);
    await tester.pumpWidget(app(overMap(sheet(_firedMonitor(), SafetyTrigger.stationary))));
    await tester.pump(const Duration(seconds: 1));
    await _snap(tester, 'safety-sheet-small-phone');
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));

    // 6. Raised on elapsed time because the location went stale.
    await tester.pumpWidget(app(overMap(sheet(_timerFallbackMonitor(), SafetyTrigger.stationary))));
    await tester.pump(const Duration(seconds: 1));
    await _snap(tester, 'safety-sheet-no-gps');

    // 7. The impact copy.
    final impactMonitor = _firedMonitor();
    DriverSafetyService.instance.setEscalationForTest(SafetyEscalation.none);
    await tester.pumpWidget(app(overMap(sheet(impactMonitor, SafetyTrigger.impact))));
    await tester.pump(const Duration(milliseconds: 300));
    await _snap(tester, 'safety-sheet-impact');

    // 4. The rows the check-ins leave on the order.
    DriverSafetyService.instance.outbox
      ..clear()
      ..addAll([
        {
          'order_id': 'demo-job-3',
          'trigger': 'stationary',
          'outcome': 'no_answer',
          'occurred_at': '2026-12-13T08:12:00.000Z',
        },
        {
          'order_id': 'demo-job-3',
          'trigger': 'impact',
          'outcome': 'accident_ok',
          'occurred_at': '2026-12-12T17:40:00.000Z',
        },
      ]);
    await tester.pumpWidget(app(Scaffold(
      backgroundColor: kBg,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [OrderSafetyCard(orderId: 'demo-job-3')],
      ),
    )));
    await tester.pump(const Duration(milliseconds: 300));
    await _snap(tester, 'safety-order-card');

    // 5. The row where the driver actually meets it: the order screen.
    DeliveryState.instance.mine = [
      DeliveryJob.fromRow({
        'id': 'demo-job-3',
        'code': 'OM-1039',
        'status': 'onTheWay',
        'total': 178.0,
        'payment_method': 'cash',
        'payment_state': 'none',
        'zone': 'العجمي',
        'address': {
          'label': 'المنزل',
          'receiver': 'كريم فؤاد',
          'street': 'شارع البيطاش الرئيسي 22',
          'city': 'الإسكندرية',
        },
        'note': 'الدور التالت',
        'created_at': '2026-12-13T07:40:00.000Z',
        'customer_name': 'كريم فؤاد',
        'customer_phone': '01229998877',
        'driver_id': 'demo-driver',
        'dispatched_at': '2026-12-13T08:00:00.000Z',
        'lines': [
          {
            'id': 'dl5',
            'name': 'لبن كامل الدسم',
            'emoji': '🥛',
            'unit': 'علبة',
            'price': 34.0,
            'quantity': 2,
            'barcode': '',
          },
        ],
      }),
    ];
    await tester.pumpWidget(app(const DeliveryOrderDetailPage(jobId: 'demo-job-3')));
    await tester.pump(const Duration(seconds: 2));
    await _snap(tester, 'safety-order-page');

    // Let the countdown timers go before teardown.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });
}
