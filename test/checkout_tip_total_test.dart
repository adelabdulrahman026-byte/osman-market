import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_state.dart';

/// The summary lists what makes up the total. The captain's tip is part of the
/// total, so it has to be one of those lines — the customer read 13 + 18 = 31
/// beside a total of 51 and had no way to see where the other 20 went.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
  });

  test('the tip is inside the total and the lines add up to it', () {
    final state = AppState();
    state.increment(demoProducts.first);
    state.increment(demoProducts.first);
    state.setTip(20);

    final lines = state.subtotal -
        state.discount +
        state.deliveryFee +
        state.vatAdded +
        state.paymentFee +
        state.tipEgp;
    expect(state.total, closeTo(lines, 0.001));
    expect(state.total - (state.subtotal - state.discount + state.deliveryFee),
        closeTo(20, 0.001));
    state.dispose();
  });

  test('no tip leaves the total alone', () {
    final state = AppState();
    state.increment(demoProducts.first);
    final before = state.total;
    state.setTip(0);
    expect(state.total, before);
    expect(state.tipEgp, 0);
    state.dispose();
  });
}
