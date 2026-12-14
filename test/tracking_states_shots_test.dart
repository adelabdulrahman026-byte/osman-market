// The three honest states of the order headline, shot from the real page:
// no captain, a captain at the counter, and on the way.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/order_detail_page.dart';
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

Order _order({
  required String id,
  required OrderStatus status,
  String driverName = '',
  DateTime? dispatchedAt,
}) =>
    Order(
      id: id,
      code: 'OSM-1014',
      lines: const [],
      subtotal: 100,
      deliveryFee: 18,
      discount: 0,
      total: 118,
      paymentState: PaymentState.captured,
      paymentMethod: PaymentMethod.cash,
      status: status,
      createdAt: DateTime(2026, 12, 14, 17, 10),
      address: demoAddress.copyWith(receiver: 'منى الحسيني', phone: '01115556677'),
      zoneName: 'سموحة',
      etaMinutes: 25,
      driverName: driverName,
      driverPhone: driverName.isEmpty ? '' : '01115556677',
      dispatchedAt: dispatchedAt,
    );

void main() {
  testWidgets('the three states of the tracking headline', (tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(loadShotFonts);

    final state = AppState();
    state.phase = AppPhase.ready;
    state.orders.addAll([
      _order(id: 'o-none', status: OrderStatus.preparing),
      _order(
          id: 'o-claimed',
          status: OrderStatus.onTheWay,
          driverName: 'أحمد سامي'),
      _order(
          id: 'o-moving',
          status: OrderStatus.onTheWay,
          driverName: 'أحمد سامي',
          dispatchedAt: DateTime(2026, 12, 14, 17, 30)),
    ]);

    for (final id in ['o-none', 'o-claimed', 'o-moving']) {
      await tester.pumpWidget(AppScope(
        state: state,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          builder: (c, child) =>
              Directionality(textDirection: TextDirection.rtl, child: child!),
          home: OrderDetailPage(orderId: id),
        ),
      ));
      await tester.settleFor(700);
      await _snap(tester, 'tracking_state_$id');
    }
    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor(200);
  });
}
