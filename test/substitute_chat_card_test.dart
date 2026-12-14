// The substitute card in the order chat, checked against the two real rows the
// market side wrote into the live order_messages table.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/chat/chat_page.dart';
import 'package:osman_market/core/theme.dart';

/// A real substitute_offer row, copied from the live table.
const Map<String, dynamic> _offerRow = {
  "id": "397bdf18-d856-476e-a7bd-2386815d6291",
  "order_id": "e0e7c1a2-0bc4-47b2-bb40-07e88a654c5a",
  "sender_id": "6b677caa-21b8-4cc3-9bad-85482b90276c",
  "sender_role": "merchant",
  "body":
      "المنتج «شاي العروسة 250 جم» مش متوفر — المتجر بيقترح 2 بدائل: «هيرمان مايونيز 236 مل»، «دريم جيلى اناناس 70 جم». اختار واحد منهم أو ارفضهم من التطبيق.",
  "created_at": "2026-12-13T12:12:17.523135+00:00",
  "kind": "substitute_offer",
  "payload": {
    "options": [
      {
        "name": "هيرمان مايونيز 236 مل",
        "index": 0,
        "price": 52,
        "image_url":
            "https://www.osmanmarket.com/us/136/pidwebp600l/0/appp134290195783991699-1.webp",
        "product_id": "osm-451"
      },
      {
        "name": "دريم جيلى اناناس 70 جم",
        "index": 1,
        "price": 15,
        "image_url":
            "https://www.osmanmarket.com/us/136/pidwebp600l/0/appp134290195783991699-1.webp",
        "product_id": "osm-635"
      }
    ],
    "product_name": "شاي العروسة 250 جم"
  },
  "line_id": "282f75bb-b3e6-4088-ad29-3e69de8ba960"
};

/// The customer's real answer to it.
const Map<String, dynamic> _answerRow = {
  "id": "dc3d84a3-33cf-4035-8866-470a8e96c589",
  "order_id": "e0e7c1a2-0bc4-47b2-bb40-07e88a654c5a",
  "sender_id": "bc0653d5-0572-4c8c-bae0-34e5ee325a65",
  "sender_role": "customer",
  "body": "وافقت على البديل: «دريم جيلى اناناس 70 جم» بـ 15 ج.م",
  "created_at": "2026-12-13T12:12:20.660581+00:00",
  "kind": "substitute_answer",
  "payload": {
    "line_id": "282f75bb-b3e6-4088-ad29-3e69de8ba960",
    "accepted": true
  },
  "line_id": "282f75bb-b3e6-4088-ad29-3e69de8ba960"
};

Widget _wrap(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (c, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Scaffold(
          backgroundColor: kBg, body: SingleChildScrollView(child: child)),
    );

void main() {
  test('the real offer row parses into a card with its options', () {
    final message = ChatMessage.fromRow(_offerRow);
    expect(message.kind, 'substitute_offer');
    expect(message.isSubstituteOffer, isTrue);
    expect(message.lineId, '282f75bb-b3e6-4088-ad29-3e69de8ba960');
    expect(message.productName, 'شاي العروسة 250 جم');
    expect(message.options.length, 2);
    expect(message.options[0]['product_id'], 'osm-451');
    expect(message.options[0]['name'], 'هيرمان مايونيز 236 مل');
    expect(message.options[0]['price'], 52);
    expect(message.options[1]['product_id'], 'osm-635');
  });

  test('the real answer row closes the card it belongs to', () {
    final answer = ChatMessage.fromRow(_answerRow);
    expect(answer.kind, 'substitute_answer');
    expect(answer.isSubstituteAnswer, isTrue);
    expect(answer.lineId, ChatMessage.fromRow(_offerRow).lineId);
    expect(answer.payload?['accepted'], true);
    expect(answer.body, contains('وافقت على البديل'));
  });

  _splitCheckTests();

  testWidgets(
      'the customer sees the sold-out item, both options and both answers',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var acceptedIndex = -1;
    var acceptedId = '';
    var rejected = 0;
    final message = ChatMessage.fromRow(_offerRow);
    await tester.pumpWidget(_wrap(OrderChatBubble(
      message: message,
      mine: false,
      onAccept: (index, productId) {
        acceptedIndex = index;
        acceptedId = productId;
      },
      onReject: () => rejected++,
    )));
    await tester.pump();

    expect(find.text('عرض بديل'), findsOneWidget);
    expect(find.textContaining('شاي العروسة'), findsOneWidget);
    expect(find.textContaining('هيرمان مايونيز'), findsOneWidget);
    expect(find.textContaining('دريم جيلى'), findsOneWidget);
    expect(find.text('موافق'), findsNWidgets(2));
    expect(find.text('مش عايزه'), findsOneWidget);

    await tester.tap(find.text('موافق').last);
    await tester.pump();
    expect(acceptedIndex, 1);
    expect(acceptedId, 'osm-635');
    await tester.tap(find.text('مش عايزه'));
    await tester.pump();
    expect(rejected, 1);
  });

  testWidgets('the market sees the same card with no buttons', (tester) async {
    await tester.pumpWidget(_wrap(OrderChatBubble(
      message: ChatMessage.fromRow(_offerRow),
      mine: false,
    )));
    await tester.pump();
    expect(find.textContaining('هيرمان مايونيز'), findsOneWidget);
    expect(find.text('موافق'), findsNothing);
    expect(find.text('مش عايزه'), findsNothing);
  });

  testWidgets('an answered card collapses to «تم الرد» and the answer',
      (tester) async {
    await tester.pumpWidget(_wrap(OrderChatBubble(
      message: ChatMessage.fromRow(_offerRow),
      mine: false,
      answer: ChatMessage.fromRow(_answerRow),
    )));
    await tester.pump();
    expect(find.text('تم الرد'), findsOneWidget);
    expect(find.textContaining('دريم جيلى اناناس 70 جم'), findsOneWidget);
    expect(find.text('موافق'), findsNothing);
  });
}

void _splitCheckTests() {
  testWidgets('a split check note is the shop\'s business, not the customer\'s',
      (tester) async {
    final message = ChatMessage(
      id: 'm-split',
      senderId: 'x',
      senderRole: 'customer',
      body: 'تطبيق العميل: التوصيل اتحسب على 2 مندوبين، ونظام المتجر بيقول 3',
      createdAt: DateTime(2026, 12, 14, 14, 0),
      kind: 'split_check',
    );
    await tester
        .pumpWidget(_wrap(OrderChatBubble(message: message, mine: true)));
    await tester.pump();
    expect(find.textContaining('نظام المتجر'), findsNothing);
  });
}
