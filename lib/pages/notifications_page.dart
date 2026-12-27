import 'dart:async';
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/notification_route.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../widgets/ui.dart';
import 'order_detail_page.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  NotificationKind? _filter;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = _filter == null
        ? state.notifications
        : state.notifications.where((item) => item.kind == _filter).toList();

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppPageHeader(
              title: tr('notif.title'),
              subtitle: state.unreadNotifications > 0
                  ? tr('notif.subNew',
                      vars: {'n': trNum(state.unreadNotifications)})
                  : tr('notif.subAll'),
              actions: [
                if (state.unreadNotifications > 0)
                  TextButton(
                    onPressed: state.markAllNotificationsRead,
                    child: Text(
                      tr('notif.markAll'),
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _FilterChip(
                    label: tr('notif.fAll'),
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  _FilterChip(
                    label: tr('notif.fOrders'),
                    selected: _filter == NotificationKind.order,
                    onTap: () =>
                        setState(() => _filter = NotificationKind.order),
                  ),
                  _FilterChip(
                    label: tr('notif.fPay'),
                    selected: _filter == NotificationKind.payment,
                    onTap: () =>
                        setState(() => _filter = NotificationKind.payment),
                  ),
                  _FilterChip(
                    label: tr('notif.fOffers'),
                    selected: _filter == NotificationKind.offer,
                    onTap: () =>
                        setState(() => _filter = NotificationKind.offer),
                  ),
                  _FilterChip(
                    label: tr('notif.fAccount'),
                    selected: _filter == NotificationKind.account,
                    onTap: () =>
                        setState(() => _filter = NotificationKind.account),
                  ),
                  _FilterChip(
                    label: tr('notif.fZone'),
                    selected: _filter == NotificationKind.zone,
                    onTap: () =>
                        setState(() => _filter = NotificationKind.zone),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: items.isEmpty
                  ? EmptyState(
                      emoji: '🔔',
                      title: tr('notif.empty'),
                      body: tr('notif.emptyBody'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 9),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _NotificationTile(
                          item: item,
                          onTap: () {
                            state.markNotificationRead(item.id);
                            // A notification the shop wrote says where it
                            // opens; an order notification still opens its
                            // order.
                            if (item.destinationKind != null) {
                              unawaited(openNotificationDestination(
                                context,
                                state,
                                kind: item.destinationKind,
                                id: item.destinationId,
                                link: item.linkUrl,
                              ));
                              return;
                            }
                            final order = state.orderById(item.orderId);
                            if (order != null) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      OrderDetailPage(orderId: order.id),
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.onTap});

  final AppNotification item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = item.kind.color;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: item.read ? Colors.white : const Color(0xFFF4F8FF),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: item.read ? kLine : color.withValues(alpha: .18),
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
                color: color.withValues(alpha: .11),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(item.kind.icon, color: color, size: 20),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                      ),
                      if (!item.read)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: kBlue,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: kMuted,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    agoText(item.createdAt),
                    style: const TextStyle(
                      fontSize: 9,
                      color: kMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: PressableScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? kBlue : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? kBlue : kLine),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : kMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
