// The four location states of the tracking card, shot at phone width from the
// real widgets: never shared, live, stale, stopped. The map surface itself is a
// platform view that cannot paint in a test, so these shots are the card's text
// block: the sentence, the call button and the ETA caveat.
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
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: child,
          ),
        ),
      ),
    );

void main() {
  testWidgets('the location states of the tracking card', (tester) async {
    await tester.runAsync(loadShotFonts);

    Future<void> shot(
      String name,
      TrackingHeader header, {
      bool caveat = false,
      double width = 390,
    }) async {
      tester.view.physicalSize = Size(width, 300);
      tester.view.devicePixelRatio = 1.0;
      await tester
          .pumpWidget(_card(Column(mainAxisSize: MainAxisSize.min, children: [
        header,
        if (caveat) const EtaCaveatLine(),
      ])));
      await tester.settleFor(200);
      final line = TrackingHeader.textFor(
        hasLocation: header.hasLocation,
        stale: header.stale,
        claimed: header.claimed,
        stopped: header.stopped,
        ageMinutes: header.ageMinutes,
      );
      final rp = tester.renderObject<RenderParagraph>(find.text(line));
      final boxes = rp.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: line.length));
      final tops = <double>{};
      for (final b in boxes) {
        tops.add(b.top.roundToDouble());
      }
      // ignore: avoid_print
      print('LINES $name width=$width lines=${tops.length} '
          'textHeight=${rp.size.height}');
      await _snap(tester, name);
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await shot(
        'tracking_loc_never_shared',
        const TrackingHeader(
            hasLocation: false, stale: true, driverPhone: '01115556677'));
    await shot(
        'tracking_loc_live',
        const TrackingHeader(
            hasLocation: true, stale: false, driverPhone: '01115556677'));
    await shot(
        'tracking_loc_stale',
        const TrackingHeader(
            hasLocation: true,
            stale: true,
            ageMinutes: 3,
            driverPhone: '01115556677'),
        caveat: true);
    await shot(
        'tracking_loc_stopped',
        const TrackingHeader(
            hasLocation: true,
            stale: true,
            stopped: true,
            driverPhone: '01115556677'),
        caveat: true);

    // The narrowest phone the app supports: does the long sentence hold?
    await shot(
        'tracking_loc_never_shared_320',
        const TrackingHeader(
            hasLocation: false, stale: true, driverPhone: '01115556677'),
        width: 320);
    await shot(
        'tracking_loc_stopped_320',
        const TrackingHeader(
            hasLocation: true,
            stale: true,
            stopped: true,
            driverPhone: '01115556677'),
        caveat: true,
        width: 320);
  });
}
