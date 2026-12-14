import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/delivery/safety/speed_nudge.dart';
import 'package:osman_market/delivery/safety/speed_nudge_banner.dart';

/// Renders the real banner widget over a real map, so the look can be judged
/// before it ever goes on a phone. Same approach as the other *_shots tests.
///
/// The map behind it is OpenStreetMap raster tiles around Alexandria, stitched
/// to a phone-shaped image at /tmp/preview/map_bg.png. The app itself draws
/// vector tiles; the backdrop here is only there to judge the banner against.

Future<void> _fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final loader = FontLoader('Tajawal');
  for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    loader.addFont(f('assets/fonts/Tajawal-$weight.ttf'));
  }
  await loader.load();
  final iconPath =
      '${Platform.environment['HOME']}/work/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(iconPath).existsSync()) {
    final icons = FontLoader('MaterialIcons')..addFont(f(iconPath));
    await icons.load();
  }
}

Future<void> _snap(WidgetTester tester, String name) async {
  Directory('/tmp/preview').createSync(recursive: true);
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final widget = element.widget as Image;
      try {
        await precacheImage(widget.image, element);
      } catch (_) {}
    }
  });
  await tester.pump(const Duration(milliseconds: 300));
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final image = await layer.toImage(Offset.zero & size, pixelRatio: 2.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The backdrop is stitched locally from map tiles; it is not in the repo, so
  // a machine without it (CI included) has nothing to render the banner over.
  // Skip with the reason printed rather than failing, and keep the test so it
  // still runs wherever the backdrop has been built.
  final backdrop = File('/tmp/preview/map_bg.png');
  final hasBackdrop = backdrop.existsSync();
  if (!hasBackdrop) {
    // ignore: avoid_print
    print('SKIP speed_nudge_shots_test: no map backdrop at ${backdrop.path}; '
        'build it locally to render the nudge shots. '
        'The behaviour tests in speed_nudge_test.dart still run.');
  }

  testWidgets('speed and brake nudges over the map', (tester) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final map = backdrop.readAsBytesSync();

    Widget overMap(SpeedNudgeEvent event) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(isMerchant: true),
          builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink()),
          home: Stack(
            children: [
              Positioned.fill(
                child: Image.memory(map, fit: BoxFit.cover, gaplessPlayback: true),
              ),
              SpeedNudgeBanner(
                event: event,
                duration: const Duration(minutes: 5),
              ),
            ],
          ),
        );

    await tester.pumpWidget(overMap(SpeedNudgeEvent(
      kind: NudgeKind.overSpeed,
      at: DateTime(2026, 12, 13, 19, 50),
      speedKmh: 78,
      limitKmh: 60,
    )));
    await tester.pump(const Duration(milliseconds: 400));
    await _snap(tester, 'nudge-speed');

    await tester.pumpWidget(overMap(SpeedNudgeEvent(
      kind: NudgeKind.hardBrake,
      at: DateTime(2026, 12, 13, 19, 51),
      speedKmh: 22,
      limitKmh: 60,
    )));
    await tester.pump(const Duration(milliseconds: 400));
    await _snap(tester, 'nudge-brake');
  }, skip: !hasBackdrop);
}
