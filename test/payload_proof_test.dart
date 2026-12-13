// Prints the order row the app sends now, next to the row it used to send, so
// the two hours and the placeholder contact can be seen side by side.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/state/order_payload.dart';

void main() {
  test('print the order payload before and after', () {
    final order = Order(
      id: '08531019-6b42-422c-a3ad-910057162b0d',
      code: 'OSM-1008',
      lines: const [],
      subtotal: 100,
      deliveryFee: 18,
      discount: 0,
      total: 118,
      paymentState: PaymentState.none,
      paymentMethod: PaymentMethod.cash,
      status: OrderStatus.awaitingMerchant,
      createdAt: DateTime(2026, 12, 13, 16, 16, 21),
      address: Address(
        label: 'البيت',
        details: '١٢ شارع ٩، المعادي',
        zoneName: 'المعادي',
        hasPin: true,
        lat: 29.9602,
        lng: 31.2569,
      ).copyWith(receiver: 'منى الحسيني', phone: '01115556677'),
      zoneName: 'المعادي',
      etaMinutes: 25,
    );

    final before = <String, dynamic>{
      'code': order.code,
      'address': {
        'label': 'البيت',
        'details': '١٢ شارع ٩، المعادي',
        'zone': 'المعادي',
        'receiver': 'عثمان محمد',
        'phone': '01000000000',
      },
      'created_at': '2026-12-13T16:16:21.000',
    };

    final after = customerOrderPayload(order, includePromo: true)
      ..addAll(customerOrderInsertFields(order, 'user-1'));

    // ignore: avoid_print
    print('BEFORE (row 08531019, as the app sent it): '
        '${const JsonEncoder.withIndent('  ').convert(before)}');
    // ignore: avoid_print
    print('AFTER (the row the app sends now): '
        '${const JsonEncoder.withIndent('  ').convert(after)}');
    expect(after.containsKey('created_at'), isFalse);
    expect((after['address'] as Map)['receiver'], 'منى الحسيني');
  });
}
