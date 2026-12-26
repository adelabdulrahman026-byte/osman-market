import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  test('online payment is only a hold until the merchant confirms', () async {
    final state = AppState();
    state.increment(demoProducts.first);
    state.increment(demoProducts.first);

    final order = await state.placeOrder(
      method: PaymentMethod.card,
      note: 'اتصل قبل الوصول',
      etaMinutes: 25,
    );

    expect(order, isNotNull);
    expect(order!.status, OrderStatus.awaitingMerchant);
    expect(order.paymentState, PaymentState.authorized);
    expect(order.merchantConfirmed, isFalse);
    expect(state.cart, isEmpty);

    final confirmed = await state.confirmMerchant(order.id);

    expect(confirmed, isNotNull);
    expect(confirmed!.merchantConfirmed, isTrue);
    expect(confirmed.status, OrderStatus.confirmed);
    expect(confirmed.paymentState, PaymentState.captured);
    expect(confirmed.capturedAt, isNotNull);
  });

  test('cash orders never touch the gateway', () async {
    final state = AppState();
    state.increment(demoProducts[2]);

    final order = await state.placeOrder(
      method: PaymentMethod.cash,
      note: '',
      etaMinutes: 20,
    );

    expect(order!.paymentState, PaymentState.cashOnDelivery);
    expect(order.fawryCode, isNull);

    final confirmed = await state.confirmMerchant(order.id);
    expect(confirmed!.paymentState, PaymentState.cashOnDelivery);
    expect(confirmed.status, OrderStatus.confirmed);
  });

  test('cancelling an authorized order releases the hold', () async {
    final state = AppState();
    state.increment(demoProducts.first);
    final order = await state.placeOrder(
      method: PaymentMethod.fawry,
      note: '',
      etaMinutes: 30,
    );

    expect(order!.fawryCode, isNotNull);
    expect(order.fawryCode!.length, 8);

    final cancelled = await state.cancelOrder(order.id);
    expect(cancelled!.status, OrderStatus.cancelled);
    expect(cancelled.paymentState, PaymentState.refunded);
  });

  test('zone votes are recorded once and new areas can be requested',
      () async {
    final state = AppState();
    final zone = demoZones.first;

    // Both calls now ask the server and answer with its verdict, so they are
    // awaited: a vote the server refuses must never read as a success.
    final first = await state.voteZone(zone);
    expect(first.ok, isTrue);
    expect(state.votedZoneIds, contains(zone.id));

    final second = await state.voteZone(zone);
    expect(second.ok, isFalse);

    final request = await state.requestZone(
      name: 'العبور الجديدة',
      landmark: 'بجوار النادي',
    );
    expect(request.ok, isTrue);
    expect(state.zones.any((z) => z.name == 'العبور الجديدة'), isTrue);
  });
}
