// The home screen ended with a band of empty page above the offers strip: the
// shell reports the whole bottom area as the page's padding, and that report is
// larger than what actually covers the page. The room a page reserves is now
// the bar, the offers strip and the device's own safe area — never the report.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';

double roomFor(BuildContext context, {bool offerBar = false}) =>
    shellBottomRoom(context, offerBar: offerBar);

void main() {
  testWidgets('the room is what covers the page, not the shell\'s report',
      (tester) async {
    late double withStrip;
    late double withoutStrip;
    late double realReport;

    await tester.pumpWidget(
      MediaQuery(
        // A phone with a 34px safe area, in a shell that reports 280px of
        // bottom padding while only 124px of bar plus the safe area covers the
        // page. Trusting the report left ~120px of nothing on the home screen.
        data: const MediaQueryData(
          padding: EdgeInsets.only(bottom: 280),
          viewPadding: EdgeInsets.only(bottom: 34),
        ),
        child: Builder(builder: (context) {
          withStrip = roomFor(context, offerBar: true);
          withoutStrip = roomFor(context);
          realReport = MediaQuery.paddingOf(context).bottom;
          return const SizedBox();
        }),
      ),
    );

    expect(realReport, 280);
    // bar 62 + gap 4 + strip 58 + safe 34 + gap 20
    expect(withStrip, 178);
    // bar 62 + gap 4 + safe 34 + gap 20
    expect(withoutStrip, 120);
    // Never the inflated report plus a gap.
    expect(withStrip, lessThan(realReport));
  });
}
