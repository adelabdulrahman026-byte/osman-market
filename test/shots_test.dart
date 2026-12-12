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
import 'package:osman_market/pages/app_shell.dart';
import 'package:osman_market/pages/auth_page.dart';
import 'package:osman_market/pages/cart_page.dart';
import 'package:osman_market/widgets/customer_account_dialog.dart';
import 'package:osman_market/pages/product_page.dart';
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
  // Decode every Image widget's bytes inside runAsync, otherwise the fake
  // async zone never completes the codec future and assets paint blank.
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final w = e.widget as Image;
      try {
        await precacheImage(w.image, e);
      } catch (_) {}
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
  // Pre-caching the pictures starts flutter_cache_manager's 10s
  // housekeeping timer; let it fire so the binding is not left with a
  // pending timer at teardown.
  await tester.pump(const Duration(seconds: 11));
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 2.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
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
  testWidgets('shots', (tester) async {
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
    final miro = products.firstWhere((p) => p.name.contains('ميرو'));
    final other = products.firstWhere((p) => p.name.contains('بامبرز'));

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

    await tester.pumpWidget(app(const AuthPage()));
    await tester.settleFor(600);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.settleFor(1200);
    await snap(tester, 'p0_login');
    await tester.pumpWidget(app(const CustomerAccountDialog(reset: false)));
    await tester.settleFor(900);
    await snap(tester, 'p6_signup');
    await tester.pumpWidget(app(ProductPage(product: miro)));
    await tester.settleFor(1500);
    await snap(tester, 'p1_product_miro');

    await tester.pumpWidget(app(const AppShell()));
    await tester.settleFor(2500);
    await snap(tester, 'p3_home');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -620));
    await tester.settleFor(900);
    await snap(tester, 'p3b_home_scrolled');
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -620));
    await tester.settleFor(900);
    await snap(tester, 'p3c_home_more');

    state.increment(miro);
    state.increment(other);
    state.selectTab(2);
    await tester.settleFor(1500);
    await tester.drag(find.byType(CartPage), const Offset(0, -300));
    await tester.settleFor(700);
    await snap(tester, 'p4_cart');
    state.selectTab(4);
    await tester.settleFor(1500);
    await snap(tester, 'p5_account');
    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}
