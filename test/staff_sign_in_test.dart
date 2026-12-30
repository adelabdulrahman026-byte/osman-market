import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/widgets/staff_login_page.dart';
import 'pump_helper.dart';

void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));

  Future<void> open(WidgetTester tester,
      {required bool driver, VoidCallback? onSignUp}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: StaffLoginPage(
        driver: driver,
        onSignedIn: () async {},
        onDemo: () {},
        onSignUp: onSignUp,
      ),
    ));
    await tester.settleFor();
  }

  testWidgets('the merchant gets his own greeting, and no sign-up',
      (tester) async {
    await open(tester, driver: false);
    expect(find.text('أهلاً يا تاجر'), findsOneWidget);
    expect(find.text('سجّل دخولك وتابع طلبات متجرك'), findsOneWidget);
    expect(find.text('دخول'), findsOneWidget);
    expect(find.text('عثمان ماركت • التاجر'), findsOneWidget);
    // Providers belong to the customer app only.
    expect(find.text('جوجل'), findsNothing);
    expect(find.text('فيسبوك'), findsNothing);
    expect(find.text('أو'), findsNothing);
    // The merchant has no sign-up: the store opens the account.
    expect(find.text('إنشاء حساب'), findsNothing);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(tester.takeException(), null);
  });

  testWidgets('the captain gets his own greeting and can apply from here',
      (tester) async {
    var tapped = false;
    await open(tester, driver: true, onSignUp: () => tapped = true);
    expect(find.text('أهلاً يا كابتن'), findsOneWidget);
    expect(find.text('سجّل دخولك وتشوف الطلبات اللي مستنياك'), findsOneWidget);
    expect(find.text('دخول'), findsOneWidget);
    expect(find.text('عثمان ماركت • المندوب'), findsOneWidget);
    expect(find.text('إنشاء حساب'), findsOneWidget);
    await tester.ensureVisible(find.text('إنشاء حساب'));
    await tester.tap(find.text('إنشاء حساب'));
    await tester.settleFor();
    expect(tapped, isTrue);
    expect(tester.takeException(), null);
  });

  testWidgets('the two boxes are the same size, as in the customer app',
      (tester) async {
    await open(tester, driver: true, onSignUp: () {});
    final a = tester.getSize(find.byType(TextField).at(0));
    final b = tester.getSize(find.byType(TextField).at(1));
    expect(a.height, b.height);
    expect(a.width, b.width);
  });
}
