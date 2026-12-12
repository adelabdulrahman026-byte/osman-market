import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/widgets/offline_view.dart';

/// The offline page replaces the shop, so it has to say what happened and give
/// the customer a way back.
void main() {
  testWidgets('the offline page says there is no connection and retries', (
    tester,
  ) async {
    var retries = 0;
    final semantics = tester.ensureSemantics();
    // A phone-shaped page: the drawing is full screen, so the button only
    // exists where the picture puts it.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: OfflineView(onRetry: () async => retries++),
      ),
    ));
    await tester.pump();

    // The words are drawn into the picture, so the page is read out through
    // its semantics instead of text widgets.
    expect(
      find.bySemanticsLabel(RegExp('لا يوجد اتصال بالإنترنت')),
      findsWidgets,
    );

    await tester.tap(find.byType(InkWell));
    await tester.pump();
    expect(retries, 1);
    semantics.dispose();
  });
}
