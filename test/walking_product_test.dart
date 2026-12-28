// The walking product: the shop turns it on and picks a product, and on the
// customer's home it walks in once, stops with its pill and its ×, opens the
// product when tapped and disappears for the session when the × is used.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/merchant/merchant_walking_product_page.dart';
import 'package:osman_market/widgets/walking_product.dart';

void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));

  Widget app(Widget child) => MaterialApp(
        theme: buildAppTheme(isMerchant: true),
        home: Directionality(textDirection: TextDirection.rtl, child: child),
      );

  testWidgets('the switch will not save without a product', (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(const MerchantWalkingProductPage()));
    await tester.pump(const Duration(milliseconds: 300));

    // Turn it on, then press save without picking anything.
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.tap(find.text('احفظ'));
    await tester.pump();

    // On with nothing to walk is refused: no product and no uploaded picture.
    expect(find.textContaining('اختار منتج أو ارفع صورة'), findsOneWidget);
  });

  testWidgets('it walks in, stops with its pill and its ×, and the × closes it',
      (tester) async {
    final product = demoProducts.first;
    var opened = 0;
    var closed = 0;

    // The walk starts when its picture is ready. A test has no network, so the
    // picture is handed in already prepared: what is under test here is the
    // walk, the pill and the ×, not the download.
    late ui.Image pack;
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 60, 120),
        Paint()..color = const Color(0xFF1D4ED8),
      );
      pack = await recorder
          .endRecording()
          .toImage(60, 120);
    });

    await tester.pumpWidget(app(Scaffold(
      body: Stack(children: [
        const SizedBox.expand(),
        WalkingProduct(
          product: product,
          pill: 'عرض',
          bottomInset: 120,
          debugCutImage: pack,
          onOpen: () => opened++,
          onClose: () => closed++,
        ),
      ]),
    )));

    // Before it stops there is no pill and no ×.
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('عرض'), findsNothing);

    // After the walk it rests: the pill and the × are there.
    await tester.pump(const Duration(milliseconds: 3600));
    expect(find.text('عرض'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    expect(closed, 1);
    expect(opened, 0);
  });
}
