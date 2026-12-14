import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/delivery/driver_score_page.dart';
import 'package:osman_market/merchant/batches/drivers_hub_page.dart';

/// These screens must build and lay out with no database behind them: every
/// call answers null, and the screen has to say so instead of throwing.
Widget host(Widget child) => MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      home: Directionality(textDirection: TextDirection.rtl, child: child),
    );

void main() {
  testWidgets('the drivers hub renders all four tabs', (tester) async {
    tester.view.physicalSize = const Size(1620, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(host(const DriversHubPage()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('الكباتن'), findsOneWidget);
    expect(find.text('الدرجات'), findsOneWidget);
    expect(find.text('البونص'), findsOneWidget);
    expect(find.text('الشيفتات'), findsOneWidget);
    expect(find.text('الحسابات'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('البونص'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('الشيفتات'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('الحسابات'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the driver score screen renders with no session',
      (tester) async {
    tester.view.physicalSize = const Size(1620, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(host(const DriverScorePage()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('درجتي وحسابي'), findsOneWidget);
    expect(find.text('درجتي'), findsOneWidget);
    expect(find.text('البونص'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
