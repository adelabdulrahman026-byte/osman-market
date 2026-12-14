import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/delivery/offer_card.dart';
import 'package:osman_market/delivery/state.dart';

/// Renders the offer card as the driver sees it, so the look can be judged
/// before it goes on a phone. Same harness as the other *_shots tests.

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

  testWidgets('offer card', (tester) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(390, 500);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final job = DeliveryJob.fromRow({
      'id': 'demo-offer',
      'code': 'OSM-1042',
      'status': 'preparing',
      'total': 235.0,
      'zone': 'سموحة',
      'created_at': DateTime.now().toIso8601String(),
    });
    final offer = DriverOffer(
      id: 'offer-1',
      orderId: 'demo-offer',
      expiresAt: DateTime.now().add(const Duration(seconds: 42)),
      job: job,
    );

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(isMerchant: false),
      builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink()),
      home: Scaffold(
        backgroundColor: kBg,
        body: Align(
          alignment: Alignment.topCenter,
          child: DriverOfferCard(offer: offer),
        ),
      ),
    ));
    await _snap(tester, 'offer-card');
  });
}
