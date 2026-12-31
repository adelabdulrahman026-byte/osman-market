import 'dart:async';
import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/notification_route.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../services/order_chat_badges.dart';
import '../services/push_service.dart';
import '../widgets/lottie_art.dart';
import '../widgets/motion.dart';
import '../widgets/ui.dart';
import '../chat/chat_page.dart';
import 'notifications_page.dart';
import 'ask_osman_page.dart';
import 'order_detail_page.dart';

/// The hero animation on the orders list. One constant, so swapping the
/// artwork later is a one-line change and no layout moves.
const String kOrdersHeroArt = 'assets/lottie/order_delivered.json';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  /// Held so the hook can be removed without guessing at a tear-off's identity.
  late final void Function(Map<String, dynamic> data) _pushHandler =
      _openFromPush;

  @override
  void initState() {
    super.initState();
    // Keeps the chat badges and the "message arrived" notifications alive
    // while the customer is looking at his orders.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.of(context, listen: false).startOrderChatWatch();
    });
    // This page owns the order chat, so it owns the door a tapped push comes
    // through. A substitution offer lands in that order's chat; a tap that
    // arrived before this page existed is taken here, once.
    PushService.onOpen = _pushHandler;
    final pending = PushService.takePendingOpen();
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openFromPush(pending);
      });
    }
  }

  @override
  void dispose() {
    if (identical(PushService.onOpen, _pushHandler)) PushService.onOpen = null;
    super.dispose();
  }

  /// A substitution offer means the customer has a decision waiting in the
  /// chat. Any other type is not ours to open and is ignored.
  void _openFromPush(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase();
    final orderId = (data['order_id'] ?? '').toString().trim();
    // A notification the shop wrote itself carries the screen it opens. It is
    // not about an order, so it is routed before the order rules below.
    final destination = destinationFromPush(data);
    if (destination.kind != null) {
      final state = AppScope.of(context, listen: false);
      unawaited(openNotificationDestination(
        context,
        state,
        kind: destination.kind,
        id: destination.id,
        link: destination.link,
      ));
      return;
    }
    if (orderId.isEmpty) return;
    if (type != 'substitution' && type != 'substitute_offer') return;
    final state = AppScope.of(context, listen: false);
    final order = state.orders.where((o) => o.id == orderId).firstOrNull;
    final title = order == null
        ? tr('orders.chat')
        : tr('orders.chatFor', vars: {'code': order.code});
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderChatPage(
          orderId: orderId,
          title: title,
          myRole: 'customer',
        ),
      ),
    );
  }

  bool _showPast = false;

  /// Opens this order's chat and clears its unread count.
  void _openChat(Order order) {
    OrderChatBadges.instance.markRead(order.id);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderChatPage(
          orderId: order.id,
          title: tr('order.chatTitle', vars: {'code': order.code}),
          myRole: 'customer',
        ),
      ),
    );
  }

  void _open(Order order) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => OrderDetailPage(orderId: order.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = _showPast ? state.pastOrders : state.activeOrders;

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: AppPageHeader(
                title: tr('orders.title'),
                subtitle: state.activeOrders.isEmpty &&
                        state.pastOrders.isEmpty
                    ? tr('orders.subtitleEmpty')
                    : tr('orders.subtitleCounts', vars: {
                        'active': _count(state.activeOrders.length),
                        'past': _count(state.pastOrders.length),
                      }),
                showBack: false,
                actions: [
                  CircleIconButton(
                    icon: Icons.notifications_none_rounded,
                    badgeCount: state.unreadNotifications,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const NotificationsPage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SliverToBoxAdapter(child: _hero(state)),
            if (state.unsentOrders.isNotEmpty)
              SliverToBoxAdapter(child: _unsentStrip(state)),
            if (state.syncError != null)
              SliverToBoxAdapter(child: _syncBanner(state)),
            SliverToBoxAdapter(child: _segments(state)),
            if (items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 26),
                  child: EmptyState(
                    emoji: _showPast ? '🧾' : '🛍️',
                    title: _showPast
                        ? tr('orders.emptyPastTitle')
                        : tr('orders.emptyNowTitle'),
                    body: _showPast
                        ? tr('orders.emptyPastBody')
                        : tr('orders.emptyNowBody'),
                    actionLabel: _showPast
                        ? tr('orders.orderNow')
                        : tr('orders.startShopping'),
                    onAction: () => state.selectTab(0),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 140),
                sliver: SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final order = items[index];
                    return FadeSlideIn(
                        delay: Duration(
                            milliseconds: 70 * (index < 8 ? index : 8)),
                        child: _OrderCard(
                          order: order,
                          onTap: () => _open(order),
                          onTrack: () => _open(order),
                          onReorder: order.status == OrderStatus.delivered
                              ? () {
                                  state.reorder(order);
                                  state.selectTab(2);
                                }
                              : null,
                          // Complaints are a message to the shop now, in the
                          // same conversation as everything else.
                          onComplain: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AskOsmanPage(),
                            ),
                          ),
                          onChat: () => _openChat(order),
                          unreadChat:
                              OrderChatBadges.instance.unreadFor(order.id),
                        ));
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _unsentStrip(AppState state) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: kAmber.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kAmber.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: kAmber, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('orders.unsent',
                      vars: {'count': state.unsentOrders.length}),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            tr('orders.notSent'),
            style: TextStyle(fontSize: 11, height: 1.6, color: kInkSoft),
          ),
          for (final order in state.unsentOrders)
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr('orders.line', vars: {
                      'code': order.code,
                      'total': money(order.total),
                    }),
                    style: const TextStyle(fontSize: 11.5, color: kInk),
                  ),
                ),
                TextButton(
                  onPressed: state.syncOrdersToServer,
                  child: Text(tr('orders.send'),
                      style: const TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _syncBanner(AppState state) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: kAmber.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kAmber.withValues(alpha: .35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, color: kAmber, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              state.syncError!,
              style: const TextStyle(fontSize: 11.5, color: kInk),
            ),
          ),
          TextButton(
            onPressed: state.syncOrdersToServer,
            child: Text(tr('orders.tryAgain'),
                style: const TextStyle(fontSize: 11.5)),
          ),
        ],
      ),
    );
  }

  /// Arabic-Indic numerals in Arabic, plain digits in the other two languages.
  String _count(int value) =>
      LanguageController.instance.lang == AppLang.ar
          ? toArabicDigits('$value')
          : '$value';

  /// The approved hero: the courier handing the bag over at the door, with the
  /// promise that nothing is charged before the shop confirms. The animation
  /// file lives in one constant so the artwork can be swapped without touching
  /// this layout.
  Widget _hero(AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Colors.white, Color(0xFFEAF1FF)],
          ),
          boxShadow: [
            BoxShadow(
              color: kBlue.withValues(alpha: .10),
              blurRadius: 26,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              // A soft glow behind the artwork, the way the mockup lights it.
              Positioned(
                left: -30,
                top: -30,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        kBlue.withValues(alpha: .13),
                        kBlue.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
                child: LayoutBuilder(builder: (context, box) {
                  final artWidth =
                      (box.maxWidth * .52).clamp(120.0, 206.0);
                  return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tr('orders.heroTitle'),
                            maxLines: 2,
                            style: const TextStyle(
                              color: kInk,
                              fontSize: 17.5,
                              height: 1.35,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr('orders.heroBody'),
                            maxLines: 2,
                            style: TextStyle(
                              color: kInk.withValues(alpha: .55),
                              fontSize: 11.5,
                              height: 1.6,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                      // About 206 x 212 on a normal phone, never more than
                      // half the card on the narrowest one.
                      width: artWidth,
                      height: artWidth * 1.03,
                      child: LottieArt(
                        kOrdersHeroArt,
                        fit: BoxFit.contain,
                        fallback: Icon(
                          Icons.delivery_dining_rounded,
                          color: kBlue.withValues(alpha: .5),
                          size: 54,
                        ),
                      ),
                    ),
                  ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _segments(AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: Row(
          children: [
            _Segment(
              label: tr('orders.current'),
              count: state.activeOrders.length,
              selected: !_showPast,
              onTap: () => setState(() => _showPast = false),
            ),
            _Segment(
              label: tr('orders.past'),
              count: state.pastOrders.length,
              selected: _showPast,
              onTap: () => setState(() => _showPast = true),
            ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: PressableScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? kBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: selected ? Colors.white : kMuted,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: .2)
                      : kBlue.withValues(alpha: .07),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    color: selected ? Colors.white : kBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onTap,
    required this.onTrack,
    this.onReorder,
    this.onComplain,
    this.onChat,
    this.unreadChat = 0,
  });

  final Order order;
  final VoidCallback onTap;
  final VoidCallback onTrack;
  final VoidCallback? onReorder;

  /// A complaint about this order, sent from the card so the customer never
  /// has to dig into the details to file one.
  final VoidCallback? onComplain;

  /// Opens the order chat. Every order has one, whatever its status: the
  /// merchant answers on orders the driver has not taken yet.
  final VoidCallback? onChat;

  /// Unread messages waiting on this order's chat.
  final int unreadChat;

  Color get _statusColor => switch (order.status) {
        OrderStatus.awaitingPayment => kMuted,
        OrderStatus.awaitingMerchant => kAmber,
        OrderStatus.confirmed => kBlue,
        OrderStatus.preparing => kViolet,
        OrderStatus.onTheWay => kSky,
        OrderStatus.delivered => kMint,
        OrderStatus.cancelled => kRose,
      };

  @override
  Widget build(BuildContext context) {
    final active = order.status != OrderStatus.delivered &&
        order.status != OrderStatus.cancelled;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: kLine.withValues(alpha: .55)),
          boxShadow: kShadowSoft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _statusArt(order, _statusColor),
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
                              tr('orders.codeOnly', vars: {'code': order.code}),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: kInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${dateText(order.createdAt)} • ${clockText(order.createdAt)}',
                        style: const TextStyle(fontSize: 9, color: kMuted),
                      ),
                    ],
                  ),
                ),
                // The chip keeps its whole label even when the order title is
                // long: it shrinks rather than clipping the status word.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: StatusChip(
                      label: order.statusHeadline,
                      color: _statusColor,
                    ),
                  ),
                ),
              ],
            ),
            if (active) ...[
              const SizedBox(height: 12),
              _MiniTracker(order: order),
            ],
            const SizedBox(height: 11),
            Row(
              children: [
                // A vector cart from the app's own icon family: no emoji is
                // ever used as an icon on this screen.
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 15,
                  color: kMuted.withValues(alpha: .9),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tr('orders.items', vars: {'count': order.itemCount}),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, color: kMuted),
                  ),
                ),
                Text(
                  money(order.total),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  order.paymentMethod.icon,
                  size: 13,
                  color: order.paymentState.color,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    '${order.paymentMethod.label} • ${order.paymentState.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      color: order.paymentState.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (active) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: SoftDivider(),
              ),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(
                      label: tr('orders.track'),
                      icon: Icons.local_shipping_rounded,
                      expand: true,
                      filled: true,
                      onTap: onTrack,
                    ),
                  ),
                  if (onChat != null) ...[
                    const SizedBox(width: 8),
                    Expanded(child: _chatButton()),
                  ],
                ],
              ),
              if (onComplain != null) _complaintLink(),
            ] else if (order.status == OrderStatus.delivered) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: SoftDivider(),
              ),
              Row(
                children: [
                  Expanded(
                    child: SoftButton(
                      label: tr('orders.orderAgain'),
                      icon: Icons.replay_rounded,
                      expand: true,
                      onTap: onReorder,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SoftButton(
                      label: tr('orders.details'),
                      icon: Icons.receipt_long_rounded,
                      color: kMuted,
                      expand: true,
                      onTap: onTap,
                    ),
                  ),
                  if (onChat != null) ...[
                    const SizedBox(width: 8),
                    Expanded(child: _chatButton()),
                  ],
                ],
              ),
              if (onComplain != null) _complaintLink(),
            ],
          ],
        ),
      ),
    );
  }

  /// Chat on this order, with a count when messages are waiting.
  Widget _chatButton() => Stack(
        clipBehavior: Clip.none,
        children: [
          SoftButton(
            label: tr('orders.chatShort'),
            icon: Icons.chat_bubble_outline_rounded,
            expand: true,
            onTap: onChat,
          ),
          if (unreadChat > 0)
            PositionedDirectional(
              top: -4,
              end: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                constraints: const BoxConstraints(minWidth: 17),
                decoration: BoxDecoration(
                  color: kRose,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  unreadChat > 9 ? tr('common.ninePlus') : trNum(unreadChat),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      );

  /// One quiet line under the buttons: a complaint is always one tap away from
  /// the order it is about, and it never competes with the main action.
  Widget _complaintLink() => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: onComplain,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            minimumSize: const Size(0, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.report_problem_outlined,
              size: 15, color: kMuted),
          label: Text(
            tr('orders.complaintQuestion'),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: kMuted,
            ),
          ),
        ),
      );
}

