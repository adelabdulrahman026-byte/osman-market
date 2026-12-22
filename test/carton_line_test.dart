import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_state.dart';

/// The owner added a carton of eggs, and by the payment step it was plain
/// eggs: the cart line had been re-read from the base product row, which is
/// priced and labelled by the piece.
///
/// A carton line must stay a carton from the chooser to the row the server
/// receives: same unit, same price, and the thirty pieces the order sends.
Product _base() => Product(
      id: 'pos-eggs',
      name: 'بالعدد بيض أحمر',
      subtitle: '٣٠ حبة',
      price: 50,
      unit: 'قطعة',
      categoryId: 'dairy',
      emoji: '🥚',
      tint: const Color(0xFFFFF6E5),
      stock: 300,
      unit2Label: 'كرتونة',
      unit2Price: 146,
      unit2Factor: 30,
    );

AppState _stateWithCart(String cartJson) {
  final state = AppState()..phase = AppPhase.ready;
  state.setServerProductsForTest([_base()]);
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  test('the carton goes into the cart as a carton', () {
    final state = _stateWithCart('');
    final carton = _base().asUnit2();

    expect(state.addToCart(carton), isTrue);

    final line = state.cart.single;
    expect(line.product.unit, 'كرتونة');
    expect(line.product.price, 146);
    expect(line.product.piecesPerUnit, 30);
    expect(state.subtotal, 146);
  });

  test('the stored cart line carries the unit and the pieces in it', () {
    final state = _stateWithCart('');
    state.addToCart(_base().asUnit2());

    final row = state.cart.single.toJson();
    expect(row['unit'], 'كرتونة');
    expect(row['pieces_per_unit'], 30);
    expect(row['price'], 146);
  });

  test('a carton line comes back as a carton after the app restarts', () async {
    // What the phone writes when the customer adds one carton.
    SharedPreferences.setMockInitialValues({
      'osman.cart': jsonEncode([
        {
          'product_id': 'pos-eggs',
          'product_name': 'بالعدد بيض أحمر',
          'unit': 'كرتونة',
          'pieces_per_unit': 30,
          'price': 146,
          'quantity': 1,
          'vat_percent': 0,
          'vat_included': true,
        },
      ]),
    });
    StorageService.resetForTests();
    await StorageService.init();

    // The catalogue holds the *base* row: قطعة at 50.
    final state = AppState()
      ..phase = AppPhase.ready
      ..setServerProductsForTest([_base()])
      ..restoreForTest();

    final line = state.cart.single;
    expect(line.product.unit, 'كرتونة',
        reason: 'the catalogue row must not turn the carton back into pieces');
    expect(line.product.price, 146,
        reason: 'the carton price, not the piece price');
    expect(line.product.piecesPerUnit, 30,
        reason: 'thirty eggs, not one');
    expect(state.subtotal, 146);
  });

  test('a price move keeps the carton a carton', () {
    final carton = _base().asUnit2();
    final moved = carton.withPrice(150);
    expect(moved.unit, 'كرتونة');
    expect(moved.price, 150);
    expect(moved.piecesPerUnit, 30);
  });

  test('the order line the server receives is one carton of thirty', () {
    final state = _stateWithCart('');
    state.addToCart(_base().asUnit2());
    final line = state.cart.single;

    // exactly what the order_lines insert writes
    final unit = line.product.unit;
    final unitQty = line.quantity;
    final pieces = line.product.piecesPerUnit > 1
        ? line.quantity * line.product.piecesPerUnit
        : line.quantity;
    final price = line.price;

    expect(unit, 'كرتونة');
    expect(unitQty, 1);
    expect(pieces, 30);
    expect(price, 146);
  });

  group('the cart totals', () {
    double check(AppState state) {
      // The row the customer reads must be the sum of the rows above it.
      expect(
        state.total,
        closeTo(
          state.subtotal - state.discount + state.deliveryFee + state.vatAdded,
          0.001,
        ),
        reason: 'total must be subtotal - discount + delivery + added VAT',
      );
      return state.total;
    }

    test('one line adds up, delivery included', () {
      final state = _stateWithCart('');
      state.addToCart(_base());
      expect(state.subtotal, 50);
      expect(state.deliveryFee, greaterThan(0));
      expect(check(state), closeTo(50 + state.deliveryFee, 0.001));
    });

    test('several lines add up', () {
      final state = _stateWithCart('');
      state.addToCart(_base());
      state.addToCart(_base().asUnit2());
      expect(state.subtotal, 50 + 146);
      expect(check(state), closeTo(196 + state.deliveryFee, 0.001));
    });

    test('a coupon comes off the total and is shown as its own row', () {
      final state = _stateWithCart('');
      state.addToCart(_base());
      state.setPromoCode('SAVE10');
      state.setPromoPreviewForTest(
        const PromoPreview(ok: true, code: 'SAVE10', discount: 10),
      );
      expect(state.discount, 10);
      expect(check(state), closeTo(50 - 10 + state.deliveryFee, 0.001));
    });

    test('with a carton and a coupon the arithmetic still holds', () {
      final state = _stateWithCart('');
      state.addToCart(_base().asUnit2());
      state.addToCart(_base());
      state.setPromoCode('SAVE10');
      state.setPromoPreviewForTest(
        const PromoPreview(ok: true, code: 'SAVE10', discount: 10),
      );
      expect(state.subtotal, 196);
      expect(check(state), closeTo(196 - 10 + state.deliveryFee, 0.001));
    });
  });
}
