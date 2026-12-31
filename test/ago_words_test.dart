import 'package:flutter_test/flutter_test.dart';

import 'package:osman_market/core/l10n.dart';

/// How long ago, in the words Arabic actually uses: one, two, three to ten,
/// and eleven and up are four different words, not one with a number in front.
void main() {
  setUp(() {
    LanguageController.instance.setForTests(AppLang.ar);
  });

  test('days read the way Arabic says them', () {
    expect(trAgo('daysAgo', 1), 'قبل يوم');
    expect(trAgo('daysAgo', 2), 'قبل يومين');
    expect(trAgo('daysAgo', 3), 'قبل ٣ أيام');
    expect(trAgo('daysAgo', 8), 'قبل ٨ أيام');
    expect(trAgo('daysAgo', 10), 'قبل ١٠ أيام');
    expect(trAgo('daysAgo', 11), 'قبل ١١ يوم');
    expect(trAgo('daysAgo', 29), 'قبل ٢٩ يوم');
  });

  test('months and years follow the same four forms', () {
    expect(trAgo('monthsAgo', 1), 'قبل شهر');
    expect(trAgo('monthsAgo', 2), 'قبل شهرين');
    expect(trAgo('monthsAgo', 5), 'قبل ٥ شهور');
    expect(trAgo('monthsAgo', 14), 'قبل ١٤ شهر');
    expect(trAgo('yearsAgo', 1), 'قبل سنة');
    expect(trAgo('yearsAgo', 2), 'قبل سنتين');
    expect(trAgo('yearsAgo', 4), 'قبل ٤ سنين');
    expect(trAgo('yearsAgo', 12), 'قبل ١٢ سنة');
  });

  test('English keeps two forms and Latin digits', () {
    LanguageController.instance.setForTests(AppLang.en);
    expect(trAgo('daysAgo', 1), '1 day ago');
    expect(trAgo('daysAgo', 8), '8 days ago');
    expect(trAgo('monthsAgo', 3), '3 months ago');
  });
}
