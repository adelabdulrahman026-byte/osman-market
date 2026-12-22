// A category tile must never show a subject from another department: the
// bundled art is used only where it matches, and the icon follows the name.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/widgets/ui.dart';

void main() {
  group('the bundled art', () {
    test('never gives biscuits or snacks an ice cream', () {
      for (final name in ['بسكويت', 'سناكس', 'شيكولاته']) {
        final art = categoryArtFor(name, 'pos-1');
        expect(art, isNot(contains('soft_ice_cream')), reason: name);
        expect(art, isNot(contains('baby_bottle')), reason: name);
      }
    });

    test('each sweet department gets its own picture in the same family', () {
      expect(categoryArtFor('بسكويت', 'x'), contains('croissant'));
      expect(categoryArtFor('سناكس', 'x'), isNull);
      expect(categoryArtFor('حلويات', 'x'), contains('soft_ice_cream'));
    });

    test('never gives hair care a baby bottle', () {
      final art = categoryArtFor('عناية الشعر', 'pos-4');
      expect(art, isNotNull);
      expect(art, contains('soap'));
      expect(art, isNot(contains('baby_bottle')));
    });

    test('keeps the bottle for babies and the right art where it fits', () {
      expect(categoryArtFor('حفاضات', 'pos-5'), contains('baby_bottle'));
      expect(categoryArtFor('خضروات وفاكهة', 'veg'), contains('leafy_green'));
      expect(categoryArtFor('جبن', 'pos-6'), contains('cheese_wedge'));
      expect(categoryArtFor('مخبوزات', 'pos-7'), contains('bread'));
    });
  });

  group('the icon for a name', () {
    test('matches the department', () {
      expect(categoryLook('سناكس', 'x').icon, Icons.fastfood_rounded);
      expect(categoryLook('بسكويت', 'x').icon, Icons.cookie_rounded);
      expect(categoryLook('عناية الشعر', 'x').icon, Icons.content_cut_rounded);
      expect(categoryLook('عناية اليدين', 'x').icon, Icons.wash_rounded);
      expect(categoryLook('منظفات ملابس', 'x').icon,
          Icons.local_laundry_service_rounded);
      expect(categoryLook('شاي', 'x').icon, Icons.emoji_food_beverage_rounded);
      expect(categoryLook('أرز', 'x').icon, Icons.rice_bowl_rounded);
    });

    test('an unknown name gets a neutral tile, not a random subject', () {
      final look = categoryLook('ماركة فاضية', 'zzz');
      expect(look.icon, Icons.category_rounded);
    });
  });
}
