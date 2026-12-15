// The row a captain's problem report writes, and the sentence he gets when it
// does not land.
//
// The shape asserted here is the request body delivery/report-problem reads:
// { order_id, problem }. The server turns that into one complaints row
// (phone from his profile, kind delivery_problem, reason the label he tapped,
// order_code the order's code) and refuses it unless he is the driver carrying
// the order and it is still on the way.
//
// Every value here is a fixture: no real order id, phone or amount.
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/state.dart';

void main() {
  group('reportProblem', () {
    test('sends exactly the order id and the label that was tapped', () async {
      Map<String, dynamic>? body;
      final error = await DeliveryState.instance.reportProblem(
        'order-1',
        'العنوان غلط',
        send: (sent) async {
          body = sent;
          return {'ok': true};
        },
      );

      expect(error, isNull);
      expect(body, {'order_id': 'order-1', 'problem': 'العنوان غلط'});
    });

    test('a refused write returns a sentence, never null', () async {
      final error = await DeliveryState.instance.reportProblem(
        'order-1',
        'مش لاقي المكان',
        send: (sent) async => {'ok': false, 'error': 'الطلب مش في الطريق'},
      );

      expect(error, isNotNull);
      expect(error, contains('البلاغ ماوصلش'));
    });

    test('a transport that throws returns a sentence', () async {
      final error = await DeliveryState.instance.reportProblem(
        'order-1',
        'العميل مش بيرد',
        send: (sent) async => throw StateError('offline'),
      );

      expect(error, isNotNull);
      expect(error, contains('البلاغ ماوصلش'));
    });

    test('an empty answer from the server is a failure', () async {
      final error = await DeliveryState.instance.reportProblem(
        'order-1',
        'العميل مش بيرد',
        send: (sent) async => null,
      );

      expect(error, isNotNull);
    });

    test('no order id means nothing is sent at all', () async {
      var called = false;
      final error = await DeliveryState.instance.reportProblem(
        '',
        'العنوان غلط',
        send: (sent) async {
          called = true;
          return {'ok': true};
        },
      );

      expect(called, isFalse);
      expect(error, isNotNull);
    });
  });
}
