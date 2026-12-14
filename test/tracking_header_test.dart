// The line above the tracking map must describe the location, never the
// captain: an order can be on its way with his name and number on the same
// screen while no location row exists.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/widgets/order_tracking_map.dart';

import 'pump_helper.dart';
import 'shot_fonts.dart';

Future<void> _snap(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 1.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    await Directory('/tmp/preview').create(recursive: true);
    await File('/tmp/preview/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
  });
}

Widget _card(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (c, kid) =>
          Directionality(textDirection: TextDirection.rtl, child: kid!),
      home: Scaffold(
        backgroundColor: kBg,
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(16),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: child,
          ),
        ),
      ),
    );

void main() {
  test('a missing location is the location\'s absence, not the captain\'s', () {
    final missing = TrackingHeader.textFor(hasLocation: false, stale: true);
    expect(missing, 'موقع الكابتن مش متاح دلوقتي — كلمه لو محتاج تعرف هو فين');
    // It never claims he has not started.
    expect(missing.contains('في انتظار'), isFalse);
    expect(missing.contains('مكان الاستلام'), isFalse);
  });

  test('the stale and live lines are unchanged', () {
    expect(TrackingHeader.textFor(hasLocation: true, stale: true),
        'آخر موقع معروف للكابتن. التحديث متوقف');
    expect(TrackingHeader.textFor(hasLocation: true, stale: false),
        'موقع الكابتن أثناء التوصيل');
  });

  testWidgets('the missing-location line wraps beside a call button at 360 px',
      (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(loadShotFonts);

    await tester.pumpWidget(_card(const TrackingHeader(
      hasLocation: false,
      stale: true,
      driverPhone: '01115556677',
    )));
    await tester.pump();
    expect(find.text(TrackingHeader.textFor(hasLocation: false, stale: true)),
        findsOneWidget);
    expect(find.byIcon(Icons.call_rounded), findsOneWidget);
    await _snap(tester, 'tracking_header_missing_location');

    // Without a number there is nothing to call, so no button is drawn.
    await tester.pumpWidget(_card(const TrackingHeader(
      hasLocation: false,
      stale: true,
    )));
    await tester.pump();
    expect(find.byIcon(Icons.call_rounded), findsNothing);
  });
}
