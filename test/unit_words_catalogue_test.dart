import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/state/app_state.dart';

/// Every distinct unit and unit2_label on the live catalogue, read off the
/// products table on 24 December 2026: 8,000 rows, 27 distinct labels. The
/// English and French pages have to read in their own language for every one
/// of them, and the Arabic page has to read exactly as the till stored it.
const List<String> kCatalogueUnitLabels = [
  '',
  'قطعة',
  'كيلو',
  'علبة',
  'كجم',
  'كرتونة',
  'كبير',
  'عرض 4 قطع',
  'عرض 3',
  'عرض',
  '1/2 كيلو',
  'عرض 2 قطعة',
  'عرض 6 قطع',
  'بالتة',
  'عرض 3 قطع',
  'عرض 4قطعة',
  'عرض 5+1',
  'كرتون',
  'كيس',
  '1 كجم',
  'طبق',
  'عرض2 قطعة',
  'فرد',
  'ق',
  'كانز',
  'كرتونه Pure',
  '١/٢ فرخة',
];

final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

void main() {
  tearDown(() => LanguageController.instance.setForTests(AppLang.ar));

  test('the Arabic page keeps every label exactly as the till stored it', () {
    LanguageController.instance.setForTests(AppLang.ar);
    for (final label in kCatalogueUnitLabels) {
      expect(displayUnitWord(label), label.trim(), reason: 'Arabic: $label');
    }
  });

  test('no catalogue unit label is left in Arabic on the English page', () {
    LanguageController.instance.setForTests(AppLang.en);
    for (final label in kCatalogueUnitLabels) {
      final shown = displayUnitWord(label);
      expect(_arabic.hasMatch(shown), isFalse,
          reason: 'English still shows «$shown» for «$label»');
    }
  });

  test('no catalogue unit label is left in Arabic on the French page', () {
    LanguageController.instance.setForTests(AppLang.fr);
    for (final label in kCatalogueUnitLabels) {
      final shown = displayUnitWord(label);
      expect(_arabic.hasMatch(shown), isFalse,
          reason: 'French still shows «$shown» for «$label»');
    }
  });

  test('the two the shopkeeper saw read right', () {
    LanguageController.instance.setForTests(AppLang.en);
    expect(displayUnitWord('كبير'), 'Large');
    expect(displayUnitWord('قطعة'), 'piece');

    LanguageController.instance.setForTests(AppLang.fr);
    expect(displayUnitWord('كبير'), 'Grand');
    expect(displayUnitWord('قطعة'), 'pièce');
  });

  test('a label built out of a number and a word reads whole', () {
    LanguageController.instance.setForTests(AppLang.en);
    expect(displayUnitWord('عرض 4 قطع'), 'Offer 4 pcs');
    expect(displayUnitWord('عرض 4قطعة'), 'Offer 4 pcs');
    expect(displayUnitWord('عرض 5+1'), 'Offer 5+1');
    expect(displayUnitWord('عرض'), 'Offer');
    expect(displayUnitWord('1/2 كيلو'), '1/2 kilo');
    expect(displayUnitWord('1 كجم'), '1 kg');

    LanguageController.instance.setForTests(AppLang.fr);
    expect(displayUnitWord('عرض 4 قطع'), 'Offre 4 pcs');
    expect(displayUnitWord('1/2 كيلو'), '1/2 kilo');
  });

  test('a word the table does not know is still shown as stored', () {
    LanguageController.instance.setForTests(AppLang.en);
    expect(displayUnitWord('صفيحة'), 'صفيحة');
  });

  test('a count of units is plural in English and French, and Arabic keeps '
      'the line it always printed', () {
    LanguageController.instance.setForTests(AppLang.ar);
    expect(packSizeText(12, 'ظرف'), packSizeLabel(12, 'ظرف'));
    expect(packSizeText(12, 'ظرف'), '١٢ ظرف');
    expect(packSizeText(1.5, 'كيس'), '١.٥ كيس');
    expect(packSizeText(12, ''), '١٢ حبة');

    LanguageController.instance.setForTests(AppLang.en);
    expect(packSizeText(12, 'ظرف'), '12 sachets');
    expect(packSizeText(6, 'بيضة'), '6 eggs');
    expect(packSizeText(2, 'علبة'), '2 boxes');

    LanguageController.instance.setForTests(AppLang.fr);
    expect(packSizeText(12, 'ظرف'), '12 sachets');
    expect(packSizeText(2, 'علبة'), '2 boîtes');
  });

  test('a department reads in the customer language, and Arabic keeps its '
      'short label', () {
    const cats = [
      Category(
          id: 'pos-cat-baladi',
          name: 'لحوم بلدي',
          emoji: '🛒',
          colors: [Colors.blue, Colors.blue],
          nameEn: 'Local meat',
          nameFr: 'Viande locale'),
      Category(
          id: 'pos-cat-36de7526c0',
          name: 'مياه معدنية',
          emoji: '🛒',
          colors: [Colors.blue, Colors.blue],
          nameEn: 'Mineral water',
          nameFr: 'Eau minérale'),
    ];

    LanguageController.instance.setForTests(AppLang.ar);
    expect(AppState.categoryLabels(cats), {
      'pos-cat-baladi': 'لحوم',
      'pos-cat-36de7526c0': 'مياه',
    });

    LanguageController.instance.setForTests(AppLang.en);
    expect(AppState.categoryLabels(cats), {
      'pos-cat-baladi': 'Local meat',
      'pos-cat-36de7526c0': 'Mineral water',
    });

    LanguageController.instance.setForTests(AppLang.fr);
    expect(AppState.categoryLabels(cats), {
      'pos-cat-baladi': 'Viande locale',
      'pos-cat-36de7526c0': 'Eau minérale',
    });
  });
}
