// The batch and bonus block on the account page.
//
// The rule changed on purpose: the block is always drawn, because a captain who
// is told why it is empty learns the card exists and where the numbers come
// from, while a captain shown nothing asks why the batches are missing too. A
// null is still never drawn as 0 ج.م, and when no rule is configured at all the
// card is one sentence naming the reason, not rows of «مش متاح».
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

Future<void> _pump(WidgetTester tester, DriverScore s) => tester.pumpWidget(
      MaterialApp(home: Scaffold(body: BatchBonusCard(score: s))),
    );

void main() {
  testWidgets('no score yet and a batch configured: the batch line counts him in',
      (tester) async {
    await _pump(tester, _score(delivered: 4, tier: 'باتش 1', incentive: 50));
    expect(find.text('الباتش والبونص'), findsOneWidget);
    expect(find.text('لسه محتاج 1 توصيلة — خلصت 4'), findsOneWidget);
    expect(find.text('مفيش بونص متاح دلوقتي'), findsOneWidget);
    expect(find.text('0 ج.م'), findsNothing);
  });

  testWidgets('nothing configured at all: one sentence, no rows', (tester) async {
    await _pump(tester, _score(delivered: 4));
    expect(find.text('الباتش والبونص'), findsOneWidget);
    expect(find.text('مفيش باتشات متظبطة للفرع لسه'), findsOneWidget);
    expect(find.text('مش متاح'), findsNothing);
    expect(find.text('مفيش بونص متاح دلوقتي'), findsNothing);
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
    expect(find.text('مفيش بونص متاح دلوقتي'), findsNothing);
  });

  testWidgets('nothing configured: the block stays and says why', (tester) async {
    await _pump(tester, _score(value: 87));
    expect(find.text('الباتش والبونص'), findsOneWidget);
    expect(find.text('مفيش باتشات متظبطة للفرع لسه'), findsOneWidget);
    expect(find.text('مش متاح'), findsNothing);
    expect(find.text('مفيش بونص متاح دلوقتي'), findsNothing);
    expect(find.textContaining('0 ج.م'), findsNothing);
    expect(find.text('بونص متوقع'), findsNothing);
  });

  testWidgets('a zero pending is not a line', (tester) async {
    await _pump(tester, _score(value: 87, tier: 'باتش 1', earned: 120, pending: 0));
    expect(find.text('بونص متوقع'), findsNothing);
    expect(find.text('120 ج.م'), findsOneWidget);
  });
}
