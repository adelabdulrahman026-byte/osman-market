import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/widgets/ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A product the till prices by the carton gets both units on its card, each
/// with its own +, and the cart keeps them apart.
Product _espresso({String unit = 'قطعة'}) => Product(
      id: 'pos-espresso',
      name: 'اسبريسو نسكافيه ظرف 1جم',
      subtitle: '',
      price: 9,
      unit: unit,
      categoryId: 'coffee',
      emoji: '☕',
      tint: const Color(0xFFFFF1E0),
      stock: 120,
      unit2Label: 'كرتونة',
      unit2Price: 195,
      unit2Factor: 24,
    );

Product _plain() => Product(
      id: 'pos-milk',
      name: 'لبن جهينة كامل الدسم ١ لتر',
      subtitle: '',
      price: 32,
      unit: 'علبة',
      categoryId: 'dairy',
      emoji: '🥛',
      tint: const Color(0xFFEAF3FF),
      stock: 40,
    );

Widget _card(Product product, {VoidCallback? onAddUnit2}) => MaterialApp(
      home: Material(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 169,
            height: 270,
            child: ProductCard(
              product: product,
              isFavorite: false,
              quantity: 0,
              onTap: () {},
              onAdd: () {},
              onRemove: () {},
              onFavorite: () {},
              onAddUnit2: onAddUnit2,
              onRemoveUnit2: () {},
            ),
          ),
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the shop word wins over the till word, and nothing is invented', () {
    // The shop named the unit himself: his word is the one the card shows.
    expect(
      unitLabelFromRow({'unit': 'كيس', 'unit_label_override': 'ظرف'}),
      'ظرف',
    );
    // No word of his own: the till's unit, as stored.
    expect(
      unitLabelFromRow({'unit': 'كيس', 'unit_label_override': null}),
      'كيس',
    );
    expect(
      unitLabelFromRow({'unit': 'كيس', 'unit_label_override': '   '}),
      'كيس',
    );
    // Nothing anywhere: empty, so the button shows its price and no word.
    expect(unitLabelFromRow({'unit': '', 'unit_label_override': ''}), '');
  });

  test('a piece and a carton are two lines in the cart', () {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    final state = AppState()..phase = AppPhase.ready;
    final base = _espresso();
    state.setServerProductsForTest([base]);

    expect(state.addToCart(base), isTrue);
    expect(state.addToCart(base.asUnit2()), isTrue);

    expect(state.cart.length, 2);
    expect(state.cart[0].product.unit, 'قطعة');
    expect(state.cart[0].product.price, 9);
    expect(state.cart[1].product.unit, 'كرتونة');
    expect(state.cart[1].product.price, 195);
    expect(state.subtotal, 204);
  });

  testWidgets('both units are written on their buttons', (tester) async {
    await tester.pumpWidget(_card(_espresso(), onAddUnit2: () {}));

    // The unit words come from the product, not from the card.
    expect(find.text('قطعة'), findsOneWidget);
    expect(find.text('كرتونة'), findsOneWidget);
    expect(find.text('9 ج.م'), findsOneWidget);
    expect(find.text('195 ج.م'), findsOneWidget);
  });

  testWidgets('the stored unit word is the one shown', (tester) async {
    await tester.pumpWidget(_card(_espresso(unit: 'ظرف'), onAddUnit2: () {}));

    expect(find.text('ظرف'), findsOneWidget);
    expect(find.text('قطعة'), findsNothing);
  });

  testWidgets('a product with no carton keeps today\'s single button',
      (tester) async {
    await tester.pumpWidget(_card(_plain()));

    expect(find.text('علبة'), findsOneWidget);
    expect(find.text('كرتونة'), findsNothing);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
  });
}
