import 'dart:async';

import 'package:flutter/material.dart';

import '../chat/chat_page.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import 'inbox_door.dart';
import 'inbox_threads.dart';
import 'merchant_customer_page.dart';

/// The store's inbox: one list of customers, however many orders each has.
///
/// Grouped اليوم / أمس / أقدم with a search field, the unread count beside the
/// customer's name, and the order the row is about as a chip under the preview.
/// A complaint rides in the same thread as a card, because a complaint has no
/// reply thread of its own; answering it means opening that order's chat.
///
/// The list comes from `merchant_inbox` in one call, so opening the screen is
/// one request rather than one per customer.
class MerchantInboxPage extends StatefulWidget {
  const MerchantInboxPage({super.key, this.debugRows});

  /// Test seam: draw the list without a server.
  final List<Map<String, dynamic>>? debugRows;

  @override
  State<MerchantInboxPage> createState() => _MerchantInboxPageState();
}

class _MerchantInboxPageState extends State<MerchantInboxPage> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  List<InboxThread> _threads = const [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.debugRows != null) {
      _threads = [
        for (final row in widget.debugRows!) InboxThread.fromCustomerRow(row),
      ];
      _loading = false;
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted && _threads.isEmpty) setState(() => _loading = true);
    // One row per customer: the general conversation and the order chats are
    // merged by the database, so a customer who wrote in both is one row.
    final rows = await SupabaseService.instance.rpcRows(
      'merchant_customer_inbox',
      {'p_search': _search.text.trim()},
    );
    if (!mounted) return;
    setState(() {
      _failed = rows == null;
      _threads = [
        for (final row in rows ?? const <Map<String, dynamic>>[])
          InboxThread.fromCustomerRow(row),
      ];
      _loading = false;
    });
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _load);
  }

  /// Opening a thread clears its badge: the mark is written first so the count
  /// is right when the screen comes back.
  Future<void> _open(InboxThread thread) async {
    if (thread.key.isNotEmpty) {
      await SupabaseService.instance.rpc(
        'merchant_mark_thread_read',
        {'p_thread_key': thread.key},
      );
      // The door is behind this screen. It counts the same rows, so it is
      // re-read now rather than left up to a minute out of date after the
      // merchant has already read the thread.
      unawaited(MerchantInboxFeed.instance.refresh());
    }
    if (!mounted) return;
    setState(() {
      _threads = [
        for (final t in _threads)
          if (t.key == thread.key)
            InboxThread(
              key: t.key,
              customerName: t.customerName,
              customerPhone: t.customerPhone,
              lastAt: t.lastAt,
              lastBody: t.lastBody,
              lastRole: t.lastRole,
              orderId: t.orderId,
              orderCode: t.orderCode,
              orderStatus: t.orderStatus,
              ordersCount: t.ordersCount,
              complaintCount: t.complaintCount,
              complaintBody: t.complaintBody,
              complaintOrderCode: t.complaintOrderCode,
              unread: 0,
            )
          else
            t,
      ];
    });
    if (!mounted) return;
    // Everything that customer ever wrote, in one conversation: the general
    // chat, the order chats and the complaints, with the order number on the
    // messages that belong to an order.
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MerchantCustomerPage(
          customerKey: thread.key,
          customerName: thread.customerName,
        ),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sections = groupThreads(_threads, now);
    final totalUnread =
        _threads.fold<int>(0, (sum, thread) => sum + thread.unread);
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Text(
              'رسائل العملاء',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
            if (totalUnread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  unreadLabel(totalUnread),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: kBlueDeep,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          // There used to be a second door here, to a separate list of the
          // general «اسأل عثمان» conversations. That list is this one: every
          // customer's general chat, order chats and complaints are rows in
          // this inbox, and opening a row shows all three in one conversation.
          // A second list meant the same customer appeared twice and the order
          // chat appeared in neither.
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: kBlue,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: AppSearchBar(
              controller: _search,
              hint: 'دوّر باسم العميل أو رقم الطلب',
              onChanged: _onSearch,
              onClear: () {
                _search.clear();
                _load();
              },
            ),
          ),
          Expanded(child: _body(sections, now)),
        ],
      ),
    );
  }

  Widget _body(List<InboxSection> sections, DateTime now) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          EmptyState(
            emoji: '📡',
            title: 'مش عارفين نجيب الرسائل دلوقتي',
            body: 'جرّب تحديث الصفحة. لو لسه، يمكن النت قطع.',
          ),
        ],
      );
    }
    if (sections.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 120),
          EmptyState(
            emoji: '💬',
            title: 'مفيش رسائل لسه',
            body: 'أول ما عميل يكتب لك أو يبعت شكوى، هتلاقيها هنا.',
          ),
        ],
      );
    }
    return RefreshIndicator(
      color: kBlue,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          for (final section in sections) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
              child: Text(
                section.label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: kMuted,
                ),
              ),
            ),
            for (final thread in section.threads)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ThreadRow(
                  thread: thread,
                  when: whenLabel(thread.lastAt, now),
                  onTap: () => _open(thread),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({
    required this.thread,
    required this.when,
    required this.onTap,
  });

  final InboxThread thread;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final complaint = thread.lastIsComplaint;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: thread.hasUnread ? kBlue.withValues(alpha: 0.35) : kLine,
            ),
            boxShadow: kShadowSoft,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: complaint
                      ? const Color(0xFFFFF1F1)
                      : const Color(0xFFE8F2FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  complaint
                      ? Icons.report_problem_rounded
                      : Icons.person_rounded,
                  size: 22,
                  color: complaint ? const Color(0xFFB3261E) : kBlue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            thread.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              color: kInk,
                            ),
                          ),
                        ),
                        if (thread.hasUnread) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: kBlue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              unreadLabel(thread.unread),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Text(
                          when,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: kMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      // A preview of what he last said, marked as a message so
                      // it cannot be read as an order state.
                      'رسالة · ${thread.previewLabel}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: thread.hasUnread ? kInk : kMuted,
                        fontWeight:
                            thread.hasUnread ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    if (thread.orderLine.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          thread.orderLine,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: kBlueDeep,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
