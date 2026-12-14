// «الكابتن unknown unknown» and «الوصول بعد 71 h من الدقائق» are what the
// tracking screen showed him. Neither line may ever read like that again.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/format.dart';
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

  test('digits convert both ways', () {
    expect(toArabicDigits('25'), '٢٥');
    expect(normalizeDigits('٢٥'), '25');
  });
}
