import '../models.dart';

/// A card order is not a live order until there is money behind it.
///
/// Build 152 sent a card order to the market before the customer had paid
/// anything: opening the card page and closing it still left a live order in
/// front of the merchant. The order now waits in [OrderStatus.awaitingPayment]
/// until the gateway confirms, and these two rules are the whole of it, in one
/// place so both the app and the market read them the same way.

/// Where a card order stands once the payment step has answered.
///
/// A hosted page means the customer still has to pay, so the order keeps
/// waiting. A payment with no page (a simulated one, or a gateway that took the
/// money there and then) is already paid, so the order goes to the market.
OrderStatus cardOrderStatusAfterAuthorize({
  required OrderStatus current,
  required PaymentState paymentState,
  required String? paymentPageUrl,
  required bool simulated,
}) {
  if (current != OrderStatus.awaitingPayment) return current;
  if (paymentPageUrl != null && paymentPageUrl.trim().isNotEmpty) {
    return OrderStatus.awaitingPayment;
  }
  if (paymentState == PaymentState.captured)
    return OrderStatus.awaitingMerchant;
  // «authorized» alone is not money: a real gateway writes it when it creates
  // the payment page, before the customer has typed anything. Only the
  // simulated gateway, which has no page and no capture step, means paid.
  if (paymentState == PaymentState.authorized && simulated) {
    return OrderStatus.awaitingMerchant;
  }
  return OrderStatus.awaitingPayment;
}

/// The orders the market may see: everything except an order whose money has
/// not landed. The server already keeps those out of its list; this is the
/// second lock, so an un-redeployed function cannot show an unpaid order.
List<Order> merchantVisibleOrders(Iterable<Order> orders) => [
      for (final order in orders)
        if (order.status != OrderStatus.awaitingPayment) order,
    ];
