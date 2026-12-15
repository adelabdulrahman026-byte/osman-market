// The three problem buttons were drawn and did nothing: the sheet called
// onProblem only when it was not null, and the home page pushed the trip screen
// with job: only, so it was null on every real trip. These tests hold the fix:
// each button writes one row, a second tap cannot write a second, and a failure
// says so in red instead of looking like a success.
//
// Every value below is a fixture. No real order, customer, number or amount is
// in this file, and nothing here touches the network: the write goes through a
// fake transport.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/delivery_trip_sheet.dart';
import 'package:osman_market/delivery/state.dart';

/// Fixture order: cash 178 on a fake code, invented customer and number.
DeliveryJob _job({String customerPhone = '01001234567'}) => DeliveryJob(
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
      customerPhone: customerPhone,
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

const _labels = ['العميل مش بيرد', 'العنوان غلط', 'مش لاقي المكان'];

Future<void> _pumpSheet(
  WidgetTester tester, {
  Future<String?> Function(String problem)? onProblem,
  DeliveryJob? job,
  Key? key,
}) async {
  tester.view.physicalSize = const Size(1000, 2200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: DeliveryTripSheet(key: key, job: job ?? _job(), onProblem: onProblem),
      ),
    ),
  ));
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
  testWidgets('each of the three buttons writes one row for its own label',
      (tester) async {
    for (final label in _labels) {
      final sent = <Map<String, dynamic>>[];
      Future<Map<String, dynamic>?> fakeSend(Map<String, dynamic> body) async {
        sent.add(body);
        return {'ok': true};
      }

      await _pumpSheet(
        tester,
        key: ValueKey(label),
        onProblem: (problem) => DeliveryState.instance
            .reportProblem('order-1', problem, send: fakeSend),
      );

      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(sent, [
        {'order_id': 'order-1', 'problem': label}
      ], reason: 'one row for «$label», shaped as the function expects');
    }
  });

  testWidgets('a second tap cannot write a second row', (tester) async {
    var calls = 0;
    await _pumpSheet(tester, onProblem: (problem) async {
      calls++;
      return null;
    });

    await tester.tap(find.text('العنوان غلط'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('الفرع اتبلّغ.'), findsOneWidget);

    // Locked now: the other two buttons are still drawn, but they are inert.
    await tester.tap(find.text('العميل مش بيرد'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('مش لاقي المكان'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('a failed write says the branch was not told, in red',
      (tester) async {
    var calls = 0;
    await _pumpSheet(tester, onProblem: (problem) async {
      calls++;
      return 'مقدرناش نبلّغ الفرع — البلاغ ماوصلش. جرّب تاني.';
    });

    await tester.tap(find.text('مش لاقي المكان'));
    await tester.pumpAndSettle();

    final line = tester.widget<Text>(
        find.text('مقدرناش نبلّغ الفرع — البلاغ ماوصلش. جرّب تاني.'));
    expect(line.style?.color, const Color(0xFFB3352B));
    expect(find.text('الفرع اتبلّغ.'), findsNothing);

    // A failure must leave the buttons alive: he is still standing there.
    await tester.tap(find.text('مش لاقي المكان'));
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  testWidgets('a callback that throws is a failure, not a success',
      (tester) async {
    await _pumpSheet(tester, onProblem: (problem) async {
      throw StateError('offline');
    });

    await tester.tap(find.text('العميل مش بيرد'));
    await tester.pumpAndSettle();

    expect(find.text('الفرع اتبلّغ.'), findsNothing);
    expect(find.textContaining('البلاغ ماوصلش'), findsOneWidget);
  });

  testWidgets('with no callback the section is not drawn at all',
      (tester) async {
    await _pumpSheet(tester);

    expect(find.text('حاجة غلط؟'), findsNothing);
    for (final label in _labels) {
      expect(find.text(label), findsNothing);
    }
  });

  testWidgets('the call button dials the number it prints', (tester) async {
    _installDialer(tester, opens: true);
    await _pumpSheet(tester);

    expect(find.text('01001234567'), findsOneWidget);
    await tester.tap(find.text('01001234567'));
    await tester.pumpAndSettle();

    // The dialer opened, so nothing on the sheet claims it did not, and the
    // number is still on the button.
    expect(find.textContaining('مقدرناش نفتح الاتصال'), findsNothing);
    expect(find.text('01001234567'), findsOneWidget);
  });

  testWidgets('a dialer that does not open says so, with the number',
      (tester) async {
    _installDialer(tester, opens: false);
    await _pumpSheet(tester);

    await tester.tap(find.text('01001234567'));
    await tester.pumpAndSettle();

    expect(find.textContaining('مقدرناش نفتح الاتصال'), findsOneWidget);
    expect(find.textContaining('01001234567'), findsWidgets);
    // Let the snack bar time out, or its timer outlives the test.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('with no customer number no call button is drawn',
      (tester) async {
    await _pumpSheet(tester, job: _job(customerPhone: ''));

    expect(find.byIcon(Icons.call_outlined), findsNothing);
    expect(find.textContaining('رقم العميل'), findsNothing);
  });

  testWidgets('a dialer that never answers times out into the failure line',
      (tester) async {
    _installHungDialer(tester);
    await _pumpSheet(tester);

    await tester.tap(find.text('01001234567'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(find.textContaining('مقدرناش نفتح الاتصال'), findsOneWidget);
    // Let the snack bar time out, or its timer outlives the test.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
