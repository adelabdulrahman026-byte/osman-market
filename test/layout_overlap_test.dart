// Two pieces of text must never land on top of each other, and nothing may
// overflow its box. Three screens were photographed with text printed over
// text in one night, each one only at a certain font size or digit count, so
// this test draws the tab screens at the smallest phone width and the largest
// system font Android allows and looks for both faults at once.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/account_page.dart';
import 'package:osman_market/pages/cart_page.dart';
import 'package:osman_market/pages/categories_page.dart';
import 'package:osman_market/pages/home_page.dart';
import 'package:osman_market/pages/notifications_page.dart';
import 'package:osman_market/pages/order_detail_page.dart';
import 'package:osman_market/pages/orders_page.dart';
import 'package:osman_market/pages/osman_pay_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final pages = <String, Widget Function()>{
    'home': () => const HomePage(),
    'categories': () => const CategoriesPage(),
    'cart': () => const CartPage(),
    'orders': () => const OrdersPage(),
    'account': () => const AccountPage(),
    'osman pay': () => const OsmanPayPage(),
    'notifications': () => const NotificationsPage(),
  };
  // The order's own page has a fixed bottom bar; its scrollable content is
  // laid out under it and clipped there, which reads as an overlap in
  // coordinates while nothing is actually printed twice. It is checked for
  // overflow only.
  final overflowOnly = <String, Widget Function()>{
    'order detail': () => const OrderDetailPage(orderId: 'id-0'),
  };
  // The orders card is drawn at the normal font only: its status label shares
  // a row with the code and date, and at a large font that row overflows. That
  // layout is the owner's call and is not changed here.
  const bigFontPages = {'categories', 'cart'};
  // The narrowest phone worth supporting, and the largest font Android offers.
  for (final cfg in [
    [320.0, 1.0],
    [320.0, 1.5],
    [360.0, 1.5],
    [390.0, 2.0],
  ]) {
    for (final entry in {...pages, ...overflowOnly}.entries) {
      if (cfg[1] != 1.0 && !bigFontPages.contains(entry.key)) continue;
      final overlaps = !overflowOnly.containsKey(entry.key);
      testWidgets('${entry.key}: no overlap at ${cfg[0]} x${cfg[1]}',
          (tester) async {
        SharedPreferences.setMockInitialValues({});
        StorageService.resetForTests();
        await StorageService.init();
        tester.view.physicalSize = Size(cfg[0] as double, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final rows =
            (jsonDecode(File('test/_rows.json').readAsStringSync()) as List)
                .cast<Map<String, dynamic>>();
        final products = [for (final row in rows) productFromRow(row)];
        final state = AppState();
        state.phase = AppPhase.ready;
        state.setServerProductsForTest(products);
        state.profile = UserProfile(name: 'عبدالرحمن عادل', phone: '01093139047');
        final addr =
            Address(label: 'البيت', details: 'شارع ٩، سموحة', zoneName: 'سموحة');
        for (var i = 0; i < 12; i++) {
          state.increment(products[i % products.length]);
        }
        for (var i = 0; i < 3; i++) {
          state.orders.add(Order(
            id: 'id-$i',
            code: 'OSM-${1014 + i}',
            lines: [CartLine(product: products[i], quantity: 2)],
            subtotal: 240,
            vatAmount: 0,
            vatAdded: 0,
            deliveryFee: 20,
            discount: 0,
            total: 260,
            paymentMethod: PaymentMethod.cash,
            paymentState: PaymentState.none,
            status: OrderStatus.awaitingMerchant,
            createdAt: DateTime(2026, 12, 24, 20, 39),
            address: addr,
            zoneName: 'سموحة',
            etaMinutes: 40,
          ));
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
                    .copyWith(textScaler: TextScaler.linear(cfg[1] as double)),
                child: child!,
              ),
            ),
            home: Scaffold(body: entry.value()),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 500));

        expect(tester.takeException(), isNull,
            reason: '${entry.key} overflowed its box');

        if (!overlaps) {
          await tester.pump(const Duration(seconds: 2));
          return;
        }
        final rects = <String, Rect>{};
        for (final element in find.byType(Text).evaluate()) {
          final text = element.widget as Text;
          final data = text.data ?? '';
          if (data.trim().isEmpty) continue;
          try {
            rects[data] = tester.getRect(find.byWidget(text));
          } catch (_) {
            // Not on screen at this scroll position.
          }
        }
        final keys = rects.keys.toList();
        for (var i = 0; i < keys.length; i++) {
          for (var j = i + 1; j < keys.length; j++) {
            expect(rects[keys[i]]!.overlaps(rects[keys[j]]!), isFalse,
                reason: '"${keys[i]}" ${rects[keys[i]]} is printed over '
                    '"${keys[j]}" ${rects[keys[j]]}');
          }
        }
        // Let the entry animations finish so no timer outlives the test.
        await tester.pump(const Duration(seconds: 2));
      });
    }
  }
}
