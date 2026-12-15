// «فيه حاجة ناقصة؟ بلّغ الفرع قبل ما تمشي» was a line that drew and did
// nothing. It is now the branch's own number, dialed from store.phone, which
// every order already carries.
//
// The tap is proved against a fake dialer installed on the plugin's own
// channel: the line is a control that opens it, it says so when the dialer
// refuses or never answers, and it is not drawn at all when the order carries
// no number.
//
// Every value here is a fixture: invented shop, code and number.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/delivery_pickup_page.dart';
import 'package:osman_market/delivery/state.dart';

DeliveryJob _job({required String storePhone}) => DeliveryJob(
      id: 'order-1',
      code: 'OSM-1001',
      status: 'onTheWay',
      total: 178,
      paymentMethod: 'cash',
      paymentState: 'none',
      zone: 'سموحة',
      address: const {'details': '14 شارع فوزي معاذ'},
      note: '',
      createdAt: DateTime(2026, 12, 15, 12),
      customerName: 'أحمد سامي',
      customerPhone: '01001234567',
      storeName: 'عثمان ماركت',
      storePhone: storePhone,
      lines: [
        DeliveryLine(
            id: 'l1',
            name: 'طماطم بلدي',
            emoji: '🍅',
            unit: 'كيلو',
            price: 18,
            quantity: 2,
            barcode: ''),
      ],
    );

const _line = 'فيه حاجة ناقصة؟ بلّغ الفرع قبل ما تمشي';

Future<void> _pumpPickup(WidgetTester tester, DeliveryJob job) async {
  DeliveryState.instance.mine = [job];
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
      const MaterialApp(home: DeliveryPickupPage(jobId: 'order-1')));
}

/// A dialer that answers at once, installed on the plugin's own channel.
///
/// The real plugin has no platform implementation under `flutter test`, so
/// `launchUrl` never returns, the failure path is never reached, and a tap
/// proves nothing either way. This stands in for the phone's dialer: [opens]
/// is what the dialer reports back.
void _installDialer(WidgetTester tester, {required bool opens}) {
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    if (call.method == 'launch') return opens;
    if (call.method == 'canLaunch') return opens;
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

/// A dialer that never answers: the app must stop waiting and say so.
void _installHungDialer(WidgetTester tester) {
  const channel = MethodChannel('plugins.flutter.io/url_launcher');
  final messenger = tester.binding.defaultBinaryMessenger;
  final never = Completer<bool>();
  messenger.setMockMethodCallHandler(channel, (call) async {
    if (call.method == 'launch') return never.future;
    return null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}

void main() {
  tearDown(() => DeliveryState.instance.mine = []);

  testWidgets('the branch line dials the number the order carries',
      (tester) async {
    _installDialer(tester, opens: true);
    await _pumpPickup(tester, _job(storePhone: '01000000000'));

    expect(find.text(_line), findsOneWidget);
    expect(find.text('01000000000'), findsOneWidget);

    await tester.tap(find.text(_line));
    await tester.pumpAndSettle();

    // The dialer opened, so the page does not claim it failed.
    expect(find.textContaining('مقدرناش نفتح الاتصال'), findsNothing);
  });

  testWidgets('a dialer that does not open says so, with the number',
      (tester) async {
    _installDialer(tester, opens: false);
    await _pumpPickup(tester, _job(storePhone: '01000000000'));

    await tester.tap(find.text(_line));
    await tester.pumpAndSettle();

    expect(find.textContaining('مقدرناش نفتح الاتصال'), findsOneWidget);
    expect(find.textContaining('01000000000'), findsWidgets);
  });

  testWidgets('with no number on the order the line is not drawn',
      (tester) async {
    await _pumpPickup(tester, _job(storePhone: ''));

    expect(find.text(_line), findsNothing);
    expect(find.textContaining('بلّغ الفرع'), findsNothing);
  });

  testWidgets('a dialer that never answers times out into the failure line',
      (tester) async {
    _installHungDialer(tester);
    await _pumpPickup(tester, _job(storePhone: '01000000000'));

    await tester.tap(find.text(_line));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.textContaining('مقدرناش نفتح الاتصال'), findsOneWidget);
  });
}
