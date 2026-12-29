import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/widgets/opening_video.dart';

void main() {
  setUp(() => OpeningGate.played = false);
  tearDown(() => OpeningGate.played = false);

  testWidgets('the opening never keeps him out of the app', (tester) async {
    // In the test host there is no video decoder, so the clip cannot open.
    // That is the worst case on a phone too, and the sign-in screen must come.
    await tester.pumpWidget(const MaterialApp(
      home: OpeningGate(child: Text('sign in')),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('sign in'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('it plays once, not again after signing out', (tester) async {
    OpeningGate.played = true;
    await tester.pumpWidget(const MaterialApp(
      home: OpeningGate(child: Text('sign in')),
    ));
    await tester.pump();
    expect(find.text('sign in'), findsOneWidget);
    expect(tester.takeException(), null);
  });
}