class _MiniTracker extends StatelessWidget {
  const _MiniTracker({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final labels = [
      tr('orders.stepShop'),
      tr('orders.stepConfirmed'),
      tr('orders.stepOnTheWay'),
      tr('orders.stepDelivered'),
    ];
    final step = order.status == OrderStatus.awaitingMerchant
        ? 0
        : order.status == OrderStatus.confirmed
            ? 1
            : order.status == OrderStatus.preparing
                ? 1
                : order.status == OrderStatus.onTheWay
                    ? 2
                    : 3;
    return Row(
      children: List.generate(labels.length, (index) {
        final done = index < step;
        final current = index == step;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  if (index > 0)
                    Expanded(
                      child: Container(
                        height: 3,
                        color: done || current
                            ? kBlue.withValues(alpha: .55)
                            : kLine,
                      ),
                    ),
                  Container(
                    width: current ? 18 : 14,
                    height: current ? 18 : 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done || current ? kBlue : Colors.white,
                      border: Border.all(
                        color: done || current ? kBlue : kLine,
                        width: 2,
                      ),
                    ),
                    child: done
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 9,
                          )
                        : current
                            ? Center(
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : null,
                  ),
                  if (index < labels.length - 1)
                    Expanded(
                      child: Container(
                        height: 3,
                        color:
                            index < step ? kBlue.withValues(alpha: .55) : kLine,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                labels[index],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: current ? FontWeight.w900 : FontWeight.w600,
                  color: current ? kBlue : kMuted,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// The status tile's picture. Each of the owner's animations sits in the same
/// 42 px tile, zoomed to fill it, and anything without one keeps its icon.
Widget _statusArt(Order order, Color color) {
  final (asset, fallback) = switch (order.status) {
    OrderStatus.onTheWay => (
        'assets/lottie/scooter_delivery.json',
        Icons.two_wheeler_rounded
      ),
    OrderStatus.awaitingMerchant => (
        'assets/lottie/timer.json',
        Icons.hourglass_empty_rounded
      ),
    OrderStatus.confirmed => (
        'assets/lottie/task_checklist.json',
        Icons.check_circle_outline_rounded
      ),
    _ => (null, null),
  };
  if (asset == null) {
    return Icon(order.status.icon, color: color, size: 21);
  }
  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Transform.scale(
      scale: 1.35,
      child: LottieArt(
        asset,
        size: 42,
        fallback: Icon(fallback, color: color, size: 21),
      ),
    ),
  );
}
