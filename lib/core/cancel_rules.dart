import '../models.dart';
import 'format.dart';
import 'l10n.dart';

/// What cancelling an order does to the customer's money, decided in one place
/// so the dialog, the call that moves the money, and the message afterwards
/// cannot disagree.
///
/// Under the plan the owner confirmed the card is charged in full when the
/// order is placed, so "cancel" is no longer only a status: for a paid order it
/// is a refund, and the customer has to be told that plainly before they tap.
class CancelMoney {
  const CancelMoney({
    required this.refunds,
    required this.releases,
    required this.body,
  });

  /// Money already taken goes back to the card.
  final bool refunds;

  /// A hold is released. Nothing was ever charged.
  final bool releases;

  /// The sentence the confirmation dialog shows.
  final String body;

  /// Nothing to say about money: a cash order, or one nobody paid for.
  bool get silent => !refunds && !releases;
}

CancelMoney cancelMoneyFor(Order order) {
  if (!order.paymentMethod.isOnline) {
    return const CancelMoney(
      refunds: false,
      releases: false,
      body: 'مش هتقدر ترجع الطلب بعد الإلغاء.',
    );
  }

  if (order.paymentState == PaymentState.captured) {
    final back = order.chargedAmount;
    if (order.isTestPayment) {
      return const CancelMoney(
        refunds: true,
        releases: false,
        body: 'الطلب ده دفع تجريبي، فمفيش فلوس هتتحرك. هيتلغي وخلاص.',
      );
    }
    return CancelMoney(
      refunds: true,
      releases: false,
      body: 'هيترجعلك ${money(back)} على نفس الكارت اللي دفعت بيه. '
          'البنك بياخد عادةً من ٥ لـ ٧ أيام عمل، والطلب هيتلغي على طول.',
    );
  }

  if (order.paymentState == PaymentState.authorized) {
    return CancelMoney(
      refunds: false,
      releases: true,
      body: 'الحجز هيتحرر فورًا ومش هيتخصم منك أي مبلغ.',
    );
  }

  if (order.status == OrderStatus.awaitingPayment) {
    return const CancelMoney(
      refunds: false,
      releases: false,
      body: 'الطلب لسه ما اتدفعش، وهيتلغي من غير أي خصم.',
    );
  }

  return const CancelMoney(
    refunds: false,
    releases: false,
    body: 'مش هتقدر ترجع الطلب بعد الإلغاء.',
  );
}
