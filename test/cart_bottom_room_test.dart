// The confirm button on the cart must be reachable: scrolling to the end shows
// it whole, above the bar that floats over the page. This is the bug the owner
// photographed — the button's top edge showing under the bar — written down as
// a test so it cannot come back.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/cart_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pump_helper.dart';

/// A stand-in for the shell's bottom area: the bar's own row plus the phone's
/// safe inset, which is exactly what floats over the page.
const double _barHeight = kNavBarHeight + 4 + 34;

void main() {
  testWidgets('the confirm button clears the bottom bar at the end of the cart',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final rows = (jsonDecode(File('test/_rows.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final products = [for (final row in rows) productFromRow(row)];
    final state = AppState();
    state.phase = AppPhase.ready;
    state.setServerProductsForTest(products);
    state.zone = const Zone(
        id: 'z',
        name: 'سموحة',
        city: 'الإسكندرية',
        emoji: '📍',
        lat: 31.2,
        lng: 29.9,
        radiusKm: 3,
        votes: 0,
        deliveryFee: 20);
    // Enough lines that the page is taller than the screen: with a short cart
    // there is nothing to scroll and the bug cannot show itself.
    for (var i = 0; i < 12; i++) {
      state.increment(products[i % products.length]);
    }

    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const Scaffold(
          extendBody: true,
          body: CartPage(),
          // The bar floats: it takes no space from the page, which is what
          // makes a short gap at the end of the page hide the button.
          bottomNavigationBar: SizedBox(height: _barHeight),
        ),
      ),
    ));
    await tester.settleFor(600);

    // Scrolling to the very end is what the owner asked for: he wants to be
    // able to scroll down to the button rather than have it fixed and half
    // hidden. The page is taller than the screen, so nothing below the fold is
    // built until it is scrolled to.
    final scrollable = find.byType(Scrollable).first;
    final position = tester.state<ScrollableState>(scrollable).position;
    // jumpTo, not a drag: the page bounces, and a drag can end past the end.
    position.jumpTo(position.maxScrollExtent);
    await tester.settleFor(400);
    expect(position.pixels, closeTo(position.maxScrollExtent, 1),
        reason: 'the page must be scrolled all the way down for this check');

    // The cart's own button: the last thing on the page, and the one the owner
    // photographed half hidden under the bar.
    final button = find.textContaining('متابعة الطلب');
    expect(button, findsOneWidget, reason: 'the cart ends with its button');

    final buttonBottom = tester.getRect(button).bottom;
    final barTop = tester.view.physicalSize.height - _barHeight;
    expect(buttonBottom, lessThanOrEqualTo(barTop),
        reason: 'the button must end above the bar, not under it '
            '(button bottom $buttonBottom, bar top $barTop)');
    state.dispose();
  });
}
