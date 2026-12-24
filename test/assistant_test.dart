import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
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

    // «اسأل عثمان» lives on the account page, which «المزيد» opens, as it did
    // before عثمان باي took a tab of its own.
    await tester.tap(find.byIcon(Icons.more_horiz_rounded));
    await tester.settleFor();
    await tester.scrollUntilVisible(find.text('اسأل عثمان'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.settleFor();
    await tester.tap(find.text('اسأل عثمان'));
    await tester.settleFor();
    expect(tester.takeException(), isNull);
    // One screen since the merge: the title names it, and the quick questions
    // the old assistant page carried are gone with it.
    expect(find.widgetWithText(AppBar, 'اسأل عثمان'), findsOneWidget);
    expect(find.text('التوصيل بكام؟'), findsNothing);

    await tester.enterText(find.byType(TextField).last, 'فين أوردری؟');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.settleFor();
    expect(tester.takeException(), isNull);
    // What he typed is on the screen as his own message, straight away.
    expect(find.text('فين أوردری؟'), findsWidgets);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
