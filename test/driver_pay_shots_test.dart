import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/driver_pay.dart';
import 'package:osman_market/merchant/driver_pay_page.dart';
import 'package:osman_market/merchant/merchant_content_page.dart';
import 'package:osman_market/merchant/order_split_page.dart';
import 'package:osman_market/merchant/split_plan.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/services/storage_service.dart';

import 'pump_helper.dart';

/// Screenshots of the driver pay rate card and of the split editor showing
/// what each load pays its driver. Writes PNGs to /tmp/preview.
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
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 1.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

const _ladder = DriverPayRule(
  enabled: true,
  tiers: [
    DriverPayTier(minOrderValue: 0, amountEgp: 10),
    DriverPayTier(minOrderValue: 100, amountEgp: 15),
    DriverPayTier(minOrderValue: 200, amountEgp: 20),
  ],
);

SplitLine _line(
  String id,
  String name,
  int qty,
  int unitGrams,
  double price, {
  String? driver,
  int? slot,
  String productId = 'osm-1',
}) =>
    SplitLine(
      id: id,
      name: name,
      quantity: qty,
      grams: unitGrams * qty,
      driverId: driver,
      slot: slot,
      status: 'ok',
      productId: productId,
      unitGrams: unitGrams,
      weightSource: splitWeightFromCategory,
      price: price,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => '/tmp',
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  Widget app(Widget home) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(isMerchant: true),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: home,
      );

  testWidgets('driver pay rate card', (tester) async {
    await tester.runAsync(_fonts);
    MerchantState.instance.driverPay = _ladder;
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: DriverPayView()),
    )));
    await tester.settleFor(1200);
    MerchantState.instance.driverPay = _ladder;
    await tester.pump();
    await _snap(tester, 'merchant_driver_pay');

    // Editing a tier.
    await tester.tap(find.text('من 100 ج.م'));
    await tester.settleFor(800);
    await _snap(tester, 'merchant_driver_pay_tier');
  });

  testWidgets('the rate card sits next to the split settings', (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    state.driverPay = _ladder;
    state.products = [];
    state.offers = [];
    state.banners = [];
    state.categories = [];
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const MerchantContentPage()));
    await tester.settleFor(1200);
    state.driverPay = _ladder;
    await tester.pump();
    await _snap(tester, 'merchant_content_tabs');
    // شكل المحتوى الجديد (كروت كبيرة): الأجور بقت كارت بيتفتح منه صفحة،
    // مش تاب في شريط ثابت.
    await tester.tap(find.text('أجور الكباتن'));
    await tester.settleFor(900);
    state.driverPay = _ladder;
    await tester.pump();
    await _snap(tester, 'merchant_content_driver_pay_tab');
  });

  testWidgets('split editor shows what each load pays', (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    state.splitSettings = SplitSettings.defaults;
    state.driverPay = _ladder;
    state.splitDrivers = [
      {
        'id': 'd1',
        'name': 'أحمد سيد',
        'phone': '01000000001',
        'vehicle_type': 'motorcycle',
        'active': true,
        'blocked': false,
      },
    ];
    final loads = [
      SplitLoad(
        slot: 1,
        driverId: 'd1',
        lines: [
          _line('l1', 'ابو عوف بن سادة غامق 200جم', 4, 1000, 32.5,
              driver: 'd1', slot: 1),
          _line('l2', 'Amr تونة مفتتة بالفلفل 140 جرام', 3, 140, 18.0,
              driver: 'd1', slot: 1, productId: 'osm-2'),
        ],
      ),
      SplitLoad(
        slot: 2,
        lines: [
          _line('l4', 'هيرمان مايونيز 236 مل', 6, 800, 12.0,
              slot: 2, productId: 'osm-4'),
        ],
      ),
    ];
    tester.view.physicalSize = const Size(390, 1500);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(OrderSplitPage(
      orderId: 'qa-order',
      code: 'OSM-1007',
      deliveryFee: 30,
      status: 'awaitingMerchant',
      debugLoads: loads,
      debugChargedLoads: 3,
    )));
    await tester.settleFor(1200);
    state.driverPay = _ladder;
    await tester.pump();
    await _snap(tester, 'merchant_order_split_pay');

    // Load 1 has a captain, so the amount is his. Load 2 has none, so it must
    // read as what the load pays whoever takes it, not as a promise.
    expect(find.textContaining('أجر الكابتن 15 ج.م'), findsOneWidget);
    expect(find.textContaining('لو خدها كابتن: 10 ج.م'), findsOneWidget);
    expect(find.textContaining('أجر الكابتن 10 ج.م'), findsNothing);
  });
}
