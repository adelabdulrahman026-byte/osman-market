import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_state.dart';

/// The checkout field only carries a code. Its discount is the server's, so a
/// code the app does not know must never turn into a number on this side.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
  });

  test('a typed code is trimmed and uppercased', () {
    final state = AppState();
    state.setPromoCode('  eid 25 ');
    expect(state.promoCode, 'EID25');
    state.dispose();
  });

  test('an unknown code earns no discount on the device', () {
    final state = AppState();
    state.increment(demoProducts.first);
    state.setPromoCode('EID25');
    expect(state.discount, 0);
    expect(state.promoLabel, contains('السيرفر'));
    state.dispose();
  });

  test('an empty field clears the code', () {
    final state = AppState();
    state.setPromoCode('EID25');
    state.setPromoCode('   ');
    expect(state.promoCode, isNull);
    expect(state.promoLabel, isNull);
    state.dispose();
  });

  test('the live answer shape parses, nulls and all', () {
    final refused = PromoPreview.fromJson({
      'ok': false,
      'code': 'NOPE123',
      'discount': 0,
      'kind': null,
      'value': 0,
      'message': 'كود الخصم مش موجود',
    });
    expect(refused.ok, isFalse);
    expect(refused.kind, '');
    expect(refused.message, 'كود الخصم مش موجود');

    final valid = PromoPreview.fromJson({
      'ok': true,
      'code': 'EID25',
      'discount': 11.4,
      'kind': 'percent',
      'value': 15,
      'message': '',
    });
    expect(valid.ok, isTrue);
    expect(valid.discount, 11.4);
    expect(valid.kind, 'percent');
    expect(valid.value, 15);
  });

  test('the server preview is the discount, never local arithmetic', () {
    final state = AppState();
    state.increment(demoProducts.first);
    state.setPromoCode('EID25');
    expect(state.discount, 0);

    state.setPromoPreviewForTest(const PromoPreview(
      ok: true,
      code: 'EID25',
      discount: 3.6,
      kind: 'percent',
      value: 30,
    ));
    expect(state.discount, 3.6);
    expect(state.promoLabel, 'خصم 30%');
    expect(
      state.total,
      state.subtotal - 3.6 + state.deliveryFee + state.vatAdded,
    );
    state.dispose();
  });

  test('a refused preview takes nothing off', () {
    final state = AppState();
    state.increment(demoProducts.first);
    state.setPromoCode('EID25');
    state.setPromoPreviewForTest(const PromoPreview(
      ok: false,
      code: 'EID25',
      message: 'كود الخصم مش موجود',
    ));
    expect(state.discount, 0);
    expect(state.promoLabel, 'الكود مش مقبول');
    state.dispose();
  });

  test('an answer for a code that is no longer in the box is ignored', () {
    final state = AppState();
    state.increment(demoProducts.first);
    state.setPromoCode('EID25');
    state.setPromoPreviewForTest(const PromoPreview(
      ok: true,
      code: 'OTHER',
      discount: 5,
      kind: 'amount',
      value: 5,
    ));
    expect(state.discount, 0);
    state.dispose();
  });
}
