import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/services/review_service.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/pages/product_page.dart';
import 'package:osman_market/pages/app_shell.dart';
import 'dart:convert';
import 'package:osman_market/widgets/home_reviews.dart';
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

  testWidgets('review block', (tester) async {
    await tester.runAsync(fonts);
    tester.view.physicalSize = const Size(390, 560);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final state = AppState();
    state.phase = AppPhase.ready;

    Widget app(Widget child) => AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            builder: (c, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
            home: Scaffold(
              backgroundColor: kBg,
              body: Center(child: child),
            ),
          ),
        );

    await tester.pumpWidget(app(const HomeReviewsStrip()));
    await tester.settleFor(700);
    await snap(tester, 'reviews_zero');

    // Two real reviews on this phone, as a customer would have written them.
    await ReviewService.instance.addReview(
        name: 'سارة',
        stars: 5,
        text: 'الطلب وصل بسرعة والتغليف سليم، تجربة مريحة.');
    await ReviewService.instance.addReview(
        name: 'محمود',
        stars: 4,
        text: 'الأسعار كويسة بالنسبة للسوق، وهطلب تاني.');
    await tester.pumpWidget(app(const HomeReviewsStrip(key: ValueKey('two'))));
    await tester.settleFor(700);
    await snap(tester, 'reviews_list');

    // The product page carries no reviews block at all now.
    final rows = (jsonDecode(File('test/_rows.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final products = [for (final r in rows) productFromRow(r)];
    state.setServerProductsForTest(products);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: ProductPage(product: products.first),
      ),
    ));
    await tester.settleFor(900);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -700));
    await tester.settleFor(600);
    await snap(tester, 'product_no_reviews');

    // The section as it lands on the home screen.
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const AppShell(),
      ),
    ));
    await tester.settleFor(1200);
    await tester.scrollUntilVisible(
        find.text('آراء عملائنا'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.settleFor(500);
    await tester.drag(
        find.byType(CustomScrollView).first, const Offset(0, 120));
    await tester.settleFor(400);
    await snap(tester, 'home_reviews_ctx');

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}
