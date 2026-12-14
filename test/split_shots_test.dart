// The cart totals with a split active, so the fee line and the explanation are
// judged as pixels.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/cart_page.dart';
import 'package:osman_market/services/split_service.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

void main() {
  testWidgets('cart totals with two drivers', (tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(loadShotFonts);

    final rows = (jsonDecode(File('test/_rows.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final products = [for (final row in rows) productFromRow(row)];
    final state = AppState();
    state.phase = AppPhase.ready;
    state.setServerProductsForTest(products);
    state.zone = const Zone(
        id: 'z', name: 'سموحة', city: 'الإسكندرية', emoji: '📍',
        lat: 31.2, lng: 29.9, radiusKm: 3, votes: 0, deliveryFee: 20);
    for (var i = 0; i < 3; i++) {
      state.increment(products.first);
    }
    state.setSplitForTest(
      const SplitSettings(
        enabled: true,
        capacityGrams: {'motorcycle': 30000, 'bicycle': 10000},
        defaultVehicle: 'motorcycle',
      ),
      {for (final product in products) product.categoryId: 12000},
    );

    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const CartPage(),
      ),
    ));
    await tester.settleFor(800);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -600));
    await tester.settleFor(600);
    await _snap(tester, 'cart_split_two_drivers');

    // Four drivers on the narrowest phone: the sentence has to wrap, not clip.
    tester.view.physicalSize = const Size(360, 780);
    state.setSplitForTest(
      const SplitSettings(
        enabled: true,
        capacityGrams: {'motorcycle': 30000, 'bicycle': 10000},
        defaultVehicle: 'motorcycle',
      ),
      {for (final product in products) product.categoryId: 30000},
    );
    for (var i = 0; i < 3; i++) {
      state.increment(products.first);
    }
    await tester.pump();
    await tester.settleFor(600);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -600));
    await tester.settleFor(600);
    await _snap(tester, 'cart_split_four_drivers_narrow');
    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor(200);
  });
}
