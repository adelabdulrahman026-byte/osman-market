// The walking product: the shop turns it on and picks a product, and on the
// customer's home it walks in once, stops with its pill and its ×, opens the
// product when tapped and disappears for the session when the × is used.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

  // The arms hang off the pack, not off the picture's box. A pack photographed
  // with a tag beside it, or a PNG exported with room around it, is wider than
  // the pack: anchored to the picture the arms float in the air beside it.
  testWidgets('the arms attach to the pack, not to the picture beside it',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    const packColor = Color(0xFFC2410C);
    const tagColor = Color(0xFF9CA3AF);
    const limbColor = Color(0xFF20305C);

    // A pack on the right of the canvas, a small tag away to the left, and
    // room around both.
    late ui.Image pack;
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawRect(
          const Rect.fromLTWH(120, 60, 130, 210), Paint()..color = packColor);
      canvas.drawRect(
          const Rect.fromLTWH(40, 170, 50, 35), Paint()..color = tagColor);
      pack = await recorder.endRecording().toImage(300, 300);
    });

    final key = GlobalKey();
    await tester.pumpWidget(app(RepaintBoundary(
      key: key,
      child: Scaffold(
        body: Stack(fit: StackFit.expand, children: [
          const SizedBox.expand(),
          WalkingProduct(
            product: null,
            pill: 'عرض',
            bottomInset: 120,
            debugCutImage: pack,
            debugPhase: 1,
            onOpen: null,
            onClose: () {},
          ),
        ]),
      ),
    )));
    // Measuring the picture reads its pixels, which needs a real event loop.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
    }

    late Uint8List bytes;
    late int width;
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final shot = await boundary.toImage(pixelRatio: 3);
      width = shot.width;
      final data = await shot.toByteData(format: ui.ImageByteFormat.rawRgba);
      bytes = data!.buffer.asUint8List();
    });

    bool at(int x, int y, Color c) {
      final o = (y * width + x) * 4;
      return bytes[o] == (c.r * 255).round() &&
          bytes[o + 1] == (c.g * 255).round() &&
          bytes[o + 2] == (c.b * 255).round();
    }

    var packLeft = width, packRight = -1, packTop = 1 << 30, packBottom = -1;
    for (var y = 0; y < bytes.length ~/ (width * 4); y++) {
      for (var x = 0; x < width; x++) {
        if (!at(x, y, packColor)) continue;
        if (x < packLeft) packLeft = x;
        if (x > packRight) packRight = x;
        if (y < packTop) packTop = y;
        if (y > packBottom) packBottom = y;
      }
    }
    expect(packRight, greaterThan(packLeft), reason: 'the pack is drawn');

    // On the row half way up the pack, the arm nearest it on each side.
    final row = (packTop + packBottom) ~/ 2;
    var armLeft = -1;
    var armRight = -1;
    for (var x = 0; x < packLeft; x++) {
      if (at(x, row, limbColor)) armLeft = x;
    }
    for (var x = width - 1; x > packRight; x--) {
      if (at(x, row, limbColor)) armRight = x;
    }

    expect(armLeft, greaterThanOrEqualTo(0), reason: 'a left arm is drawn');
    expect(armRight, greaterThanOrEqualTo(0), reason: 'a right arm is drawn');
    // A stroke is 7 logical wide, so its edge overlaps the pack; a few device
    // pixels of gap is the round cap. The old box-anchored arm left 40.
    expect(packLeft - armLeft, lessThanOrEqualTo(3));
    expect(armRight - packRight, lessThanOrEqualTo(3));
  });
}
