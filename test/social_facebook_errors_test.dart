import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/services/social_auth_service.dart';
import 'package:osman_market/widgets/customer_account_dialog.dart';
import 'package:osman_market/widgets/customer_reference_welcome.dart';
import 'pump_helper.dart';

void main() {
  test('the Facebook SDK words are told apart into one code each', () {
    String code(String? message) =>
        SocialAuthService.facebookFailureCode(message);

    expect(
        code('Invalid key hash. The key hash X does not match any stored key '
            'hashes. Make sure your Android app is configured correctly'),
        'fb:key-hash');
    expect(
        code('android.content.ActivityNotFoundException: Unable to find '
            'explicit activity class '
            '{com.osmanmarket.osman_market/com.facebook.FacebookActivity}'),
        'fb:no-activity');
    expect(code('App ID 1712440700437146 is not configured'), 'fb:config');
    expect(code('Client token is missing from the manifest'), 'fb:config');
    expect(code('App not active: This app is not currently accessible'),
        'fb:app-not-active');
    expect(code('Invalid Scopes: public_profile'), 'fb:permission');
    expect(code('Failed to connect: SocketException: No route to host'),
        'fb:network');
    expect(code('Connection reset by peer'), 'fb:network');
    expect(code('Something nobody has seen before'), 'fb:failed');
    expect(code(null), 'fb:failed');
  });

  test('every code has its own Arabic sentence, and the unknown keeps the '
      'plain one', () {
    const plain = 'مش قادر أفتح حساب فيسبوك، جرّب تاني';
    const codes = [
      'fb:key-hash',
      'fb:no-activity',
      'fb:config',
      'fb:app-not-active',
      'fb:permission',
      'fb:network',
      'fb:failed',
    ];
    for (final code in codes) {
      expect(SocialAuthService.facebookSentence(code).trim(), isNotEmpty);
    }
    expect(SocialAuthService.facebookSentence('fb:failed'), plain);
    for (final code in codes.where((c) => c != 'fb:failed')) {
      expect(SocialAuthService.facebookSentence(code), isNot(plain),
          reason: '$code must say something of its own');
    }
  });

  testWidgets('the create-account screen carries the code and the SDK words',
      (tester) async {
    SocialAuthService.debugProviders = {'facebook'};
    SocialAuthService.debugFailure = (
      'fb:key-hash',
      'Invalid key hash. The key hash X does not match any stored key hashes.',
      SocialAuthService.facebookSentence('fb:key-hash'),
    );
    addTearDown(() {
      SocialAuthService.debugProviders = null;
      SocialAuthService.debugFailure = null;
    });
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: CustomerAccountDialog(reset: false)),
      ),
    ));
    await tester.ensureVisible(find.text('متابعة بفيسبوك'));
    await tester.settleFor();
    await tester.tap(find.text('متابعة بفيسبوك'));
    await tester.settleFor();
    expect(find.text('مفتاح التطبيق مش مسجّل عند فيسبوك (Key hash)'),
        findsOneWidget);
    expect(find.textContaining('fb:key-hash'), findsOneWidget);
    expect(find.textContaining('Invalid key hash'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('the sign-in screen shows the same two lines', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: CustomerReferenceWelcome(
          onContinue: () {},
          onGoogle: () {},
          onFacebook: () {},
          error: SocialAuthService.facebookSentence('fb:network'),
          errorDetail: 'fb:network · SocketException: No route to host',
        ),
      ),
    ));
    await tester.settleFor();
    expect(find.text('مفيش اتصال بفيسبوك، اتأكد من النت وجرّب تاني'), findsOneWidget);
    expect(find.textContaining('fb:network'), findsOneWidget);
    expect(find.textContaining('No route to host'), findsOneWidget);
  });
}
