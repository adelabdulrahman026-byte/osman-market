import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/order_tracking_service.dart';

void main() {
  test('retry backoff grows then holds at a minute', () {
    expect(OrderTrackingService.retryDelay(1), const Duration(seconds: 5));
    expect(OrderTrackingService.retryDelay(2), const Duration(seconds: 15));
    expect(OrderTrackingService.retryDelay(3), const Duration(seconds: 30));
    expect(OrderTrackingService.retryDelay(4), const Duration(seconds: 60));
    expect(OrderTrackingService.retryDelay(9), const Duration(seconds: 60));
    expect(OrderTrackingService.retryDelay(0), const Duration(seconds: 5));
  });

  test('server reasons survive into the log', () {
    expect(
        OrderTrackingService.serverReason(
            'PostgrestException(message: order not in transit, code: P0001, details: null)'),
        'order not in transit');
    expect(
        OrderTrackingService.serverReason(
            'PostgrestException(message: not assigned driver, code: P0001)'),
        'not assigned driver');
    expect(OrderTrackingService.serverReason('SocketException: no route to host'),
        'SocketException: no route to host');
  });

  test('the assignment decides which order is shared', () {
    Map<String, dynamic> row(
            String id, String status, String? dispatchedAt, String createdAt) =>
        {
          'id': id,
          'status': status,
          'dispatched_at': dispatchedAt,
          'created_at': createdAt,
        };

    // Claimed but not dispatched: nothing to share yet.
    expect(
        OrderTrackingService.activeOrderId([
          row('a', 'onTheWay', null, '2026-12-14T17:00:00Z'),
        ]),
        isNull);

    // Delivered: nothing to share.
    expect(
        OrderTrackingService.activeOrderId([
          row('a', 'delivered', '2026-12-14T17:00:00Z', '2026-12-14T16:00:00Z'),
        ]),
        isNull);

    // Two active orders: the newest wins.
    expect(
        OrderTrackingService.activeOrderId([
          row('old', 'onTheWay', '2026-12-14T16:00:00Z',
              '2026-12-14T15:00:00Z'),
          row('new', 'onTheWay', '2026-12-14T17:15:54Z',
              '2026-12-14T17:14:58Z'),
        ]),
        'new');
  });
}
