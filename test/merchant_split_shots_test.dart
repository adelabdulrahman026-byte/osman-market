import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/order_split_page.dart';
import 'package:osman_market/merchant/split_plan.dart';
import 'package:osman_market/merchant/split_settings_page.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/storage_service.dart';

import 'pump_helper.dart';

/// Screenshots of the two new split screens: the merchant's settings screen
/// and the split editor for one order. Writes PNGs to /tmp/preview.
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

SplitLine _line(
  String id,
  String name,
  int qty,
  int unitGrams, {
  String? driver,
  int? slot,
  String productId = 'osm-1',
  String source = splitWeightFromCategory,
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
      weightSource: source,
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

  testWidgets('split settings screen', (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    state.splitSettings = SplitSettings.defaults;
    state.categoryWeights = {
      'osm-dep-beverages': 1000,
      'osm-dep-canned-food': 800,
    };
    state.categories = const [
      Category(
          id: 'veg',
          name: 'خضروات وفاكهة',
          emoji: '🥬',
          colors: [Color(0xFFE8F6EC), Color(0xFF7CD39A)]),
      Category(
          id: 'osm-dep-canned-food',
          name: 'معلبات Canned food',
          emoji: '🥫',
          colors: [Color(0xFFFFF1E5), Color(0xFFFFB27A)]),
      Category(
          id: 'osm-dep-beverages',
          name: 'مشروبات Beverages',
          emoji: '🥤',
          colors: [Color(0xFFE9F1FF), Color(0xFF7CA8FF)]),
      Category(
          id: 'osm-dep-frozen-products',
          name: 'المجمدات Frozen products',
          emoji: '🧊',
          colors: [Color(0xFFE9F1FF), Color(0xFF7CA8FF)]),
      Category(
          id: 'osm-dep-unclassified',
          name: 'غير مصنف Unclassified',
          emoji: '📦',
          colors: [Color(0xFFF1F3F9), Color(0xFFB9C3D6)]),
    ];
    state.categoryFallbackIds = {'osm-dep-unclassified'};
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
    tester.view.physicalSize = const Size(390, 1750);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: SplitSettingsView()),
    )));
    await tester.settleFor(1200);
    await _snap(tester, 'merchant_split_settings');

    // The catch-all row explains itself instead of offering a pencil.
    await tester.tap(find.textContaining('غير مصنف').first);
    await tester.settleFor(800);
    await _snap(tester, 'merchant_split_catchall_dialog');
  });

  testWidgets('order split editor', (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    state.splitSettings = SplitSettings.defaults;
    state.splitDrivers = [
      {
        'id': 'd1',
        'name': 'أحمد سيد',
        'phone': '01000000001',
        'vehicle_type': 'motorcycle',
        'active': true,
        'blocked': false,
      },
      {
        'id': 'd2',
        'name': 'محمود عبد الله',
        'phone': '01000000002',
        'vehicle_type': 'bicycle',
        'active': true,
        'blocked': false,
      },
    ];
    final loads = [
      SplitLoad(
        slot: 1,
        driverId: 'd1',
        lines: [
          _line('l1', 'ابو عوف بن سادة غامق 200جم', 4, 1000,
              driver: 'd1', slot: 1),
          _line('l2', 'Amr تونة مفتتة بالفلفل 140 جرام', 3, 140,
              driver: 'd1',
              slot: 1,
              productId: 'osm-2',
              source: splitWeightFromProduct),
          _line('l3', 'دريم جيلى اناناس 70 جم', 2, 70,
              driver: 'd1',
              slot: 1,
              productId: 'osm-3',
              source: splitWeightFromProduct),
        ],
      ),
      SplitLoad(
        slot: 2,
        lines: [
          _line('l4', 'هيرمان مايونيز 236 مل', 6, 800,
              slot: 2,
              productId: 'osm-4',
              source: splitWeightFromFallback),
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
    await _snap(tester, 'merchant_order_split');

    // The driver picker: the first thing the merchant taps.
    await tester.tap(find.text('أحمد سيد').first);
    await tester.settleFor(800);
    await _snap(tester, 'merchant_split_driver_picker');

    // Close it and open the merge/remove menu on the first load.
    await tester.tapAt(const Offset(195, 40));
    await tester.settleFor(600);
    await tester.tap(find.byIcon(Icons.more_horiz_rounded).first);
    await tester.settleFor(800);
    await _snap(tester, 'merchant_split_load_menu');

    // Tapping an item: the sheet that lets him fix that item's weight.
    await tester.tapAt(const Offset(195, 40));
    await tester.settleFor(600);
    await tester.tap(find.textContaining('ابو عوف').first);
    await tester.settleFor(800);
    await _snap(tester, 'merchant_split_item_sheet');
  });
}
