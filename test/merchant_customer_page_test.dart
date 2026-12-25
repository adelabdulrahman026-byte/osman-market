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

  // The offer that was in the order chat has to be in this conversation too,
  // as the card it is: the sold-out item, each alternative with its price, and
  // the customer's answer once he has given one. Before the timeline carried
  // the message's real kind, payload and line id, this arrived as one sentence
  // and the alternatives were gone.
  testWidgets('the substitution card draws in the conversation, answered',
      (tester) async {
    final cardRows = <Map<String, dynamic>>[
      {
        'message_id': 'card-1',
        'sender_role': 'merchant',
        'source': 'order',
        'kind': 'substitute_offer',
        'body': 'المنتج «شاي العروسة 250 جم» مش متوفر — المتجر بيقترح بديل',
        'order_code': 'OSM-1020',
        'line_id': 'line-1',
        'payload': {
          'product_name': 'شاي العروسة 250 جم',
          'options': [
            {'product_id': 'p-a', 'name': 'شاي تاني', 'price': 18},
          ],
        },
        'created_at': now.subtract(const Duration(minutes: 30)).toIso8601String(),
      },
      {
        'message_id': 'ans-1',
        'sender_role': 'customer',
        'source': 'order',
        'kind': 'substitute_answer',
        'body': 'اخترت «شاي تاني»',
        'order_code': 'OSM-1020',
        'line_id': 'line-1',
        'created_at': now.subtract(const Duration(minutes: 20)).toIso8601String(),
      },
    ];

    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MerchantCustomerPage(
          customerKey: 'c:c903c4bd',
          customerName: 'abo',
          debugRows: cardRows,
          debugThreadId: 'thread-1',
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    // The card itself, not a paragraph about it, and it is closed: the answer
    // he gave is on it instead of the alternatives.
    expect(find.textContaining('مش متوفر'), findsOneWidget);
    expect(find.textContaining('تم الرد'), findsOneWidget);
    // The answer is on the card and as the message it is: both, the same way
    // the order chat shows them.
    expect(find.textContaining('اخترت «شاي تاني»'), findsWidgets);
    // The shop never answers the offer on the customer's behalf.
    expect(find.text('موافق'), findsNothing);
    expect(find.text('مش عايزه'), findsNothing);
  });

  testWidgets('an offer still waiting shows its alternatives and no buttons',
      (tester) async {
    final pendingRows = <Map<String, dynamic>>[
      {
        'message_id': 'card-2',
        'sender_role': 'merchant',
        'source': 'order',
        'kind': 'substitute_offer',
        'body': 'المنتج «شاي العروسة 250 جم» مش متوفر — المتجر بيقترح بديل',
        'order_code': 'OSM-1020',
        'line_id': 'line-2',
        'payload': {
          'product_name': 'شاي العروسة 250 جم',
          'options': [
            {'product_id': 'p-a', 'name': 'شاي تاني', 'price': 18},
          ],
        },
        'created_at': now.subtract(const Duration(minutes: 30)).toIso8601String(),
      },
    ];

    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MerchantCustomerPage(
          customerKey: 'c:c903c4bd',
          customerName: 'abo',
          debugRows: pendingRows,
          debugThreadId: 'thread-1',
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('مش متوفر'), findsOneWidget);
    expect(find.text('«شاي تاني»'), findsOneWidget);
    expect(find.text('موافق'), findsNothing);
    expect(find.textContaining('تم الرد'), findsNothing);
  });

  testWidgets('the first answer opens the conversation instead of dead-ending',
      (tester) async {
    final opened = <String>[];
    final sent = <String>[];
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MerchantCustomerPage(
          customerKey: 'c:c903c4bd',
          customerName: 'abo',
          debugRows: rows,
          debugOpenThread: (customerId) async {
            opened.add(customerId);
            return 'thread-9';
          },
          debugReply: (threadId, body) async {
            sent.add('$threadId|$body');
            return 'message-1';
          },
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    // A customer who has only ever written on orders still gets a reply box.
    expect(find.text('رد على العميل…'), findsOneWidget);
    expect(find.text('العميل ده معروف برقمه بس، مفيش محادثة تتفتح.'), findsNothing);

    await tester.enterText(find.byType(TextField), 'تمام يا فندم');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump(const Duration(milliseconds: 300));

    // The conversation is opened for that customer first, and the answer goes
    // into the thread the server handed back.
    expect(opened, ['c903c4bd']);
    expect(sent, ['thread-9|تمام يا فندم']);
  });

  testWidgets('a customer known only by number says so instead of a dead box',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(isMerchant: true),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MerchantCustomerPage(
          customerKey: 'p:01091234567',
          customerName: '01091234567',
          debugRows: rows,
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('العميل ده معروف برقمه بس، مفيش محادثة تتفتح.'), findsOneWidget);
    expect(find.text('رد على العميل…'), findsNothing);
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
