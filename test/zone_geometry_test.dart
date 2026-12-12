import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/zone_geometry.dart';

void main() {
  const square = [
    GeoPoint(0, 0),
    GeoPoint(0, 1),
    GeoPoint(1, 1),
    GeoPoint(1, 0)
  ];
  test('valid polygon accepts either winding', () {
    expect(ZoneGeometry.validationError(square), isNull);
    expect(ZoneGeometry.validationError(square.reversed.toList()), isNull);
  });
  test('crossing, repeated, collinear and missing points rejected', () {
    expect(
        ZoneGeometry.validationError(
            [square[0], square[2], square[1], square[3]]),
        isNotNull);
    expect(ZoneGeometry.validationError([...square, square[0]]), isNotNull);
    expect(
        ZoneGeometry.validationError(
            const [GeoPoint(0, 0), GeoPoint(1, 1), GeoPoint(2, 2)]),
        isNotNull);
    expect(ZoneGeometry.validationError(square.take(2).toList()), isNotNull);
    expect(
        ZoneGeometry.validationError(
            const [GeoPoint(91, 0), GeoPoint(0, 1), GeoPoint(1, 0)]),
        isNotNull);
  });
  test('points on every edge and vertex belong to zone', () {
    for (final p in [
      ...square,
      const GeoPoint(0, .5),
      const GeoPoint(1, .5),
      const GeoPoint(.5, 0),
      const GeoPoint(.5, 1),
      const GeoPoint(.5, .5)
    ]) {
      expect(ZoneGeometry.contains(square, p), isTrue);
    }
    expect(ZoneGeometry.contains(square, const GeoPoint(2, 2)), isFalse);
    expect(ZoneGeometry.contains([], const GeoPoint(0, 0)), isFalse);
  });
}
