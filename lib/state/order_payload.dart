import '../core/clock.dart';
import '../models.dart';

/// The order row the customer app writes.
///
/// created_at is deliberately absent: orders.created_at defaults to now() on
/// the server, and that is the only clock that knows what now is. The app used
/// to stamp its own local wall-clock time here, PostgREST stored it as UTC, and
/// every order landed two hours in the future in Cairo - which mis-sorted the
/// merchant's list, skewed its Excel period export, and made "how long has this
/// been waiting" wrong.
Map<String, dynamic> customerOrderPayload(
  Order order, {
  bool includePromo = false,
}) {
  final payload = <String, dynamic>{
    'code': order.code,
    'payment_method': order.paymentMethod.name,
    'zone_name': order.zoneName,
    'eta_minutes': order.etaMinutes,
    'address': order.address.toJson(),
    'payment_reference': order.paymentReference,
    'fawry_code': order.fawryCode,
    'note': order.note,
  };
  // The promo code is written once, with the row. After that the row owns the
  // code and the discount the trigger computed for it, so a later
  // customer-field patch must not send the code again.
  if (includePromo) payload['promo_code'] = order.promoCode;
  return payload;
}

/// The extra columns the first write of an order carries: the whole row at
/// once, money columns included, so every NOT NULL column is satisfied.
Map<String, dynamic> customerOrderInsertFields(Order order, String userId) {
  return <String, dynamic>{
    'id': order.id,
    'user_id': userId,
    'status': order.status.name,
    'payment_state': order.paymentState.name,
    'is_test_payment': order.isTestPayment,
    'subtotal': order.subtotal,
    'vat_amount': order.vatAmount,
    'vat_added': order.vatAdded,
    'delivery_fee': order.deliveryFee,
    'discount': order.discount,
    'total': order.total,
    'tip_egp': order.tipEgp,
    'merchant_confirmed': order.merchantConfirmed,
    'captured_at':
        order.capturedAt == null ? null : serverIso(order.capturedAt!),
  };
}
