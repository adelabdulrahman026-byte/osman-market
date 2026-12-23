import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/pages/osman_pay_page.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:osman_market/main.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

void main() {
  testWidgets('assistant answers from the app state', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    LocalAuthPlatform.instance = _NoBiometrics();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/geolocator'),
      (call) async => call.method == 'isLocationServiceEnabled' ? false : null,
    );
    await tester.pumpWidget(const OsmanMarketApp());
    await tester.settleFor();

    final quickLogin = find.text('دخول سريع للتجربة');
    await tester.scrollUntilVisible(quickLogin, 150,
        scrollable: find.byType(Scrollable).first);
    await tester.settleFor();
    await tester.tap(quickLogin);
    await tester.settleFor();

    // «اسأل عثمان» lives on the account page, which عثمان باي opens from its
    // own tab now that «المزيد» gave the slot away.
    await tester.tap(find.byIcon(Icons.credit_card_outlined));
    await tester.settleFor();
    await tester.scrollUntilVisible(find.text('حسابي وبياناتي'), 250,
        scrollable: find
            .descendant(
              of: find.byType(OsmanPayPage),
              matching: find.byType(Scrollable),
            )
            .first);
    await tester.settleFor();
    await tester.tap(find.text('حسابي وبياناتي'));
    await tester.settleFor();
    await tester.scrollUntilVisible(find.text('اسأل عثمان'), 200,
        scrollable: find.byType(Scrollable).last);
    await tester.settleFor();
    await tester.tap(find.text('اسأل عثمان'));
    await tester.settleFor();
    expect(tester.takeException(), isNull);
    expect(find.text('عثمان'), findsWidgets);

    await tester.tap(find.text('التوصيل بكام؟'));
    await tester.settleFor();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('التوصيل'), findsWidgets);

    await tester.enterText(find.byType(TextField).last, 'فين أوردری؟');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.settleFor();
    expect(tester.takeException(), isNull);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
