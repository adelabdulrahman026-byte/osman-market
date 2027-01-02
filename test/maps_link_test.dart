import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/maps_link.dart';

void main() {
  test('reads the place marker first', () {
    final point = storePointFromMapsLink(
        'https://www.google.com/maps/place/Othman/@31.10,29.90,17z/data=!3m1!4b1!4m5!3d31.200100!4d29.918700');
    expect(point, isNotNull);
    expect(point!.lat, closeTo(31.2001, 1e-6));
    expect(point.lng, closeTo(29.9187, 1e-6));
  });

  test('reads the @ marker', () {
    final point = storePointFromMapsLink(
        'https://www.google.com/maps/@31.2055,29.9211,17z');
    expect(point!.lat, closeTo(31.2055, 1e-6));
    expect(point.lng, closeTo(29.9211, 1e-6));
  });

  test('reads a ?q= link and an encoded comma', () {
    final plain = storePointFromMapsLink('https://maps.google.com/?q=31.2,29.9');
    expect(plain!.lat, closeTo(31.2, 1e-6));
    final encoded = storePointFromMapsLink(
        'https://www.google.com/maps/search/?api=1&query=31.2%2C29.9');
    expect(encoded!.lng, closeTo(29.9, 1e-6));
  });

  test('reads a bare pair and refuses junk', () {
    expect(storePointFromMapsLink('31.1987, 29.9041'), isNotNull);
    expect(storePointFromMapsLink('https://maps.app.goo.gl/abc123'), isNull);
    expect(storePointFromMapsLink(''), isNull);
    expect(storePointFromMapsLink('91.0,29.9'), isNull);
  });
}
