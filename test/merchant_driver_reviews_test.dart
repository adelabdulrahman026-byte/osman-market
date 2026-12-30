import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:osman_market/core/theme.dart';
import 'package:osman_market/delivery/driver_approval.dart';
import 'package:osman_market/merchant/batches/driver_reviews_tab.dart';

import 'pump_helper.dart';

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
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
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
    File('/tmp/preview/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  test('owner sends the reviewed version and rejection requires a reason', () {
    expect(
      driverReviewParams(driverId: 'd1', status: 'approved', papersVersion: 7),
      {
        'p_driver_id': 'd1',
        'p_status': 'approved',
        'p_reason': null,
        'p_expected_papers_version': 7,
      },
    );
    expect(
      () => driverReviewParams(
        driverId: 'd1',
        status: 'rejected',
        papersVersion: 7,
        reason: ' ',
      ),
      throwsArgumentError,
    );
    expect(
      driverReviewParams(
        driverId: 'd1',
        status: 'rejected',
        papersVersion: 7,
        reason: ' الصورة مش واضحة ',
      )['p_reason'],
      'الصورة مش واضحة',
    );
  });

  test('approved, pending, rejected and suspended are distinguished', () {
    expect(
      approvalMessageFor({'status': 'approved', 'can_take_work': true}),
      isNull,
    );
    expect(
      approvalMessageFor({'status': 'pending', 'can_take_work': false}),
      driverPendingApprovalMessage,
    );
    expect(
      approvalMessageFor({
        'status': 'rejected',
        'can_take_work': false,
        'reason': 'الصورة ناقصة',
      }),
      'التاجر رفض اعتماد حسابك: الصورة ناقصة',
    );
    expect(
      approvalMessageFor({
        'status': 'approved',
        'can_take_work': false,
        'suspended': true,
      }),
      'التاجر موقف حسابك عن الشغل دلوقتي.',
    );
  });

  testWidgets('shows accounts awaiting review, approved and rejected', (
    tester,
  ) async {
    await tester.runAsync(_fonts);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(isMerchant: true),
        builder: (_, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: Scaffold(
          appBar: AppBar(title: const Text('اعتماد الحسابات')),
          body: DriverReviewsTab(
            loadReview: (id) async => {
              'driver': {
                'id': id,
                'status': 'pending',
                'name': 'أحمد سيد',
                'phone': '01000000000',
              },
              'vehicle': {
                'vehicle_type': 'motorcycle',
                'model': 'موديل تجريبي',
                'plate_number': 'لوحة تجريبية',
                'chassis_number': 'بيانات تجريبية',
              },
              'papers': {
                'licence_expiry': '2027-04-12',
                'moto_licence_expiry': '2027-05-12',
                'insurance_expiry': '2027-06-12',
              },
              'papers_version': 7,
              'documents': [
                for (final kind in [
                  'photo',
                  'licence',
                  'moto_licence',
                  'insurance',
                ])
                  {
                    'id': kind,
                    'kind': kind,
                    'storage_path': '$id/$kind.png',
                    'status': 'pending',
                    'uploaded_at': '2026-12-15',
                  },
              ],
            },
            loadDrivers: () async => [
              {'driver_id': 'a', 'name': 'أحمد سيد', 'status': 'pending'},
              {'driver_id': 'b', 'name': 'محمود محمد', 'status': 'approved'},
              {'driver_id': 'c', 'name': 'محمد علي', 'status': 'rejected'},
            ],
          ),
        ),
      ),
    );
    await tester.settleFor(450);
    for (final label in ['مستني المراجعة', 'معتمد', 'مرفوض']) {
      expect(find.text(label), findsOneWidget);
    }
    await _snap(tester, 'merchant_driver_reviews');
    await tester.tap(find.text('أحمد سيد'));
    await tester.settleFor(500);
    // The list is lazy: only the rows on screen are built, and the screen now
    // lists the captain's selfie angles and ID as well.
    expect(find.text('افتح الصورة وراجعها'), findsAtLeastNWidgets(2));
    final approve = find.widgetWithText(FilledButton, 'اعتمد الحساب');
    await tester.scrollUntilVisible(approve, 220,
        scrollable: find.byType(Scrollable).first);
    await tester.settleFor(200);
    expect(tester.widget<FilledButton>(approve).enabled, isFalse);
    expect(find.text('البطاقة من الوش'), findsOneWidget);
    await _snap(tester, 'merchant_driver_review_detail');
  });
}
