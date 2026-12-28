// The sign-up screen offers Google and Facebook next to the phone. Those
// buttons used to answer "not available" every time, however the project was
// set: the shop switching a provider on could never light them up. The tap now
// reads the project first, so a screen built before the switch still works.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/services/social_auth_service.dart';
import 'package:osman_market/widgets/customer_account_dialog.dart';

void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));
  tearDown(() => SocialAuthService.debugProviders = null);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      builder: (c, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const Scaffold(body: CustomerAccountDialog(reset: false)),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('a provider the project has off still says it is not available',
      (tester) async {
    SocialAuthService.debugProviders = const <String>{};
    await open(tester);

    await tester.ensureVisible(find.text('متابعة بجوجل'));
    await tester.pump();
    await tester.tap(find.text('متابعة بجوجل'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('لسه مش متاح'), findsOneWidget);
    // Let the snackbar's own timer run out before the test ends.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a provider switched on after the screen was built opens',
      (tester) async {
    // The screen is built while nothing is switched on.
    SocialAuthService.debugProviders = const <String>{};
    await open(tester);

    // Then Google is switched on, with the screen already open.
    SocialAuthService.debugProviders = const <String>{'google'};
    await tester.ensureVisible(find.text('متابعة بجوجل'));
    await tester.pump();
    await tester.tap(find.text('متابعة بجوجل'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // The tap is not refused: it goes on to start the sign-in, which has no
    // server in a test and says so in its own words instead.
    expect(find.textContaining('لسه مش متاح'), findsNothing);
    expect(find.textContaining('الخادم مش متاح'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
