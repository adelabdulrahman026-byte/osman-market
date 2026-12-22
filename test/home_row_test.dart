// The home row: only categories that hold products, one tile per stored name,
// catalogue order first and the fuller category first inside a sort tie.
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/state/app_state.dart';

Category _cat(String id, String name, int sort) => Category(
      id: id,
      name: name,
      emoji: '🛒',
      colors: const [],
      sort: sort,
    );

Brand _brand(String id, String name,
        {bool featured = false, int sort = 0}) =>
    Brand(
        id: id,
        name: name,
        logoUrl: '',
        isFeatured: featured,
        featuredSort: sort);

void main() {
  test('a brand with nothing behind it gets no tile', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([
      _brand('b1', 'المراعي'),
      _brand('b2', 'ماركة فاضية'),
      _brand('b3', 'جهينه'),
    ]);
    state.setBrandCountsForTest({'b1': 127, 'b2': 0, 'b3': 124});
    expect(state.brandsWithProducts.map((b) => b.name), ['المراعي', 'جهينه']);
  });

  test('brands lead with the fullest, own brand still first', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([
      _brand('b1', 'جهينه'),
      _brand('b2', 'المراعي'),
      _brand('own', 'عثمان ماركت'),
    ]);
    state.setBrandCountsForTest({'b1': 124, 'b2': 127, 'own': 21});
    expect(state.brandsWithProducts.map((b) => b.name),
        ['عثمان ماركت', 'المراعي', 'جهينه']);
  });

  test('the shelf follows the owner list, own brand first, names matched '
      'across spellings', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([
      _brand('x1', 'ماركة مش في القائمة'),
      _brand('own', 'عثمان ماركت'),
      _brand('a', 'المراعي'),
      _brand('b', 'جهينه'), // ه where the list writes ة
      _brand('c', 'ابو عوف'), // no hamza
      _brand('d', 'كوكي'), // ي where the list writes ى
    ]);
    state.setBrandCountsForTest(
        {'x1': 99, 'own': 21, 'a': 127, 'b': 124, 'c': 108, 'd': 25});
    expect(state.featuredBrands.map((b) => b.name),
        ['عثمان ماركت', 'المراعي', 'جهينه', 'ابو عوف', 'كوكي']);
  });

  test('a listed name with no live products is skipped', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([
      _brand('a', 'المراعي'),
      _brand('k', 'الكرمة'),
    ]);
    state.setBrandCountsForTest({'a': 127, 'k': 0});
    expect(state.featuredBrands.map((b) => b.name), ['المراعي']);
  });

  test('the shelf is the marked brands, own brand first', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([
      _brand('own', 'عثمان ماركت', featured: false, sort: 0),
      _brand('a', 'المراعي', featured: true, sort: 2),
      _brand('b', 'جهينة', featured: true, sort: 1),
      _brand('c', 'ماركة مش مشهورة', featured: false, sort: 0),
    ]);
    state.setBrandCountsForTest({'own': 21, 'a': 127, 'b': 124, 'c': 9});
    expect(state.featuredBrands.map((b) => b.name),
        ['عثمان ماركت', 'جهينة', 'المراعي']);
  });

  test('a marked brand with nothing behind it never reaches the shelf', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([
      _brand('a', 'المراعي', featured: true),
      _brand('b', 'فاضية', featured: true),
    ]);
    state.setBrandCountsForTest({'a': 127, 'b': 0});
    expect(state.featuredBrands.map((b) => b.name), ['المراعي']);
  });

  test('nothing marked falls back to the fullest-first list', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([_brand('a', 'جهينة'), _brand('b', 'المراعي')]);
    state.setBrandCountsForTest({'a': 124, 'b': 127});
    expect(state.featuredBrands.map((b) => b.name), ['المراعي', 'جهينة']);
  });

  test('without brand counts the shelf behaves as before', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerBrandsForTest([_brand('b1', 'جهينه')]);
    expect(state.brandsWithProducts.map((b) => b.name), ['جهينه']);
  });

  test('an empty category never gets a tile', () {
    final all = [
      _cat('a', 'ألبان ومشتقاتها', 2),
      _cat('b', 'زيوت', 101),
      _cat('c', 'بقالة', 101),
    ];
    final row = AppState.homeRowCategories(all, {'b': 119, 'c': 0});
    expect(row.map((c) => c.id), ['b']);
  });

  test('the same stored name appears once', () {
    final all = [
      _cat('x', 'حلويات', 100),
      _cat('y', 'حلويات', 100),
      _cat('z', 'عطارة', 101),
    ];
    final row = AppState.homeRowCategories(all, {'x': 5, 'y': 243, 'z': 223});
    expect(row.map((c) => c.id), ['y', 'z']);
  });

  test('the merchant order leads, whatever the product counts', () {
    // The merchant put سناكس first by giving it the lowest sort number; the
    // row follows that, not the number of products behind each department.
    final all = [
      _cat('snacks', 'سناكس', 1),
      _cat('a', 'عناية الشعر', 100),
      _cat('b', 'عناية شخصية', 100),
      _cat('c', 'بسكويت', 100),
    ];
    final row = AppState.homeRowCategories(
        all, {'snacks': 12, 'a': 400, 'b': 283, 'c': 334});
    expect(row.map((c) => c.id), ['snacks', 'a', 'c', 'b']);
  });

  test('two categories the merchant gave the same number read fullest first',
      () {
    final all = [_cat('a', 'أرز', 7), _cat('b', 'بسكويت', 7)];
    final row = AppState.homeRowCategories(all, {'a': 50, 'b': 120});
    expect(row.map((c) => c.id), ['b', 'a']);
  });

  test('a real tie on sort and count breaks on the name', () {
    final all = [_cat('b', 'بسكويت', 1), _cat('a', 'أرز', 1)];
    final row = AppState.homeRowCategories(all, {'a': 50, 'b': 50});
    expect(row.map((c) => c.id), ['a', 'b']);
  });

  test('every screen that lists categories gets only the full ones', () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerCategoriesForTest([
      _cat('empty', 'ألبان ومشتقاتها', 2),
      _cat('full', 'زيوت', 101),
      _cat('big', 'سناكس', 200),
    ]);
    state.setCategoryCountsForTest({'empty': 0, 'full': 119, 'big': 431});
    // The order is the merchant's `sort`, and the empty one is dropped.
    expect(state.categoriesWithProducts.map((c) => c.id), ['full', 'big']);
  });

  test('nine categories at most, and counts unknown keeps the old behaviour',
      () {
    final all = [for (var i = 0; i < 14; i++) _cat('c$i', 'قسم $i', i)];
    expect(AppState.homeRowCategories(all, {'c0': 1}).length, 1);
    expect(AppState.homeRowCategories(all, const {}).length, 9);
  });

  test('the home row is every category that holds products, not the first few',
      () {
    final state = AppState()..phase = AppPhase.ready;
    final all = [for (var i = 0; i < 14; i++) _cat('c$i', 'قسم $i', i)];
    state.setServerCategoriesForTest(all);
    state.setCategoryCountsForTest({
      for (var i = 0; i < 14; i++) 'c$i': 100 - i,
    });
    // 14 departments, fullest first, nothing dropped at nine.
    expect(state.categoriesWithProducts.length, 14);
    expect(state.categoriesWithProducts.first.id, 'c0');
    expect(state.categoriesWithProducts.last.id, 'c13');
  });

  test('the cancelled bucket never reaches the customer app', () {
    // The till's «لاغى» bucket, in the spellings it writes, plus the
    // unclassified bucket that was already dropped. A named product under any
    // of them must not turn one into a department.
    final all = [
      _cat('cancelled', 'لاغى', 1),
      _cat('cancelled2', 'لاغي', 2),
      _cat('cancelled3', 'ملغى', 3),
      _cat('cancelled4', 'ملغي', 4),
      _cat('unknown', 'غير مصنف', 5),
      _cat('eggs', 'بيض', 6),
    ];
    final row = AppState.homeRowCategories(all, {
      'cancelled': 12,
      'cancelled2': 3,
      'cancelled3': 5,
      'cancelled4': 1,
      'unknown': 40,
      'eggs': 30,
    });
    expect(row.map((c) => c.id), ['eggs']);
  });

  test('a real department whose name merely starts with a word is kept', () {
    final all = [_cat('a', 'ألعاب أطفال', 1), _cat('b', 'بالعدل', 2)];
    final row = AppState.homeRowCategories(all, {'a': 9, 'b': 4});
    expect(row.map((c) => c.id), ['a', 'b']);
  });
}
