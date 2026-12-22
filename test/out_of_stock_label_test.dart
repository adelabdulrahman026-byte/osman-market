import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/widgets/ui.dart';

Product _product({required double stock}) => Product(
      id: 'p-$stock',
      name: 'لبن جهينة كامل الدسم ١ لتر',
      subtitle: '١ لتر',
      price: 42.5,
      unit: 'علبة',
      categoryId: 'dairy',
      emoji: '🥛',
      tint: const Color(0xFFEFF6FF),
      stock: stock,
    );

Widget _host(Widget child) => MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(width: 150, child: child),
        ),
      ),
    );

void main() {
  testWidgets('a zero-stock product still shows a card, marked غير متوفر',
      (tester) async {
    var added = 0;
    await tester.pumpWidget(_host(ProductCard(
      product: _product(stock: 0),
      isFavorite: false,
      quantity: 0,
      onTap: () {},
      onAdd: () => added++,
      onRemove: () {},
      onFavorite: () {},
    )));
    await tester.pumpAndSettle();

    // The customer still sees the product, with the words he asked for.
    expect(find.text('غير متوفر'), findsOneWidget);
    expect(find.text('خلص'), findsNothing);
    // And it cannot be added to the cart.
    expect(find.byIcon(Icons.add_rounded), findsNothing);
    expect(added, 0);
    // The longer label must not break the card at the narrowest width.
    expect(tester.takeException(), isNull);
  });

  testWidgets('a product in stock shows the add button, not the mark',
      (tester) async {
    var added = 0;
    await tester.pumpWidget(_host(ProductCard(
      product: _product(stock: 7),
      isFavorite: false,
      quantity: 0,
      onTap: () {},
      onAdd: () => added++,
      onRemove: () {},
      onFavorite: () {},
    )));
    await tester.pumpAndSettle();

    expect(find.text('غير متوفر'), findsNothing);
    final add = find.byIcon(Icons.add_rounded);
    expect(add, findsOneWidget);
    await tester.tap(add);
    expect(added, 1);
    expect(tester.takeException(), isNull);
  });
}
