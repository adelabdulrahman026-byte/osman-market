// Renders the order chat with the real substitute card in it, so the card is
// judged as pixels inside the thread and not only as widgets.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/chat/chat_page.dart';
import 'package:osman_market/core/theme.dart';

import 'pump_helper.dart';
import 'shot_fonts.dart';

/// The real substitute_offer row from the live order_messages table.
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

Widget _thread(List<Widget> children) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (c, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: kBlueDeep,
          foregroundColor: Colors.white,
          title: const Text(
            'محادثة طلب ١٠٤٢',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          children: children,
        ),
      ),
    );

void main() {
  testWidgets('thread with the real substitute card', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(loadShotFonts);

    final offer = ChatMessage.fromRow(_offerRow);
    final answer = ChatMessage.fromRow(_answerRow);

    await tester.pumpWidget(_thread([
      OrderChatBubble(
        message: ChatMessage(
          id: 'm1',
          senderId: 'x',
          senderRole: 'merchant',
          body: 'استلمت طلبك وبجهزه حالًا.',
          createdAt: DateTime(2026, 12, 13, 12, 12),
        ),
        mine: false,
      ),
      OrderChatBubble(
        message: offer,
        mine: false,
        onAccept: (_, __) {},
        onReject: () {},
      ),
    ]));
    await tester.settleFor(500);
    await _snap(tester, 'chat_substitute_card_open');

    await tester.pumpWidget(_thread([
      OrderChatBubble(message: offer, mine: false, answer: answer),
      OrderChatBubble(
        message: ChatMessage(
          id: 'm2',
          senderId: 'y',
          senderRole: 'merchant',
          body: 'تم، الطلب اتعدل والأسعار اتحدثت.',
          createdAt: DateTime(2026, 12, 13, 12, 13),
        ),
        mine: false,
      ),
    ]));
    await tester.settleFor(500);
    await _snap(tester, 'chat_substitute_card_answered');

    // The narrowest phone we support, to see the card without clipping.
    tester.view.physicalSize = const Size(360, 780);
    await tester.pumpWidget(_thread([
      OrderChatBubble(
        message: offer,
        mine: false,
        onAccept: (_, __) {},
        onReject: () {},
      ),
    ]));
    await tester.settleFor(500);
    await _snap(tester, 'chat_substitute_card_narrow');
  });
}
