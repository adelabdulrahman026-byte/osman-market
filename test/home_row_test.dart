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

void main() {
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

  test('the fuller category leads, whatever its sort value', () {
    final all = [
      _cat('low', 'سناكس', 200),
      _cat('a', 'عناية الشعر', 100),
      _cat('b', 'عناية شخصية', 100),
      _cat('c', 'بسكويت', 100),
    ];
    final row = AppState.homeRowCategories(
        all, {'low': 431, 'a': 400, 'b': 283, 'c': 334});
    expect(row.map((c) => c.id), ['low', 'a', 'c', 'b']);
  });

  test('a tie on count breaks on the name', () {
    final all = [_cat('b', 'بسكويت', 1), _cat('a', 'أرز', 2)];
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
    expect(state.categoriesWithProducts.map((c) => c.id), ['big', 'full']);
  });

  test('nine categories at most, and counts unknown keeps the old behaviour',
      () {
    final all = [for (var i = 0; i < 14; i++) _cat('c$i', 'قسم $i', i)];
    expect(AppState.homeRowCategories(all, {'c0': 1}).length, 1);
    expect(AppState.homeRowCategories(all, const {}).length, 9);
  });
}
