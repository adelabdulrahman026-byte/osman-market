import 'dart:async';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../core/weight.dart';
import '../models.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import '../services/push_service.dart';
import '../services/supabase_service.dart';
import 'batches/drivers_hub_page.dart';
import 'inbox_door.dart';
import 'merchant_content_page.dart';
import 'merchant_inbox_page.dart';
import 'merchant_orders_page.dart';
import 'merchant_products_page.dart';
import 'merchant_reviews_page.dart';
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
        Icons.bar_chart_rounded,
        Icons.analytics_rounded,
        'إحصائيات',
        'reports',
        const MerchantStats()
      ),
      (
        Icons.dashboard_customize_rounded,
        Icons.dashboard_customize_outlined,
        'المحتوى',
        'content',
        const MerchantContentPage()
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
      // Staff accounts are the owner's alone.
      if (state.isOwner)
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
        if (tab.$4 == 'staff'
            ? true
            : tab.$4 == 'inbox'
                ? state.can('orders')
                : state.can(tab.$4))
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
          int index, int unread, bool tight) =>
      SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 6),
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: kLine),
            boxShadow: [
              BoxShadow(
                color: kInk.withValues(alpha: .08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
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
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    decoration: BoxDecoration(
                      color: active
                          ? kBlue.withValues(alpha: .08)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _tabIcon(
                          active ? item.$1 : item.$2,
                          active ? kBlue : kMuted,
                          tight ? 19 : 21,
                          // The same rule as the bell: a number up to nine, a
                          // plain dot beyond that, so the badge stays a signal.
                          showBadge: item.$4 == 'inbox' && unread > 0,
                          count: unread,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.$3,
                          style: TextStyle(
                            fontSize: tight ? 9 : 10,
                            fontWeight:
                                active ? FontWeight.w800 : FontWeight.w600,
                            color: active ? kBlue : kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      );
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

class MerchantStats extends StatefulWidget {
  const MerchantStats({super.key});
  @override
  State<MerchantStats> createState() => _MerchantStatsState();
}

class _MerchantStatsState extends State<MerchantStats> {
  static const periods = <(String, int)>[
    ('النهارده', 1),
    ('يومين', 2),
    ('٣ أيام', 3),
    ('أسبوع', 7),
    ('شهر', 30),
    ('سنة', 365)
  ];
  int period = 1;

  /// Active products with no English or French name yet. It is the only signal
  /// the shop has that a product arrived from the till and was never named:
  /// the app falls back to Arabic silently, so without this the gap is
  /// invisible until a customer reads an Arabic name in English mode.
  int _missingNames = 0;

  @override
  void initState() {
    super.initState();
    _loadMissingNames();
  }

  Future<void> _loadMissingNames() async {
    // The queue, not a count over the catalogue: a row leaves it the moment
    // both names are written, so the number falls as the names land and grows
    // if the daily naming run stops working.
    final raw = await SupabaseService.instance.client
        ?.rpc('merchant_missing_names');
    final value = raw is int ? raw : int.tryParse(raw?.toString() ?? '');
    if (!mounted || value == null || value == _missingNames) return;
    setState(() => _missingNames = value < 0 ? 0 : value);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: MerchantState.instance,
        builder: (context, child) {
          final state = MerchantState.instance;
          final now = DateTime.now();
          final start = DateTime(now.year, now.month, now.day)
              .subtract(Duration(days: period - 1));
          final orders = state.orders
              .where((o) =>
                  !o.createdAt.isBefore(start) && !o.createdAt.isAfter(now))
              .toList();
          final delivered =
              orders.where((o) => o.status == OrderStatus.delivered).toList();
          final cancelled =
              orders.where((o) => o.status == OrderStatus.cancelled).length;
          final awaiting = orders
              .where((o) => o.status == OrderStatus.awaitingMerchant)
              .length;
          final revenue = delivered.fold<double>(0, (sum, o) => sum + o.total);
          final active = orders.length - delivered.length - cancelled;
          final products = <String, (String, double)>{};
          for (final o in delivered) {
            for (final l in o.lines) {
              final old = products[l.product.id];
              products[l.product.id] =
                  (l.product.name, (old?.$2 ?? 0) + l.quantity);
            }
          }
          final quantities = state.products
              .map((p) => (p.name, products[p.id]?.$2 ?? 0))
              .toList();
          final ranked = quantities.where((p) => p.$2 > 1).toList()
            ..sort((a, b) => b.$2.compareTo(a.$2));
          final highCount = ranked.isEmpty ? 0 : (ranked.length / 3).ceil();
          final top = ranked.take(highCount).toList();
          final medium = ranked.skip(highCount).toList();
          final low = quantities.where((p) => p.$2 <= 1).toList()
            ..sort((a, b) => a.$2.compareTo(b.$2));
          return Scaffold(
            backgroundColor: kBg,
            body: SafeArea(
                child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    children: [
                  Row(children: [
                    const OthmanLogo(size: 44),
                    const SizedBox(width: 10),
                    const Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('نظرة على متجرك',
                              style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w900,
                                  color: kInk)),
                          SizedBox(height: 4),
                          Text('الأرقام اللي تساعدك تاخد قرار',
                              style: TextStyle(color: kMuted, fontSize: 12))
                        ])),
                    IconButton(
                        onPressed: state.refresh,
                        tooltip: 'تحديث',
                        icon: const Icon(Icons.refresh_rounded, color: kBlue))
                  ]),
                  const SizedBox(height: 20),
                  Wrap(spacing: 8, runSpacing: 6, children: [
                    for (final p in periods)
                      ChoiceChip(
                          label: Text(p.$1),
                          selected: period == p.$2,
                          onSelected: (_) => setState(() => period = p.$2))
                  ]),
                  const SizedBox(height: 16),
                  Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [kBlue, Color(0xFF1345C2)],
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft),
                          borderRadius: BorderRadius.circular(24)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(children: [
                              Icon(Icons.account_balance_wallet_outlined,
                                  color: Colors.white70, size: 20),
                              SizedBox(width: 8),
                              Text('قيمة الطلبات المسلّمة',
                                  style: TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w700))
                            ]),
                            const SizedBox(height: 14),
                            Text(egp(revenue),
                                style: const TextStyle(
                                    fontSize: 31,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900)),
                            const SizedBox(height: 6),
                            Text('من ${delivered.length} طلب مسلّم خلال الفترة',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 11))
                          ])),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                      builder: (context, constraints) =>
                          Wrap(spacing: 10, runSpacing: 10, children: [
                            for (final item
                                in <(IconData, String, String, Color)>[
                              (
                                Icons.receipt_long_outlined,
                                '${orders.length}',
                                'كل الطلبات',
                                kBlue
                              ),
                              (
                                Icons.local_shipping_outlined,
                                '$active',
                                'طلبات شغالة',
                                kAmber
                              ),
                              (
                                Icons.schedule_rounded,
                                '$awaiting',
                                'بانتظار القبول',
                                kViolet
                              ),
                              (
                                Icons.cancel_outlined,
                                '$cancelled',
                                'طلبات ملغية',
                                kRose
                              ),
                              // Only when there is something to fix: a shop
                              // with every name translated sees the four cards
                              // it has always seen.
                              if (_missingNames > 0)
                                (
                                  Icons.translate_rounded,
                                  '$_missingNames',
                                  'أسماء ناقصة',
                                  kRose
                                ),
                            ])
                              SizedBox(
                                  width: (constraints.maxWidth - 10) / 2,
                                  child: _StatCard(
                                      icon: item.$1,
                                      value: item.$2,
                                      label: item.$3,
                                      color: item.$4))
                          ])),
                  const SizedBox(height: 14),
                  AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(children: [
                        Row(children: [
                          const Icon(Icons.trending_up_rounded, color: kMint),
                          const SizedBox(width: 8),
                          const Expanded(
                              child: Text('متوسط الطلب المسلّم',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12))),
                          Text(
                              egp(delivered.isEmpty
                                  ? 0
                                  : revenue / delivered.length),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900, color: kInk))
                        ]),
                        const Divider(height: 28),
                        Row(children: [
                          const Icon(Icons.inventory_2_outlined, color: kBlue),
                          const SizedBox(width: 8),
                          const Expanded(
                              child: Text('منتجات بدون مخزون',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12))),
                          Text(
                              '${state.products.where((p) => p.stock <= 0).length}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w900))
                        ])
                      ])),
                  const SizedBox(height: 20),
                  _demandGroup('الأكثر مبيعًا', top,
                      'أعلى ثلث من المنتجات المباعة بأكتر من قطعة'),
                  const SizedBox(height: 16),
                  _demandGroup('طلب متوسط', medium,
                      'باقي المنتجات المباعة بأكتر من قطعة'),
                  const SizedBox(height: 16),
                  _demandGroup('طلب قليل أو مفيش طلبات', low,
                      'صفر أو قطعة واحدة خلال الفترة'),
                  const SizedBox(height: 14),
                  _AreasCard(orders: orders),
                  const SizedBox(height: 12),
                  const Text(
                      'شهر = آخر ٣٠ يوم، سنة = آخر ٣٦٥ يوم. القيم تشمل التوصيل والخصم وليست صافي ربح. الإحصائيات من الطلبات المحمّلة على الجهاز.',
                      style:
                          TextStyle(fontSize: 10, color: kMuted, height: 1.6)),
                ])),
          );
        },
      );
  Widget _demandGroup(
          String title, List<(String, double)> items, String rule) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w900, color: kInk)),
        const SizedBox(height: 4),
        Text(rule, style: const TextStyle(fontSize: 10, color: kMuted)),
        const SizedBox(height: 10),
        AppCard(
            padding: const EdgeInsets.all(16),
            child: items.isEmpty
                ? const Text('مفيش منتجات في المجموعة دي',
                    style: TextStyle(color: kMuted, fontSize: 12))
                : Column(children: [
                    for (final item in items.take(10))
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(children: [
                            Expanded(
                                child: Text(item.$1,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700))),
                            Text(
                                '${item.$2 == item.$2.roundToDouble() ? '${item.$2.toStringAsFixed(0)} قطعة' : weightLabel(item.$2)}',
                                style: const TextStyle(
                                    color: kBlue, fontWeight: FontWeight.w800))
                          ])),
                    if (items.length > 10)
                      Text('و ${items.length - 10} منتج آخر',
                          style: const TextStyle(color: kMuted, fontSize: 10))
                  ])),
      ]);
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22)),
        const SizedBox(height: 12),
        Text(value,
            style: const TextStyle(
                fontSize: 25, fontWeight: FontWeight.w900, color: kInk)),
        Text(label, style: const TextStyle(fontSize: 11, color: kMuted))
      ]));
}

