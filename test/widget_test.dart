import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:osman_market/main.dart';
import 'package:osman_market/pages/account_page.dart';
import 'package:osman_market/pages/osman_pay_page.dart';
import 'package:osman_market/pages/zone_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/widgets/ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// No biometric hardware in widget tests: report "unsupported" so every
/// payment falls straight through to the app PIN fallback.
class _NoBiometrics extends LocalAuthPlatform {
  @override
  Future<bool> isDeviceSupported() async => false;
  @override
  Future<bool> deviceSupportsBiometrics() async => false;
  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async => const [];
  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async => false;
}

Future<void> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  StorageService.resetForTests();
  LocalAuthPlatform.instance = _NoBiometrics();
  // No GPS in widget tests: report the service as disabled so the zone flow
  // falls back to manual selection instead of waiting on a real fix.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/geolocator'),
    (call) async => call.method == 'isLocationServiceEnabled' ? false : null,
  );
  await tester.pumpWidget(const OsmanMarketApp());
  await tester.settleFor();
}

Future<void> _demoLogin(WidgetTester tester) async {
  await _pumpApp(tester);
  expect(find.byType(TextField), findsNWidgets(2));
  final quickLogin = find.text('دخول سريع للتجربة');
  await tester.scrollUntilVisible(
    quickLogin,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.settleFor();
  await tester.tap(quickLogin);
  await tester.settleFor();
}

void main() {
  testWidgets('boots to the WhatsApp welcome screen', (tester) async {
    await _pumpApp(tester);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('demo login opens the new home face', (tester) async {
    await _demoLogin(tester);

    // The categories now stand three rows tall, so the cards under them sit
    // below the first screen; the row is reached by scrolling to it.
    await tester.scrollUntilVisible(
      find.text('عروض النهاردة'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.settleFor();
    expect(find.text('عروض النهاردة'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('العروض'), findsNothing);
    // «المزيد» gave its slot to عثمان باي, and its contents moved inside it.
    expect(find.text('المزيد'), findsNothing);
    expect(find.text('عثمان باي'), findsWidgets);
    expect(find.text('الطلبات'), findsOneWidget);
    expect(find.text('الفئات'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('المنتجات الأكثر طلب'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.settleFor();
    expect(find.text('المنتجات الأكثر طلب'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add to cart, checkout with PIN, order waits for merchant', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _demoLogin(tester);

    // Scroll to the popular rail and open the first product.
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -700));
    await tester.settleFor();
    await tester.ensureVisible(find.byType(ProductCard).first);
    await tester.pump();
    await tester.tap(find.byType(ProductCard).first);
    await tester.settleFor();
    expect(tester.takeException(), isNull);

    await tester.tap(find.textContaining('أضف للسلة'));
    await tester.settleFor();

    // Back to the shell: the cart now lives in the raised disc of the bar,
    // with the item count on its shoulder.
    await tester.tap(find.byIcon(Icons.arrow_forward_rounded).first);
    await tester.settleFor();
    expect(find.byKey(const Key('nav-cart-disc')), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-cart-disc')));
    await tester.settleFor();
    expect(find.text('راجع طلبك قبل الدفع'), findsOneWidget);

    await tester.tap(find.textContaining('متابعة الطلب'));
    await tester.settleFor();
    expect(find.text('إتمام الطلب'), findsOneWidget);
    expect(find.text('الدفع عند الاستلام'), findsWidgets);

    await tester.tap(find.text('تأكيد الطلب'));
    await tester.settleFor();

    // The PIN fallback is shown when biometrics are unavailable in tests.
    expect(find.text('أدخل الرقم السري'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.pump();
    await tester.tap(find.widgetWithText(PrimaryButton, 'تأكيد الدفع'));
    await tester.settleFor();

    expect(find.text('تم استلام طلبك'), findsOneWidget);
    expect(find.text('بانتظار تأكيد المتجر'), findsWidgets);

    await tester.tap(find.text('تتبع الطلب'));
    await tester.settleFor();

    // The shell lands on the orders tab with the new order.
    expect(find.textContaining('طلب OSM-'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account tab shows profile, security and demo hints', (
    tester,
  ) async {
    await _demoLogin(tester);

    // عثمان باي took the slot «المزيد» had, and the account page opens from
    // inside it, unchanged.
    await tester.tap(find.byIcon(Icons.credit_card_outlined));
    await tester.settleFor();
    // The account page sits under the cards and the movements, so the test
    // scrolls to it the way a person would.
    await tester.scrollUntilVisible(
      find.text('حسابي وبياناتي'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(OsmanPayPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.settleFor();
    await tester.tap(find.text('حسابي وبياناتي'));
    await tester.settleFor();

    expect(find.text('عثمان محمد'), findsWidgets);
    expect(find.text('بطاقة العضوية'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('الأمان والخصوصية'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(AccountPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.settleFor();
    expect(find.text('الأمان والخصوصية'), findsOneWidget);

    final logout = find.text('تسجيل الخروج');
    await tester.scrollUntilVisible(
      logout,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.settleFor();
    expect(logout, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('zone page lists delivery zones and voting', (tester) async {
    await _demoLogin(tester);

    // The home address card is gone, so open the zone page directly.
    Navigator.of(tester.element(find.byType(Scaffold).first)).push(
      MaterialPageRoute<void>(builder: (_) => const ZonePage()),
    );
    await tester.settleFor();

    expect(find.text('منطقة التوصيل'), findsWidgets);
    expect(find.text('المعادي'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('صوّت'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.settleFor();
    expect(find.text('صوّت'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home timeline has no render overflows on a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _demoLogin(tester);
    expect(tester.takeException(), isNull);

    for (var i = 0; i < 4; i++) {
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -500),
      );
      await tester.settleFor();
      expect(tester.takeException(), isNull);
    }

    // Tabs render without overflowing.
    await tester.tap(find.byIcon(Icons.grid_view_outlined));
    await tester.settleFor();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.credit_card_outlined));
    await tester.settleFor();
    expect(tester.takeException(), isNull);
  });
}
