// The shop's own notification: nothing goes out until it says who receives it
// and what it opens, and a link that would open nothing is refused on the
// screen before the server ever sees it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_broadcast_page.dart';

void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));

  Widget app(Widget child) => MaterialApp(
        theme: buildAppTheme(isMerchant: true),
        home: Directionality(textDirection: TextDirection.rtl, child: child),
      );

  Future<void> pumpTall(WidgetTester tester) async {
    // The page is one long column: a tall surface keeps every section built so
    // a finder can reach it without scrolling through the list.
    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(const MerchantBroadcastPage()));
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(
        find.widgetWithText(TextField, 'العنوان'), 'عرض بكرة');
    await tester.enterText(find.widgetWithText(TextField, 'النص'), 'خصم ١٠٪');
    await tester.pump();
  }

  testWidgets('an empty notification never reaches the confirmation',
      (tester) async {
    await pumpTall(tester);

    await tester.tap(find.text('ابعت الإشعار'));
    await tester.pump();
    expect(find.text('تبعت الإشعار؟'), findsNothing);
    expect(find.textContaining('اكتب عنوان الإشعار'), findsOneWidget);
  });

  testWidgets('a link that is not http(s) is refused with the reason',
      (tester) async {
    await pumpTall(tester);
    await fill(tester);

    await tester.tap(find.text('لينك'));
    await tester.pump();
    await tester.enterText(
        find.widgetWithText(TextField, 'اللينك'), 'facebook.com/osman');
    await tester.pump();

    // The field says what is wrong while he types.
    expect(find.textContaining('لازم يبدأ بـ http'), findsOneWidget);

    await tester.tap(find.text('ابعت الإشعار'));
    await tester.pump();
    // The confirmation never opens, and the reason is on the screen.
    expect(find.text('تبعت الإشعار؟'), findsNothing);
    // The reason is on the screen, in the field and under the button.
    expect(find.textContaining('لازم يبدأ بـ http'), findsWidgets);
  });

  testWidgets('a real link shows the domain he is about to send people to',
      (tester) async {
    await pumpTall(tester);
    await fill(tester);

    await tester.tap(find.text('لينك'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'اللينك'),
        'https://www.facebook.com/osmanmarket');
    await tester.pump();

    expect(find.textContaining('العملاء هيفتحوا: www.facebook.com'),
        findsOneWidget);
  });

  testWidgets('the history is on the screen even when it is empty',
      (tester) async {
    await pumpTall(tester);

    expect(find.text('اللي اتبعت قبل كده'), findsOneWidget);
    expect(find.textContaining('مفيش إشعارات اتبعتت لسه'), findsOneWidget);
  });
}
