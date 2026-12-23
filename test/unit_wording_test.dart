import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/pages/product_page.dart';

/// The two small lines under the unit cards on the product page carry the
/// shop's own unit word, never the generic «حبة»:
///   * the second-unit option says how many of the single unit are inside it
///     («١٢ ظرف», «٦ بيضة», «٣٠ كيس»);
///   * the single-unit option names that unit with «ال» («الظرف», «البيضة»).
/// A product with no unit word keeps the old wording instead of inventing one.
void main() {
  test('the single-unit line names the shop\'s unit with ال', () {
    expect(unitInsideLabel('ظرف'), 'الظرف');
    expect(unitInsideLabel('بيضة'), 'البيضة');
    expect(unitInsideLabel('كيس'), 'الكيس');
    expect(unitInsideLabel('برطمان'), 'البرطمان');
  });

  test('a word that already carries ال is not doubled', () {
    expect(unitInsideLabel('الظرف'), 'الظرف');
    expect(unitInsideLabel('الكيس'), 'الكيس');
  });

  test('no unit word falls back to the old الحبة', () {
    expect(unitInsideLabel(''), 'الحبة');
    expect(unitInsideLabel('   '), 'الحبة');
  });

  test('the second-unit line counts in the shop\'s own unit', () {
    expect(packSizeLabel(12, 'ظرف'), '١٢ ظرف');
    expect(packSizeLabel(6, 'بيضة'), '٦ بيضة');
    expect(packSizeLabel(30, 'كيس'), '٣٠ كيس');
  });

  test('the second-unit line keeps a fractional count and the old fallback', () {
    expect(packSizeLabel(1.5, 'كيس'), '١.٥ كيس');
    expect(packSizeLabel(12, ''), '١٢ حبة');
  });

  test('the till\'s own generic word is used when that is what the row says', () {
    expect(unitInsideLabel('قطعة'), 'القطعة');
    expect(packSizeLabel(12, 'قطعة'), '١٢ قطعة');
  });
}
