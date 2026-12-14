import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/widgets/splash_intro.dart';

Future<void> fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final one = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    one.addFont(f('assets/fonts/Tajawal-$w.ttf'));
  }
  await one.load();
}

Future<void> snap(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final w = e.widget as Image;
      try {
        await precacheImage(w.image, e);
      } catch (_) {}
    }
  });
  await tester.pump(const Duration(milliseconds: 30));
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 2.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    // This file is the only writer of these stills, so it creates the folder
    // itself: running it alone on a clean machine must not depend on another
    // test having made the directory first.
    Directory('/tmp/preview').createSync(recursive: true);
    await File('/tmp/preview/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('splash sequence stills', (tester) async {
    await tester.runAsync(fonts);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (c, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const SplashIntro(),
    ));
    await tester.pump(const Duration(milliseconds: 20));
    await snap(tester, 'splash_000');
    await tester.pump(const Duration(milliseconds: 380));
    await snap(tester, 'splash_400');
    await tester.pump(const Duration(milliseconds: 500));
    await snap(tester, 'splash_900');
    await tester.pump(const Duration(milliseconds: 600));
    await snap(tester, 'splash_1500');
  });
}
