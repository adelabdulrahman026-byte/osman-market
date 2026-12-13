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

/// The looping new-order sound, as the market sees it: the bar that says it is
/// ringing, and the same screen after «إيقاف الصوت» stops it.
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

  testWidgets('sound bar shows while ringing and clears when stopped',
      (tester) async {
    await tester.runAsync(_fonts);
    final state = MerchantState.instance;
    state.authReady = true;
    state.isLoading = false;
    state.prepMinutes = 20;
    final fresh =
        _aged(state, 1, OrderStatus.awaitingMerchant, const Duration(minutes: 3));
    state.orders
      ..clear()
      ..addAll([
        fresh,
        _aged(state, 2, OrderStatus.preparing, const Duration(minutes: 9)),
      ]);
    state.markRingingForTest([fresh.id]);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(isMerchant: true),
      builder: (c, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const MerchantOrdersPage(),
    ));
    await tester.settleFor(600);

    expect(find.text('إيقاف الصوت'), findsOneWidget);
    await _snap(tester, 'm_sound_ringing');

    await tester.tap(find.text('إيقاف الصوت'));
    await tester.settleFor(500);

    expect(find.text('إيقاف الصوت'), findsNothing);
    expect(MerchantState.instance.alertRinging, isFalse);
    await _snap(tester, 'm_sound_stopped');
  });
}
