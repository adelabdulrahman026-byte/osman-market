import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/data/server_catalog.dart';

void main() {
  test('catalog clean-up hides system words and the logo placeholder', () {
    expect(cleanSubtitle('generic'), '');
    expect(cleanSubtitle(' Generic '), '');
    expect(cleanSubtitle('مستورد'), 'مستورد');
    expect(
        realImageUrl(
            'https://www.osmanmarket.com/us/136/pidwebp600l/0/appp134290195783991699-1.webp'),
        '');
    expect(realImageUrl('https://x.com/real.webp'), 'https://x.com/real.webp');
    expect(packSizeFromName('ميرو لبن بودرة 400 جم'), '400 جم');
    expect(packSizeFromName('زبادي'), isNull);
    final p = productFromRow({
      'id': 'a',
      'name': 'ميرو لبن بودرة 400 جم',
      'subtitle': 'generic',
      'shop_id': 's1',
      'rating': 4.7,
      'description': '',
      'image_url':
          'https://www.osmanmarket.com/us/136/pidwebp600l/0/appp134290195783991699-1.webp',
    });
    expect(p.subtitle, '');
    expect(p.imageUrl, '');
    expect(p.description, '');
    expect(p.shopName.contains('s1'), isFalse);
    expect(p.features, isEmpty);
  });

  test('product page: no blanket claims, no second price, no rating pill', () {
    final src = File('lib/pages/product_page.dart').readAsStringSync();
    expect(src.contains('طازج النهاردة'), isFalse);
    expect(src.contains('على موقع الماركت'), isFalse);
    expect(src.contains('RatingPill'), isFalse);
    for (final f in ['lib/models.dart', 'lib/data/server_catalog.dart']) {
      final t = File(f).readAsStringSync();
      expect(t.contains('الاستبدال'), isFalse);
    }
  });
}
