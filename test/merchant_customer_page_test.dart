import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_customer_page.dart';
import 'package:osman_market/merchant/merchant_inbox_page.dart';


/// One customer's conversation, with bundled rows: the general chat, an order
/// chat and a complaint in one list, the order number on the message, and the
/// reply box underneath.
void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));

  final now = DateTime(2026, 12, 24, 18, 10);

  final rows = <Map<String, dynamic>>[
    {
      'sender_role': 'customer',
      'source': 'order',
      'kind': 'text',
      'body': 'الأوردر اتأخر',
      'order_code': '0106-OSM',
      'created_at': now.subtract(const Duration(minutes: 120)).toIso8601String(),
    },
    {
      'sender_role': 'merchant',
      'source': 'order',
      'kind': 'text',
      'body': 'جاهز حالاً يا فندم',
      'order_code': '0106-OSM',
      'created_at': now.subtract(const Duration(minutes: 110)).toIso8601String(),
    },
    {
      'sender_role': 'complaint',
      'source': 'complaint',
      'kind': 'text',
      'body': 'الأوردر اتأخر — المندوب وحش',
      'order_code': '0106-OSM',
      'created_at': now.subtract(const Duration(minutes: 100)).toIso8601String(),
    },
    {
      'sender_role': 'customer',
      'source': 'ask',
      'kind': 'text',
      'body': 'الطلب وصل ناقص',
      'order_code': '',
      'created_at': now.subtract(const Duration(minutes: 40)).toIso8601String(),
    },
    {
      'sender_role': 'customer',
      'source': 'ask',
      'kind': 'voice',
      'body': '',
      'duration_ms': 30000,
      'media_path': 'chat-media/v.m4a',
      'created_at': now.subtract(const Duration(minutes: 30)).toIso8601String(),
    },
    {
      'sender_role': 'customer',
      'source': 'ask',
      'kind': 'product',
      'body': '',
      'product_id': 'p1',
      'created_at': now.subtract(const Duration(minutes: 20)).toIso8601String(),
    },
  ];

  testWidgets('one conversation: order chat, complaint and general chat in order',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MerchantCustomerPage(
          customerKey: 'c:c903c4bd',
          customerName: 'abo',
          debugRows: rows,
          debugThreadId: 'thread-1',
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('abo'), findsOneWidget);
    expect(find.text('طلب 0106-OSM'), findsNWidgets(3));
    expect(find.textContaining('الأوردر اتأخر'), findsWidgets);
    expect(find.textContaining('الطلب وصل ناقص'), findsOneWidget);
    expect(find.text('رد على العميل…'), findsOneWidget);

  });

  testWidgets('the inbox row shows one customer and a message preview',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MerchantInboxPage(
          debugRows: [
            {
              'customer_key': 'c:c903c4bd',
              'customer_name': 'abo',
              'last_body': 'الطلب وصل ناقص',
              'last_kind': 'text',
              'last_role': 'customer',
              'orders_count': 3,
              'complaint_count': 2,
              'unread_count': 2,
            },
            {
              'customer_key': 'c:1111',
              'customer_name': 'عميل',
              'last_body': '',
              'last_kind': 'voice',
              'last_role': 'customer',
              'orders_count': 0,
              'complaint_count': 1,
              'unread_count': 0,
            },
          ],
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    // One row for abo, and the line under his name says it is a message.
    expect(find.text('abo'), findsOneWidget);
    expect(find.textContaining('رسالة · الطلب وصل ناقص'), findsOneWidget);
    expect(find.textContaining('رسالة · فويس نوت'), findsOneWidget);
  });
}
