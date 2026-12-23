import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';

/// The app speaks three languages, and a screen is not done until every one of
/// its strings is in all three. These tests hold the table to that.
void main() {
  test('every string has Arabic, English and French', () {
    final missing = <String>[];
    for (final entry in kStrings.entries) {
      if (entry.value.length != AppLang.values.length) {
        missing.add('${entry.key}: wrong number of languages');
        continue;
      }
      for (var i = 0; i < entry.value.length; i++) {
        if (entry.value[i].trim().isEmpty) {
          missing.add('${entry.key}: empty ${AppLang.values[i].code}');
        }
      }
    }
    expect(missing, isEmpty, reason: missing.join('\n'));
  });

  test('a missing key shows the key, not Arabic', () {
    LanguageController.instance.setForTests(AppLang.en);
    expect(tr('no.such.key'), 'no.such.key');
  });

  test('the same key answers in the language picked', () {
    LanguageController.instance.setForTests(AppLang.ar);
    expect(tr('nav.home'), 'الرئيسية');
    LanguageController.instance.setForTests(AppLang.en);
    expect(tr('nav.home'), 'Home');
    LanguageController.instance.setForTests(AppLang.fr);
    expect(tr('nav.home'), 'Accueil');
  });

  test('a number goes into the sentence, not beside it', () {
    LanguageController.instance.setForTests(AppLang.en);
    expect(tr('pay.cardsCount', vars: {'count': 3}), contains('3'));
  });

  test('Arabic reads right to left, the other two left to right', () {
    expect(AppLang.ar.isRtl, isTrue);
    expect(AppLang.en.isRtl, isFalse);
    expect(AppLang.fr.isRtl, isFalse);
  });

  test('a stored unit or size word reads in the customer language', () {
    LanguageController.instance.setForTests(AppLang.ar);
    expect(displayUnitWord('قطعة'), 'قطعة');
    expect(displayUnitWord('كبير'), 'كبير');

    LanguageController.instance.setForTests(AppLang.en);
    expect(displayUnitWord('قطعة'), 'piece');
    expect(displayUnitWord('كرتونة'), 'carton');
    expect(displayUnitWord('وسط'), 'Medium');
    expect(displayUnitWord('كبير'), 'Large');
    expect(displayUnitWord('صغير'), 'Small');
    // A word the table does not know is shown exactly as stored.
    expect(displayUnitWord('صفيحة'), 'صفيحة');

    LanguageController.instance.setForTests(AppLang.fr);
    expect(displayUnitWord('كبير'), 'Grand');
    expect(displayUnitWord('وسط'), 'Moyen');
  });

  test('the phone decides the first open, and only the first open', () {
    expect(languageFromDevice('ar'), AppLang.ar);
    expect(languageFromDevice('ar-EG'), AppLang.ar);
    expect(languageFromDevice('fr'), AppLang.fr);
    expect(languageFromDevice('fr-CA'), AppLang.fr);
    expect(languageFromDevice('en'), AppLang.en);
    expect(languageFromDevice('de'), AppLang.en);
    expect(languageFromDevice('tr'), AppLang.en);
  });
}
