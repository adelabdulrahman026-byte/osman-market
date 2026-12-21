// The photo wall is a real catalogue view: it must open the product the photo
// belongs to, matched by product id, not by position in the list.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/photo_gallery_page.dart';
import 'package:osman_market/pages/product_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';

Product _product(String id, String name, double price) => productFromRow({
      'id': id,
      'name': name,
      'price': price,
      'image_url': 'asset:assets/demo/logo.png',
      'category': 'خضروات',
      'is_active': true,
      'stock': 5,
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  testWidgets('tapping a photo opens that product, by id', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final products = [
      _product('pos-9001', 'طماطم بلدي', 12),
      _product('pos-9002', 'خيار صوب', 18),
      _product('pos-9003', 'بطاطس', 9),
    ];
    final state = AppState()..phase = AppPhase.ready;
    state.setServerProductsForTest(products);
    state.setPhotoGalleryForTest(products, total: 4007);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const PhotoGalleryPage(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('كل اللي أنت محتاجه في مكان واحد'), findsWidgets);
    expect(find.text('4007 صورة'), findsOneWidget);

    // The middle photo, chosen by its own name rather than by its position.
    await tester.tap(find.text(products[1].name).first);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    final pages =
        tester.widgetList<ProductPage>(find.byType(ProductPage)).toList();
    expect(pages, isNotEmpty);
    expect(pages.first.product.id, 'pos-9002');
    expect(pages.first.product.name, 'خيار صوب');
  });
}
