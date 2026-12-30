import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/delivery/captain_signup_page.dart';
import 'pump_helper.dart';

void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: const CaptainSignupPage(),
    ));
    await tester.settleFor();
  }

  testWidgets('it asks for the Arabic name in five parts and the English in two',
      (tester) async {
    await open(tester);
    expect(find.text('اسمك زي البطاقة'), findsOneWidget);
    for (final label in const [
      'اسمك',
      'اسم الأب',
      'اسم الجد',
      'اسم الجد التاني',
      'اسم العيلة',
    ]) {
      expect(find.text(label), findsWidgets);
    }
    expect(find.text('اكتبه زي ما هو مكتوب في البطاقة بالظبط'), findsOneWidget);
    await _fillArabicName(tester);
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    expect(find.text('اسمك بالإنجليزي'), findsWidgets);
    expect(find.text('First name'), findsOneWidget);
    expect(find.text('Family name'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('a half-filled name does not go through', (tester) async {
    await open(tester);
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    expect(find.textContaining('بخمس أجزاء كاملة'), findsOneWidget);
    expect(find.text('رقمك'), findsNothing);
  });

  testWidgets('a full name opens the number step, and a bad number stays',
      (tester) async {
    await open(tester);
    await _fillArabicName(tester);
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    await _fillEnglishName(tester);
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    expect(find.text('رقم الواتساب'), findsWidgets);

    final phone = find.byType(TextField).first;
    await tester.enterText(phone, '0100');
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    expect(find.textContaining('اكتب رقم واتساب مصري صحيح'), findsOneWidget);

    await tester.enterText(phone, '01091390470');
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    expect(find.text('كلمة السر'), findsWidgets);
    expect(tester.takeException(), null);
  });

  testWidgets('the two passwords have to agree', (tester) async {
    await open(tester);
    await _fillArabicName(tester);
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    await _fillEnglishName(tester);
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    await tester.enterText(find.byType(TextField).first, '01091390470');
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    final pass = find.byType(TextField);
    await tester.enterText(pass.at(0), 'abcd');
    await tester.enterText(pass.at(1), 'abce');
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    expect(find.textContaining('كلمتا السر مش زي بعض'), findsOneWidget);
    // No rule about letters or numbers: four letters are enough.
    await tester.enterText(pass.at(1), 'abcd');
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    expect(find.textContaining('صوّر نفسك'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('the selfie step asks for three angles and nothing else',
      (tester) async {
    await open(tester);
    await _toStep(tester, 'صورتك');
    expect(find.text('من قدام'), findsOneWidget);
    expect(find.text('يمين'), findsOneWidget);
    expect(find.text('شمال'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
    expect(find.textContaining('صوّر نفسك من التلات جهات'), findsOneWidget);
    expect(tester.takeException(), null);
  });

}

/// Fills the five Arabic name parts on the first step.
Future<void> _fillArabicName(WidgetTester tester) async {
  final fields = find.byType(TextField);
  for (var i = 0; i < 5; i++) {
    await tester.enterText(fields.at(i), 'اسم$i');
  }
}

/// Fills the two English name parts on the second step.
Future<void> _fillEnglishName(WidgetTester tester) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'Ahmed');
  await tester.enterText(fields.at(1), 'Adel');
}

/// Walks the wizard to the named step by filling what each one wants.
Future<void> _toStep(WidgetTester tester, String title) async {
  var guard = 0;
  while (find.textContaining(title).evaluate().isEmpty && guard++ < 10) {
    final fields = find.byType(TextField);
    if (find.text('اسمك زي البطاقة').evaluate().isNotEmpty) {
      await _fillArabicName(tester);
    } else if (find.text('اسمك بالإنجليزي').evaluate().isNotEmpty) {
      await _fillEnglishName(tester);
    } else if (find.text('رقم الواتساب').evaluate().isNotEmpty) {
      await tester.enterText(fields.at(0), '01091390470');
    } else if (find.text('كلمة السر').evaluate().isNotEmpty) {
      await tester.enterText(fields.at(0), 'abcd');
      await tester.enterText(fields.at(1), 'abcd');
    }
    await tester.tap(find.text('التالي'));
    await tester.settleFor();
  }
}
