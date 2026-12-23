import '../models.dart';

/// What the customer's money did, one line per movement.
///
/// The page reads these from the same rows the money actually moved through:
/// a payment the gateway captured, a refund that came back, and the difference
/// charged or returned after the market weighed the order. Nothing here is
/// calculated from a screen's idea of the order — the numbers are the ones on
/// the payment rows.
enum PayKind { paid, refunded, priceUp, priceDown }

/// One payment row, as the page needs it.
class PayPayment {
  const PayPayment({
    required this.orderId,
    required this.amount,
    required this.state,
    required this.at,
    this.kind = '',
    this.refunds = const [],
  });

  final String orderId;
  final double amount;
  final String state;
  final DateTime at;

  /// `mit_difference` for a difference charged after weighing, empty for the
  /// charge the customer made at checkout.
  final String kind;
  final List<PayRefund> refunds;
}

class PayRefund {
  const PayRefund({required this.amount, this.reason = '', this.at});

  final double amount;
  final String reason;
  final DateTime? at;
}

class PayEntry {
  const PayEntry({
    required this.kind,
    required this.orderCode,
    required this.amount,
    required this.at,
    this.note = '',
    this.orderId,
    this.items = 0,
  });

  final PayKind kind;
  final String orderCode;

  /// Signed: negative is money leaving the customer, positive is money back.
  final double amount;
  final DateTime at;
  final String note;
  final String? orderId;

  /// How many items the order had, when the row is a payment.
  final int items;

  bool get incoming => amount > 0;

  String get title => switch (kind) {
        PayKind.paid => 'أوردر $orderCode',
        PayKind.refunded => 'مسترد · أوردر $orderCode',
        PayKind.priceUp => 'تعديل سعر · أوردر $orderCode',
        PayKind.priceDown => 'تعديل سعر · أوردر $orderCode',
      };

  String get badge => switch (kind) {
        PayKind.paid => 'مدفوع',
        PayKind.refunded => 'مسترد',
        PayKind.priceUp => 'زيادة سعر',
        PayKind.priceDown => 'نقص سعر',
      };
}

/// The rows the page shows, newest first.
///
/// When the payment rows are there they are the truth, down to the difference
/// charged after weighing. Without them (no server, or a demo build) the
/// customer's own orders still describe what was paid and what came back.
List<PayEntry> buildPayLedger({
  required List<Order> orders,
  required List<PayPayment> payments,
}) {
  final codes = {for (final order in orders) order.id: order.code};
  final items = {for (final order in orders) order.id: order.lines.length};
  final entries = <PayEntry>[];

  if (payments.isNotEmpty) {
    for (final payment in payments) {
      final code = codes[payment.orderId] ?? '';
      if (code.isEmpty) continue;
      if (payment.state == 'captured') {
        if (payment.kind == 'mit_difference') {
          entries.add(PayEntry(
            kind: PayKind.priceUp,
            orderCode: code,
            amount: -payment.amount.abs(),
            at: payment.at,
            note: 'فرق السعر بعد الوزن',
            orderId: payment.orderId,
          ));
        } else {
          entries.add(PayEntry(
            kind: PayKind.paid,
            orderCode: code,
            amount: -payment.amount.abs(),
            at: payment.at,
            orderId: payment.orderId,
            items: items[payment.orderId] ?? 0,
          ));
        }
      }
      for (final refund in payment.refunds) {
        final difference = refund.reason == 'price_difference';
        entries.add(PayEntry(
          kind: difference ? PayKind.priceDown : PayKind.refunded,
          orderCode: code,
          amount: refund.amount.abs(),
          at: refund.at ?? payment.at,
          note: difference ? 'فرق السعر بعد الوزن' : 'المبلغ رجع على الكارت',
          orderId: payment.orderId,
        ));
      }
    }
  } else {
    for (final order in orders) {
      if (!order.paymentMethod.isOnline) continue;
      if (order.paymentState != PaymentState.captured &&
          order.paymentState != PaymentState.refunded) {
        continue;
      }
      final at = order.capturedAt ?? order.createdAt;
      entries.add(PayEntry(
        kind: PayKind.paid,
        orderCode: order.code,
        amount: -order.total,
        at: at,
        orderId: order.id,
        items: order.lines.length,
      ));
      if (order.refundedAmount > 0) {
        entries.add(PayEntry(
          kind: PayKind.refunded,
          orderCode: order.code,
          amount: order.refundedAmount,
          at: at,
          note: 'المبلغ رجع على الكارت',
          orderId: order.id,
        ));
      }
    }
  }

  entries.sort((a, b) => b.at.compareTo(a.at));
  return entries;
}

const _months = <int, String>{
  1: 'يناير',
  2: 'فبراير',
  3: 'مارس',
  4: 'أبريل',
  5: 'مايو',
  6: 'يونيو',
  7: 'يوليو',
  8: 'أغسطس',
  9: 'سبتمبر',
  10: 'أكتوبر',
  11: 'نوفمبر',
  12: 'ديسمبر',
};

/// `ديسمبر 2026` — the heading the rows are grouped under.
String payMonthLabel(DateTime date) =>
    '${_months[date.month] ?? ''} ${date.year}';

/// The rows of one month, in the order they should be drawn.
List<PayEntry> filterPayEntries(List<PayEntry> entries, PayKind? kind) =>
    kind == null
        ? entries
        : [
            for (final e in entries)
              if (e.kind == kind) e
          ];
