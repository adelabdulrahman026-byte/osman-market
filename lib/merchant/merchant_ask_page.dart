import 'dart:async';

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';

/// One customer conversation in the shop's «اسأل عثمان» list.
class AskThread {
  AskThread.fromRow(Map<String, dynamic> row)
      : id = row['thread_id']?.toString() ?? '',
        customerName = row['customer_name']?.toString() ?? '',
        customerPhone = row['customer_phone']?.toString() ?? '',
        isOpen = row['is_open'] == true,
        unread = (row['unread_count'] as num?)?.toInt() ?? 0,
        lastBody = row['last_body']?.toString() ?? '',
        lastKind = row['last_kind']?.toString() ?? 'text',
        lastRole = row['last_role']?.toString() ?? 'customer',
        lastAt = DateTime.tryParse(row['last_at']?.toString() ?? '')?.toLocal();

  final String id;
  final String customerName;
  final String customerPhone;
  final bool isOpen;
  final int unread;
  final String lastBody;
  final String lastKind;
  final String lastRole;
  final DateTime? lastAt;

  String get preview => switch (lastKind) {
        'voice' => 'فويس نوت',
        'photo' => 'صورة',
        _ => lastBody,
      };
}

/// The shop's side of «اسأل عثمان»: the conversations customers started, the
/// messages in each, an answer box, and the one action the owner asked for —
/// closing the conversation, which empties it for the customer and the shop at
/// the same moment.
class MerchantAskPage extends StatefulWidget {
  const MerchantAskPage({super.key, this.debugThreads});

  /// Test seam: draw the list without a server.
  final List<AskThread>? debugThreads;

  @override
  State<MerchantAskPage> createState() => _MerchantAskPageState();
}

class _MerchantAskPageState extends State<MerchantAskPage> {
  List<AskThread> _threads = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final seed = widget.debugThreads;
    if (seed != null) {
      _threads = seed;
      _loading = false;
    } else {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final rows = await SupabaseService.instance.rpcRows('merchant_ask_threads', const {});
    if (!mounted) return;
    setState(() {
      _threads = [
        for (final row in rows ?? const <Map<String, dynamic>>[]) AskThread.fromRow(row),
      ];
      _loading = false;
    });
  }

  Future<void> _open(AskThread thread) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _AskThreadPage(thread: thread)),
    );
    if (mounted) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text(
          'اسأل عثمان',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
        ),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _threads.isEmpty
                  ? ListView(
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 60, horizontal: 24),
                          child: Text(
                            'مفيش رسايل من العملاء لسه.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: kMuted),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _threads.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final t = _threads[index];
                        return InkWell(
                          onTap: () => _open(t),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: kLine),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: kBlue.withValues(alpha: .12),
                                  child: const Icon(Icons.support_agent_rounded, color: kBlueDeep),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              t.customerName.isEmpty ? 'عميل' : t.customerName,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                color: kInk,
                                              ),
                                            ),
                                          ),
                                          if (!t.isOpen)
                                            const Text(
                                              'مقفولة',
                                              style: TextStyle(fontSize: 10, color: kMuted),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        t.preview,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11, color: kMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                if (t.unread > 0)
                                  Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: kRose,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      trNum(t.unread),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ),
    );
  }
}

class _AskThreadPage extends StatefulWidget {
  const _AskThreadPage({required this.thread});

  final AskThread thread;

  @override
  State<_AskThreadPage> createState() => _AskThreadPageState();
}

class _AskThreadPageState extends State<_AskThreadPage> {
  final TextEditingController _reply = TextEditingController();
  final ScrollController _scroll = ScrollController();
  List<Map<String, dynamic>> _messages = const [];
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _reply.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rows = await SupabaseService.instance.rpcRows(
      'merchant_ask_messages',
      {'p_thread': widget.thread.id},
    );
    if (!mounted) return;
    setState(() {
      _messages = rows ?? const [];
      _loading = false;
    });
  }

  Future<void> _send() async {
    final body = _reply.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final id = await SupabaseService.instance.rpcRows(
      'merchant_ask_reply',
      {'p_thread': widget.thread.id, 'p_body': body},
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (id == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(SupabaseService.instance.lastServerMessage ?? 'الرد ماوصلش.')));
      return;
    }
    _reply.clear();
    await _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _close() async {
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
    final done = await SupabaseService.instance.rpc(
      'close_ask_thread',
      {'p_thread': widget.thread.id},
    );
    if (!mounted) return;
    if (done == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(SupabaseService.instance.lastServerMessage ?? 'مقدرناش نقفلها.')));
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: Text(
          widget.thread.customerName.isEmpty ? 'محادثة عميل' : widget.thread.customerName,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
        ),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _close,
            child: const Text('إغلاق المحادثة', style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  if (!_loading && _messages.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'المحادثة فاضية — آخر رسايل اتقفلت.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: kMuted),
                      ),
                    ),
                  for (final row in _messages) _bubble(row),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: kLine)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _reply,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'رد على العميل…',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded, color: kMint),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(Map<String, dynamic> row) {
    final mine = row['sender_role']?.toString() != 'customer';
    final kind = row['kind']?.toString() ?? 'text';
    final body = row['body']?.toString() ?? '';
    final at = DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal();
    final label = switch (kind) {
      'voice' => 'فويس نوت',
      'photo' => 'صورة',
      _ => body,
    };
    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 290),
        decoration: BoxDecoration(
          color: mine ? kBlueDeep : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: mine ? null : Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 13, height: 1.5, color: mine ? Colors.white : kInk),
            ),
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
}
