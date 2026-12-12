import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show RealtimeChannel;

import '../core/format.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';

/// One chat message on an order.
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderRole,
    required this.body,
    required this.createdAt,
  });

  factory ChatMessage.fromRow(Map<String, dynamic> row) => ChatMessage(
        id: row['id']?.toString() ?? '',
        senderId: row['sender_id']?.toString() ?? '',
        senderRole: row['sender_role']?.toString() ?? 'customer',
        body: row['body']?.toString() ?? '',
        createdAt:
            DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                DateTime.now(),
      );

  final String id;
  final String senderId;
  final String senderRole;
  final String body;
  final DateTime createdAt;
}

/// Order chat — shared by the customer app, the market app and the delivery
/// app. Messages live in `order_messages`; new ones arrive over realtime.
///
/// [myRole] is 'customer', 'merchant' or 'driver' and decides which side of
/// the bubble row a message lands on and the sender_role we write.
class OrderChatPage extends StatefulWidget {
  const OrderChatPage({
    super.key,
    required this.orderId,
    required this.title,
    required this.myRole,
  });

  final String orderId;
  final String title;
  final String myRole;

  @override
  State<OrderChatPage> createState() => _OrderChatPageState();
}

class _OrderChatPageState extends State<OrderChatPage> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  RealtimeChannel? _channel;
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _channel = SupabaseService.instance.listenToOrderMessages(
      widget.orderId,
      (row) {
        final message = ChatMessage.fromRow(row);
        if (_messages.any((m) => m.id == message.id)) return;
        setState(() => _messages.add(message));
      },
    );
  }

  Future<void> _load() async {
    final rows = await SupabaseService.instance.select(
      'order_messages',
      eqColumn: 'order_id',
      eqValue: widget.orderId,
      orderBy: 'created_at',
      ascending: true,
      limit: 200,
    );
    if (!mounted) return;
    setState(() {
      _messages
        ..clear()
        ..addAll(rows.map(ChatMessage.fromRow));
      _loading = false;
    });
  }

  Future<void> _send() async {
    final body = _controller.text.trim();
    if (body.isEmpty || _sending) return;
    final supabase = SupabaseService.instance;
    final userId = supabase.userId;
    if (userId == null) return;
    setState(() => _sending = true);
    final ok = await supabase.insert('order_messages', {
      'order_id': widget.orderId,
      'sender_id': userId,
      'sender_role': widget.myRole,
      'body': body,
    });
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _controller.clear();
      // The realtime insert event renders the message; _load() is the
      // fallback when realtime is off.
      if (_channel == null) unawaited(_load());
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              SupabaseService.instance.lastError ??
                  'الرسالة ما اتبعتتش — جرّب تاني',
            ),
          ),
        );
    }
  }

  @override
  void dispose() {
    final channel = _channel;
    _channel = null;
    final client = SupabaseService.instance.client;
    if (channel != null && client != null) {
      unawaited(client.removeChannel(channel));
    }
    _controller.dispose();
    super.dispose();
  }

  bool _isMine(ChatMessage message) =>
      message.senderId == SupabaseService.instance.userId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const EmptyState(
                        emoji: '💬',
                        title: 'ابدأ المحادثة',
                        body: 'أي رسالة هنا بتخص الطلب ده بس.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) => _bubble(_messages[i]),
                      ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالة…',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleIconButton(
                    icon: Icons.send_rounded,
                    size: 44,
                    onTap: _sending ? null : _send,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(ChatMessage message) {
    final mine = _isMine(message);
    final color = mine
        ? kBlue
        : switch (message.senderRole) {
            'driver' => kMint,
            'merchant' => kViolet,
            _ => kInkSoft,
          };
    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: mine ? color : kCard,
          borderRadius: BorderRadius.circular(16),
          border: mine ? null : Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!mine)
              Text(
                switch (message.senderRole) {
                  'driver' => 'الكابتن',
                  'merchant' => 'المتجر',
                  _ => 'العميل',
                },
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            Text(
              message.body,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: mine ? Colors.white : kInk,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              clockTime(message.createdAt),
              style: TextStyle(
                fontSize: 8.5,
                color: mine ? Colors.white70 : kMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
