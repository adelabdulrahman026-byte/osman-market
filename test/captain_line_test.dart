// «الكابتن unknown unknown» and «الوصول بعد 71 h من الدقائق» are what the
// tracking screen showed him. Neither line may ever read like that again.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';

void main() {
  test('a placeholder name is not printed as a name', () {
    expect(captainLabel('unknown unknown'), 'الكابتن');
    expect(captainLabel('unknown'), 'الكابتن');
    expect(captainLabel(''), 'الكابتن');
    expect(captainLabel('   '), 'الكابتن');
    expect(captainLabel('null'), 'الكابتن');
    expect(captainLabel('غير معروف'), 'الكابتن');
    expect(captainLabel('أحمد سامي'), 'الكابتن أحمد سامي');
  });

  test('the order row drops a placeholder driver name', () {
    final order = Order.fromJson({
      'id': 'o1',
      'code': 'OSM-1008',
      'lines': const [],
      'subtotal': 100,
      'delivery_fee': 18,
      'discount': 0,
      'total': 118,
      'payment_method': 'cash',
      'payment_state': 'none',
      'status': 'onTheWay',
      'created_at': '2026-12-14T10:00:00Z',
      'zone': 'سموحة',
      'eta_minutes': 25,
      'driver_name': 'unknown unknown',
      'address': jsonDecode(
          '{"label":"البيت","details":"شارع","zone":"سموحة","has_pin":true,"lat":31.2,"lng":29.9}'),
    }, const []);
    expect(order.driverName, isEmpty);
    expect(captainLabel(order.driverName), 'الكابتن');
  });

  test('the arrival line is Arabic, in Arabic numerals, and never invents one',
      () {
    expect(etaLine(25), 'الوصول بعد ٢٥ دقيقة');
    expect(etaLine(25, withPrefix: false), '٢٥ دقيقة');
    expect(etaLine(71), 'الوصول بعد ٧١ دقيقة');
    // No Latin hours, no «h من الدقائق».
    expect(etaLine(71).contains('h'), isFalse);
    expect(etaLine(71).contains('الدقائق'), isFalse);
    // Nothing honest to say: say that, do not invent a number.
    for (final value in [null, 0, -5, 181, 4200]) {
      expect(etaLine(value), 'مفيش تقدير دقيق للوصول دلوقتي',
          reason: 'for $value');
    }
  });

  test('the three states agree with each other, line by line', () {
    Order make(OrderStatus status, {DateTime? dispatched}) => Order(
          id: 'o', code: 'OSM-1014', lines: const [], subtotal: 100,
          deliveryFee: 18, discount: 0, total: 118,
          paymentState: PaymentState.captured, paymentMethod: PaymentMethod.cash,
          status: status, createdAt: DateTime(2026, 12, 14, 17, 10),
          address: demoAddress, zoneName: 'سموحة', etaMinutes: 25,
          driverName: 'أحمد سامي', dispatchedAt: dispatched,
        );

    // 1. no captain yet: the status speaks for itself.
    final none = make(OrderStatus.preparing);
    expect(none.statusHeadline, 'جاري التجهيز');
    expect(none.claimedNotDispatched, isFalse);
    expect(none.timelineStep, 2);

    // 2. claimed, not handed over: at the store, and the tracker says so too.
    final claimed = make(OrderStatus.onTheWay);
    expect(claimed.claimedNotDispatched, isTrue);
    expect(claimed.statusHeadline, 'الكابتن في المتجر بيستلم طلبك');
    expect(claimed.statusSubline, contains('بيستلم الطلب من المتجر'));
    // The subline must not claim he has left.
    expect(claimed.statusSubline.contains('في الطريق'), isFalse);
    expect(claimed.timelineStep, 2, reason: 'still being prepared, not moving');

    // 3. dispatched: on the way, in every line.
    final moving =
        make(OrderStatus.onTheWay, dispatched: DateTime(2026, 12, 14, 17, 30));
    expect(moving.claimedNotDispatched, isFalse);
    expect(moving.statusHeadline, 'في الطريق إليك');
    expect(moving.statusSubline, 'الكابتن في الطريق ليك.');
    expect(moving.timelineStep, 3);
  });

  test('digits convert both ways', () {
    expect(toArabicDigits('25'), '٢٥');
    expect(normalizeDigits('٢٥'), '25');
  });
}
