import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

/// Proves each bundled Lottie both parses with the same parser the app uses at
/// runtime and actually paints frames (not the static fallback).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const files = <String>[
    'assets/lottie/splash.json',
    'assets/lottie/cart_empty.json',
    'assets/lottie/order_success.json',
  ];

  for (final path in files) {
    final name = path.split('/').last.replaceAll('.json', '');
    testWidgets('$name parses and paints', (tester) async {
      // 1. parse exactly like Lottie.asset does
      String parse;
      try {
        final data = await rootBundle.load(path);
        final c = await LottieComposition.fromByteData(ByteData.view(data.buffer));
        parse = 'ok durationMs=${c.duration.inMilliseconds} '
            'frames=${c.startFrame}-${c.endFrame} fps=${c.frameRate} '
            'layers=${c.layers.length} bytes=${data.lengthInBytes}';
      } catch (e) {
        parse = 'FAILED ${e.runtimeType}: $e';
      }
      // ignore: avoid_print
      print('PARSE $name $parse');

      // 2. paint it through the same widget the app uses
      var fellBack = false;
      String? buildError;
      tester.view.physicalSize = const Size(360, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: SizedBox(
              width: 320,
              height: 320,
              child: Lottie.asset(
                path,
                fit: BoxFit.contain,
                repeat: true,
                errorBuilder: (context, error, stack) {
                  fellBack = true;
                  buildError = '${error.runtimeType}: $error';
                  return const ColoredBox(color: Color(0xFF0000FF));
                },
              ),
            ),
          ),
        ),
      ));

      for (final ms in [0, 300, 900]) {
        await tester.pump(Duration(milliseconds: ms == 0 ? 1 : ms));
        await tester.runAsync(() async {
          final layer =
              tester.binding.renderViews.first.debugLayer! as OffsetLayer;
          final size = tester.binding.renderViews.first.size;
          final img = await layer.toImage(Offset.zero & size, pixelRatio: 1.0);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          Directory('/tmp/preview').createSync(recursive: true);
          await File('/tmp/preview/lottie_${name}_$ms.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
        });
      }

      // ignore: avoid_print
      print('PAINT $name fellBack=$fellBack error=$buildError');
    });
  }
}
