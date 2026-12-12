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
import 'package:osman_market/widgets/splash_intro.dart';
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
  // Pre-caching the pictures starts flutter_cache_manager's 10s
  // housekeeping timer; let it fire so the binding is not left with a
  // pending timer at teardown.
  await tester.pump(const Duration(seconds: 11));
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

  testWidgets('status bar inset', (tester) async {
    await tester.runAsync(fonts);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    // A 24 dp status bar and a 12 dp gesture bar, as a real phone reports them.
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 12);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 12);
    addTearDown(tester.view.reset);
    final rows = (jsonDecode(File('test/_rows.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final state = AppState();
    state.phase = AppPhase.ready;
    state.setServerProductsForTest([for (final r in rows) productFromRow(r)]);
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
    await tester.settleFor(2000);
    // What Android draws in that reserved strip: clock on one side, signal,
    // wifi and battery on the other, in the icon brightness the app asked for.
    Widget systemBar(Brightness icons) => SizedBox(
          height: 24,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Text(
                  '9:41',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: icons == Brightness.dark ? Colors.black87 : Colors.white,
                  ),
                ),
                const Spacer(),
                Icon(Icons.signal_cellular_alt_rounded,
                    size: 14,
                    color: icons == Brightness.dark ? Colors.black87 : Colors.white),
                const SizedBox(width: 4),
                Icon(Icons.wifi_rounded,
                    size: 14,
                    color: icons == Brightness.dark ? Colors.black87 : Colors.white),
                const SizedBox(width: 4),
                Container(
                  width: 22,
                  height: 11,
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: icons == Brightness.dark
                            ? Colors.black87
                            : Colors.white,
                        width: 1.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.all(1.4),
                      width: 15,
                      decoration: BoxDecoration(
                        color: icons == Brightness.dark
                            ? Colors.black87
                            : Colors.white,
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    Widget withBar(Widget child, Brightness icons) => Directionality(
          textDirection: TextDirection.rtl,
          child: Stack(children: [
            Positioned.fill(child: child),
            Positioned(top: 0, left: 0, right: 0, child: systemBar(icons)),
          ]),
        );
    await tester.pumpWidget(withBar(
        AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            builder: (c, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
            home: const AppShell(),
          ),
        ),
        Brightness.dark));
    await tester.settleFor(1200);
    await snap(tester, 'status_home');
    await tester.pumpWidget(withBar(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          builder: (c, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: const SplashIntro(),
        ),
        Brightness.light));
    await tester.settleFor(700);
    await snap(tester, 'status_splash');
    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}
