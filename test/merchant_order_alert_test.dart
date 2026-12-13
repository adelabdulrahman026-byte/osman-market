import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/notification_service.dart';

/// The new-order alert must ring once for the batch, not once per order, and
/// every stop path must clear it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<String> calls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls = <String>[];
    NotificationService.debugRecorder =
        (id, title, body) => calls.add('$id|$title|$body');
    MerchantState.instance.orders = [];
    MerchantState.instance.resetAlertsForTest();
  });

  tearDown(() {
    NotificationService.debugRecorder = null;
  });

  Order fresh(int seed, OrderStatus status) =>
      MerchantState.instance.demoOrder(seed, status);

  test('two orders arriving together ring once, with both codes', () {
    final state = MerchantState.instance;
    final a = fresh(21, OrderStatus.awaitingMerchant);
    final b = fresh(22, OrderStatus.awaitingMerchant);
    state.orders = [a, b];

    state.ringNewOrdersForTest();

    expect(calls.length, 1, reason: 'one notification, not one per order');
    final call = calls.single;
    expect(call, startsWith('${MerchantState.newOrderAlertId}|'));
    expect(call, contains('2 طلبات جديدة'));
    expect(call, contains(a.code));
    expect(call, contains(b.code));
    expect(state.alertRinging, isTrue);
    expect(state.ringingCount, 2);
  });

  test('a third order re-posts the same notification with count 3', () {
    final state = MerchantState.instance;
    final a = fresh(31, OrderStatus.awaitingMerchant);
    final b = fresh(32, OrderStatus.awaitingMerchant);
    state.orders = [a, b];
    state.ringNewOrdersForTest();

    final c = fresh(33, OrderStatus.awaitingMerchant);
    state.orders = [a, b, c];
    state.ringNewOrdersForTest();

    expect(calls.length, 2);
    expect(calls.last, startsWith('${MerchantState.newOrderAlertId}|'));
    expect(calls.last, contains('3 طلبات جديدة'));
    expect(calls.last, contains(c.code));
    expect(state.ringingCount, 3);
  });

  test('an order already known does not ring again', () {
    final state = MerchantState.instance;
    final a = fresh(41, OrderStatus.awaitingMerchant);
    state.orders = [a];
    state.ringNewOrdersForTest();
    state.ringNewOrdersForTest();
    expect(calls.length, 1);
  });

  test('stopping one order keeps the alert until the last one stops',
      () async {
    final state = MerchantState.instance;
    final a = fresh(51, OrderStatus.awaitingMerchant);
    final b = fresh(52, OrderStatus.awaitingMerchant);
    state.orders = [a, b];
    state.ringNewOrdersForTest();

    await state.stopAlertSound(orderId: a.id);
    expect(state.alertRinging, isTrue);
    expect(state.ringingCount, 1);

    await state.stopAlertSound(orderId: b.id);
    expect(state.alertRinging, isFalse);
  });

  test('stop everything clears the ring', () async {
    final state = MerchantState.instance;
    state.orders = [
      fresh(61, OrderStatus.awaitingMerchant),
      fresh(62, OrderStatus.awaitingMerchant),
      fresh(63, OrderStatus.awaitingMerchant),
    ];
    state.ringNewOrdersForTest();
    expect(state.ringingCount, 3);

    await state.stopAlertSound();
    expect(state.alertRinging, isFalse);
    expect(state.ringingCount, 0);
  });

  test('orders that are not awaiting the merchant never ring', () {
    final state = MerchantState.instance;
    state.orders = [
      fresh(71, OrderStatus.confirmed),
      fresh(72, OrderStatus.delivered),
      fresh(73, OrderStatus.cancelled),
    ];
    state.ringNewOrdersForTest();
    expect(calls, isEmpty);
    expect(state.alertRinging, isFalse);
  });
}
