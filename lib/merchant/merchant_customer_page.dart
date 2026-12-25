import 'dart:async';

import 'package:flutter/material.dart';

import '../chat/chat_page.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../pages/ask_media.dart';
import '../services/supabase_service.dart';

/// One customer's whole conversation: the general «اسأل عثمان» chat, the order
/// chats and the complaints, in time order, with the order number carried on
/// the message that belongs to an order.
///
/// The merge is the database's: `merchant_customer_timeline` answers it, so
/// this screen never has to decide which list a message came from.
class MerchantCustomerPage extends StatefulWidget {
  const MerchantCustomerPage({
    super.key,
    required this.customerKey,
    required this.customerName,
    this.debugRows,
    this.debugThreadId,
    this.debugOpenThread,
    this.debugReply,
  });

  /// `c:<profile id>` for a customer we know, `p:<phone>` for one we only know
  /// by number.
  final String customerKey;
  final String customerName;

  /// Test seam: draw the conversation without a server.
  final List<Map<String, dynamic>>? debugRows;

  /// Test seam: the reply box is drawn without looking the thread up.
  final String? debugThreadId;

  /// Test seams for the two calls the reply box makes, so a test can prove the
  /// first answer opens the conversation instead of dead-ending.
  final Future<String> Function(String customerId)? debugOpenThread;
  final Future<String?> Function(String threadId, String body)? debugReply;

  @override
  State<MerchantCustomerPage> createState() => _MerchantCustomerPageState();
}

class _MerchantCustomerPageState extends State<MerchantCustomerPage> {
  final TextEditingController _reply = TextEditingController();
  final ScrollController _scroll = ScrollController();
  List<Map<String, dynamic>> _rows = const [];
  bool _loading = true;
  bool _sending = false;
  String _error = '';
  String _threadId = '';
  /// Whether the customer's general conversation is open. A closed one is the
  /// shop's record: the customer's side is cleared, so the only way back is the
  /// shop opening it again.
  bool _threadOpen = false;

  /// `c:<profile id>` is a customer we know, and only a customer we know has a
  /// conversation that can be opened. `p:<phone>` is one we know by number
  /// only, which has no profile and therefore no conversation.
  String get _customerId =>
      widget.customerKey.startsWith('c:') ? widget.customerKey.substring(2) : '';

