import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/models.dart';
void main() {
  test('legacy fallback coordinates never count as a chosen delivery pin', () {
    final old = Address.fromJson({'lat':30.0444,'lng':31.2357});
    expect(old.hasPin,isFalse);
    final chosen=old.copyWith(lat:30.05,lng:31.24,hasPin:true);
    final restored=Address.fromJson(chosen.toJson());
    expect(restored.hasPin,isTrue);
    expect(restored.lat,30.05);
    expect(restored.lng,31.24);
  });
}
