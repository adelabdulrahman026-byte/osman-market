import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/order_tracking_service.dart';

void main() {
  test('location parses only finite in-range coordinates and accuracy', () {
    final row = {
      'lat': 30.0,
      'lng': 31.0,
      'accuracy_m': 15,
      'updated_at': '2026-11-23T16:00:00Z'
    };
    expect(DriverLocation.fromRow(row), isNotNull);
    expect(DriverLocation.fromRow({...row, 'lat': double.nan}), isNull);
    expect(DriverLocation.fromRow({...row, 'lng': 181}), isNull);
    expect(DriverLocation.fromRow({...row, 'accuracy_m': -1}), isNull);
    expect(DriverLocation.fromRow({...row, 'updated_at': 'bad'}), isNull);
  });
  test('trail only accepts real finite in-range points and is capped', () {
    expect(
        DriverLocation.parseTrail([
          {'lat': 30, 'lng': 31},
          {'lat': double.nan, 'lng': 31},
          {'lat': 91, 'lng': 31},
          {}
        ]).length,
        1);
    expect(
        DriverLocation.parseTrail(
            List.generate(100, (_) => {'lat': 30, 'lng': 31})).length,
        60);
    expect(DriverLocation.parseTrail('bad'), isEmpty);
    final recent = DriverLocation.parseTrail(
        List.generate(100, (i) => {'lat': 30, 'lng': i}));
    expect(recent.first.longitude, 40);
    expect(recent.last.longitude, 99);
  });
  test('concurrent tracker stops are idempotent without a session', () async {
    await Future.wait([
      OrderTrackingService.instance.stop(),
      OrderTrackingService.instance.stop()
    ]);
  });
  test('old location is stale rather than shown as live', () {
    final time = DateTime.utc(2026, 11, 23, 16);
    final location =
        DriverLocation(lat: 30, lng: 31, accuracy: 15, updatedAt: time);
    expect(location.isStale(time.add(const Duration(seconds: 30))), isFalse);
    expect(location.isStale(time.add(const Duration(seconds: 91))), isTrue);
  });
}
