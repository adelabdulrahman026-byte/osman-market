import 'l10n.dart';

/// How a card payment behaves today, written once.
///
/// PayMob charges the card at checkout, about a minute before the merchant
/// confirms, and a rejected order is refunded in full. PayMob is being asked
/// to enable an authorisation hold instead: when that lands, set
/// [cardChargedAtCheckout] to false and every line below goes back to the hold
/// wording without touching a screen.
///
/// One rule for every string here: never promise a time for money coming back.
/// Every line is in all three languages, so a money screen never falls back to
/// Arabic in an English or French app.
const bool cardChargedAtCheckout = true;

/// The key for the wording this plan uses: [charged] while the card is
/// charged at checkout, [held] while PayMob only holds the amount.
String _copy(String charged, String held) =>
    cardChargedAtCheckout ? charged : held;

class PaymentCopy {
  const PaymentCopy._();

  /// Small line under the amount on the payment sheet.
  static String get sheetAmountNote => tr(_copy(
      'pay.sheetAmountNote', 'pay.sheetAmountNoteHold'));

  /// Paragraph under the payment methods, before paying.
  static String sheetNote(String amount) =>
      tr(_copy('pay.sheetNote', 'pay.sheetNoteHold'), vars: {'amount': amount});

  /// Order-success sheet, the moment the order is placed.
  static String successNote(String amount) => tr(
      _copy('pay.successNote', 'pay.successNoteHold'),
      vars: {'amount': amount});

  /// Reassurance line under the cart.
  static String get cartNote =>
      tr(_copy('pay.cartNote', 'pay.cartNoteHold'));

  /// Push notification straight after an online order.
  static String orderedTitle(String amount) => tr(
      _copy('pay.orderedTitle', 'pay.orderedTitleHold'),
      vars: {'amount': amount});

  static String orderedBody(String amount, String methodLabel) => tr(
      _copy('pay.orderedBody', 'pay.orderedBodyHold'),
      vars: {'amount': amount, 'method': methodLabel});

  /// «حماية الدفع» dialog.
  static String get helpChargeLine =>
      tr(_copy('pay.helpCharge', 'pay.helpChargeHold'));

  static String get helpMerchantLine =>
      tr(_copy('pay.helpMerchant', 'pay.helpMerchantHold'));

  static String get helpRefundLine =>
      tr(_copy('pay.helpRefund', 'pay.helpRefundHold'));

  /// Account page row that sums the payment up in one line.
  static String get accountRow =>
      tr(_copy('pay.accountRow', 'pay.accountRowHold'));

  /// Order tracker, the "merchant confirmed" step.
  static String get trackerConfirmStep =>
      tr(_copy('pay.trackerConfirm', 'pay.trackerConfirmHold'));

  /// Cancel-order dialog while the payment is not settled.
  static String get cancelNote =>
      tr(_copy('pay.cancelNote', 'pay.cancelNoteHold'));

  /// Order screen, payment card: paid.
  static String get paidTitle => tr('pay.paidTitle');

  static String paidBody(String amount, String? at) {
    final key = at == null
        ? _copy('pay.paidBody', 'pay.paidBodyHold')
        : _copy('pay.paidBodyAt', 'pay.paidBodyHoldAt');
    return tr(key, vars: {'amount': amount, if (at != null) 'at': at});
  }

  /// Order screen, payment card: money returned.
  static String get refundedTitle =>
      tr(_copy('pay.refundedTitle', 'pay.refundedTitleHold'));

  static String get refundedBody =>
      tr(_copy('pay.refundedBody', 'pay.refundedBodyHold'));

  /// Order screen, payment card: while the payment is only held.
  static String get authorizedTitle => tr('pay.authorizedTitle');

  static String authorizedBody(String amount, String methodLabel) =>
      tr('pay.authorizedBody',
          vars: {'amount': amount, 'method': methodLabel});
}
