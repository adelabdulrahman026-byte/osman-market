import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/ui.dart';
import '../services/push_service.dart';
import 'batches/drivers_hub_page.dart';
import 'inbox_door.dart';
import 'merchant_content_page.dart';
import 'merchant_inbox_page.dart';
import 'merchant_orders_page.dart';
import 'merchant_products_page.dart';
import 'merchant_reviews_page.dart';
import 'merchant_stats_page.dart';
import 'merchant_staff_page.dart';
import 'state.dart';

/// Merchant home: tabbed. Tabs = Orders | Products | Content | Stats.
class MerchantDashboard extends StatefulWidget {
  const MerchantDashboard({super.key});

  @override
  State<MerchantDashboard> createState() => _MerchantDashboardState();
}

class _MerchantDashboardState extends State<MerchantDashboard> {
  /// Dismissed for this session only: the warning must never sit in the way of
  /// the orders list, so one tap hides it until the app restarts.
  bool _pushBannerHidden = false;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // The messages tab carries the unread count, so the same feed the orders
    // header uses is started here: one number for both, read from the server.
    unawaited(MerchantInboxFeed.instance.start());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
          [MerchantState.instance, MerchantInboxFeed.instance]),
      builder: (_, __) => _build(),
    );
  }

  Widget _build() {
    final state = MerchantState.instance;
    final unread = MerchantInboxFeed.instance.unread;
    final all = <(IconData, IconData, String, String, Widget)>[
      (
        Icons.receipt_long_rounded,
        Icons.receipt_long_outlined,
        'الطلبات',
        'orders',
        const MerchantOrdersPage()
      ),
      // Customer messages, in one tap: the same inbox the orders header opens,
      // with the same unread count on the icon. A complaint on an order still
      // shows inside that customer's chat, because this is the same screen.
      (
        Icons.forum_rounded,
        Icons.forum_outlined,
        'الرسائل',
        'inbox',
        const MerchantInboxPage()
      ),
      (
        Icons.inventory_2_rounded,
        Icons.inventory_2_outlined,
        'المنتجات',
        'products',
        const MerchantProductsPage()
      ),
      (
        Icons.dashboard_customize_rounded,
        Icons.dashboard_customize_outlined,
        'المحتوى',
        'content',
        const MerchantContentPage()
      ),
      (
        Icons.bar_chart_rounded,
        Icons.analytics_rounded,
        'إحصائيات',
        'reports',
        const MerchantStats()
      ),
      (
        Icons.star_rounded,
        Icons.star_outline_rounded,
        'التقييمات',
        'customers',
        const MerchantReviewsPage()
      ),
      // The batches, the bonus, the shifts and the money: all of it is his.
      (
        Icons.groups_rounded,
        Icons.groups_outlined,
        'الكباتن',
        'drivers',
        const DriversHubPage()
      ),
      // Staff accounts: the owner always has them, and a staff account only
      // when that permission was given on purpose.
      if (state.can('staff'))
        (
          Icons.badge_rounded,
          Icons.badge_outlined,
          'الموظفين',
          'staff',
          const MerchantStaffPage()
        ),
    ];
    // A staff member only sees what their permissions allow.
    final tabs = [
      for (final tab in all)
        if (state.can(tab.$4))
          tab,
    ];
    final index = tabs.isEmpty ? 0 : _tab.clamp(0, tabs.length - 1);
    final pushProblem = PushService.problem;
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          if (!_pushBannerHidden && pushProblem != null)
            SafeArea(bottom: false, child: _pushBanner(pushProblem)),
          Expanded(
            child: IndexedStack(
              index: index,
              children: [for (final tab in tabs) tab.$5],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _navBar(tabs, index, unread),
    );
  }

  /// One thin line above the tabs when this device cannot receive push. It
  /// states the reason and takes no space from the list, and dismissing it
  /// changes nothing except the banner.
  Widget _pushBanner(String reason) => Material(
        color: kAmber.withValues(alpha: .14),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
          child: Row(children: [
            const Icon(Icons.notifications_off_outlined,
                size: 17, color: kAmber),
            const SizedBox(width: 8),
            Expanded(
                child: Text(
                    'الإشعارات مش متفعّلة على الجهاز ده، فممكن الطلب يوصلك من غير تنبيه. $reason',
                    style: const TextStyle(fontSize: 11.5, color: kInk),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis)),
            IconButton(
                onPressed: () => setState(() => _pushBannerHidden = true),
                icon: const Icon(Icons.close_rounded, size: 16),
                visualDensity: VisualDensity.compact,
                tooltip: 'إخفاء'),
          ]),
        ),
      );

  /// Floating pill nav matching the customer app's bottom bar.
  Widget _navBar(List<(IconData, IconData, String, String, Widget)> tabs,
          int index, int unread) =>
      // A seventh and eighth tab make the same bar tight, so the icon and the
      // label step down a notch rather than the labels wrapping or clipping.
      _navBarBody(tabs, index, unread, tabs.length > 6);

  Widget _navBarBody(List<(IconData, IconData, String, String, Widget)> tabs,
      int index, int unread, bool tight) {
    // شكل الشريط اللي المستخدم اختاره: شريط أبيض، خط أزرق رفيع فوقه على عرض
    // الشاشة، والتاب المفتوح عليه خط أزرق قصير تحت الكلمة بس — من غير مربع
    // ملوّن ولا خلفية دايرية. مفيش تاب اتشال ومفيش حاجة اتغيّرت غير ده.
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: kBlue.withValues(alpha: .85), width: 1.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: List.generate(tabs.length, (i) {
              final item = tabs[i];
              final active = index == i;
              return Expanded(
                child: PressableScale(
                  onTap: () {
                    setState(() => _tab = i);
                    // Coming back to the inbox re-reads the count, so the
                    // badge cannot sit stale after messages were read.
                    if (item.$4 == 'inbox') {
                      unawaited(MerchantInboxFeed.instance.refresh());
                    }
                  },
                  scale: .94,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7, top: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _tabIcon(
                              active ? item.$1 : item.$2,
                              active ? kBlue : kMuted,
                              tight ? 19 : 21,
                              // The same rule as the bell: a number up to
                              // nine, a plain dot beyond that, so the badge
                              // stays a signal.
                              showBadge: item.$4 == 'inbox' && unread > 0,
                              count: unread,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.$3,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: tight ? 8.5 : 10,
                                fontWeight:
                                    active ? FontWeight.w800 : FontWeight.w600,
                                color: active ? kBlue : kMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (active)
                        Positioned(
                          bottom: 3,
                          child: Container(
                            width: 22,
                            height: 2.5,
                            decoration: BoxDecoration(
                              color: kBlue,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// The tab's icon, with the unread badge the owner asked for: a red count that
/// is there without opening anything and disappears once the messages are read.
Widget _tabIcon(IconData icon, Color color, double size,
    {bool showBadge = false, int count = 0}) {
  final child = Icon(icon, size: size, color: color);
  if (!showBadge) return child;
  return count <= 9
      ? Badge(label: Text('$count'), child: child)
      : Badge(child: child);
}

class MerchantStats extends StatelessWidget {
  const MerchantStats({super.key});

  /// The tab is the page: the numbers live in merchant_stats_page.dart, read
  /// from the server for the chosen period. The tab used to do the arithmetic
  /// here, on the orders this phone had loaded, which is why the figures looked
  /// invented.
  @override
  Widget build(BuildContext context) => const MerchantStatsPage();
}
