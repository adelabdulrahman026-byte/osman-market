// The cart's title must stay whole and must never run under the round button
// that opens the cart. The owner photographed the title cut off beside that
// button. The title and the count badge together are what overflowed, so the
// squeeze is reproduced here with a narrow phone, a large system font and a
// four-digit count.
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
import 'package:osman_market/widgets/lottie_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pump_helper.dart';

void main() {
  testWidgets('the cart title keeps its room beside the round button',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    tester.view.physicalSize = const Size(320, 780);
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
    for (var i = 0; i < 1234; i++) {
      state.increment(products[i % products.length]);
    }

    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
        ),
        home: const Scaffold(body: CartPage()),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    // Nothing may be clipped: an overflowing row is the bug itself.
    expect(tester.takeException(), isNull);

    final title = tester.getRect(find.text('السلة'));
    // The header's round button now carries the basket animation, so it is
    // measured by the animation's own box.
    final button = tester.getRect(find.byType(LottieArt).first);
    // RTL: the title sits to the left of the button, so its right edge must
    // stop before the button starts.
    expect(title.right, lessThanOrEqualTo(button.left - 4),
        reason: 'title $title runs under the round button $button');
    expect(title.width, greaterThan(0));
    // The title must be whole, not shortened to make room for the badge.
    expect(title.width, greaterThan(80),
        reason: 'title was shortened to $title');
    // And the badge must not be printed over it.
    final chip = tester.getRect(find.textContaining('منتج'));
    expect(title.overlaps(chip), isFalse,
        reason: 'title $title overlaps the badge $chip');
  });
}
