import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
