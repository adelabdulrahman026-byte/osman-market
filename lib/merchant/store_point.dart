/// The shop's own point on the map: where every delivery starts from.
///
/// It lives on the `stores` row, not on the merchant account, so a second
/// branch is a second row later rather than new work. `lat` and `lng` are null
/// until the merchant drops the pin, and null must never be read as a
/// coordinate: a pin at 0,0 or at the middle of the city would look set and be
/// wrong.
library;

class StorePoint {
  const StorePoint({
    required this.id,
    required this.name,
    this.lat,
    this.lng,
    this.address = '',
  });

  final String id;
  final String name;
  final double? lat;
  final double? lng;
  final String address;

  /// True only when both coordinates are real numbers. This is the one check
  /// every map feature should read before it draws a route from the shop.
  bool get hasPin => lat != null && lng != null;

  /// Where the map opens when there is no pin yet: the city centre, as a
  /// starting view only, never as a saved value.
  static const double fallbackLat = 31.2001;
  static const double fallbackLng = 29.9187;

  static StorePoint? fromRow(Map<String, dynamic>? row) {
    if (row == null) return null;
    final id = row['id']?.toString();
    if (id == null || id.isEmpty) return null;
    return StorePoint(
      id: id,
      name: row['name']?.toString() ?? '',
      lat: (row['lat'] as num?)?.toDouble(),
      lng: (row['lng'] as num?)?.toDouble(),
      address: row['address']?.toString() ?? '',
    );
  }

  StorePoint copyWith({double? lat, double? lng, String? address}) =>
      StorePoint(
        id: id,
        name: name,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        address: address ?? this.address,
      );

  /// The coordinate the merchant is about to save, worded so he can read it
  /// back: five decimals is about a metre, enough to see a wrong block.
  String get coordinateLine =>
      hasPin ? 'خط العرض ${format(lat!)} • خط الطول ${format(lng!)}' : '';

  static String format(double value) => value.toStringAsFixed(5);

  static String coordinateLineFor(double lat, double lng) =>
      'خط العرض ${format(lat)} • خط الطول ${format(lng)}';

  /// The middle of his own delivery zones: where the map opens when the shop
  /// has no point yet, so he starts in his neighbourhood instead of hunting
  /// for it from the city centre. Null when no zone carries coordinates.
  static ({double lat, double lng})? zoneFocus(
      List<Map<String, dynamic>> zones) {
    var lat = 0.0;
    var lng = 0.0;
    var count = 0;
    for (final zone in zones) {
      if (zone['active'] == false) continue;
      final zoneLat = (zone['lat'] as num?)?.toDouble();
      final zoneLng = (zone['lng'] as num?)?.toDouble();
      if (zoneLat == null || zoneLng == null) continue;
      if (zoneLat == 0 && zoneLng == 0) continue;
      lat += zoneLat;
      lng += zoneLng;
      count++;
    }
    if (count == 0) return null;
    return (lat: lat / count, lng: lng / count);
  }

  /// A pin this far outside Egypt is a mis-tap, not a shop. It is a warning
  /// rather than a block, because the app should not refuse a real place.
  static String? distanceWarning(double lat, double lng) {
    const minLat = 22.0, maxLat = 31.8, minLng = 24.6, maxLng = 37.0;
    if (lat < minLat || lat > maxLat || lng < minLng || lng > maxLng) {
      return 'الدبوس ده بعيد عن مصر. اتأكد إنك حاططه على المحل نفسه.';
    }
    return null;
  }
}
