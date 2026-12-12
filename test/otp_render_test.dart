import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/widgets/customer_account_dialog.dart';

void main() {
  testWidgets('OTP step: full-size field, focus on tap, Arabic digits normalize',
      (tester) async {
    tester.view.physicalSize = const Size(804, 1429);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MaterialApp(
        home: Directionality(
            textDirection: TextDirection.rtl,
            child: CustomerAccountDialog(reset: true))));
    await tester.pump();
    final st = tester.state(find.byType(CustomerAccountDialog)) as dynamic;
    st.setState(() {
      st.sent = true;
      st.phone.text = '01099990005';
    });
    await tester.pump(const Duration(milliseconds: 700));

    // fallback link present
    expect(find.text('لو الكيبورد مش ظاهرة، اضغط هنا'), findsOneWidget);

    // the input field is full-size (58h), not the old 1px hidden field
    final field = find.byType(TextField).last;
    final size = tester.getSize(field);
    expect(size.height, greaterThan(40));

    // tapping the boxes focuses the field
    await tester.tap(field);
    await tester.pump(const Duration(milliseconds: 300));
    final editable = tester.widget<TextField>(field);
    expect(editable.focusNode!.hasFocus, isTrue);

    // the overlay field must stay invisible: the app theme fills every
    // TextField white, so an unfilled/transparent decoration is required
    // (regression: v1.5.25 rendered a white bar over the boxes)
    expect(editable.decoration?.filled ?? false, isFalse);
    expect(editable.decoration?.border, InputBorder.none);
    expect(editable.style?.color, Colors.transparent);
    expect(editable.enableInteractiveSelection, isFalse);

    // Arabic-Indic digits normalize to ASCII and fill the controller
    await tester.enterText(field, '١٢٣٤٥٦');
    await tester.pump();
    final st2 = tester.state(find.byType(CustomerAccountDialog)) as dynamic;
    expect(st2.code.text, '123456');

    // let the onCompleted delay fire, then unmount so no timers are pending
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
