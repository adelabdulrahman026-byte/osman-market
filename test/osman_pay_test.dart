import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/pay_ledger.dart';
import 'package:osman_market/core/saved_cards.dart';
import 'package:osman_market/models.dart';

/// The rows under the cards on عثمان باي, and the card faces above them.
///
/// The numbers on this page are money, so they come from the payment rows
/// themselves: what the gateway captured, what it gave back, and the difference
/// charged after the market weighed the order.
Order _order({
  required String id,
  required String code,
  PaymentState paymentState = PaymentState.captured,
  PaymentMethod method = PaymentMethod.card,
  double total = 112,
  double refunded = 0,
  DateTime? at,
}) =>
    Order(
      id: id,
      code: code,
      lines: const [],
      subtotal: total - 12,
      vatAmount: 0,
      vatAdded: 0,
      deliveryFee: 12,
      discount: 0,
      total: total,
      paymentMethod: method,
      paymentState: paymentState,
      status: OrderStatus.delivered,
      createdAt: at ?? DateTime(2026, 12, 4, 16, 12),
      capturedAt: at ?? DateTime(2026, 12, 4, 16, 12),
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
      refundedAmount: refunded,
    );

void main() {
  group('the movements come from the payment rows', () {
    test('a charge, a difference and a refund are three different lines', () {
      final entries = buildPayLedger(
        orders: [_order(id: 'o1', code: 'OSM-1042')],
        payments: [
          // The charge the customer made, with the difference that came back
          // on the same payment later.
          PayPayment(
            orderId: 'o1',
            amount: 185.5,
            state: 'captured',
            at: DateTime(2026, 12, 4, 16, 12),
            refunds: [
              PayRefund(
                amount: 20,
                reason: 'price_difference',
                at: DateTime(2026, 12, 4, 18, 0),
              ),
            ],
          ),
          // The difference the market charged after weighing.
          PayPayment(
            orderId: 'o1',
            amount: 12.5,
            state: 'captured',
            at: DateTime(2026, 12, 4, 17, 2),
            kind: 'mit_difference',
          ),
        ],
      );

      expect(entries.length, 3);
      // Newest first.
      expect(entries.first.kind, PayKind.priceDown);
      expect(entries.first.amount, 20);
      expect(entries.first.title, 'تعديل سعر · أوردر OSM-1042');

      final paid = entries.where((e) => e.kind == PayKind.paid).toList();
      expect(paid.single.amount, -185.5);
      expect(paid.single.title, 'أوردر OSM-1042');
      expect(paid.single.badge, 'مدفوع');

      final up = entries.firstWhere((e) => e.kind == PayKind.priceUp);
      expect(up.amount, -12.5);
      expect(up.badge, 'زيادة سعر');
    });

    test('a refund that is not a price difference reads as a refund', () {
      final entries = buildPayLedger(
        orders: [_order(id: 'o1', code: 'OSM-7')],
        payments: [
          PayPayment(
            orderId: 'o1',
            amount: 112,
            state: 'captured',
            at: DateTime(2026, 12, 5, 10, 0),
            refunds: const [PayRefund(amount: 112)],
          ),
        ],
      );
      final refund = entries.firstWhere((e) => e.kind == PayKind.refunded);
      expect(refund.amount, 112);
      expect(refund.incoming, isTrue);
      expect(refund.badge, 'مسترد');
    });

    test('a payment for an order the customer no longer has is left out', () {
      final entries = buildPayLedger(
        orders: const [],
        payments: [
          PayPayment(
            orderId: 'gone',
            amount: 50,
            state: 'captured',
            at: DateTime(2026, 12, 5, 10, 0),
          ),
        ],
      );
      expect(entries, isEmpty);
    });

    test('an order whose money never landed has no line at all', () {
      final entries = buildPayLedger(
        orders: [_order(id: 'o1', code: 'OSM-8')],
        payments: [
          PayPayment(
            orderId: 'o1',
            amount: 112,
            state: 'authorized',
            at: DateTime(2026, 12, 5, 10, 0),
          ),
        ],
      );
      expect(entries, isEmpty);
    });
  });

  group('without payment rows the orders still tell the story', () {
    test('a paid card order is a paid line, and cash is not', () {
      final entries = buildPayLedger(
        orders: [
          _order(id: 'o1', code: 'OSM-1', total: 200),
          _order(
            id: 'o2',
            code: 'OSM-2',
            method: PaymentMethod.cash,
            paymentState: PaymentState.cashOnDelivery,
          ),
        ],
        payments: const [],
      );
      expect(entries.single.orderCode, 'OSM-1');
      expect(entries.single.amount, -200);
    });

    test('what came back shows as its own line', () {
      final entries = buildPayLedger(
        orders: [_order(id: 'o1', code: 'OSM-1', refunded: 12)],
        payments: const [],
      );
      expect(entries.length, 2);
      final back = entries.firstWhere((e) => e.kind == PayKind.refunded);
      expect(back.amount, 12);
      expect(back.incoming, isTrue);
    });

    test('an unpaid order is not a movement', () {
      final entries = buildPayLedger(
        orders: [
          _order(
            id: 'o1',
            code: 'OSM-1',
            paymentState: PaymentState.none,
          ),
        ],
        payments: const [],
      );
      expect(entries, isEmpty);
    });
  });

  test('rows are grouped under the month they happened in', () {
    expect(payMonthLabel(DateTime(2026, 12, 4)), 'ديسمبر 2026');
    expect(payMonthLabel(DateTime(2026, 1, 31)), 'يناير 2026');
  });

  group('a saved card knows only what it is allowed to know', () {
    test('the masked number gives the last four digits', () {
      final card = SavedCard.fromRow({
        'id': 'c1',
        'masked_pan': 'xxxx-xxxx-xxxx-2346',
        'brand': 'MasterCard',
        'is_primary': true,
        'expiry_month': '9',
        'expiry_year': '2029',
      });
      expect(card.last4, '2346');
      expect(card.network, 'mastercard');
      expect(card.expiryLabel, '09/29');
      expect(card.isPrimary, isTrue);
    });

    test('a visa with no expiry still renders', () {
      final card = SavedCard.fromRow({
        'id': 'c2',
        'masked_pan': 'xxxx-xxxx-xxxx-4023',
        'brand': 'Visa',
      });
      expect(card.network, 'visa');
      expect(card.last4, '4023');
      expect(card.expiryLabel, '');
      expect(card.isPrimary, isFalse);
    });

    test('an unknown network is not given a logo it does not have', () {
      final card = SavedCard.fromRow({'id': 'c3', 'brand': 'Meeza'});
      expect(card.network, 'meeza');
      expect(card.last4, '');
    });

    test('three is the most a customer keeps', () {
      expect(kMaxSavedCards, 3);
    });
  });
}
