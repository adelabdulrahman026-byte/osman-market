import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_orders_page.dart';
import 'package:osman_market/merchant/state.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/storage_service.dart';

import 'pump_helper.dart';

/// The per-order prep countdown, as the merchant sees it: the labelled chip in
/// the details pane and the compact clock on the list tiles, in three states
/// (fresh, urgent, late) at the same moment.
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
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 2.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Order _aged(MerchantState state, int id, OrderStatus status, Duration age) {
  final d = state.demoOrder(id, status);
  return Order(
    id: d.id,
    code: d.code,
    lines: d.lines,
    subtotal: d.subtotal,
    deliveryFee: d.deliveryFee,
    discount: d.discount,
    total: d.total,
    paymentMethod: d.paymentMethod,
    paymentState: d.paymentState,
    status: status,
    createdAt: DateTime.now().subtract(age),
    address: d.address,
    zoneName: d.zoneName,
    etaMinutes: d.etaMinutes,
  );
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

  testWidgets('prep countdown on the order list and the details pane',
      (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    state.authReady = true;
    state.isLoading = false;
    state.prepMinutes = 20;
    state.orders
      ..clear()
      ..addAll([
        _aged(state, 1, OrderStatus.awaitingMerchant, const Duration(minutes: 4)),
        _aged(state, 2, OrderStatus.preparing, const Duration(minutes: 17)),
        _aged(state, 3, OrderStatus.confirmed, const Duration(minutes: 30)),
      ]);
    state.notifyForTest();

    Widget app(Widget home) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(isMerchant: true),
          builder: (c, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: home,
        );

    // A real narrow phone: 390 logical pixels wide.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(700);
    await _snap(tester, 'm_prep_timer_list');

    // Wide: the same list beside the details pane, which carries the label.
    tester.view.physicalSize = const Size(900, 900);
    await tester.pumpWidget(app(const MerchantOrdersPage()));
    await tester.settleFor(700);
    await _snap(tester, 'm_prep_timer_split');
  });
}
