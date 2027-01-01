import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/card_gateway.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/widgets/add_card_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('a mistyped digit is caught before anything leaves the phone', () {
    // The gateway's own test number, and the same number with one digit moved.
    expect(isPlausibleCardNumber('4242424242424242'), isTrue);
    expect(isPlausibleCardNumber('4242424242424243'), isFalse);
    expect(isPlausibleCardNumber('4242'), isFalse);
    expect(passesLuhn('4111111111111111'), isTrue);
  });

  test('the network is read from the first digits', () {
    expect(cardNetworkOf('4242424242424242'), 'visa');
    expect(cardNetworkOf('5555555555554444'), 'mastercard');
    expect(cardNetworkOf('5078030000000000'), 'meeza');
    expect(cardNetworkOf('9999999999999999'), '');
  });

  test('an expired card is refused, a live one passes', () {
    final now = DateTime(2027, 1, 2);
    expect(isLiveExpiry('12', '26', now: now), isFalse);
    expect(isLiveExpiry('01', '27', now: now), isTrue);
    expect(isLiveExpiry('13', '30', now: now), isFalse);
    expect(isLiveExpiry('00', '30', now: now), isFalse);
    expect(isLiveExpiry('09', '2030', now: now), isTrue);
  });

  test('the number is shown the way it is printed on the card', () {
    expect(formatCardNumber('4242424242424242'), '4242 4242 4242 4242');
    expect(digitsOnly('4242-4242 42a42'), '424242424242');
  });

  testWidgets('the card turns its back when the CVV is being typed',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(430, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: const Scaffold(body: SingleChildScrollView(child: AddCardSheet())),
    ));

    // The front first: the holder line is on it, the back's strip is not.
    expect(find.text('عثمان ماركت • Alexandria'), findsNothing);

    await tester.tap(find.byType(TextField).at(2));
    await tester.pumpAndSettle();
    expect(find.text('عثمان ماركت • Alexandria'), findsOneWidget);

    // Leaving the field turns the card face up again.
    await tester.tap(find.byType(TextField).at(1));
    await tester.pumpAndSettle();
    expect(find.text('عثمان ماركت • Alexandria'), findsNothing);
  });

  testWidgets('the brand follows the first digits as they are typed',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(430, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: const Scaffold(body: SingleChildScrollView(child: AddCardSheet())),
    ));
    await tester.enterText(find.byType(TextField).first, '5555555555554444');
    await tester.pumpAndSettle();
    // MasterCard draws two circles and no wordmark; Visa draws its name.
    expect(find.text('VISA'), findsNothing);

    await tester.enterText(find.byType(TextField).first, '4242424242424242');
    await tester.pumpAndSettle();
    expect(find.text('VISA'), findsWidgets);
  });

  testWidgets('a bad number is refused in place, and nothing is stored',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(430, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: const Scaffold(body: SingleChildScrollView(child: AddCardSheet())),
    ));

    await tester.enterText(find.byType(TextField).first, '4242424242424243');
    await tester.ensureVisible(find.text('حفظ الكارت'));
    await tester.tap(find.text('حفظ الكارت'));
    await tester.pumpAndSettle();

    expect(find.textContaining('رقم الكارت مش مظبوط'), findsOneWidget);
    // Nothing was written anywhere: the sheet has no storage of its own.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  testWidgets('a good card says the gateway is not connected, then clears it',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(430, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: const Scaffold(body: SingleChildScrollView(child: AddCardSheet())),
    ));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '4242424242424242');
    await tester.enterText(fields.at(1), 'ABDULRAHMAN ADEL');
    await tester.enterText(fields.at(4), '12');
    await tester.enterText(fields.at(3), '30');
    await tester.enterText(fields.at(2), '123');
    await tester.ensureVisible(find.text('حفظ الكارت'));
    await tester.tap(find.text('حفظ الكارت'));
    await tester.pumpAndSettle();

    expect(find.textContaining('الحفظ هيتفعّل'), findsOneWidget);
    // The digits do not stay on screen after the attempt.
    final number = tester.widget<TextField>(fields.at(0)).controller!.text;
    final cvv = tester.widget<TextField>(fields.at(2)).controller!.text;
    expect(number, isEmpty);
    expect(cvv, isEmpty);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });
}
