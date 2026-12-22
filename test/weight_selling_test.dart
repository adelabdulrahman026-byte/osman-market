// Selling by weight: a kilo product is ordered as a quarter kilo or as an
// amount of money, the market weighs it for real, and the money moves with the
// scale weight. A normal product keeps behaving exactly as it did.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/core/weight.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/product_page.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/widgets/ui.dart';
import 'package:osman_market/widgets/weight_sheet.dart';

Product _product({
  String id = 'p1',
  String name = 'جبنة رومي',
  String unit = 'كيلو',
  double price = 240,
  double stock = 50,
  bool weighedByCategory = false,
}) =>
    Product(
      id: id,
      name: name,
      subtitle: '',
      price: price,
      unit: unit,
      categoryId: 'c1',
      emoji: '🧀',
      tint: Colors.blue,
      stock: stock,
      weighedByCategory: weighedByCategory,
    );

void main() {
  group('the weight arithmetic', () {
    test('a quarter kilo of a 240 pound kilo costs 60', () {
      expect(amountForWeight(0.25, 240), 60.0);
      expect(weightLabel(0.25), '٢٥٠ جم');
    });

    test('30 pounds of a 400 pound kilo is 75 grams', () {
      expect(weightForAmount(30, 400), 0.075);
      expect(amountForWeight(0.075, 400), 30.0);
    });

    test('the line total lands on the piastre, never on a third decimal', () {
      // 33.33 x 0.25 = 8.3325
      expect(roundMoney(33.33 * 0.25), 8.33);
      // 99.99 x 0.333 = 33.29667
      expect(roundMoney(99.99 * 0.333), 33.3);
      expect(amountForWeight(0.333, 99.99), 33.3);
    });

    test('weights read the way a customer reads them', () {
      expect(weightLabel(1), '١ كجم');
      expect(weightLabel(1.5), '١٫٥ كجم');
      expect(weightLabel(0.075), '٧٥ جم');
      expect(weightInputValue(1.0), '1');
      expect(weightInputValue(0.25), '0.25');
    });

    test('a weight unit or the weights department makes a product weighed', () {
      expect(isWeightUnit('كيلو'), isTrue);
      expect(isWeightUnit(' كيلو '), isTrue);
      expect(isWeightUnit('كجم'), isTrue);
      expect(isWeightUnit('قطعة'), isFalse);
      expect(isWeightUnit(''), isFalse);
      expect(isWeightUnit('زجاجة'), isFalse);
      expect(isWeightsCategory('موازين'), isTrue);
      expect(isWeightsCategory('الأوزان'), isTrue);
      expect(isWeightsCategory('ميزان'), isTrue);
      expect(isWeightsCategory('عطارة'), isFalse);
    });
  });

  group('the cart', () {
    test('a weighed line holds kilos, a piece line holds pieces', () {
      final state = AppState()..phase = AppPhase.ready;
      final cheese = _product();
      final bread = _product(id: 'p2', name: 'عيش', unit: 'قطعة', price: 15);

      state.addToCart(cheese, quantity: 0.25);
      state.addToCart(bread);
      state.addToCart(bread);

      expect(state.quantityOf('p1'), 0.25);
      expect(state.quantityOf('p2'), 2.0);
      expect(state.cart.first.total, 60.0);
      expect(state.cart.last.total, 30.0);
      // The badge counts the weighed line as one thing, not as a quarter.
      expect(state.cartCount, 3);
    });

    test('a weighed line steps by a quarter kilo and disappears at zero', () {
      final state = AppState()..phase = AppPhase.ready;
      final cheese = _product();
      state.addToCart(cheese, quantity: 0.25);
      state.increment(cheese);
      expect(state.quantityOf('p1'), 0.5);
      state.decrement(cheese);
      expect(state.quantityOf('p1'), 0.25);
      state.decrement(cheese);
      expect(state.cart, isEmpty);
    });

    test('a product in the weights department is weighed even without the unit',
        () {
      final state = AppState()..phase = AppPhase.ready;
      final loose = _product(unit: 'قطعة', weighedByCategory: true);
      state.addToCart(loose, quantity: 0.5);
      expect(state.cart.single.quantity, 0.5);
      expect(state.cart.single.isWeighed, isTrue);
    });
  });

  group('ordering by amount', () {
    test('30 pounds stays exactly 30, not 30.09 from a rounded weight', () {
      final state = AppState()..phase = AppPhase.ready;
      final pepper = _product(name: 'فلفل اسود', price: 510);
      state.addToCart(pepper, amount: 30);

      final line = state.cart.single;
      // 30 / 510 = 0.0588 kg, kept to the gram.
      expect(line.quantity, 0.059);
      expect(line.wantedQuantity, 0.059);
      // The line is priced so it costs the 30 the customer typed.
      expect(line.total, 30.0);
      expect(egp(line.total), '30 ج.م');
    });

    test('a kilo price that divides evenly needs no adjustment', () {
      final state = AppState()..phase = AppPhase.ready;
      final cheese = _product(price: 400);
      state.addToCart(cheese, amount: 100);
      final line = state.cart.single;
      expect(line.quantity, 0.25);
      expect(line.total, 100.0);
      expect(line.price, 400);
    });
  });

  group('the order total', () {
    test('three lines: a quarter kilo, 30 pounds worth, and a piece', () {
      final cheese = _product(); // 240 a kilo
      final pepper = _product(id: 'p2', name: 'فلفل اسود', price: 400);
      final bread =
          _product(id: 'p3', name: 'عيش', unit: 'قطعة', price: 15);

      final lines = [
        CartLine(product: cheese, quantity: 0.25, requestedQuantity: 0.25),
        CartLine(
            product: pepper,
            quantity: weightForAmount(30, 400),
            requestedQuantity: weightForAmount(30, 400)),
        CartLine(product: bread, quantity: 2),
      ];
      final subtotal =
          roundMoney(lines.fold<double>(0, (sum, line) => sum + line.total));

      expect(lines[0].total, 60.0);
      expect(lines[1].total, 30.0);
      expect(lines[2].total, 30.0);
      expect(subtotal, 120.0);
      // Delivery 15, no discount: what the customer owes.
      expect(roundMoney(subtotal + 15), 135.0);
    });

    test('the scale weight moves the line and the order, and the difference '
        'is what the customer sees', () {
      final cheese = _product();
      final line =
          CartLine(product: cheese, quantity: 0.25, requestedQuantity: 0.25);

      // The market weighed 280 grams instead of 250.
      line.actualQuantity = 0.28;
      line.quantity = 0.28;

      expect(line.total, 67.2);
      expect(roundWeight(line.weightDifference), 0.03);
      expect(line.priceDifference, 7.2);
      expect(weightLabel(line.weightDifference.abs()), '٣٠ جم');
    });
  });

  group('the merchant weighs a line', () {
    test('the order total is recomputed from the scale weight', () async {
      final merchant = MerchantState.instance;
      final cheese = _product();
      final bread = _product(id: 'p3', name: 'عيش', unit: 'قطعة', price: 15);
      final order = Order(
        id: 'o1',
        code: 'OSM-1005',
        lines: [
          CartLine(product: cheese, quantity: 0.25, requestedQuantity: 0.25),
          CartLine(product: bread, quantity: 2),
        ],
        subtotal: 90,
        vatAmount: 0,
        vatAdded: 0,
        deliveryFee: 15,
        discount: 0,
        total: 105,
        paymentMethod: PaymentMethod.cash,
        paymentState: PaymentState.none,
        status: OrderStatus.awaitingMerchant,
        createdAt: DateTime(2026, 12, 22),
        address: Address(
          label: 'البيت',
          details: 'ش ١٠',
          zoneName: 'المنتزه',
          lat: 31.2,
          lng: 29.9,
        ),
        zoneName: 'المنتزه',
        etaMinutes: 30,
      );
      merchant.orders = [order];

      final error = await merchant.setLineWeight('o1', 'p1', 0.28);

      expect(error, isNull);
      final updated = merchant.orders.single;
      final weighed = updated.lines.first;
      expect(weighed.actualQuantity, 0.28);
      expect(weighed.quantity, 0.28);
      expect(weighed.total, 67.2);
      // 67.2 + 30 + 15 delivery
      expect(updated.subtotal, 97.2);
      expect(updated.total, 112.2);
      // What the payment capture will charge is this total, read from the
      // order at the "ready" moment - not the pre-weight 105.
      expect(updated.total, isNot(105));
      expect(egp(updated.total), '112.20 ج.م');
    });

    test('a weight of zero is refused', () async {
      final merchant = MerchantState.instance;
      expect(await merchant.setLineWeight('o1', 'p1', 0), isNotNull);
    });
  });

  group('the stock cap', () {
    test('asking for three of a two-piece shelf is refused, not clamped', () {
      final state = AppState()..phase = AppPhase.ready;
      final product = _product(unit: 'قطعة', stock: 2);
      expect(state.addToCart(product, quantity: 3), isFalse);
      expect(state.quantityOf('p1'), 0);
      expect(state.stockNote(product), contains('متوفر ٢ بس'));
    });

    test('the + button stops at the last piece and says the number', () {
      final state = AppState()..phase = AppPhase.ready;
      final product = _product(unit: 'قطعة', stock: 2);
      expect(state.addToCart(product), isTrue);
      expect(state.increment(product), isTrue);
      expect(state.increment(product), isFalse);
      expect(state.quantityOf('p1'), 2);
      expect(state.stockNote(product), contains('متوفر ٢ بس'));
    });

    test('a weighed line says its kilos when the shelf runs out', () {
      final state = AppState()..phase = AppPhase.ready;
      final product = _product(stock: 1);
      expect(state.stockNote(product), contains('متوفر ١ كجم بس'));
    });

    test('stock reads as a whole number, and a weighed one keeps its fraction',
        () {
      expect(stockText(3), '3');
      expect(stockText(3.0), '3');
      expect(stockText(2.5), '2.5');
      expect(stockText(0.125), '0.125');
    });
  });

  group('the weight sheet', () {
    testWidgets('a quarter kilo up and down after a weight is picked',
        (tester) async {
      final state = AppState()..phase = AppPhase.ready;
      await tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          builder: (c, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: Scaffold(
            body: Builder(
              builder: (c) => TextButton(
                onPressed: () =>
                    showWeightSheet(c, _product(stock: 50), pricePerKilo: 240),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('الوزن شامل وزن العبوة'), findsOneWidget);
      await tester.tap(find.text('١ كجم'));
      await tester.pumpAndSettle();
      expect(find.text('زوّد أو قلل ربع كيلو'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add_rounded));
      await tester.pumpAndSettle();
      expect(find.text('١٫٢٥ كجم'), findsWidgets);

      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pumpAndSettle();
      expect(find.text('١ كجم'), findsWidgets);

      // The amount field still prices the whole line exactly.
      await tester.enterText(find.byType(TextField), '30');
      await tester.pumpAndSettle();
      expect(find.textContaining('٣٠ ج.م'), findsWidgets);
    });
  });

  group('the + at the last unit', () {
    test('the short sentence names how many are left', () {
      final state = AppState()..phase = AppPhase.ready;
      expect(state.stockLimitNote(_product(unit: 'قطعة', stock: 2)),
          'متاح قطعتين بس');
      expect(state.stockLimitNote(_product(unit: 'قطعة', stock: 1)),
          'متاح قطعة واحدة بس');
      expect(state.stockLimitNote(_product(unit: 'قطعة', stock: 5)),
          'متاح ٥ قطع بس');
      expect(state.stockLimitNote(_product(unit: 'قطعة', stock: 20)),
          'متاح ٢٠ قطعة بس');
      expect(state.stockLimitNote(_product(stock: 1)), 'متاح ١ كجم بس');
      expect(state.stockLimitNote(_product(stock: 0.5)), 'متاح ٥٠٠ جم بس');
    });

    testWidgets('a closed + adds nothing and answers with the number',
        (tester) async {
      var taps = 0;
      var adds = 0;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(
            child: QtyStepper(
              quantity: 2,
              atLimit: true,
              onAdd: () => adds++,
              onLimitTap: () => taps++,
              onRemove: () {},
            ),
          ),
        ),
      ));
      await tester.tap(find.byIcon(Icons.add_rounded));
      expect(taps, 1);
      expect(adds, 0);
    });
  });

  group('arabic money and the product page limit', () {
    test('money reads in arabic digits, with the arabic decimal point', () {
      expect(egpAr(510), '٥١٠ ج.م');
      expect(egpAr(127.5), '١٢٧٫٥٠ ج.م');
      expect(egpAr(63.75), '٦٣٫٧٥ ج.م');
      expect(egpAr(5100), '٥١٠٠ ج.م');
    });

    testWidgets('the + on the product page closes at the last unit and says so',
        (tester) async {
      final state = AppState()..phase = AppPhase.ready;
      final product = _product(unit: 'قطعة', stock: 2);
      state.setServerProductsForTest([product]);

      await tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: ProductPage(product: product),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));

      // Two pieces on the shelf, two in the cart.
      state.addToCart(product);
      state.addToCart(product);
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byIcon(Icons.add_rounded).last);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('متاح قطعتين بس'), findsOneWidget);
      expect(state.quantityOf(product.id), 2);
    });
  });
}
