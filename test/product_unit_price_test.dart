import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/product_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'pump_helper.dart';

/// The reported bug: the price badge on the product image and the price on the
/// navy add-to-cart bar kept showing one number while the unit chips offered
/// «قطعة» at one price and «كرتونة» at another.
///
/// Both surfaces read the price of the unit being sold. Picking the carton
/// moves the badge and the bar to the carton's own price, and the piece price
/// stays only on the piece chip.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  testWidgets('the image badge and the navy bar follow the chosen unit',
      (tester) async {
    final product = Product(
      id: 'pos-9001',
      name: 'زبادي جهينة',
      subtitle: '',
      price: 50,
      unit: 'قطعة',
      categoryId: 'dairy',
      emoji: '🥛',
      tint: const Color(0xFFEFF6FF),
      stock: 100,
      unit2Label: 'كرتونة',
      unit2Price: 146,
      unit2Factor: 30,
    );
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

    final piece = egpAr(50);
    final carton = egpAr(146);

    // Before choosing: badge, navy bar and the piece chip all say the piece
    // price. The carton price sits on its own chip only.
    expect(find.textContaining(piece), findsNWidgets(3));
    expect(find.textContaining(carton), findsOneWidget);

    // Pick the carton.
    await tester.tap(find.text('كرتونة').first, warnIfMissed: false);
    await tester.settleFor(600);

    // Badge and navy bar now read the carton's price; the piece price is left
    // on the piece chip alone.
    expect(find.textContaining(carton), findsNWidgets(3));
    expect(find.textContaining(piece), findsOneWidget);
  });
}
