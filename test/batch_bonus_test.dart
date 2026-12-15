// The batch and bonus block on the account page.
//
// The owner's rule, stated three times and then settled: the card is always
// drawn, with zeros where nothing is configured. He wants to see the shape of
// the card and the numbers he still has to set, not a sentence explaining that
// it is empty. A number nobody has set reads as 0 ج.م.
//
// Every value here is a fixture: no real score, batch or amount.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/driver_score_card.dart';

DriverScore _score({
  double? value,
  String? tier,
  int delivered = 0,
  int? needs,
  double? incentive,
  double? earned,
  double? pending,
}) =>
    DriverScore(
      score: value,
      tierLabel: tier,
      resolvedCount: delivered,
      minOrders: 5,
      windowDays: 28,
      parts: const [],
      needsMore: needs,
      tierIncentiveEgp: incentive,
      bonusEarnedEgp: earned,
      bonusPendingEgp: pending,
    );

Future<void> _pump(WidgetTester tester, DriverScore? s) => tester.pumpWidget(
      MaterialApp(home: Scaffold(body: BatchBonusCard(score: s))),
    );

void main() {
  testWidgets('nothing configured: the card draws its four rows at zero',
      (tester) async {
    await _pump(tester, _score(value: 87));
    expect(find.text('الباتش والبونص'), findsOneWidget);
    expect(find.text('الباتش'), findsOneWidget);
    expect(find.text('الباتش بيدفع'), findsOneWidget);
    expect(find.text('بونص الفترة'), findsOneWidget);
    expect(find.text('بونص متوقع'), findsOneWidget);
    expect(find.text('0 ج.م'), findsNWidgets(3));
    expect(find.textContaining('مفيش باتشات'), findsNothing);
  });

  testWidgets('no payload at all: the card still draws, at zero',
      (tester) async {
    await _pump(tester, null);
    expect(find.text('الباتش والبونص'), findsOneWidget);
    expect(find.text('0 ج.م'), findsNWidgets(3));
  });

  testWidgets('with a score and a bonus: every number is the payload',
      (tester) async {
    await _pump(
        tester,
        _score(
            value: 87,
            tier: 'باتش 1',
            delivered: 24,
            incentive: 50,
            earned: 120,
            pending: 30));
    expect(find.text('باتش 1'), findsOneWidget);
    expect(find.text('50 ج.م'), findsOneWidget);
    expect(find.text('120 ج.م'), findsOneWidget);
    expect(find.text('30 ج.م'), findsOneWidget);
  });

  testWidgets('a zero score from the server is drawn as a score', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: DriverScoreCard(score: _score(value: 0, delivered: 2)))));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('مش متاح'), findsNothing);
  });
}
