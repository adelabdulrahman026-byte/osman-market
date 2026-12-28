// The owner signed out and the app still showed his orders, his saved address
// and his membership code. These tests hold the two halves of the fix: a
// signed-out phone draws no personal screen, and signing out clears the
// account's cache while keeping the cart.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/account_page.dart';
import 'package:osman_market/pages/app_shell.dart';
import 'package:osman_market/pages/osman_pay_page.dart';
import 'package:osman_market/pages/orders_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pump_helper.dart';

const _gateText = 'سجّل دخولك الأول';

Widget _app(AppState state) => AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const AppShell(),
      ),
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  testWidgets(
      'a signed-out phone shows the sign-in card, not the last '
      'account orders, address book or membership code', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    state.phase = AppPhase.ready;
    expect(state.profile, isNull);

    await tester.pumpWidget(_app(state));
    await tester.settleFor(400);

    state.selectTab(3); // orders
    await tester.settleFor(400);
    expect(find.byType(OrdersPage), findsNothing);
    expect(find.text(_gateText), findsWidgets);

    state.selectTab(6); // account
    await tester.settleFor(400);
    expect(find.byType(AccountPage), findsNothing);
    expect(find.text(_gateText), findsWidgets);
    // The membership code and the address book live behind these words.
    expect(find.text('كارت العضوية'), findsNothing);
    expect(find.text('دفتر العناوين'), findsNothing);

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor(200);
  });

  // A guest could see nothing but the sign-in card. The language, what the app
  // is, the terms and a way to reach the shop need no account, so they are on
  // that screen too, under the card.
  testWidgets('the signed-out account screen still shows what needs no account',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    state.phase = AppPhase.ready;
    await tester.pumpWidget(_app(state));
    await tester.settleFor(400);

    state.selectTab(6); // account
    await tester.settleFor(400);

    expect(find.text(_gateText), findsWidgets);
    expect(find.text('اللغة'), findsWidgets);
    expect(find.text('عن التطبيق'), findsWidgets);
    expect(find.text('الشروط والأحكام'), findsWidgets);
    expect(find.text('الدعم والشكاوى'), findsWidgets);

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor(200);
  });

  testWidgets('a signed-in customer gets the real orders and account pages',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = AppState();
    state.phase = AppPhase.ready;
    state.profile = UserProfile(name: 'عثمان', phone: '01000000000');

    await tester.pumpWidget(_app(state));
    await tester.settleFor(400);

    // Tab 4 is عثمان باي, and tab 6 is «المزيد» with the account page, so a
    // guest is still asked to sign in before either.
    state.selectTab(4);
    await tester.settleFor(600);
    expect(find.byType(OsmanPayPage), findsOneWidget);
    expect(find.text(_gateText), findsNothing);
    expect(find.byType(AccountPage), findsNothing);

    state.selectTab(6);
    await tester.settleFor(600);
    expect(find.byType(AccountPage), findsOneWidget);
    expect(find.text(_gateText), findsNothing);

    state.selectTab(3);
    await tester.settleFor(600);
    expect(find.byType(OrdersPage), findsOneWidget);

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor(200);
  });

  test('signing out clears the account cache and keeps the cart', () async {
    await StorageService.init();
    final state = AppState();
    state.increment(demoProducts.first);
    state.increment(demoProducts.first);
    state.profile = UserProfile(name: 'عثمان', phone: '01000000000');
    state.pushNotification(
      title: 'طلبك في الطريق',
      body: 'المندوب خرج بالمشتريات',
      kind: NotificationKind.order,
    );
    state.updateAddress(Address(
      id: 'home',
      label: 'البيت',
      details: 'شارع النصر',
      zoneName: 'سموحة',
      hasPin: true,
      lat: 31.2,
      lng: 29.9,
    ));
    final order = await state.placeOrder(
      method: PaymentMethod.cash,
      note: '',
      etaMinutes: 25,
    );
    expect(order, isNotNull);
    expect(state.orders, isNotEmpty);
    expect(state.savedAddresses, isNotEmpty);
    expect(state.notifications, isNotEmpty);
    // The order took the cart with it; a new one is being built when the
    // customer signs out.
    state.increment(demoProducts.first);
    expect(state.cart, isNotEmpty);
    final cartLines = state.cart.length;

    await state.logout();

    expect(state.profile, isNull);
    expect(state.orders, isEmpty);
    expect(state.savedAddresses, isEmpty);
    expect(state.notifications, isEmpty);
    expect(state.favorites, isEmpty);
    // The cart is device-level: it survives the sign-out.
    expect(state.cart.length, cartLines);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('osman.orders'), isNull);
    expect(prefs.getString('osman.address_book'), isNull);
    expect(prefs.getString('osman.profile'), isNull);
    expect(prefs.getString('osman.notifications'), isNull);
    expect(prefs.getString('osman.cart'), isNotNull);
    state.dispose();
  });

  test('a boot with no session wipes the previous account cache too', () async {
    // What the phone looked like before the fix: cache on disk, no session.
    SharedPreferences.setMockInitialValues({
      'osman.orders': '[{"id":"o1"}]',
      'osman.address_book': '[{"id":"home"}]',
      'osman.profile': '{"name":"عثمان","phone":"01000000000"}',
      'osman.notifications': '[{"id":"n1"}]',
      'osman.cart': '[{"productId":"p1","qty":1}]',
      'customer.remember': false,
    });
    StorageService.resetForTests();
    await StorageService.init();
    final state = AppState();
    await state.clearAccountCacheForTest();

    expect(state.orders, isEmpty);
    expect(state.savedAddresses, isEmpty);
    expect(state.profile, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('osman.orders'), isNull);
    expect(prefs.getString('osman.address_book'), isNull);
    expect(prefs.getString('osman.profile'), isNull);
    expect(prefs.getString('osman.cart'), isNotNull);
    state.dispose();
  });
}
