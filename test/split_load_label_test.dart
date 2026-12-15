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
import 'package:osman_market/delivery/delivery_order_detail_page.dart';

/// A big order can travel in more than one load. These tests pin the two
/// things a captain must never get wrong: which load is his, and what is on it.

DeliveryLine _line(String id, String name, int quantity) => DeliveryLine(
      id: id,
      name: name,
      emoji: '🛒',
      unit: '',
      price: 10,
      quantity: quantity,
      barcode: '',
    );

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

  test('parses the split block and keeps only this driver\'s load', () {
    final split = OrderSplit.fromJson({
      'of': 3,
      'slot': 2,
      'line_ids': ['b', 'c'],
    });
    final lines = [_line('a', 'مياه', 1), _line('b', 'جبن', 2), _line('c', 'عيش', 3)];

    expect(split.of, 3);
    expect(split.slot, 2);
    expect(split.hasLoad, isTrue);
    expect(split.loadOf(lines).map((l) => l.id), ['b', 'c']);
  });

  test('claims no load when the server has not placed this driver on one', () {
    final split = OrderSplit.fromJson({
      'of': 2,
      'slot': null,
      'line_ids': <String>[],
    });
    final lines = [_line('a', 'مياه', 1), _line('b', 'جبن', 2)];

    expect(split.hasLoad, isFalse);
    // Nothing disappears: he still sees the whole order.
    expect(split.loadOf(lines).length, 2);
  });

  test('an order that is not split carries no split block', () {
    final job = DeliveryJob.fromRow({
      'id': 'o-1',
      'code': 'OSM-1',
      'status': 'preparing',
      'total': 100.0,
      'lines': [
        {'id': 'a', 'name': 'مياه', 'quantity': 1, 'price': 10},
      ],
    });

    expect(job.split, isNull);
    expect(job.lines.length, 1);
  });

  testWidgets('offer card says which load it is', (tester) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(390, 560);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final job = DeliveryJob.fromRow({
      'id': 'demo-offer',
      'code': 'OSM-1042',
      'status': 'preparing',
      'total': 235.0,
      'zone': 'سموحة',
      'created_at': DateTime.now().toIso8601String(),
      'split': {
        'of': 3,
        'slot': 2,
        'line_ids': ['a', 'b'],
      },
      'lines': [
        {'id': 'a', 'name': 'مياه', 'quantity': 2, 'price': 11},
        {'id': 'b', 'name': 'جبن', 'quantity': 1, 'price': 60},
      ],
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
    await _snap(tester, 'offer-card-split');

    expect(find.textContaining('حملة 2 من 3'), findsOneWidget);
    expect(find.textContaining('صنفين عليك'), findsOneWidget);
  });

  testWidgets('order detail shows the load and only its items', (tester) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final job = DeliveryJob.fromRow({
      'id': 'detail-split',
      'code': 'OSM-1044',
      'status': 'preparing',
      'total': 235.0,
      'zone': 'سموحة',
      'created_at': DateTime.now().toIso8601String(),
      'split': {'of': 3, 'slot': 2, 'line_ids': ['b']},
      'lines': [
        {'id': 'a', 'name': 'مياه ايلانو 1.5 لتر', 'quantity': 2, 'price': 11},
        {'id': 'b', 'name': 'جبن رومي', 'quantity': 1, 'price': 60},
        {'id': 'c', 'name': 'عيش فينو', 'quantity': 3, 'price': 5},
      ],
    });
    DeliveryState.instance.mine = [job];

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(isMerchant: false),
      builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink()),
      home: const DeliveryOrderDetailPage(jobId: 'detail-split'),
    ));
    await _snap(tester, 'order-detail-split');

    expect(find.textContaining('دي الحملة 2'), findsOneWidget);
    expect(find.textContaining('اللي عليك صنف واحد'), findsOneWidget);
  });

  testWidgets('a load with no slot yet does not invent one', (tester) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(390, 560);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final job = DeliveryJob.fromRow({
      'id': 'demo-offer-2',
      'code': 'OSM-1043',
      'status': 'preparing',
      'total': 235.0,
      'zone': 'سموحة',
      'created_at': DateTime.now().toIso8601String(),
      'split': {'of': 2, 'slot': null, 'line_ids': <String>[]},
      'lines': [
        {'id': 'a', 'name': 'مياه', 'quantity': 2, 'price': 11},
      ],
    });
    final offer = DriverOffer(
      id: 'offer-2',
      orderId: 'demo-offer-2',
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

    expect(find.textContaining('متقسمة على 2 كباتن'), findsOneWidget);
    expect(find.textContaining('حملة'), findsNothing);
  });
}
