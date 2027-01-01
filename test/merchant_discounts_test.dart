import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_discounts_page.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

Product discounted(String id, {bool active = true, int shelf = 30, int? online = 22}) =>
    Product(
      id: id,
      name: id,
      subtitle: '',
      price: shelf.toDouble(),
      onlinePrice: online?.toDouble(),
      discountActive: active,
      unit: 'قطعة',
      categoryId: '',
      emoji: '🧴',
      tint: Colors.blue,
      stock: 10,
    );

void main() {
  test('a discount that is switched off charges the shelf price again', () {
    final on = discounted('فيتا');
    expect(on.sellingPrice, 22);
    expect(on.compareAtPrice, 30);
    expect(on.discountPercent, 27);
    expect(on.savingsAmount, 8);
    expect(on.hasDiscountValue, isTrue);

    final off = on.withDiscountActive(false);
    // The value is still on the row, so switching it back on restores it.
    expect(off.onlinePrice, 22);
    expect(off.hasDiscountValue, isTrue);
    // Nothing about it reaches the customer while it is off.
    expect(off.sellingPrice, 30);
    expect(off.compareAtPrice, isNull);
    expect(off.discountPercent, 0);
    expect(off.savingsAmount, 0);
    expect(off.withDiscountActive(true).sellingPrice, 22);
  });

  test('a product with no discount value is not in the list', () {
    final plain = discounted('مياه', shelf: 7, online: null);
    expect(plain.hasDiscountValue, isFalse);
  });

  testWidgets('the screen lists only discounted products, with a switch each',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    MerchantState.instance.products = [
      discounted('فيتا المراعي 250 جم'),
      discounted('سمنة روابى', active: false, shelf: 210, online: 170),
      discounted('مياه ايلانو', shelf: 7, online: null),
    ];
    await tester.pumpWidget(
        MaterialApp(theme: buildAppTheme(), home: const MerchantDiscountsPage()));
    await tester.settleFor();

    // Two of the three carry a discount; the water has none and stays out.
    // The name shows twice on a row: on the card and inside the photo
    // placeholder, which has no picture in a test.
    expect(find.text('فيتا المراعي 250 جم'), findsWidgets);
    expect(find.text('سمنة روابى'), findsWidgets);
    expect(find.text('مياه ايلانو'), findsNothing);

    // One switch per row, and the off one says so.
    expect(find.byType(Switch), findsNWidgets(2));
    expect(find.text('الخصم مقفول'), findsOneWidget);
    expect(find.text('٢ صنف عليه خصم'), findsOneWidget);
    expect(find.text('شغال ١ · مقفول ١'), findsOneWidget);

    // The two bulk buttons are there for the whole list.
    expect(find.text('شغّل الكل'), findsOneWidget);
    expect(find.text('اقفل الكل'), findsOneWidget);

    // Flipping one switch moves the counts and keeps the row.
    await tester.tap(find.byType(Switch).first);
    await tester.settleFor();
    expect(find.text('شغال ٠ · مقفول ٢'), findsOneWidget);
    expect(find.text('الخصم مقفول'), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox());
    MerchantState.instance.products = [];
  });
}
