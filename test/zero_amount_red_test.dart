// A line whose amount is zero stands out in red; a non-zero line on the same
// row keeps its colour, and the numbers themselves are unchanged. One switch
// (kZeroAmountsInRed) turns the whole treatment off.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/widgets/ui.dart';

void main() {
  test('a zero amount is a whole-row red line, any other row is left alone', () {
    expect(isZeroAmount(0), isTrue);
    expect(isZeroAmount(0.0), isTrue);
    expect(isZeroAmount(240), isFalse);
    expect(isZeroAmount(0.5), isFalse);
  });

  testWidgets('the row with a zero amount carries the red line under it',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Column(children: [
          InfoRow(label: 'ضريبة القيمة المضافة', value: '0 ج.م', zeroLine: true),
          InfoRow(label: 'الإجمالي', value: '260 ج.م'),
        ]),
      ),
    ));
    // Two short strokes on the zero row - one over the label, one over the
    // amount - and none on the row that has an amount. They hang over the
    // text's own box, so they cannot move it.
    final strokes = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .where((c) => c.painter is PenStrokePainter);
    expect(strokes.length, 2);
    // The text keeps its own colour: only the line under the row changes.
    final label = tester.widget<Text>(find.text('ضريبة القيمة المضافة'));
    expect(label.style?.color, kMuted);
  });
}
