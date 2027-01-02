import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/checkout_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/widgets/ui.dart';

import 'pump_helper.dart';

/// The total carries the captain's tip, so the summary has to name it. A
/// customer read 13 + 18 beside a total of 51 and asked where the 20 went.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  testWidgets('the summary names the tip, and only when there is one',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final rows = (jsonDecode(File('test/_rows.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final products = [for (final r in rows) productFromRow(r)];

    final state = AppState();
    state.phase = AppPhase.ready;
    state.setServerProductsForTest(products);
    state.increment(products.first);
    state.updateAddress(Address(
      id: 'a1',
      label: 'البيت',
      details: '١٢ شارع ٩، المعادي',
      zoneName: 'المعادي',
      receiver: 'عثمان محمد',
      phone: '01000000000',
      hasPin: true,
      lat: 29.9602,
      lng: 31.2569,
    ));
    state.address = state.savedAddresses.first;
    state.setTip(20);

    Widget app() => AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            builder: (c, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
            home: const CheckoutPage(),
          ),
        );

    await tester.pumpWidget(app());
    await tester.settleFor(1200);

    // The summary sits under the page, so read it the way a customer does: at
    // the bottom, after the list has built it.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2500));
    await tester.settleFor(700);

    final tipRow = find.byWidgetPredicate((w) =>
        w is InfoRow && w.label == 'إكرامية للطيار' && w.value == money(20));
    expect(tipRow, findsOneWidget,
        reason: 'the tip is inside the total and has to be a line of its own');

    // The lines add up to the total the customer pays.
    expect(
        state.total,
        closeTo(
            state.subtotal -
                state.discount +
                state.deliveryFee +
                state.vatAdded +
                state.paymentFee +
                state.tipEgp,
            0.001));

    state.setTip(0);
    await tester.pumpWidget(app());
    await tester.settleFor(800);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2500));
    await tester.settleFor(700);
    expect(
        find.byWidgetPredicate(
            (w) => w is InfoRow && w.label == 'إكرامية للطيار'),
        findsNothing,
        reason: 'no tip means no line in the summary');

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}
