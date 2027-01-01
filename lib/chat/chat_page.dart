import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show RealtimeChannel;

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/basket_refresh.dart';
import '../widgets/ui.dart';

/// One chat message on an order.
///
/// [kind] is 'text' for a normal message, 'substitute_offer' for the card the
/// market sends when an item is out of stock, and 'substitute_answer' for the
/// customer's reply to that card. A card carries its data in [payload] and
/// points at the order line it is about through [lineId].
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderRole,
    required this.body,
    required this.createdAt,
    this.kind = 'text',
    this.payload,
    this.lineId = '',
  });

  factory ChatMessage.fromRow(Map<String, dynamic> row) => ChatMessage(
        id: row['id']?.toString() ?? '',
        senderId: row['sender_id']?.toString() ?? '',
        senderRole: row['sender_role']?.toString() ?? 'customer',
        body: row['body']?.toString() ?? '',
        createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ??
            DateTime.now(),
        kind: row['kind']?.toString() ?? 'text',
        payload: row['payload'] is Map
            ? Map<String, dynamic>.from(row['payload'] as Map)
            : null,
        lineId: row['line_id']?.toString() ?? '',
      );

  final String id;
  final String senderId;
  final String senderRole;
  final String body;
  final DateTime createdAt;
  final String kind;
  final Map<String, dynamic>? payload;
  final String lineId;

  bool get isSubstituteOffer => kind == 'substitute_offer';
  bool get isSubstituteAnswer => kind == 'substitute_answer';

  /// The options the market offered, in the order it offered them.
  List<Map<String, dynamic>> get options {
    final raw = payload?['options'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((option) => Map<String, dynamic>.from(option))
        .toList(growable: false);
  }

  String get productName => payload?['product_name']?.toString() ?? '';
}

/// One message bubble, including the substitution card.
///
/// The card is the offer itself: the sold-out item, each substitute with its
/// price and a «موافق» button, and one «مش عايزه» for the whole offer. Once
/// [answer] is set the card collapses to «تم الرد» and the answer text, so a
/// second answer is not possible from here.
class OrderChatBubble extends StatelessWidget {
  const OrderChatBubble({
    super.key,
    required this.message,
    required this.mine,
    this.answer,
    this.busy = false,
    this.onAccept,
    this.onReject,
  });

