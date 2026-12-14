import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_content_page.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/merchant/store_map_page.dart';
import 'package:osman_market/merchant/store_point.dart';
import 'package:osman_market/services/storage_service.dart';

import 'pump_helper.dart';

/// Renders of the shop point screen: not set yet, placed but not saved, and
/// already set, plus the row at the top of the content page. The real map is a
/// device-only view, so these draw a stand-in surface with the same
/// tap-to-place behaviour; everything else is the real widget.
Future<void> _fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final one = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    one.addFont(f('assets/fonts/Tajawal-$w.ttf'));
  }
  await one.load();
  final roots = <String?>[
    Platform.environment['FLUTTER_ROOT'],
    Platform.environment['HOME'] == null
        ? null
        : '${Platform.environment['HOME']}/work/flutter',
  ];
  for (final root in roots) {
    if (root == null || root.isEmpty) continue;
    final candidate = File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (candidate.existsSync()) {
      final m = FontLoader('MaterialIcons')..addFont(f(candidate.path));
      await m.load();
      break;
    }
  }
}

Future<void> _snap(WidgetTester tester, String name) async {
  Directory('/tmp/preview').createSync(recursive: true);
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final w = e.widget as Image;
      try {
        await precacheImage(w.image, e);
      } catch (_) {}
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 1.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

const _store = StorePoint(id: 'store-1', name: 'عثمان ماركت');

/// A stand-in map surface: blocks, roads, water, and the pin where it was
/// dropped. Tapping it places the pin at the shop's real coordinates.
Widget _fakeMap(
  BuildContext context,
  LatLng? pin,
  void Function(LatLng point) onTap,
  void Function(LatLng point) onDrag,
) =>
    GestureDetector(
      key: const ValueKey('debug-map'),
      onTap: () => onTap(const LatLng(31.21564, 29.95527)),
      // A drag on the pin nudges it a block north east, the way the real
      // draggable circle does on the device map.
      onPanUpdate: (_) => onDrag(const LatLng(31.21629, 29.95601)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _MapStandIn()),
          if (pin != null)
            const Center(
              child: Icon(Icons.place_rounded, color: kRose, size: 44),
            ),
          Positioned(
            left: 12,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: Colors.white70,
              child: const Text(
                'شكل توضيحي للخريطة',
                style: TextStyle(fontSize: 9, color: kMuted),
              ),
            ),
          ),
        ],
      ),
    );

class _MapStandIn extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFEDF2F7);
    canvas.drawRect(Offset.zero & size, bg);
    final water = Paint()..color = const Color(0xFFD6E9F5);
    canvas.drawRect(
        Rect.fromLTWH(0, size.height * 0.72, size.width, size.height * 0.28),
        water);
    final block = Paint()..color = const Color(0xFFE1E8F0);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 3; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(20.0 + col * 110, 40.0 + row * 90, 84, 62),
            const Radius.circular(6),
          ),
          block,
        );
      }
    }
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 9;
    canvas.drawLine(Offset(0, size.height * 0.35),
        Offset(size.width, size.height * 0.35), road);
    canvas.drawLine(Offset(size.width * 0.42, 0),
        Offset(size.width * 0.42, size.height), road);
    canvas.drawLine(Offset(0, size.height * 0.66),
        Offset(size.width, size.height * 0.66), road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => '/tmp',
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  Widget app(Widget home) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(isMerchant: true),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: home,
      );

  testWidgets('shop point not set, then placed, then nudged', (tester) async {
    await tester.runAsync(_fonts);
    MerchantState.instance.store = _store;
    MerchantState.instance.managedZones = [];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const StoreMapPage(debugMapBuilder: _fakeMap)));
    await tester.settleFor(800);
    MerchantState.instance.store = _store;
    await tester.pump();
    await _snap(tester, 'merchant_store_point_empty');

    // Tap the map: the pin lands and the coordinate he is about to save shows.
    await tester.tap(find.byKey(const ValueKey('debug-map')));
    await tester.settleFor(600);
    await _snap(tester, 'merchant_store_point_placed');
    expect(find.textContaining('هيتحفظ: خط العرض 31.21564'), findsOneWidget);
    expect(find.text('احفظ مكان المحل'), findsOneWidget);

    // Drag it a block: the coordinate card follows the pin, it does not wait
    // for the save.
    await tester.drag(find.byKey(const ValueKey('debug-map')),
        const Offset(40, -40));
    await tester.settleFor(400);
    expect(find.textContaining('هيتحفظ: خط العرض 31.21629'), findsOneWidget);
    expect(find.textContaining('31.21564'), findsNothing);
    await _snap(tester, 'merchant_store_point_dragged');
  });

  testWidgets('shop point already set', (tester) async {
    await tester.runAsync(_fonts);
    MerchantState.instance.store = const StorePoint(
      id: 'store-1',
      name: 'عثمان ماركت',
      lat: 31.21564,
      lng: 29.95527,
      address: 'شارع سعد زغلول، العطارين',
    );
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const StoreMapPage(debugMapBuilder: _fakeMap)));
    await tester.settleFor(800);
    await _snap(tester, 'merchant_store_point_set');
    expect(find.text('مكان المحل مش محدد'), findsNothing);
  });

  testWidgets('opens on his own delivery zones', (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    state.store = _store;
    state.managedZones = [
      {'name': 'سيدي جابر', 'lat': 31.2204, 'lng': 29.9425, 'active': true},
      {'name': 'سموحة', 'lat': 31.215, 'lng': 29.94, 'active': true},
      {'name': 'ميامي', 'lat': 31.268, 'lng': 29.999, 'active': true},
      {'name': 'ستانلي', 'lat': 31.234, 'lng': 29.948, 'active': true},
      {'name': 'سبورتينج', 'lat': 31.215, 'lng': 29.931, 'active': true},
    ];
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const StoreMapPage(debugMapBuilder: _fakeMap)));
    await tester.settleFor(800);
    state.store = _store;
    await tester.pump();
    expect(find.textContaining('الخريطة فتحت على وسط مناطق التوصيل بتاعتك'),
        findsOneWidget);
    await _snap(tester, 'merchant_store_point_zones');
  });

  testWidgets('the row at the top of the content page', (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    state.products = [];
    state.offers = [];
    state.banners = [];
    state.categories = [];
    state.store = _store;
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const MerchantContentPage()));
    await tester.settleFor(1200);
    state.store = _store;
    await tester.pump();
    await _snap(tester, 'merchant_content_store_row_unset');
    expect(find.text('مش محدد • كل التوصيل مستني النقطة دي'), findsOneWidget);

    state.store = const StorePoint(
        id: 'store-1', name: 'عثمان ماركت', lat: 31.21564, lng: 29.95527);
    // A fresh tree reads the new value: setting the field directly does not
    // notify listeners the way saving does.
    await tester.pumpWidget(
        app(const MerchantContentPage(key: ValueKey('set'))));
    await tester.settleFor(600);
    await _snap(tester, 'merchant_content_store_row_set');
    expect(find.text('محدد • كل التوصيل بيبدأ من هنا'), findsOneWidget);
  });
}
