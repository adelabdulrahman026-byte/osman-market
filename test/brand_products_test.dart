// The brand page reads one brand's products from the server by brand id.
// Filtering the first page in memory made a brand with 127 products open
// empty, because that page holds 60 rows out of the whole catalogue.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/brands_page.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';

Product _product(String id, String name, String brandId) => Product(
      id: id,
      name: name,
      subtitle: '1 قطعة',
      price: 10,
      unit: 'قطعة',
      categoryId: 'c1',
      emoji: '🥛',
      tint: const Color(0xFFEAF1FF),
      brandId: brandId,
    );

Brand _brand(String id, String name) =>
    Brand(id: id, name: name, logoUrl: '');

void main() {
  group('the brand grid pages by brand id', () {
    test('a brand names its own grid', () {
      expect(AppState.brandProductsKey('osm-b-02'), 'brand:osm-b-02');
    });

    test('the paged rows win over the first page in memory', () {
      final state = AppState()..phase = AppPhase.ready;
      state.setServerProductsForTest([
        _product('p1', 'حليب المراعي', 'osm-b-02'),
      ]);
      expect(state.productsForBrand('osm-b-02').map((p) => p.id), ['p1']);

      // What the server returned for this brand, beyond the first page.
      state.setPagedCategoryForTest(
        AppState.brandProductsKey('osm-b-02'),
        [
          _product('p1', 'حليب المراعي', 'osm-b-02'),
          _product('p2', 'زبادي المراعي', 'osm-b-02'),
          _product('p3', 'جبنة المراعي', 'osm-b-02'),
        ],
        total: 127,
      );
      expect(
        state.productsForBrand('osm-b-02').map((p) => p.id),
        ['p1', 'p2', 'p3'],
      );
      expect(state.categoryTotal(AppState.brandProductsKey('osm-b-02')), 127);
    });

    test('a brand the first page does not hold still gets its own rows', () {
      final state = AppState()..phase = AppPhase.ready;
      state.setServerProductsForTest([
        _product('p1', 'حليب المراعي', 'osm-b-02'),
      ]);
      // عثمان ماركت is nowhere in the first page.
      expect(state.productsForBrand('osm-b-01'), isEmpty);
      state.setPagedCategoryForTest(
        AppState.brandProductsKey('osm-b-01'),
        [_product('p9', 'بصل مجفف', 'osm-b-01')],
        total: 21,
      );
      expect(state.productsForBrand('osm-b-01').map((p) => p.id), ['p9']);
    });

    test('one brand never borrows another brand\'s rows', () {
      final state = AppState()..phase = AppPhase.ready;
      state.setPagedCategoryForTest(
        AppState.brandProductsKey('osm-b-02'),
        [_product('p1', 'حليب المراعي', 'osm-b-02')],
      );
      expect(state.productsForBrand('osm-b-03'), isEmpty);
    });
  });

  testWidgets('the page shows the brand products and its count', (tester) async {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([_brand('osm-b-02', 'المراعي')]);
    state.setPagedCategoryForTest(
      AppState.brandProductsKey('osm-b-02'),
      [
        _product('p1', 'حليب المراعي ١ لتر', 'osm-b-02'),
        _product('p2', 'زبادي المراعي', 'osm-b-02'),
      ],
      total: 127,
    );

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const BrandProductsPage(brand: Brand(id: 'osm-b-02', name: 'المراعي', logoUrl: '')),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    // Arabic reads its counts in Arabic-Indic digits.
    expect(find.text('منتجات الماركة · ١٢٧'), findsOneWidget);
    expect(find.textContaining('حليب المراعي'), findsWidgets);
    expect(find.text('مفيش منتجات للماركة دي'), findsNothing);
  });
}