  final ChatMessage message;
  final bool mine;
  final ChatMessage? answer;
  final bool busy;
  final void Function(int optionIndex, String productId)? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    if (message.isSubstituteOffer) return _offerCard(context);
    // A split check is the app talking to the shop about how the delivery was
    // priced. The customer cannot act on it, so he never sees it; the market's
    // own app shows it as a normal message.
    if (message.kind == 'split_check') return const SizedBox.shrink();
    return _textBubble(context);
  }

  Color get _roleColor => switch (message.senderRole) {
        'driver' => kMint,
        'merchant' => kViolet,
        _ => kInkSoft,
      };

  String get _roleLabel => switch (message.senderRole) {
        'driver' => tr('chat.roleDriver'),
        'merchant' => tr('chat.roleShop'),
        _ => tr('chat.roleCustomer'),
      };

  Widget _textBubble(BuildContext context) {
    final color = mine ? kBlue : _roleColor;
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
                _roleLabel,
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
              clockText(message.createdAt),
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

  Widget _offerCard(BuildContext context) {
    final answered = answer != null;
    final options = message.options;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: answered ? kMint : kViolet, width: 1.4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _roleLabel,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: kViolet,
                  ),
                ),
                const SizedBox(width: 6),
                const Text('🔄', style: TextStyle(fontSize: 11)),
                const SizedBox(width: 4),
                Text(
                  tr('chat.alternative'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: kViolet,
                  ),
                ),
              ],
            ),
            if (message.productName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                tr('chat.outOfStock', vars: {'name': message.productName}),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: kInkSoft,
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (answered)
              _answeredState()
            else ...[
              for (var i = 0; i < options.length; i++)
                _optionRow(i, options[i]),
              if (onReject != null) ...[
                const SizedBox(height: 2),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SoftButton(
                    label: tr('chat.dontWant'),
                    // A refusal reads rose everywhere else in this app.
                    color: kRose,
                    onTap: busy ? null : onReject,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 6),
            Text(
              clockText(message.createdAt),
              style: const TextStyle(fontSize: 8.5, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _answeredState() {
    return Row(
      children: [
        const Text('✅', style: TextStyle(fontSize: 12)),
        const SizedBox(width: 6),
        Text(
          tr('chat.answered'),
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: kMint,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            answer?.body ?? '',
            style: const TextStyle(
              fontSize: 11,
              height: 1.4,
              color: kInkSoft,
            ),
          ),
        ),
      ],
    );
  }

  Widget _optionRow(int index, Map<String, dynamic> option) {
    final name = option['name']?.toString() ?? '';
    final price = option['price'];
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLine),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '«$name»',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: kInk,
                  ),
                ),
                if (price is num)
                  Text(
                    money(price),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: kBlue,
                    ),
                  ),
              ],
            ),
          ),
          if (onAccept != null) ...[
            const SizedBox(width: 8),
            PrimaryButton(
              label: tr('chat.accept'),
              height: 34,
              expand: false,
              onTap: busy
                  ? null
                  : () => onAccept!(
                        index,
                        option['product_id']?.toString() ?? '',
                      ),
            ),
          ],
        ],
      ),
    );
  }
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
  String _busyLineId = '';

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
    // This page can be opened straight from a notification, on a cold start,
    // before the session exists. A read at that moment answers nothing, and
    // the page used to sit on «start the conversation» for ever — a customer
    // looking at an order with a substitute waiting and no sign of it. Wait
    // for the client, then read; the pull-to-refresh below is the manual way
    // out of the same corner.
    for (var i = 0; i < 40 && !SupabaseService.instance.isReady; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
    }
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
              SupabaseService.instance.lastError ?? tr('chat.notSent'),
            ),
          ),
        );
    }
  }

  /// Answer a substitution card. The server settles the line and recomputes
  /// the order; a second answer comes back as already_answered, which we show
  /// as a quiet note rather than an error.
  Future<void> _answer(
    ChatMessage card, {
    required bool accept,
    int optionIndex = 0,
    String productId = '',
  }) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || card.lineId.isEmpty) return;
    setState(() => _busyLineId = card.lineId);
    final response = await supabase.invoke('respond-substitution', {
      'order_id': widget.orderId,
      'line_id': card.lineId,
      'accept': accept,
      // The product id is the safe key: the function matches it against the
      // line's own options, so a difference in list order cannot pick the
      // wrong substitute. The index is the fallback for an option with no id.
      if (accept && productId.isNotEmpty)
        'option_product_id': productId
      else if (accept)
        'option_index': optionIndex,
    });
    if (!mounted) return;
    setState(() => _busyLineId = '');
    if (response == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              supabase.lastError ?? tr('chat.replyFailed'),
            ),
          ),
        );
    } else if (response['already_answered'] == true) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(tr('chat.alreadyAnswered'))),
        );
    }
    unawaited(_load());
  }

  /// The answer message for an offer card, when the customer already answered.
  ChatMessage? _answerFor(ChatMessage card) {
    if (card.lineId.isEmpty) return null;
    for (final message in _messages) {
      if (message.isSubstituteAnswer && message.lineId == card.lineId) {
        return message;
      }
    }
    return null;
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
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? EmptyState(
                        emoji: '💬',
                        title: tr('chat.startTitle'),
                        body: tr('chat.startBody'),
                      )
                    : BasketRefresh(
                        onRefresh: _load,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: ClampingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          itemCount: _messages.length,
                          itemBuilder: (_, i) => _bubble(_messages[i]),
                        ),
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
    final isCard = message.isSubstituteOffer;
    return OrderChatBubble(
      message: message,
      mine: mine,
      answer: isCard ? _answerFor(message) : null,
      busy: _busyLineId == message.lineId,
      onAccept: isCard && widget.myRole == 'customer'
          ? (index, productId) => _answer(
                message,
                accept: true,
                optionIndex: index,
                productId: productId,
              )
          : null,
      onReject: isCard && widget.myRole == 'customer'
          ? () => _answer(message, accept: false)
          : null,
    );
  }
}
