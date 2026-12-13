// Shoots the signed-out tabs at phone width so the pixels can be checked, not
// just the widget tree.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/app_shell.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pump_helper.dart';

Future<void> _fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final l = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    l.addFont(f('assets/fonts/Tajawal-$w.ttf'));
  }
  await l.load();
  final m = FontLoader('MaterialIcons')
    ..addFont(f(
        '/home/sandbox/work/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'));
  await m.load();
}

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
  testWidgets('signed-out tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(_fonts);

    final state = AppState();
    state.phase = AppPhase.ready;
    Widget app() => AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            builder: (c, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
            home: const AppShell(),
          ),
        );

    await tester.pumpWidget(app());
    await tester.settleFor(600);
    state.selectTab(3);
    await tester.settleFor(800);
    await _snap(tester, 'privacy_orders_signed_out');
    state.selectTab(4);
    await tester.settleFor(800);
    await _snap(tester, 'privacy_account_signed_out');

    // Same phone, signed in: the account page comes back with the membership
    // code, so the gate hides data and not the feature.
    state.profile = UserProfile(
      name: 'عثمان محمد',
      phone: '01000000000',
      points: 120,
      whatsappVerified: true,
    );
    await tester.pumpWidget(app());
    // The state notifies through a tab change, the way the app does.
    state.selectTab(3);
    await tester.settleFor(400);
    state.selectTab(4);
    await tester.settleFor(900);
    await _snap(tester, 'privacy_account_signed_in');

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor(200);
  });
}
