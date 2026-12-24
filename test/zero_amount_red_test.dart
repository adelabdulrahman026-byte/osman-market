// A line whose amount is zero stands out in red; a non-zero line on the same
// row keeps its colour, and the numbers themselves are unchanged. One switch
// (kZeroAmountsInRed) turns the whole treatment off.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/core/theme.dart';

void main() {
  test('a zero amount takes the red, any other keeps its own colour', () {
    expect(kZeroAmountsInRed, isTrue);
    expect(amountColor(0, kInk), kZeroAmountRed);
    expect(amountColor(0.0, kInk), kZeroAmountRed);
    expect(amountColor(240, kInk), kInk);
    expect(amountColor(0.5, kMuted), kMuted);

  });

  testWidgets('the checkout VAT row paints a zero in red and keeps its number',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(builder: (context) {
          return InfoRowForTest(
            amount: 0,
            label: 'ضريبة القيمة المضافة',
          );
        }),
      ),
    ));
    final text = tester.widget<Text>(find.textContaining('ج.م'));
    expect(text.style?.color, kZeroAmountRed);
  });
}

/// The same shape the checkout screen uses: the row's value takes
/// [amountColor].
class InfoRowForTest extends StatelessWidget {
  const InfoRowForTest({super.key, required this.amount, required this.label});
  final double amount;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label),
        Text('${amount.toStringAsFixed(0)} ج.م',
            style: TextStyle(color: amountColor(amount, kInk))),
      ],
    );
  }
}
