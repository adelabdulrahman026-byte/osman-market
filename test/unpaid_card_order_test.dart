import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/unpaid_orders.dart';
import 'package:osman_market/models.dart';

/// Build 152 let a card order reach the market before the customer had paid:
/// choosing card, opening the card page and going back still put a live order
/// in front of the merchant.
///
/// These tests pin the rule that fixes it: a card order waits in its own state
/// until there is money behind it, the market never sees it while it waits, and
/// cash is untouched.
Order _order({
  required String id,
  required OrderStatus status,
  PaymentMethod method = PaymentMethod.card,
  PaymentState paymentState = PaymentState.none,
}) =>
    Order(
      id: id,
      code: id,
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
      createdAt: DateTime(2026, 12, 23, 0, 20),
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
    );

void main() {
  group('a card order waits for its money', () {
    test('a hosted page keeps the order out of the market', () {
      // The customer is on PayMob's page and has not paid a pound yet.
      final status = cardOrderStatusAfterAuthorize(
        current: OrderStatus.awaitingPayment,
        paymentState: PaymentState.authorized,
        paymentPageUrl: 'https://accept.paymob.com/unifiedcheckout/?id=123',
        simulated: false,
      );

      expect(status, OrderStatus.awaitingPayment);
      expect(
        merchantVisibleOrders([_order(id: 'a', status: status)]),
        isEmpty,
      );
    });

    test('the gateway confirming the money releases it to the market', () {
      expect(
        cardOrderStatusAfterAuthorize(
          current: OrderStatus.awaitingPayment,
          paymentState: PaymentState.captured,
          paymentPageUrl: null,
          simulated: false,
        ),
        OrderStatus.awaitingMerchant,
      );
      expect(
        cardOrderStatusAfterAuthorize(
          current: OrderStatus.awaitingPayment,
          paymentState: PaymentState.authorized,
          paymentPageUrl: null,
          simulated: true,
        ),
        OrderStatus.awaitingMerchant,
      );
    });

    test('a real intention written as «authorized» releases nothing', () {
      // payment-authorize writes this the moment it creates the page.
      expect(
        cardOrderStatusAfterAuthorize(
          current: OrderStatus.awaitingPayment,
          paymentState: PaymentState.authorized,
          paymentPageUrl: null,
          simulated: false,
        ),
        OrderStatus.awaitingPayment,
      );
    });

    test('a failed payment keeps the order waiting', () {
      expect(
        cardOrderStatusAfterAuthorize(
          current: OrderStatus.awaitingPayment,
          paymentState: PaymentState.failed,
          paymentPageUrl: null,
          simulated: false,
        ),
        OrderStatus.awaitingPayment,
      );
    });

    test('an order already with the market is never dragged back', () {
      expect(
        cardOrderStatusAfterAuthorize(
          current: OrderStatus.confirmed,
          paymentState: PaymentState.captured,
          paymentPageUrl: null,
          simulated: false,
        ),
        OrderStatus.confirmed,
      );
    });
  });

  group('the market only sees paid orders', () {
    test('an unpaid card order is dropped, everything else is kept', () {
      final visible = merchantVisibleOrders([
        _order(id: 'unpaid', status: OrderStatus.awaitingPayment),
        _order(id: 'waiting', status: OrderStatus.awaitingMerchant),
        _order(
          id: 'cash',
          status: OrderStatus.awaitingMerchant,
          method: PaymentMethod.cash,
          paymentState: PaymentState.cashOnDelivery,
        ),
        _order(id: 'done', status: OrderStatus.delivered),
      ]);

      expect(
        visible.map((o) => o.id),
        ['waiting', 'cash', 'done'],
      );
    });

    test('the merchant counter cannot count an unpaid order', () {
      final visible = merchantVisibleOrders([
        _order(id: 'unpaid', status: OrderStatus.awaitingPayment),
        _order(id: 'waiting', status: OrderStatus.awaitingMerchant),
      ]);

      expect(
        visible.where((o) => o.status == OrderStatus.awaitingMerchant).length,
        1,
      );
    });
  });

  group('money that lands after the order died', () {
    test('a late payment is flagged, not fulfilled', () {
      final order = Order.fromJson({
        'id': 'late-1',
        'code': 'OSM-9',
        'status': 'cancelled',
        'payment_method': 'card',
        'payment_state': 'captured',
        'needs_review': true,
        'review_reason': 'paid_after_expiry',
        'subtotal': 100,
        'total': 112,
        'created_at': '2026-12-23T00:20:00Z',
        'address': {
          'label': 'البيت',
          'details': 'شارع ١',
          'zone_name': 'سموحة',
        },
      }, const []);

      // Still cancelled: it is not silently fulfilled...
      expect(order.status, OrderStatus.cancelled);
      // ...and the money is on record, waiting for a person.
      expect(order.paymentState, PaymentState.captured);
      expect(order.needsReview, isTrue);
      expect(order.reviewReason, 'paid_after_expiry');
    });

    test('a flagged order stays in the market history to be reconciled', () {
      final flagged = Order.fromJson({
        'id': 'late-2',
        'code': 'OSM-10',
        'status': 'cancelled',
        'payment_method': 'card',
        'payment_state': 'captured',
        'needs_review': true,
        'subtotal': 100,
        'total': 112,
        'created_at': '2026-12-23T00:20:00Z',
        'address': {'label': 'البيت', 'details': 'شارع ١', 'zone_name': 'سموحة'},
      }, const []);

      expect(merchantVisibleOrders([flagged]).single.id, 'late-2');
    });
  });

  group('the customer sees an honest state', () {
    test('«بانتظار الدفع» is its own status, not «بانتظار تأكيد المتجر»', () {
      expect(OrderStatus.awaitingPayment.label, 'بانتظار الدفع');
      expect(OrderStatus.awaitingMerchant.label, 'بانتظار تأكيد المتجر');
      expect(OrderStatus.awaitingPayment.hint, contains('موصلش للمتجر'));
      expect(OrderStatus.awaitingPayment.step, 0);
    });

    test('a row read back from the server keeps the state', () {
      final order = Order.fromJson({
        'id': 'unpaid-1',
        'code': 'OSM-1',
        'status': 'awaitingPayment',
        'payment_method': 'card',
        'payment_state': 'none',
        'subtotal': 100,
        'total': 112,
        'created_at': '2026-12-23T00:20:00Z',
        'address': {
          'label': 'البيت',
          'details': 'شارع ١',
          'zone_name': 'سموحة',
          'lat': 31.2,
          'lng': 29.9,
          'receiver': 'عبدالرحمن',
          'phone': '01093139047',
        },
      }, const []);

      expect(order.status, OrderStatus.awaitingPayment);
      expect(order.status.label, 'بانتظار الدفع');
      expect(merchantVisibleOrders([order]), isEmpty);
    });
  });
}
