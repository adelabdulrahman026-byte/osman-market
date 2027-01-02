import 'dart:async';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'merchant_order_detail_page.dart';
import 'merchant_stock_shortage_page.dart';
import 'safety_feed.dart';
import 'state.dart';
import '../core/l10n.dart';

/// The market's safety notifications: every driver safety row on any order,
/// newest first, with the unread ones marked until they are opened.
///
/// This is the merchant-side counterpart of the delivery app's check-in. The
/// rows themselves are written by the delivery side; here they are only read.
class MerchantNotificationsPage extends StatefulWidget {
  const MerchantNotificationsPage({super.key});

  @override
  State<MerchantNotificationsPage> createState() =>
      _MerchantNotificationsPageState();
}

class _MerchantNotificationsPageState extends State<MerchantNotificationsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(MerchantSafetyFeed.instance.start());
      unawaited(MerchantSafetyFeed.instance.refresh());
    });
  }

  Future<void> _open(MerchantSafetyEvent event) async {
    await MerchantSafetyFeed.instance.markRead(event.id);
    if (!mounted) return;
    final order = MerchantState.instance.orderOrNull(event.orderId);
    if (order == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text('الطلب مش في القايمة — حدّث الطلبات وجرّب تاني')));
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => MerchantOrderDetailPage(order: order)));
  }

  @override
  Widget build(BuildContext context) {
    final feed = MerchantSafetyFeed.instance;
    return AnimatedBuilder(
      animation: feed,
      builder: (_, __) {
        final unread = feed.unreadCount;
        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            title: const Text('الإشعارات', overflow: TextOverflow.ellipsis),
            centerTitle: true,
            actions: [
              if (unread > 0)
                TextButton(
                  onPressed: () => unawaited(feed.markAllRead()),
                  child: const Text('تحديد الكل'),
                ),
              IconButton(
                tooltip: 'تحديث',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () => unawaited(feed.refresh()),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: feed.refresh,
            child: _body(feed),
          ),
        );
      },
    );
  }

  Widget _body(MerchantSafetyFeed feed) {
    if (feed.events.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          _shortageCard(),
          const SizedBox(height: 70),
          Icon(Icons.health_and_safety_outlined, size: 54, color: kMuted),
          const SizedBox(height: 12),
          const Center(
            child: Text('مفيش إشعارات سلامة',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, color: kInk)),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'أي تنبيه من الكابتن — ارتطام أو وقفة طويلة من غير رد — هيظهر هنا.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: kMuted),
            ),
          ),
          if (feed.error != null) ...[
            const SizedBox(height: 14),
            Center(
              child: Text(feed.error!,
                  style: const TextStyle(fontSize: 12, color: kRose)),
            ),
          ],
        ],
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: feed.events.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) =>
          index == 0 ? _shortageCard() : _row(feed, feed.events[index - 1]),
    );
  }

  /// The way into the shortage list. It sits above the safety rows because
  /// the merchant asked for one place that carries every low product, and it
  /// makes no sound: the count is the whole alert.
  Widget _shortageCard() {
    if (!MerchantState.instance.can('stock')) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: MerchantLowStockFeed.instance,
      builder: (_, __) {
        final feed = MerchantLowStockFeed.instance;
        final total = feed.total;
        final out = feed.outOfStock;
        return AppCard(
          padding: EdgeInsets.zero,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const MerchantStockShortagePage()));
              unawaited(feed.refresh());
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: kAmber.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.inventory_2_outlined,
                        color: kAmber, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('نواقص المخزون',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: kInk)),
                        const SizedBox(height: 4),
                        Text(
                          total == 0
                              ? 'مفيش منتجات تحت حد التنبيه'
                              : '$total منتج تحت حد التنبيه • $out خلص',
                          style: const TextStyle(fontSize: 12, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_left_rounded, color: kMuted),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _row(MerchantSafetyFeed feed, MerchantSafetyEvent event) {
    final unread = feed.isUnread(event);
    final tint = event.needsAttention ? kRose : kAmber;
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => unawaited(_open(event)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  event.needsAttention
                      ? Icons.priority_high_rounded
                      : Icons.health_and_safety_rounded,
                  color: tint,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: unread ? FontWeight.w900 : FontWeight.w700,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.outcomeLabel,
                      style: const TextStyle(fontSize: 12, color: kMuted),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${clockText(event.occurredAt)} • ${agoText(event.occurredAt)}',
                          style: const TextStyle(fontSize: 11, color: kMuted),
                        ),
                        const Spacer(),
                        if (event.needsAttention)
                          const StatusChip(label: 'محتاج متابعة', color: kRose)
                        else
                          const StatusChip(label: 'متسجّل', color: kMint),
                      ],
                    ),
                  ],
                ),
              ),
              if (unread) ...[
                const SizedBox(width: 8),
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(top: 6),
                  decoration:
                      const BoxDecoration(color: kBlue, shape: BoxShape.circle),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
