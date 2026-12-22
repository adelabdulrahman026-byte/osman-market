import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/pages/product_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'pump_helper.dart';

/// The reported bug: pos-7711 «100جم خلنجان ناعم» costs 16, and its barcode is
/// the bare string "196", which belongs to a different product on the old
/// catalogue (ملاحه الضحى كركم ناعم 70 جم, 65). The grid card showed 16 and the
/// detail page showed 65, because the page resolved a live price by barcode.
///
/// One stored number is the price everywhere. The page must never show another
/// product's number, and it must not need the network to know its own price.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  testWidgets('the detail page shows the stored price, not the barcode match',
      (tester) async {
    final product = productFromRow(<String, dynamic>{
      'id': 'pos-7711',
      'name': '100جم خلنجان ناعم',
      'price': 16,
      'unit': 'قطعة',
      'category_id': 'pos-cat-785bca8425',
      'stock': 4,
      'barcode': '196',
      'image_url': '',
    });
    final state = AppState()..phase = AppPhase.ready;
    state.setServerProductsForTest([product]);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: ProductPage(product: product),
      ),
    ));
    await tester.settleFor(900);

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .toList();
    // The detail page prints its prices in Arabic digits now.
    final stored = egpAr(16).replaceAll(' ج.م', '');
    final other = egpAr(65).replaceAll(' ج.م', '');
    expect(texts.any((t) => t.contains(stored)), isTrue,
        reason: 'the stored price 16 must be on the page');
    expect(texts.any((t) => t.contains(other)), isFalse,
        reason: "another product's price 65 must never appear");
  });

  test('a cart line comes back even when its catalogue page is not loaded',
      () async {
    SharedPreferences.setMockInitialValues({
      'osman.cart': '[{"product_id":"pos-7711","product_name":"100جم خلنجان ناعم",'
          '"image_url":"","barcode":"196","unit":"قطعة","price":16,'
          '"vat_percent":0,"vat_included":true,"quantity":2}]',
    });
    StorageService.resetForTests();
    await StorageService.init();

    final state = AppState()..restoreForTest();

    expect(state.cart.length, 1);
    expect(state.cart.first.product.id, 'pos-7711');
    expect(state.cart.first.product.price, 16);
    expect(state.cart.first.quantity, 2);
  });
}
