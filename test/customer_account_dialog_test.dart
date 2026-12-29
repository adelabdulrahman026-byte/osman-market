import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/widgets/customer_account_dialog.dart';

void main() {
  testWidgets('signup dialog fits narrow screen and keyboard and advances',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: CustomerAccountDialog(reset: false)),
      ),
    ));
    await tester.enterText(find.byType(TextField).at(0), 'Test User');
    await tester.enterText(find.byType(TextField).at(1), '01212345678');
    await tester.enterText(find.byType(TextField).at(2), '123456');
    await tester.enterText(find.byType(TextField).at(3), '123456');
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.settleFor();
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.settleFor();
    expect(find.text('اكتب كود التأكيد'), findsOneWidget);
    expect(find.text('من ٦ إلى ١٢٨ حرف أو رقم'), findsNothing);
    expect(find.textContaining('عرض تجريبي فقط'), findsOneWidget);
    expect(tester.takeException(), null);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.settleFor();
    expect(tester.takeException(), null);
    addTearDown(tester.view.resetViewInsets);
  });

  testWidgets('every box is the same size and a one-letter password is fine',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: CustomerAccountDialog(reset: false)),
      ),
    ));
    final boxes = find.byType(TextField);
    expect(boxes, findsNWidgets(4));
    final sizes = [
      for (var i = 0; i < 4; i++) tester.getSize(boxes.at(i)),
    ];
    for (final size in sizes) {
      expect(size.height, sizes.first.height);
      expect(size.width, sizes.first.width);
    }
    await tester.enterText(boxes.at(0), 'Test User');
    await tester.enterText(boxes.at(1), '01212345678');
    await tester.enterText(boxes.at(2), '1');
    await tester.enterText(boxes.at(3), '1');
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.settleFor();
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.settleFor();
    expect(find.text('اكتب كود التأكيد'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('create account blocks until both passwords match',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: CustomerAccountDialog(reset: false)),
      ),
    ));
    await tester.enterText(find.byType(TextField).at(0), 'Test User');
    await tester.enterText(find.byType(TextField).at(1), '01212345678');
    await tester.enterText(find.byType(TextField).at(2), '123456');
    await tester.enterText(find.byType(TextField).at(3), '123457');
    await tester.settleFor();
    expect(find.text('كلمتا المرور مش متطابقتين'), findsOneWidget);
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.settleFor();
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.settleFor();
    expect(find.text('اكتب كود التأكيد'), findsNothing);
    await tester.enterText(find.byType(TextField).at(3), '123456');
    await tester.settleFor();
    expect(find.text('كلمتا المرور مش متطابقتين'), findsNothing);
    await tester.ensureVisible(find.text('إنشاء الحساب'));
    await tester.settleFor();
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.settleFor();
    expect(find.text('اكتب كود التأكيد'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('recovery takes phone and new password before OTP',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: CustomerAccountDialog(reset: true)),
      ),
    ));
    expect(find.byType(TextField), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).first, '01212345678');
    await tester.enterText(find.byType(TextField).last, '654321');
    await tester.ensureVisible(find.text('أرسل كود التأكيد'));
    await tester.settleFor();
    await tester.tap(find.text('أرسل كود التأكيد'));
    await tester.settleFor();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('الاسم الكامل'), findsNothing);
    expect(find.textContaining('عرض تجريبي فقط'), findsOneWidget);
  });
}
