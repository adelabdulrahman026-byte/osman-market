import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_notifications_page.dart';
import 'package:osman_market/merchant/safety_feed.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';

import 'pump_helper.dart';

/// Screenshot of the merchant safety notifications screen with real-looking
/// rows, plus the read/unread behaviour the bell count depends on.
Future<void> _fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final one = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    one.addFont(f('assets/fonts/Tajawal-$w.ttf'));
  }
  await one.load();
  final roots = <String?>[
    Platform.environment['FLUTTER_ROOT'],
    Platform.environment['HOME'] == null
        ? null
        : '${Platform.environment['HOME']}/work/flutter',
  ];
  for (final root in roots) {
    if (root == null || root.isEmpty) continue;
    final candidate = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (candidate.existsSync()) {
      final m = FontLoader('MaterialIcons')..addFont(f(candidate.path));
      await m.load();
      break;
    }
  }
}

Future<void> _snap(WidgetTester tester, String name) async {
  Directory('/tmp/preview').createSync(recursive: true);
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final w = e.widget as Image;
      try {
        await precacheImage(w.image, e);
      } catch (_) {}
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 2.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

MerchantSafetyEvent _event({
  required String id,
  required String orderCode,
  required String orderId,
  required String trigger,
  required String outcome,
  required Duration ago,
}) =>
    MerchantSafetyEvent(
      id: id,
      orderId: orderId,
      orderCode: orderCode,
      trigger: trigger,
      outcome: outcome,
      occurredAt: DateTime.now().subtract(ago),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget app(Widget home) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(isMerchant: true),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: home,
      );

  testWidgets('merchant safety notifications screen', (tester) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final order = MerchantState.instance.demoOrder(1, OrderStatus.preparing);
    await tester.pumpWidget(app(const MerchantNotificationsPage()));
    await tester.settleFor(400);

    MerchantSafetyFeed.instance.seedForTest([
      _event(
        id: 'e1',
        orderCode: order.code,
        orderId: order.id,
        trigger: 'stationary',
        outcome: 'no_answer',
        ago: const Duration(minutes: 3),
      ),
      _event(
        id: 'e2',
        orderCode: 'OSM-1004',
        orderId: 'other-2',
        trigger: 'impact',
        outcome: 'accident_ok',
        ago: const Duration(minutes: 41),
      ),
      _event(
        id: 'e3',
        orderCode: 'OSM-1001',
        orderId: 'other-3',
        trigger: 'stationary',
        outcome: 'emergency_call',
        ago: const Duration(hours: 3, minutes: 20),
      ),
    ], read: const {'e3'});
    await tester.settleFor(300);
    await _snap(tester, 'm_safety_notifications');
  });

  testWidgets('unread count drops when a row is opened', (tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final order = MerchantState.instance.demoOrder(1, OrderStatus.preparing);
    MerchantState.instance.orders
      ..clear()
      ..add(order);

    await tester.pumpWidget(app(const MerchantNotificationsPage()));
    await tester.settleFor(300);

    MerchantSafetyFeed.instance.seedForTest([
      _event(
        id: 'r1',
        orderCode: order.code,
        orderId: order.id,
        trigger: 'stationary',
        outcome: 'no_answer',
        ago: const Duration(minutes: 2),
      ),
      _event(
        id: 'r2',
        orderCode: order.code,
        orderId: order.id,
        trigger: 'impact',
        outcome: 'accident_ok',
        ago: const Duration(minutes: 9),
      ),
    ]);
    await tester.settleFor(200);
    expect(MerchantSafetyFeed.instance.unreadCount, 2);

    await tester.tap(find.textContaining(order.code).first);
    await tester.settleFor(400);
    expect(MerchantSafetyFeed.instance.unreadCount, 1);
    expect(MerchantSafetyFeed.instance.isUnread(MerchantSafetyFeed.instance.events[1]), isTrue);
  });
}
