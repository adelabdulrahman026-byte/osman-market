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

  testWidgets('both apps get the customer sign-in screen, without providers',
      (tester) async {
    await open(tester, driver: false);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    // Providers belong to the customer app only.
    expect(find.text('جوجل'), findsNothing);
    expect(find.text('فيسبوك'), findsNothing);
    expect(find.text('أو'), findsNothing);
    // The merchant has no sign-up, and the screen says why.
    expect(find.text('إنشاء حساب'), findsNothing);
    expect(find.textContaining('مفيش تسجيل من هنا'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(tester.takeException(), null);
  });

  testWidgets('only the delivery app offers a sign-up, and the store activates it',
      (tester) async {
    var tapped = false;
    await open(tester, driver: true, onSignUp: () => tapped = true);
    expect(find.text('إنشاء حساب'), findsOneWidget);
    expect(find.textContaining('لو لسه معندكش حساب'), findsOneWidget);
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
