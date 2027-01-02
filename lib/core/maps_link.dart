/// نقطة المحل من لينك جوجل مابس.
///
/// التاجر بيلزق اللينك اللي بيجي من «مشاركة» في جوجل مابس، والتطبيق بياخد
/// منه نفس النقطة اللي بتطلع من دوسة على الخريطة — يعني نفس خط الطول
/// والعرض، فحساب المسافة ونطاق التوصيل مش بيفرق بينهم.
class MapsPoint {
  const MapsPoint(this.lat, this.lng);

  final double lat;
  final double lng;

  @override
  String toString() => '$lat,$lng';
}

/// الأشكال اللي جوجل مابس بيطلعها، بالأولوية:
/// `!3d31.2!4d29.9` (أدق حاجة، بتاعت المكان نفسه)، بعدها `@31.2,29.9,17z`،
/// بعدها `?q=` أو `?ll=` أو `?destination=`، وأخيراً أي رقمين عشريين
/// ورا بعض في اللينك.
final _placeMarker = RegExp(r'!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)');
final _atMarker = RegExp(r'@(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)');
final _queryMarker = RegExp(
    r'[?&](?:q|ll|destination|center|query)=(-?\d+(?:\.\d+)?)(?:%2C|,)(-?\d+(?:\.\d+)?)',
    caseSensitive: false);
final _barePair = RegExp(r'(-?\d{1,3}\.\d+)\s*,\s*(-?\d{1,3}\.\d+)');

MapsPoint? storePointFromMapsLink(String link) {
  final text = link.trim();
  if (text.isEmpty) return null;
  for (final pattern in [_placeMarker, _atMarker, _queryMarker, _barePair]) {
    final match = pattern.firstMatch(text);
    if (match == null) continue;
    final lat = double.tryParse(match.group(1) ?? '');
    final lng = double.tryParse(match.group(2) ?? '');
    if (lat == null || lng == null) continue;
    if (lat.abs() > 90 || lng.abs() > 180) continue;
    if (lat == 0 && lng == 0) continue;
    return MapsPoint(lat, lng);
  }
  return null;
}
