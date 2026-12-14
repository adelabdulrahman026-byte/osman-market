import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_orders_page.dart';
import 'package:osman_market/merchant/catalog_edit.dart';
import 'package:osman_market/merchant/merchant_content_page.dart';
import 'package:osman_market/merchant/merchant_reviews_page.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/storage_service.dart';

import 'pump_helper.dart';

/// Screenshots of the merchant orders screen in both shapes: the split view on
/// a wide screen and the list on a phone. Writes PNGs to /tmp/preview.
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

/// Same product with a deliberately long Arabic name, the case that broke
/// when the details pane was squeezed into a narrow column on a phone.
Product _renamed(Product p, String name) => Product(
      id: p.id,
      name: name,
      subtitle: p.subtitle,
      price: p.price,
      unit: p.unit,
      categoryId: p.categoryId,
      emoji: p.emoji,
      tint: p.tint,
      imageUrl: p.imageUrl,
      barcode: p.barcode,
      stock: p.stock,
    );

/// The same demo order, but placed [age] ago, so the prep clock can be
/// photographed in each of its three states.
Order _aged(
  MerchantState state,
  int id,
  OrderStatus status,
  Duration age, {
  String customerPhone = '',
}) {
  final d = state.demoOrder(id, status);
  return Order(
    id: d.id,
    code: d.code,
    lines: d.lines,
    subtotal: d.subtotal,
    deliveryFee: d.deliveryFee,
    discount: d.discount,
    total: d.total,
    paymentMethod: d.paymentMethod,
    paymentState: d.paymentState,
    status: status,
    createdAt: DateTime.now().subtract(age),
    address: d.address,
    zoneName: d.zoneName,
    etaMinutes: d.etaMinutes,
    // Pinned here rather than left to the Address default: whether the call
    // button appears must be decided by this number, not by whatever default
    // a given tree happens to carry.
    customerPhone: customerPhone,
  );
}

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

  testWidgets('merchant orders screens', (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    final first = state.demoOrder(1, OrderStatus.awaitingMerchant);
    first.lines[0].product = _renamed(first.lines[0].product,
        'دريم جيلي اناناس ٧٠ جم عبوة عائلية كبيرة بالكرتونة هدية');
    state.orders
      ..clear()
      ..addAll([
        first,
        state.demoOrder(2, OrderStatus.confirmed),
        state.demoOrder(3, OrderStatus.delivered),
      ]);
    state.authReady = true;
    state.isLoading = false;

    Widget app(Widget home) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(isMerchant: true),
          builder: (c, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: home,
        );

    // Wide: the split screen.
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(900);
    await _snap(tester, 'm_orders_wide');

    // Phone: the list, then the order opened full width over it.
    tester.view.physicalSize = const Size(400, 860);
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(900);
    await _snap(tester, 'm_orders_phone');

    // On a phone the split now shows the tapped order beside the list.
    await tester.tap(find.textContaining('OSM-D1').first);
    await tester.settleFor(700);
    await _snap(tester, 'm_orders_phone_detail');

    // Tablet: two panes stay, and the details pane gets real width.
    tester.view.physicalSize = const Size(760, 1024);
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(900);
    await _snap(tester, 'm_orders_tablet_split');

    // The long name inside the split's details pane.
    await tester.tap(find.textContaining('OSM-D1').first);
    await tester.settleFor(500);
    await _snap(tester, 'm_orders_tablet_long');

    // The narrowest width that still splits: 700.
    tester.view.physicalSize = const Size(700, 1000);
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(900);
    await _snap(tester, 'm_orders_700_split');


    // Closed shop: the pill turns red and a bar explains it.
    state.storeOpen = false;
    state.notifyForTest();
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(600);
    await _snap(tester, 'm_orders_closed');
    state.storeOpen = true;
    state.notifyForTest();

    // Prep clocks: fresh, urgent, and late on one screen.
    state.orders
      ..clear()
      ..addAll([
        _aged(state, 1, OrderStatus.awaitingMerchant, const Duration(minutes: 4)),
        _aged(state, 2, OrderStatus.preparing, const Duration(minutes: 17)),
        _aged(state, 3, OrderStatus.confirmed, const Duration(minutes: 30)),
      ]);
    state.prepMinutes = 20;
    state.notifyForTest();
    tester.view.physicalSize = const Size(400, 860);
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(600);
    await _snap(tester, 'm_orders_timers');

    // A substitute offer nobody answered: the call button appears only once
    // the offer is older than five minutes.
    final stale = _aged(
        state, 4, OrderStatus.awaitingMerchant, const Duration(minutes: 12),
        customerPhone: '01000000042');
    stale.lines[0].lineStatus = 'substitute_offered';
    stale.lines[0].substituteName = 'دريم جيلي فراولة ٧٠ جم';
    stale.lines[0].substituteOfferedAt =
        DateTime.now().subtract(const Duration(minutes: 6));
    final fresh = _aged(
        state, 5, OrderStatus.awaitingMerchant, const Duration(minutes: 3));
    fresh.lines[0].lineStatus = 'substitute_offered';
    fresh.lines[0].substituteOfferedAt =
        DateTime.now().subtract(const Duration(minutes: 2));
    state.orders
      ..clear()
      ..addAll([stale, fresh]);
    state.notifyForTest();
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(600);
    await _snap(tester, 'm_orders_offer_call');
    expect(find.byIcon(Icons.call_rounded), findsWidgets,
        reason: 'the offer older than five minutes offers a call');

    // The same stale offer on an order whose number is masked (a staff account
    // without view_phone): the number is still shown, but there is no call
    // button, because dialling it cannot connect. Pinned so nobody deletes the
    // guard later because a test asked for the icon.
    final masked = _aged(
        state, 6, OrderStatus.awaitingMerchant, const Duration(minutes: 12),
        customerPhone: '012****0595');
    masked.lines[0].lineStatus = 'substitute_offered';
    masked.lines[0].substituteName = 'دريم جيلي فراولة ٧٠ جم';
    masked.lines[0].substituteOfferedAt =
        DateTime.now().subtract(const Duration(minutes: 6));
    state.orders
      ..clear()
      ..addAll([masked]);
    state.notifyForTest();
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(600);
    expect(find.byIcon(Icons.call_rounded), findsNothing,
        reason: 'a masked phone must not offer a call button');
    expect(find.textContaining('012****0595'), findsWidgets,
        reason: 'the masked number is still shown to the merchant');

    // The prep-time setting.
    state.orders
      ..clear()
      ..addAll([
        _aged(state, 1, OrderStatus.awaitingMerchant, const Duration(minutes: 4)),
        _aged(state, 2, OrderStatus.preparing, const Duration(minutes: 17)),
        _aged(state, 3, OrderStatus.confirmed, const Duration(minutes: 30)),
      ]);
    state.notifyForTest();
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(600);
    await tester.tap(find.byTooltip('وقت التجهيز (20 دقيقة)'));
    await tester.settleFor(500);
    await _snap(tester, 'm_orders_prep_dialog');
    await tester.tap(find.text('رجوع'));
    await tester.settleFor(300);

    // The product editor's brand picker.
    state.brands = [
      {'id': 'b1', 'name': 'جهينة', 'logo_url': '', 'sort': 1},
      {'id': 'b2', 'name': 'إيديتا', 'logo_url': '', 'sort': 2},
    ];
    state.notifyForTest();
    await tester.pumpWidget(app(Material(
      child: Scaffold(
      body: ProductEditSheet(
        hit: CatalogHit({
          'id': 'p1',
          'name': 'جبنة رومي',
          'price': 120,
          'stock': 8,
          'category_id': '',
          'image_url': '',
          'is_active': true,
          'brand_id': 'b2',
          'merchant_locked': [],
        }),
      ),
      ),
    )));
    await tester.settleFor(600);
    await _snap(tester, 'm_product_brand');


    // Brands editor.
    state.brands = [
      {'id': 'b1', 'name': 'جهينة', 'logo_url': '', 'sort': 1},
      {'id': 'b2', 'name': 'إيديتا', 'logo_url': '', 'sort': 2},
    ];
    state.notifyForTest();
    await tester.pumpWidget(app(const MerchantBrandsPage()));
    await tester.settleFor(400);
    await _snap(tester, 'm_brands');

    // Reviews, with two rows to show the delete control. Seeded after the
    // first pump: the page loads on its own and would clear a pre-set list.
    await tester.pumpWidget(app(const MerchantReviewsPage()));
    await tester.settleFor(300);
    state.reviews = [
      {
        'id': 'r1',
        'product_id': '',
        'name': 'أحمد',
        'stars': 5,
        'body': 'الطلب وصل بسرعة والتغليف ممتاز',
        'created_at': DateTime.now().toIso8601String(),
      },
      {
        'id': 'r2',
        'product_id': '',
        'name': 'منى',
        'stars': 3,
        'body': 'المنتج كويس بس التوصيل اتأخر شوية',
        'created_at': DateTime.now().toIso8601String(),
      },
    ];
    state.reviewsLoading = false;
    state.notifyForTest();
    await tester.settleFor(900);
    await _snap(tester, 'm_reviews');

    // The orders page runs a one-second clock; dispose it so the test ends
    // without a pending timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor(100);
  });
}
