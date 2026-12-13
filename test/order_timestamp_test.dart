// Order OSM-1008 was created at 16:16 Cairo and stored with created_at
// 16:16:21+00 against updated_at 14:16:21+00: the app stamped its own wall
// clock and the server read it as UTC. These tests hold the fix in place.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/clock.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/state/order_payload.dart';

Order _order() => Order(
      id: '08531019-6b42-422c-a3ad-910057162b0d',
      code: 'OSM-1008',
      lines: const [],
      subtotal: 100,
      deliveryFee: 18,
      discount: 0,
      total: 118,
      paymentState: PaymentState.none,
      address: demoAddress,
      createdAt: DateTime(2026, 12, 13, 16, 16, 21),
      paymentMethod: PaymentMethod.cash,
      status: OrderStatus.awaitingMerchant,
      etaMinutes: 25,
      zoneName: 'سموحة',
    );

void main() {
  test('the order row carries no created_at from the device', () {
    final payload = customerOrderPayload(_order(), includePromo: true);
    expect(payload.containsKey('created_at'), isFalse);
    // The rest of the row is untouched.
    expect(payload['code'], 'OSM-1008');
    expect(payload['eta_minutes'], 25);
  });

  test('the first write carries no created_at either', () {
    final fields = customerOrderInsertFields(_order(), 'user-1');
    expect(fields.containsKey('created_at'), isFalse);
    expect(fields['id'], '08531019-6b42-422c-a3ad-910057162b0d');
    expect(fields['user_id'], 'user-1');
  });

  test('a timestamp we do send is UTC and says so', () {
    final order = _order();
    final captured = order.copyWith(capturedAt: DateTime(2026, 12, 13, 16, 16, 21));
    final fields = customerOrderInsertFields(captured, 'user-1');
    expect(fields['captured_at'], endsWith('Z'));
    expect(serverIso(DateTime.utc(2026, 12, 13, 14, 16, 21)),
        '2026-12-13T14:16:21.000Z');
    // A local time is converted, never relabelled.
    final local = DateTime(2026, 12, 13, 16, 16, 21);
    expect(serverIso(local), local.toUtc().toIso8601String());
  });

  test('no server insert in lib/ stamps its own created_at', () {
    // models.dart keeps created_at in its own toJson for the phone's local
    // storage, which never reaches the server. delivery/state.dart stamps it
    // on the demo jobs it makes up on the phone for the driver preview, and
    // those are never written anywhere. Everything else must not.
    const localOnly = ['models.dart', 'delivery/state.dart'];
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (localOnly.any(entity.path.endsWith)) continue;
      final text = entity.readAsStringSync();
      if (RegExp(r"'created_at'\s*:\s*[^,]*toIso8601String").hasMatch(text)) {
        offenders.add(entity.path);
      }
    }
    expect(offenders, isEmpty, reason: 'stamps created_at: $offenders');
  });
}
