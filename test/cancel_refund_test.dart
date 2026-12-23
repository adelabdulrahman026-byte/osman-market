import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/cancel_rules.dart';
import 'package:osman_market/models.dart';

/// Cancelling a paid order is a refund now: the card is charged when the order
/// is placed, so the customer has to be told, before they tap, that the money
/// goes back and how long the bank takes. These tests pin that sentence and the
/// order-level amount it is built from.
Order _order({
  required OrderStatus status,
  PaymentMethod method = PaymentMethod.card,
  PaymentState paymentState = PaymentState.none,
  bool testPayment = false,
  double refunded = 0,
}) =>
    Order(
      id: 'o-1',
      code: 'OSM-1',
      lines: const [],
      subtotal: 100,
      vatAmount: 0,
      vatAdded: 0,
      deliveryFee: 12,
      discount: 0,
      total: 112,
      paymentMethod: method,
      paymentState: paymentState,
      status: status,
      createdAt: DateTime(2026, 12, 23, 10, 0),
      address: Address(
        label: 'البيت',
        details: 'شارع ١',
        zoneName: 'سموحة',
        lat: 31.2,
        lng: 29.9,
        receiver: 'عبدالرحمن',
        phone: '01093139047',
      ),
      zoneName: 'سموحة',
      etaMinutes: 20,
      isTestPayment: testPayment,
      refundedAmount: refunded,
    );

void main() {
  group('the cancel dialog tells the truth about the money', () {
    test('a paid card order promises the money back and a waiting time', () {
      final money = cancelMoneyFor(_order(
        status: OrderStatus.awaitingMerchant,
        paymentState: PaymentState.captured,
      ));
      expect(money.refunds, isTrue);
      expect(money.releases, isFalse);
      expect(money.body, contains('112'));
      expect(money.body, contains('٥ لـ ٧ أيام عمل'));
    });

    test('only what is still charged comes back', () {
      // 12 already went back as a price difference: 100 is what is left.
      final money = cancelMoneyFor(_order(
        status: OrderStatus.confirmed,
        paymentState: PaymentState.captured,
        refunded: 12,
      ));
      expect(money.refunds, isTrue);
      expect(money.body, contains('100'));
      expect(money.body, isNot(contains('112')));
    });

    test('a hold is released, not refunded', () {
      final money = cancelMoneyFor(_order(
        status: OrderStatus.awaitingMerchant,
        paymentState: PaymentState.authorized,
      ));
      expect(money.refunds, isFalse);
      expect(money.releases, isTrue);
      expect(money.body, contains('الحجز هيتحرر'));
    });

    test('an unpaid order says there is nothing to charge', () {
      final money = cancelMoneyFor(_order(
        status: OrderStatus.awaitingPayment,
        paymentState: PaymentState.none,
      ));
      expect(money.silent, isTrue);
      expect(money.body, contains('ما اتدفعش'));
    });

    test('a test payment moves no money', () {
      final money = cancelMoneyFor(_order(
        status: OrderStatus.awaitingMerchant,
        paymentState: PaymentState.captured,
        testPayment: true,
      ));
      expect(money.body, contains('تجريبي'));
    });

    test('cash says nothing about money coming back', () {
      final money = cancelMoneyFor(_order(
        status: OrderStatus.awaitingMerchant,
        method: PaymentMethod.cash,
        paymentState: PaymentState.cashOnDelivery,
      ));
      expect(money.silent, isTrue);
      expect(money.body, isNot(contains('كارت')));
    });
  });

  group('the order carries what came back', () {
    test('a row read from the server keeps the refunded amount', () {
      final order = Order.fromJson({
        'id': 'o-2',
        'code': 'OSM-2',
        'status': 'confirmed',
        'payment_method': 'card',
        'payment_state': 'captured',
        'refunded_amount': 12,
        'subtotal': 100,
        'total': 112,
        'created_at': '2026-12-23T08:00:00Z',
        'address': {'label': 'البيت', 'details': 'شارع ١', 'zone_name': 'سموحة'},
      }, const []);
      expect(order.refundedAmount, 12);
      expect(order.chargedAmount, 100);
    });

    test('the charged amount never goes below zero', () {
      final order = _order(
        status: OrderStatus.cancelled,
        paymentState: PaymentState.refunded,
        refunded: 200,
      );
      expect(order.chargedAmount, 0);
    });
  });
}
