// A Google or Facebook account arrives without a phone number. Delivery is the
// first thing that needs one, so checkout asks for it there: one field, saved
// to the account, and never shown again once it is saved. A guest's checkout
// and a signed-in customer who has a number are untouched.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/checkout_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    LanguageController.instance.setForTests(AppLang.ar);
  });

  Future<void> pumpCheckout(WidgetTester tester, AppState state) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const CheckoutPage(),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  AppState stateWithProfile(String? phone) {
    final state = AppState();
    state.phase = AppPhase.ready;
    if (phone != null) {
      state.profile = UserProfile(name: 'عثمان', phone: phone);
    }
    state.updateAddress(Address(
      id: 'a1',
      label: 'البيت',
      details: '١٢ شارع ٩، المعادي',
      zoneName: 'المعادي',
      receiver: 'عثمان',
      phone: '01000000000',
      hasPin: true,
      lat: 29.9602,
      lng: 31.2569,
    ));
    return state;
  }

  testWidgets('a social account with no number is asked for one at checkout',
      (tester) async {
    final state = stateWithProfile('');
    await pumpCheckout(tester, state);
    expect(find.text('رقم الموبايل للتوصيل'), findsOneWidget);

    // It opens one field, not a form.
    await tester.tap(find.text('رقم الموبايل للتوصيل'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('رقم الموبايل'), findsOneWidget);

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an account that already has a number is not asked again',
      (tester) async {
    final state = stateWithProfile('01000000000');
    await pumpCheckout(tester, state);

    expect(find.text('رقم الموبايل للتوصيل'), findsNothing);

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a guest checkout is left as it is', (tester) async {
    final state = stateWithProfile(null);
    await pumpCheckout(tester, state);

    expect(find.text('رقم الموبايل للتوصيل'), findsNothing);

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
