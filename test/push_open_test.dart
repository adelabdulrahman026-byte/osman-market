// The market's push contract: a tapped push carries `type` and `order_id`, is
// handed to the registered handler, and is kept exactly once when nothing is
// registered yet.
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/notification_service.dart';
import 'package:osman_market/services/push_service.dart';

void main() {
  setUp(() {
    PushService.onOpen = null;
    PushService.clearPendingOpenForTest();
  });

  test('a tap with no handler waits, and is taken exactly once', () {
    PushService.deliver({
      'type': 'substitution',
      'order_id': 'e0e7c1a2',
      'line_id': 'line-1',
    });
    final first = PushService.takePendingOpen();
    expect(first, isNotNull);
    expect(first!['type'], 'substitution');
    expect(first['order_id'], 'e0e7c1a2');
    expect(first['line_id'], 'line-1');
    // Taking it clears it, so the same tap cannot open a second page.
    expect(PushService.takePendingOpen(), isNull);
  });

  test('a tap with a handler goes straight to it', () {
    Map<String, dynamic>? seen;
    PushService.onOpen = (data) => seen = data;
    PushService.deliver({'type': 'substitution', 'order_id': 'o1'});
    expect(seen, isNotNull);
    expect(seen!['order_id'], 'o1');
    expect(PushService.takePendingOpen(), isNull);
  });

  test('a push that names no order is dropped', () {
    Map<String, dynamic>? seen;
    PushService.onOpen = (data) => seen = data;
    PushService.deliver({'type': 'substitution'});
    PushService.deliver({'type': 'substitution', 'order_id': '   '});
    expect(seen, isNull);
    expect(PushService.takePendingOpen(), isNull);
  });

  test('a stored tap is handed over once a handler registers', () {
    PushService.deliver({'type': 'substitution', 'order_id': 'o2'});
    Map<String, dynamic>? seen;
    PushService.onOpen = (data) => seen = data;
    final pending = PushService.takePendingOpen();
    if (pending != null) PushService.onOpen!(pending);
    expect(seen!['order_id'], 'o2');
  });

  test('a local payload is read as JSON, and a bare id as an order', () {
    final json = NotificationService.dataFromPayload(
        '{"type":"substitution","order_id":"o3"}');
    expect(json!['type'], 'substitution');
    expect(json['order_id'], 'o3');

    final bare = NotificationService.dataFromPayload('o4');
    expect(bare!['type'], 'order');
    expect(bare['order_id'], 'o4');

    expect(NotificationService.dataFromPayload(null), isNull);
    expect(NotificationService.dataFromPayload('  '), isNull);
  });
}
