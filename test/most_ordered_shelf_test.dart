// The most-ordered shelf must not open as a near-empty row: a ranking built
// from a handful of live products is not a ranking.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_state.dart';

Product _product(String id, String category) => productFromRow({
      'id': id,
      'name': 'منتج $id',
      'price': 10,
      'image_url': '',
      'category_id': category,
      'is_active': true,
      'stock': 5,
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  test('a ranking needs four live products before the shelf trusts it', () {
    expect(AppState.enoughOrderedRows(0), isFalse);
    expect(AppState.enoughOrderedRows(1), isFalse);
    expect(AppState.enoughOrderedRows(3), isFalse);
    expect(AppState.enoughOrderedRows(4), isTrue);
    expect(AppState.enoughOrderedRows(12), isTrue);
  });

  test('with no usable ranking the shelf keeps the mixed picks, once each',
      () {
    final state = AppState()..phase = AppPhase.ready;
    state.setServerProductsForTest([
      _product('a1', 'veg'),
      _product('a2', 'veg'),
      _product('b1', 'dairy'),
      _product('b2', 'dairy'),
      _product('c1', 'grocery'),
      _product('c2', 'grocery'),
    ]);
    state.setMostOrderedForTest(const <Product>[]);
    final shelf = state.mostOrdered;
    expect(shelf, isNotEmpty);
    expect(shelf.map((p) => p.id).toSet().length, shelf.length,
        reason: 'no product may appear twice in the shelf');
    expect(shelf, equals(state.popularProducts));
  });
}
