import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/merchant/points_rate_card.dart';
import 'package:osman_market/merchant/points_scan_page.dart';
import 'package:osman_market/merchant/state.dart';

/// The rate card is the one screen the merchant uses to set how many points
/// make a pound, so it has to show the number the server will divide by, in
/// the digits the rest of the Arabic app uses.
void main() {
  testWidgets('the rate card shows the shop rate in Arabic digits',
      (tester) async {
    final state = MerchantState.instance;
    state.pointsPerPound = 10;

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: PointsRateCard()),
    ));
    await tester.pump();

    expect(find.text('سعر النقاط'), findsOneWidget);
    expect(find.textContaining('١٠ نقطة = ١ جنيه'), findsOneWidget);

    state.pointsPerPound = 25;
    // A fresh tree, because the field alone does not notify; the merchant app
    // notifies when the server answers.
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: PointsRateCard(key: UniqueKey())),
    ));
    await tester.pump();
    expect(find.textContaining('٢٥ نقطة = ١ جنيه'), findsOneWidget);
  });

  testWidgets('tapping the card opens the rate dialog with the current number',
      (tester) async {
    final state = MerchantState.instance;
    state.pointsPerPound = 10;

    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: PointsRateCard()),
    ));
    await tester.pump();

    await tester.tap(find.text('سعر النقاط'));
    await tester.pumpAndSettle();

    expect(find.text('كل كام نقطة = جنيه؟'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, '10');
  });

  testWidgets('the counter screen turns the points into money at the shop rate',
      (tester) async {
    MerchantState.instance.pointsPerPound = 10;

    await tester.pumpWidget(const MaterialApp(home: PointsScanPage()));
    await tester.pump();

    expect(find.textContaining('١٠ نقطة = ١ جنيه'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '250');
    await tester.pump();
    expect(find.textContaining('٢٥ ج.م'), findsOneWidget);
  });
  _confirmTests();
  _formatTests();
}

/// Money and clock on one page must agree on the numeral system, and a
/// negative amount has to keep its sign in front of the digits: Arabic puts a
/// bare minus at the far end of the number.
void _formatTests() {
  test('a signed amount keeps the sign with the number', () {
    LanguageController.instance.setForTests(AppLang.ar);
    final text = signedMoney(-312.5);
    expect(text.startsWith('\u2066\u2212'), isTrue);
    expect(text.contains('٣١٢٫٥'), isTrue);
    expect(signedMoney(24).contains('+'), isTrue);
    LanguageController.instance.setForTests(AppLang.en);
    expect(signedMoney(-312.5), contains('312.5'));
    expect(signedMoney(-312.5), contains('EGP'));
    LanguageController.instance.setForTests(AppLang.ar);
  });

  test('a time and a date follow the screen language', () {
    LanguageController.instance.setForTests(AppLang.ar);
    final at = DateTime(2026, 12, 23, 6, 20);
    expect(clockText(at), '٦:٢٠ ص');
    expect(dateText(at), '٢٣/١٢/٢٠٢٦');
    LanguageController.instance.setForTests(AppLang.en);
    expect(clockText(at), '6:20 AM');
    expect(dateText(at), '23/12/2026');
    LanguageController.instance.setForTests(AppLang.ar);
  });
}

/// The counter moves a number the customer can see, so the award is written
/// only after a step that names him and repeats both numbers back.
void _confirmTests() {
  testWidgets('the award confirm names the customer and both numbers',
      (tester) async {
    bool? answer;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answer = await confirmPointsAward(
              context,
              name: 'أحمد',
              points: 50,
              total: 150,
            ),
            child: const Text('go'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.text('تأكيد النقاط'), findsOneWidget);
    expect(find.textContaining('هتدّي ٥٠ نقطة لـ أحمد.'), findsOneWidget);
    expect(find.textContaining('الرصيد هيبقى ١٥٠ نقطة.'), findsOneWidget);

    await tester.tap(find.text('أيوه، سجّلها'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
  });

  testWidgets('cancelling the award confirm writes nothing', (tester) async {
    bool? answer;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answer = await confirmPointsAward(
              context,
              name: 'أحمد',
              points: 50,
              total: 150,
            ),
            child: const Text('go'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(answer, isFalse);
  });

  testWidgets('the reversal confirm says whose points and how many',
      (tester) async {
    bool? answer;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answer = await confirmPointsReversal(
              context,
              name: 'أحمد',
              points: 50,
            ),
            child: const Text('go'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.text('تراجع عن النقاط'), findsOneWidget);
    expect(find.textContaining('هنشيل ٥٠ نقطة من رصيد أحمد؟'), findsOneWidget);
    expect(find.textContaining('مش بتتمسح'), findsOneWidget);

    await tester.tap(find.text('أيوه، ارجعها'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
  });

  test('ledger kinds are named the way the counter says them', () {
    expect(counterKindLabel('qr_credit'), 'نقاط من الفرع');
    expect(counterKindLabel('convert'), 'تحويل للمحفظة');
    expect(counterKindLabel('order_payment'), 'دفع من المحفظة');
    expect(counterKindLabel('adjust'), 'تسوية');
  });
}
