// The test-card payment is invisible on screen and visible in the data.
//
// Nothing on any screen says the order was not really paid; the row carries
// the mark so real money can be separated later without anything changing now.
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/models.dart';

void main() {
  test('a test-paid order is marked in the row and reads back marked', () {
    final order = Order.fromJson({
      'id': 'order-1',
      'total': 235.0,
      'is_test_payment': true,
      'payment_state': 'captured',
      'payment_method': 'card',
    }, const []);
    expect(order.isTestPayment, isTrue);
    expect(order.paymentState, PaymentState.captured);
    expect(order.paymentMethod, PaymentMethod.card);
    expect(order.toJson()['is_test_payment'], isTrue);
  });

  test('an order without the mark is a real payment', () {
    final order = Order.fromJson({'id': 'order-2', 'total': 100.0}, const []);
    expect(order.isTestPayment, isFalse);
    expect(order.toJson()['is_test_payment'], isFalse);
  });
}
