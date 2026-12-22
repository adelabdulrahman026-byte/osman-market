/// How a card payment behaves today, written once.
///
/// PayMob charges the card at checkout, about a minute before the merchant
/// confirms, and a rejected order is refunded in full. PayMob is being asked
/// to enable an authorisation hold instead: when that lands, set
/// [cardChargedAtCheckout] to false and every line below goes back to the hold
/// wording without touching a screen.
///
/// One rule for every string here: never promise a time for money coming back.
const bool cardChargedAtCheckout = true;

class PaymentCopy {
  const PaymentCopy._();

  /// Small line under the amount on the payment sheet.
  static String get sheetAmountNote => cardChargedAtCheckout
      ? 'هيتخصم المبلغ دلوقتي، ويرجع كامل لو المتجر رفض'
      : 'سيتم حجز المبلغ فقط';

  /// Paragraph under the payment methods, before paying.
  static String sheetNote(String amount) => cardChargedAtCheckout
      ? 'هيتخصم $amount من وسيلة الدفع دلوقتي. '
          'لو المتجر رفض طلبك أو ألغيته، المبلغ بيرجعلك كامل.'
      : 'هنحجز $amount فقط على وسيلة الدفع، '
          'ولن يتم خصم أي مبلغ إلا بعد موافقة المتجر على طلبك. '
          'لو المتجر رفض أو ألغيت الطلب، المبلغ بيتحرر تلقائيًا.';

  /// Order-success sheet, the moment the order is placed.
  static String successNote(String amount) => cardChargedAtCheckout
      ? 'خصمنا $amount من وسيلة الدفع. '
          'لو المتجر رفض أو ألغيته، المبلغ بيرجعلك كامل.'
      : 'حجزنا $amount فقط، ومش هتتخصم غير لما طلبك يجهز.';

  /// Reassurance line under the cart.
  static String get cartNote => cardChargedAtCheckout
      ? 'فلوسك بأمان: في الدفع أونلاين بيتخصم المبلغ دلوقتي، '
          'ولو المتجر رفض أو الطلب اتلغى بيرجعلك كامل.'
      : 'فلوسك بأمان: في الدفع أونلاين بنحجز المبلغ فقط، '
          'ومش بيتخصم غير بعد ما المتجر يأكد طلبك.';

  /// Push notification straight after an online order.
  static String orderedTitle(String amount) => cardChargedAtCheckout
      ? 'تم خصم $amount بأمان'
      : 'تم حجز $amount بأمان';

  static String orderedBody(String amount, String methodLabel) =>
      cardChargedAtCheckout
          ? 'اتخصم $amount من وسيلتك. لو المتجر رفض طلبك، المبلغ بيرجعلك كامل.'
          : 'المبلغ محجوز على $methodLabel ومش هيتخصم غير بعد تأكيد المتجر.';

  /// «حماية الدفع» dialog.
  static String get helpChargeLine => cardChargedAtCheckout
      ? '٢. في الدفع أونلاين بيتخصم المبلغ ساعة الطلب.'
      : '٢. في الدفع أونلاين بنحجز المبلغ فقط — مش بنخصمه.';

  static String get helpMerchantLine => cardChargedAtCheckout
      ? '٤. بعد كده المتجر بيراجع الطلب ويجهزه.'
      : '٤. بعد تأكيد المتجر بس، بيتم خصم المبلغ.';

  static String get helpRefundLine => cardChargedAtCheckout
      ? '٥. لو المتجر رفض أو الطلب اتلغى، المبلغ بيرجعلك كامل.'
      : '٥. لو الطلب اتلغى أو المتجر رفض، الحجز بيتحرر تلقائيًا ومش هتتدفع حاجة.';

  /// Account page row that sums the payment up in one line.
  static String get accountRow => cardChargedAtCheckout
      ? 'المبلغ بيتخصم عند الطلب ويرجع لو المتجر رفض'
      : 'حجز المبلغ ثم خصمه بعد تأكيد المتجر';

  /// Order tracker, the "merchant confirmed" step.
  static String get trackerConfirmStep => cardChargedAtCheckout
      ? 'بعد كده بنجهز طلبك'
      : 'بعد التأكيد بيتم خصم المبلغ';

  /// Cancel-order dialog while the payment is not settled.
  static String get cancelNote => cardChargedAtCheckout
      ? 'المبلغ هيرجعلك كامل ومش هيتخصم منك حاجة.'
      : 'الحجز هيتحرر فورًا ومش هيتخصم منك أي مبلغ.';

  /// Order screen, payment card: paid.
  static String get paidTitle => 'تم الدفع';

  static String paidBody(String amount, String? at) => cardChargedAtCheckout
      ? (at == null
          ? 'اتخصم $amount من وسيلة الدفع.'
          : 'اتخصم $amount من وسيلة الدفع الساعة $at.')
      : (at == null
          ? 'تم خصم $amount لما طلبك جهز.'
          : 'تم خصم $amount في $at لما طلبك جهز.');

  /// Order screen, payment card: money returned.
  static String get refundedTitle =>
      cardChargedAtCheckout ? 'تم استرجاع المبلغ' : 'تم تحرير المبلغ';

  static String get refundedBody => cardChargedAtCheckout
      ? 'المبلغ رجعلك كامل.'
      : 'الحجز اتلغى ومش هيتخصم منك أي مبلغ.';

  /// Order screen, payment card: while the payment is only held.
  static String get authorizedTitle => 'المبلغ محجوز — مش متخصوم';

  static String authorizedBody(String amount, String methodLabel) =>
      'حجزنا $amount على $methodLabel. '
      'الخصم بيتم لما طلبك يجهز. لو الطلب اتلغى، الحجز بيتحرر تلقائيًا.';
}
