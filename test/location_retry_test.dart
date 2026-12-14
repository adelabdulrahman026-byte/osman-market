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
}
