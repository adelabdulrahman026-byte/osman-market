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
    expect(location.isStale(time.add(const Duration(seconds: 91))), isFalse);
    expect(location.isStale(time.add(const Duration(minutes: 2, seconds: 1))),
        isTrue);
  });

  test('age is whole minutes and keeps growing with the clock', () {
    final time = DateTime.utc(2026, 12, 14, 17, 0);
    final location =
        DriverLocation(lat: 30, lng: 31, accuracy: 15, updatedAt: time);
    expect(location.ageMinutes(time), 0);
    expect(location.ageMinutes(time.add(const Duration(seconds: 59))), 0);
    expect(location.ageMinutes(time.add(const Duration(minutes: 3))), 3);
    expect(location.ageMinutes(time.add(const Duration(minutes: 7))), 7);
    expect(location.ageMinutes(time.subtract(const Duration(minutes: 5))), 0);
  });

  test('a stop is read from the row and kept apart from never sharing', () {
    final base = {
      'lat': 31.2,
      'lng': 29.9,
      'accuracy_m': 12,
      'updated_at': '2026-12-14T17:00:00Z',
      'trail': null,
    };
    final live = DriverLocation.fromRow(base)!;
    expect(live.stopped, isFalse);
    expect(live.stoppedAt, isNull);
    final stopped = DriverLocation.fromRow(
        {...base, 'stopped_at': '2026-12-14T17:01:00Z'})!;
    expect(stopped.stopped, isTrue);
    expect(stopped.stoppedAt, DateTime.utc(2026, 12, 14, 17, 1));
    expect(DriverLocation.fromRow({...base, 'stopped_at': 'bad'})!.stopped,
        isFalse);
  });
}
