import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/checkout_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'pump_helper.dart';

/// The icon font that ships with the Flutter SDK. The SDK is not always at
/// $HOME/work/flutter (a CI runner installs it elsewhere), so look in the
/// places it actually lands and fall back to no icon font rather than failing.
String _materialIconsPath() {
  const rel =
      'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final roots = <String?>[
    Platform.environment['FLUTTER_ROOT'],
    Platform.environment['HOME'] == null
        ? null
        : '${Platform.environment['HOME']}/work/flutter',
  ];
  for (final root in roots) {
    if (root == null || root.isEmpty) continue;
    final candidate = File('$root/$rel');
    if (candidate.existsSync()) return candidate.path;
  }
  final exe = Platform.resolvedExecutable;
  final fromExe = File('${File(exe).parent.parent.path}/$rel');
  if (fromExe.existsSync()) return fromExe.path;
  return '';
}

Future<void> fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final one = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    one.addFont(f('assets/fonts/Tajawal-$w.ttf'));
  }
  await one.load();
  final iconPath = _materialIconsPath();
  if (iconPath.isNotEmpty) {
    final m = FontLoader('MaterialIcons')..addFont(f(iconPath));
    await m.load();
  }
}

Future<void> snap(WidgetTester tester, String name) async {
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
    File('/tmp/preview/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

Address _addr(String id, String label, String details, String zone, double lat,
        double lng) =>
    Address(
      id: id,
      label: label,
      details: details,
      zoneName: zone,
      receiver: 'عثمان محمد',
      phone: '01000000000',
      hasPin: true,
      lat: lat,
      lng: lng,
    );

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

  testWidgets('checkout shots', (tester) async {
    await tester.runAsync(fonts);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final rows = (jsonDecode(File('test/_rows.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final products = [for (final r in rows) productFromRow(r)];

    final state = AppState();
    state.phase = AppPhase.ready;
    state.setServerProductsForTest(products);
    state.increment(products.first);
    state.increment(products.last);

    state.updateAddress(_addr('a1', 'البيت', '١٢ شارع ٩، المعادي، الدور الرابع',
        'المعادي', 29.9602, 31.2569));
    state.updateAddress(_addr('a2', 'الشغل', '٤٥ شارع مصطفى النحاس، مدينة نصر',
        'مدينة نصر', 30.0511, 31.3656));
    // The receiver on the current address holds a phone number, which is what
    // used to be printed where the street belongs.
    state.savedAddresses[0] = Address(
      id: 'a1',
      label: 'البيت',
      details: '١٢ شارع ٩، المعادي، الدور الرابع',
      zoneName: 'المعادي',
      receiver: '1234567890123',
      phone: '01000000000',
      hasPin: true,
      lat: 29.9602,
      lng: 31.2569,
    );
    state.address = state.savedAddresses[0];

    Widget app(Widget home) => AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            builder: (c, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
            home: home,
          ),
        );

    await tester.pumpWidget(app(const CheckoutPage()));
    await tester.settleFor(1500);
    await snap(tester, 'co_address');

    await tester.tap(find.text('تغيير').first);
    await tester.settleFor(900);
    await snap(tester, 'co_address_sheet');

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();

    // No saved address at all: the row must invite the customer to add one.
    final empty = AppState();
    empty.phase = AppPhase.ready;
    empty.setServerProductsForTest(products);
    empty.increment(products.first);
    empty.savedAddresses.clear();
    empty.address = empty.address.copyWith(id: '', hasPin: false);
    await tester.pumpWidget(AppScope(
      state: empty,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const CheckoutPage(),
      ),
    ));
    await tester.settleFor(1200);
    await snap(tester, 'co_address_empty');
    empty.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}