  bool get _canReply => _threadId.isNotEmpty || _customerId.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (widget.debugThreadId != null) {
      _threadId = widget.debugThreadId!;
      // The seam draws the reply box without asking the server, so the thread
      // it stands for is open: a closed one would hide the box instead.
      _threadOpen = true;
    }
    if (widget.debugRows != null) {
      _rows = widget.debugRows!;
      _loading = false;
    } else {
      unawaited(_load());
      unawaited(_findThread());
    }
  }

  @override
  void dispose() {
    _reply.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rows = await SupabaseService.instance
        .rpcRows('merchant_customer_timeline', {'p_key': widget.customerKey});
    if (!mounted) return;
    setState(() {
      _rows = rows ?? const [];
      _loading = false;
    });
    _toBottom();
  }

  /// The shop's answer goes into the customer's general conversation, which is
  /// the one thread that has a reply box; the order chat is answered on the
  /// order. A customer who only ever wrote on orders has no thread yet.
  Future<void> _findThread() async {
    final rows = await SupabaseService.instance
        .rpcRows('merchant_ask_threads', {'p_status': 'all'});
    if (!mounted) return;
    final id = widget.customerKey.replaceFirst('c:', '');
    for (final row in rows ?? const <Map<String, dynamic>>[]) {
      if (row['customer_id']?.toString() == id) {
        setState(() {
          _threadId = row['thread_id']?.toString() ?? '';
          _threadOpen = row['is_open'] == true;
        });
        return;
      }
    }
  }

  /// Closing the conversation empties it for the customer and keeps the record
  /// here. It used to live on a second screen of its own; it lives in the
  /// conversation now, because the conversation is the only screen there is.
  Future<void> _closeThread() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إغلاق المحادثة'),
        content: const Text(
          'المحادثة هتختفي من عند العميل ومن عندك. الرسايل بتفضل محفوظة عندنا '
          'في السجل، ولو العميل كتب تاني بتفتح محادثة جديدة.',
          style: TextStyle(height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('أيوه، اقفلها'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final done = await SupabaseService.instance
        .rpc('close_ask_thread', {'p_thread': _threadId});
    if (!mounted) return;
    if (done == null) {
      setState(() => _error = SupabaseService.instance.lastServerMessage ??
          'مقدرناش نقفلها.');
      return;
    }
    setState(() {
      _threadOpen = false;
      _error = '';
    });
    await _load();
  }

  Future<void> _reopenThread() async {
    final done = await SupabaseService.instance
        .rpc('merchant_open_thread', {'p_thread': _threadId});
    if (!mounted) return;
    if (done == null) {
      setState(() => _error = SupabaseService.instance.lastServerMessage ??
          'مقدرناش نفتحها.');
      return;
    }
    setState(() {
      _threadOpen = true;
      _error = '';
    });
    await _load();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final body = _reply.text.trim();
    if (body.isEmpty || _sending || !_canReply) return;
    // A closed conversation is read-only until the shop opens it again: the
    // close was deliberate, so undoing it is a deliberate press too.
    if (_threadId.isNotEmpty && !_threadOpen) return;
    setState(() => _sending = true);

    // A customer whose whole history is order chats and complaints has never
    // written in «اسأل عثمان», so there is no conversation to answer into yet.
    // The shop's first answer opens it, which is what keeps the box from
    // dead-ending on exactly the customers the shop most wants to reach.
    if (_threadId.isEmpty) {
      final opened = await _openThread();
      if (!mounted) return;
      if (opened.isEmpty) {
        setState(() {
          _sending = false;
          _error = askErrorText(SupabaseService.instance.lastServerMessage);
        });
        return;
      }
      _threadId = opened;
    }

    _reply.clear();
    final sent = await _replyTo(body);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = sent == null ? askErrorText(SupabaseService.instance.lastServerMessage) : '';
    });
    if (sent != null) await _load();
  }

  /// The customer's conversation, opened if this is the first answer.
  Future<String> _openThread() async {
    final seam = widget.debugOpenThread;
    if (seam != null) return seam(_customerId);
    final rows = await SupabaseService.instance
        .rpcRows('merchant_ask_thread_for', {'p_customer': _customerId});
    if (rows == null || rows.isEmpty) return '';
    return rows.first['thread_id']?.toString() ?? '';
  }

  /// Writes the answer. Null means the server refused it.
  Future<List<Map<String, dynamic>>?> _replyTo(String body) {
    final seam = widget.debugReply;
    if (seam != null) {
      return seam(_threadId, body).then((id) => id == null ? null : const []);
    }
    return SupabaseService.instance.rpcRows('merchant_ask_reply', {
      'p_thread': _threadId,
      'p_kind': 'text',
      'p_body': body,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          widget.customerName.isEmpty ? 'محادثة العميل' : widget.customerName,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
        actions: [
          if (_threadId.isNotEmpty)
            IconButton(
              tooltip: _threadOpen ? 'إغلاق المحادثة' : 'فتح المحادثة',
              icon: Icon(_threadOpen
                  ? Icons.lock_outline_rounded
                  : Icons.lock_open_rounded),
              onPressed: _threadOpen ? _closeThread : _reopenThread,
            ),
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _list()),
          if (_error.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                _error,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: kRose),
              ),
            ),
          _composer(),
        ],
      ),
    );
  }

  Widget _list() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_rows.isEmpty) {
      return const Center(
        child: Text(
          'مفيش رسائل في المحادثة دي.',
          style: TextStyle(fontSize: 12.5, color: kMuted),
        ),
      );
    }
    // The answer to each substitution card, by the line it settles: the card
    // draws itself as answered instead of offering the customer's choice again.
    final answers = <String, ChatMessage>{};
    for (final row in _rows) {
      if (row['kind']?.toString() != 'substitute_answer') continue;
      final lineId = row['line_id']?.toString() ?? '';
      if (lineId.isNotEmpty) answers[lineId] = _asChat(row);
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      itemCount: _rows.length,
      itemBuilder: (context, index) => _bubble(_rows[index], answers),
    );
  }

  /// The same row as the chat widget's message, so an order message draws with
  /// the order chat's own bubbles — including the substitution card, which is
  /// the reason the shop opens this conversation at all.
  ChatMessage _asChat(Map<String, dynamic> row) => ChatMessage(
        id: row['message_id']?.toString() ?? '',
        senderId: '',
        senderRole: row['sender_role']?.toString() ?? 'customer',
        body: row['body']?.toString() ?? '',
        createdAt:
            DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
                DateTime.now(),
        kind: row['kind']?.toString() ?? 'text',
        payload: row['payload'] is Map
            ? Map<String, dynamic>.from(row['payload'] as Map)
            : null,
        lineId: row['line_id']?.toString() ?? '',
      );

  Widget _bubble(Map<String, dynamic> row, Map<String, ChatMessage> answers) {
    final role = row['sender_role']?.toString() ?? 'customer';
    final source = row['source']?.toString() ?? 'ask';
    final mine = role == 'merchant' || role == 'staff' || role == 'admin';
    final kind = row['kind']?.toString() ?? 'text';
    final body = row['body']?.toString() ?? '';
    final mediaPath = row['media_path']?.toString() ?? '';
    final productId = row['product_id']?.toString() ?? '';
    final durationMs = (row['duration_ms'] as num?)?.toInt() ?? 0;
    final orderCode = row['order_code']?.toString() ?? '';
    final at = DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal();

    // The substitution card is the offer itself: the sold-out item, each
    // alternative with its price, and «تم الرد» with the customer's answer once
    // he has picked one. The shop does not answer it for him, so no buttons.
    if (source == 'order' && kind == 'substitute_offer') {
      final card = _asChat(row);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (orderCode.isNotEmpty) _orderChip(orderCode, false),
          OrderChatBubble(
            message: card,
            mine: true,
            answer: answers[card.lineId],
          ),
        ],
      );
    }
    // A split check is the app talking to the shop about how the delivery was
    // priced; the customer never sees it and the shop reads it on the order.
    if (source == 'order' && kind == 'split_check') {
      return const SizedBox.shrink();
    }

    final Widget content;
    if (source == 'complaint') {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.report_gmailerrorred_rounded, size: 16, color: kRose),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              body.isEmpty ? 'شكوى' : body,
              style: TextStyle(fontSize: 13, height: 1.5, color: mine ? Colors.white : kInk),
            ),
          ),
        ],
      );
    } else if (kind == 'photo') {
      content = AskRemotePhoto(path: mediaPath);
    } else if (kind == 'voice') {
      content = AskVoiceBubble(path: mediaPath, durationMs: durationMs, mine: mine);
    } else if (kind == 'product') {
      content = AskProductCard(productId: productId, mine: mine, opens: false);
    } else {
      content = Text(
        body,
        style: TextStyle(fontSize: 13, height: 1.5, color: mine ? Colors.white : kInk),
      );
    }

    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: mine ? kBlueDeep : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: mine ? null : Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The order the message belongs to, on the message itself.
            if (orderCode.isNotEmpty) ...[
              _orderChip(orderCode, mine),
              const SizedBox(height: 6),
            ],
            content,
            const SizedBox(height: 4),
            Text(
              at == null ? '' : clockText(at),
              style: TextStyle(fontSize: 9, color: mine ? Colors.white70 : kMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orderChip(String code, bool mine) => Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: mine ? Colors.white24 : kBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'طلب $code',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: mine ? Colors.white : kBlueDeep,
          ),
        ),
      );

  Widget _composer() {
    if (!_canReply) {
      return Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        color: Colors.white,
        child: const Text(
          'العميل ده معروف برقمه بس، مفيش محادثة تتفتح.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11.5, color: kMuted),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kLine)),
      ),
      child: _threadId.isNotEmpty && !_threadOpen
          ? Row(
              children: [
                const Icon(Icons.lock_outline_rounded, size: 16, color: kMuted),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'المحادثة مقفولة — افتحها عشان ترد.',
                    style: TextStyle(fontSize: 11.5, color: kMuted),
                  ),
                ),
                TextButton(
                  onPressed: _reopenThread,
                  child: const Text('افتحها'),
                ),
              ],
            )
          : Row(
        children: [
          IconButton(
            onPressed: _sending ? null : _send,
            icon: const Icon(Icons.send_rounded, color: kMint),
            tooltip: 'إرسال',
          ),
          Expanded(
            child: TextField(
              controller: _reply,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: const InputDecoration(
                hintText: 'رد على العميل…',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