/// Orders by area. Everything here is computed from the orders the merchant has
/// confirmed, so a cancelled or still-pending order never moves a number, and
/// the votes come from the `zones` table, which is how a customer says they
/// want their area covered.
class _AreasCard extends StatefulWidget {
  const _AreasCard({required this.orders});

  /// The orders already filtered to the chosen period.
  final List<Order> orders;

  @override
  State<_AreasCard> createState() => _AreasCardState();
}

class _AreasCardState extends State<_AreasCard> {
  List<Map<String, dynamic>> _zones = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadZones();
  }

  Future<void> _loadZones() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    try {
      final rows = await supabase.select(
        'zones',
        columns: 'name,delivery_fee,active,votes',
        limit: 100,
      );
      if (!mounted) return;
      setState(() {
        _zones = [for (final row in rows) Map<String, dynamic>.from(row)];
        _loaded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _loaded = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Test orders from the shop's own QA runs carry a QA zone or a QA code and
    // must never move a real area number.
    bool isTest(Order o) {
      final zone = o.zoneName.trim().toUpperCase();
      if (zone == 'QA' || zone == 'TEST') return true;
      return o.code.toUpperCase().contains('QA');
    }

    final confirmed = widget.orders
        .where((o) => o.merchantConfirmed && !isTest(o))
        .toList(growable: false);
    final byZone = <String, (int, double)>{};
    for (final order in confirmed) {
      final zone = order.zoneName.trim();
      if (zone.isEmpty) continue;
      final old = byZone[zone];
      byZone[zone] = ((old?.$1 ?? 0) + 1, (old?.$2 ?? 0) + order.total);
    }
    final ranked = byZone.entries.toList()
      ..sort((a, b) => b.value.$1.compareTo(a.value.$1));
    final most = ranked.take(3).toList(growable: false);
    final least = ranked.reversed.take(3).toList(growable: false);
    final wanted = _zones
        .where((z) => z['active'] != true)
        .where((z) => ((z['votes'] as num?)?.toInt() ?? 0) > 0)
        .toList(growable: false);

    Widget line(String name, (int, double) value, Color color) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
            Text('${value.$1} طلب',
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(width: 10),
            Text(egp(value.$2),
                style: const TextStyle(fontSize: 11, color: kMuted)),
          ]),
        );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.map_outlined, size: 20, color: kBlue),
          SizedBox(width: 8),
          Text('المناطق',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w900, color: kInk)),
        ]),
        const SizedBox(height: 4),
        Text(
          'من ${confirmed.length} طلب مؤكد في الفترة المختارة — الطلبات اللي اتأكدت بس، '
          'والملغية واللي لسه بانتظارك مش محسوبة.',
          style: const TextStyle(fontSize: 10, color: kMuted),
        ),
        const SizedBox(height: 14),
        if (most.isEmpty)
          const Text('مفيش طلبات مؤكدة في الفترة دي لسه',
              style: TextStyle(fontSize: 12, color: kMuted))
        else ...[
          const Text('أكتر مناطق بتطلب',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w900, color: kInk)),
          const SizedBox(height: 8),
          for (final entry in most) line(entry.key, entry.value, kMint),
          const SizedBox(height: 8),
          const Text('أقل مناطق بتطلب',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w900, color: kInk)),
          const SizedBox(height: 8),
          for (final entry in least) line(entry.key, entry.value, kRose),
        ],
        const Divider(height: 26),
        Row(children: [
          const Icon(Icons.how_to_vote_outlined, size: 16, color: kMuted),
          const SizedBox(width: 6),
          const Text('مناطق متصوّت عليها',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
          const Spacer(),
          Text(_loaded ? '${_zones.length} منطقة' : '…',
              style: const TextStyle(fontSize: 10, color: kMuted)),
        ]),
        const SizedBox(height: 8),
        if (!_loaded)
          const Text('بنجيب أصوات المناطق…',
              style: TextStyle(fontSize: 11, color: kMuted))
        else if (wanted.isEmpty)
          const Text(
            'مفيش منطقة متصوّت عليها ولسه مش مغطاة — كل المناطق المتصوّت عليها مفتوحة.',
            style: TextStyle(fontSize: 11, color: kMuted),
          )
        else
          for (final zone in wanted)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Expanded(
                  child: Text('${zone['name']}',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800)),
                ),
                Text('${zone['votes']} صوت',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: kRose)),
              ]),
            ),
      ]),
    );
  }
}
