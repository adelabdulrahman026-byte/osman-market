import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadPreviewFonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final l = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    l.addFont(f('/tmp/src/osman_market/assets/fonts/Tajawal-$w.ttf'));
  }
  await l.load();
  final m = FontLoader('MaterialIcons')
    ..addFont(f(
        '/tmp/toolchain/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'));
  await m.load();
}

Future<void> snap(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 1.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    await File('/tmp/preview/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
  });
}
