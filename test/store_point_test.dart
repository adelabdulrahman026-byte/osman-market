import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/merchant/store_point.dart';

void main() {
  group('the shop point', () {
    test('null coordinates are not a pin', () {
      final row = StorePoint.fromRow({
        'id': 'store-1',
        'name': 'عثمان ماركت',
        'lat': null,
        'lng': null,
        'address': '',
      });
      expect(row, isNotNull);
      expect(row!.hasPin, isFalse);
      expect(row.coordinateLine, '');
    });

    test('a real pair of coordinates is a pin', () {
      final store = StorePoint.fromRow({
        'id': 'store-1',
        'name': 'عثمان ماركت',
        'lat': 31.21564,
        'lng': 29.95527,
      });
      expect(store!.hasPin, isTrue);
      expect(store.lat, 31.21564);
      expect(store.lng, 29.95527);
    });

    test('one coordinate without the other is not a pin', () {
      const half = StorePoint(id: 's', name: 'عثمان', lat: 31.2);
      expect(half.hasPin, isFalse);
      const half2 = StorePoint(id: 's', name: 'عثمان', lng: 29.9);
      expect(half2.hasPin, isFalse);
    });

    test('a row without an id is not a store', () {
      expect(StorePoint.fromRow(null), isNull);
      expect(StorePoint.fromRow({'name': 'x'}), isNull);
      expect(StorePoint.fromRow({'id': ''}), isNull);
    });

    test('the coordinate he is about to save reads back in Arabic', () {
      expect(
        StorePoint.coordinateLineFor(31.215644, 29.955271),
        'خط العرض 31.21564 • خط الطول 29.95527',
      );
      final store = StorePoint.fromRow({
        'id': 's',
        'name': 'عثمان',
        'lat': 31.215644,
        'lng': 29.955271,
      });
      expect(store!.coordinateLine, contains('31.21564'));
      expect(store.coordinateLine, contains('29.95527'));
    });

    test('saving keeps the id and the name', () {
      const store = StorePoint(id: 'store-1', name: 'عثمان ماركت');
      final saved = store.copyWith(lat: 31.2, lng: 29.9, address: 'شارع سعد');
      expect(saved.id, 'store-1');
      expect(saved.name, 'عثمان ماركت');
      expect(saved.hasPin, isTrue);
      expect(saved.address, 'شارع سعد');
    });

    test('a pin far outside Egypt is flagged', () {
      expect(StorePoint.distanceWarning(31.21564, 29.95527), isNull);
      expect(StorePoint.distanceWarning(51.5074, -0.1278), isNotNull);
      expect(StorePoint.distanceWarning(0, 0), isNotNull);
    });
  });
}
