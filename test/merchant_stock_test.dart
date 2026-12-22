import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/services/location_service.dart';
import 'package:osman_market/merchant/merchant_dashboard_page.dart';
import 'package:osman_market/merchant/merchant_products_page.dart';
import 'package:osman_market/merchant/merchant_stock_shortage_page.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/core/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Product item(String id, int stock, int threshold) => Product(
    id: id,
    name: id,
    subtitle: '',
    price: 20,
    unit: 'قطعة',
    categoryId: '',
    emoji: '',
    tint: Colors.blue,
    stock: stock.toDouble(),
    lowStockThreshold: threshold);
void main() {
  test('demo polygon zone save survives refresh and delete', () async {
    SharedPreferences.setMockInitialValues({});
    final s = MerchantState.instance;
    s.managedZones = [];
    expect(
        await s.saveContentRow('zones', {
          'name': 'test',
          'polygon': [
            {'lat': 0, 'lng': 0},
            {'lat': 1, 'lng': 0},
            {'lat': 0, 'lng': 1}
          ],
          'delivery_fee': 18
        }),
        isNull);
    final id = s.managedZones.single['id'];
    s.managedZones = [];
    await s.refresh();
    expect(s.managedZones.single['delivery_fee'], 18);
    expect(s.managedZones.single['polygon'].length, 3);
    await s.deleteContentRow('zones', id);
    await s.refresh();
    expect(s.managedZones, isEmpty);
  });

  test('polygon boundary overrides radius and inactive zones never match', () {
    const polygon = [
      GeoPoint(0, 0),
      GeoPoint(0, 1),
      GeoPoint(1, 1),
      GeoPoint(1, 0)
    ];
    const zone = Zone(
        id: 'poly',
        name: 'p',
        city: '',
        emoji: '',
        lat: .5,
        lng: .5,
        radiusKm: 999,
        votes: 0,
        polygon: polygon);
    expect(
        LocationService.instance
            .resolveZone([zone], const GeoPoint(.5, .5))?.id,
        'poly');
    expect(LocationService.instance.resolveZone([zone], const GeoPoint(2, 2)),
        isNull);
    const inactive = Zone(
        id: 'off',
        name: 'off',
        city: '',
        emoji: '',
        lat: 0,
        lng: 0,
        radiusKm: 999,
        votes: 0,
        isActive: false);
    expect(
        LocationService.instance.resolveZone([inactive], const GeoPoint(0, 0)),
        isNull);
  });

  test('order lines preserve purchase price when catalog changes', () {
    final o = Order.fromJson({
      'id': 'o',
      'lines': [
        {
          'product_id': 'a',
          'product_name': 'original',
          'price': 20,
          'quantity': 2,
          'barcode': 'old'
        }
      ]
    }, [
      item('a', 10, 5)
    ]);
    expect(o.lines.first.product.price, 20);
    expect(o.lines.first.product.name, 'original');
    expect(o.lines.first.product.barcode, 'old');
  });

  test('checkout adds only exclusive VAT and uses the selected zone fee', () {
    final state = AppState();
    state.zone = const Zone(
        id: 'z',
        name: 'test',
        city: '',
        emoji: '',
        lat: 0,
        lng: 0,
        radiusKm: 1,
        votes: 0,
        deliveryFee: 18);
    state.cart.add(CartLine(
        product: const Product(
            id: 'p',
            name: 'p',
            subtitle: '',
            price: 100,
            unit: '',
            categoryId: '',
            emoji: '',
            tint: Colors.blue,
            vatPercent: 14,
            vatIncluded: false),
        quantity: 1));
    expect(state.vatAmount, 14);
    expect(state.vatAdded, 14);
    expect(state.deliveryFee, 18);
    expect(state.total, 132);
    state.cart.clear();
    state.cart.add(CartLine(
        product: const Product(
            id: 'i',
            name: 'i',
            subtitle: '',
            price: 114,
            unit: '',
            categoryId: '',
            emoji: '',
            tint: Colors.blue,
            vatPercent: 14,
            vatIncluded: true),
        quantity: 1));
    expect(state.vatAmount, closeTo(14, .001));
    expect(state.vatAdded, 0);
    expect(state.total, 132);
  });

  test('per-product VAT distinguishes inclusive and added tax', () {
    final inclusive = Product(
        id: 'i',
        name: 'i',
        subtitle: '',
        price: 114,
        unit: '',
        categoryId: '',
        emoji: '',
        tint: Colors.blue,
        vatPercent: 14,
        vatIncluded: true);
    final added = Product(
        id: 'a',
        name: 'a',
        subtitle: '',
        price: 100,
        unit: '',
        categoryId: '',
        emoji: '',
        tint: Colors.blue,
        vatPercent: 14,
        vatIncluded: false);
    expect(inclusive.vatFor(114), closeTo(14, .001));
    expect(added.vatFor(100), closeTo(14, .001));
    expect(
        productFromServer({
          'id': 'x',
          'stock': 12,
          'vat_percent': 14,
          'vat_included': false
        }).vatPercent,
        14);
  });

  test(
      'demo catalog edits and threshold survive refresh without losing other products',
      () async {
    SharedPreferences.setMockInitialValues({});
    final state = MerchantState.instance;
    state.products = [item('a', 50, 8), item('b', 20, 3)];
    expect(await state.upsertProducts([item('a', 7, 8)]), isNull);
    state.products = [];
    await state.refresh();
    expect(state.products.length, 2);
    expect(state.products.firstWhere((p) => p.id == 'a').stock, 7);
    expect(state.products.firstWhere((p) => p.id == 'a').lowStockThreshold, 8);
    await state.deleteProduct('a');
    state.products = [];
    await state.refresh();
    expect(state.products.map((p) => p.id), ['b']);
  });
  testWidgets('a low stock product never opens a popup', (tester) async {
    SharedPreferences.setMockInitialValues({});
    MerchantState.instance.products = [item('منتج قليل', 3, 5)];
    MerchantState.instance.orders = [];
    await tester.pumpWidget(
        MaterialApp(theme: buildAppTheme(), home: const MerchantDashboard()));
    await tester.settleFor();

    // The heads-up lives in the notifications now, silent. Nothing opens over
    // the merchant's screen, not on open and not on a refresh.
    expect(find.text('خلي بالك، المنتج قرب يخلص'), findsNothing);
    MerchantState.instance.notifyListeners();
    await tester.settleFor();
    expect(find.text('خلي بالك، المنتج قرب يخلص'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('the shortage screen is the low-stock surface now',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
        MaterialApp(theme: buildAppTheme(), home: const MerchantStockShortagePage()));
    await tester.settleFor();

    // The page he reaches from the bell is the shortage list, with both counts.
    expect(find.text('نواقص المخزون'), findsOneWidget);
    expect(find.text('خلص من المخزون'), findsOneWidget);
    expect(find.text('قرب يخلص'), findsOneWidget);
    // With no server it says so instead of showing an empty list as if the
    // market had nothing to sell.
    expect(find.text('مفيش اتصال بالسيرفر'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a shortage row opens the product editor on that product',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final product = item('منتج قليل', 3, 5);
    await tester.pumpWidget(MaterialApp(
        theme: buildAppTheme(),
        home: MerchantProductsPage(initialProduct: product)));
    await tester.settleFor();

    // One tap from the shortage list lands on this product's own editor.
    expect(find.text('منتج قليل'), findsWidgets);
    expect(find.text('3'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  test('the bell and the screen read the same counts', () {
    final feed = MerchantLowStockFeed.instance;
    var notified = 0;
    feed.addListener(() => notified++);
    feed.applyCounts(5, 2);
    expect(feed.total, 5);
    expect(feed.outOfStock, 2);
    expect(feed.loaded, isTrue);
    expect(notified, 1);
  });

  testWidgets('the merchant reads a whole stock as 3, and can save 2.5',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    MerchantState.instance.products = [item('منتج', 3, 5)];
    MerchantState.instance.orders = [];
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: const MerchantProductsPage(),
    ));
    await tester.settleFor();

    // The list says «المخزون: 3», never «3.0».
    for (var i = 0; i < 6; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.settleFor(400);
      if (find.textContaining('المخزون: 3 ').evaluate().isNotEmpty) break;
    }
    expect(find.textContaining('المخزون: 3 '), findsOneWidget);

    // A weighed stock reads as a fraction, and a whole one never grows a «.0»
    // in the list or in the field the merchant edits.
    expect(stockText(2.5), '2.5');
    expect(stockText(3), '3');

    await tester.pumpWidget(const SizedBox());
  });

}
