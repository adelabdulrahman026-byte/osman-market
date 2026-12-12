import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import '../services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'merchant_content_page.dart';
import 'merchant_orders_page.dart';
import 'merchant_products_page.dart';
import 'state.dart';

/// Merchant home: tabbed. Tabs = Orders | Products | Content | Stats.
class MerchantDashboard extends StatefulWidget {
  const MerchantDashboard({super.key});

  @override
  State<MerchantDashboard> createState() => _MerchantDashboardState();
}

class _MerchantDashboardState extends State<MerchantDashboard> {
  static const _tabs = <(IconData, IconData, String)>[
    (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'الطلبات'),
    (Icons.inventory_2_rounded, Icons.inventory_2_outlined, 'المنتجات'),
    (Icons.bar_chart_rounded, Icons.analytics_rounded, 'إحصائيات'),
    (
      Icons.dashboard_customize_rounded,
      Icons.dashboard_customize_outlined,
      'المحتوى'
    ),
  ];
  int _tab = 0;
  bool _stockDialogOpen = false;
  final Map<String, String> _stockAcknowledged = {};
  bool _ackReady = false;
  @override
  void initState() {
    super.initState();
    MerchantState.instance.addListener(_checkStock);
    _loadAcknowledgements();
  }

  Future<void> _loadAcknowledgements() async {
    final prefs = await SharedPreferences.getInstance();
    for (final p in MerchantState.instance.products) {
      final token = prefs.getString('stock.ack.${p.id}');
      if (token != null) _stockAcknowledged[p.id] = token;
    }
    _ackReady = true;
    _checkStock();
  }

  @override
  void dispose() {
    MerchantState.instance.removeListener(_checkStock);
    super.dispose();
  }

  String _stockToken(Product p) => '${p.stock}:${p.lowStockThreshold}';
  void _checkStock() {
    if (!mounted || !_ackReady || _stockDialogOpen) return;
    final candidates = MerchantState.instance.products
        .where((p) =>
            p.stock <= p.lowStockThreshold &&
            _stockAcknowledged[p.id] != _stockToken(p))
        .toList();
    if (candidates.isEmpty) return;
    _stockDialogOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final p = candidates.first;
      final id = ('low-stock:${p.id}').hashCode & 0x7fffffff;
      await NotificationService.instance.showAlert(
          id: id,
          title: 'المخزون قرب يخلص',
          body: '${p.name}: باقي ${p.stock} ${p.unit}',
          payload: 'stock:${p.id}');
      if (!mounted) {
        await NotificationService.instance.cancelAlert(id);
        return;
      }
      await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => PopScope(
              canPop: false,
              child: AlertDialog(
                  icon: const Icon(Icons.inventory_2_outlined,
                      color: kAmber, size: 34),
                  title: const Text('خلي بالك، المنتج قرب يخلص'),
                  content: Text(
                      '${p.name}\nالمتبقي: ${p.stock} ${p.unit}\nحد التنبيه: ${p.lowStockThreshold}'),
                  actions: [
                    TextButton(
                        onPressed: () async {
                          await NotificationService.instance.cancelAlert(id);
                          _stockAcknowledged[p.id] = _stockToken(p);
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setString(
                              'stock.ack.${p.id}', _stockToken(p));
                          if (dialogContext.mounted)
                            Navigator.of(dialogContext).pop();
                        },
                        child: const Text('تمام، استلمت التنبيه'))
                  ])));
      _stockDialogOpen = false;
      _checkStock();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: IndexedStack(
        index: _tab,
        children: const [
          MerchantOrdersPage(),
          MerchantProductsPage(),
          MerchantStats(),
          MerchantContentPage(),
        ],
      ),
      bottomNavigationBar: _navBar,
    );
  }

  /// Floating pill nav matching the customer app's bottom bar.
  Widget get _navBar => SafeArea(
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
            children: List.generate(_tabs.length, (i) {
              final item = _tabs[i];
              final active = _tab == i;
              return Expanded(
                child: PressableScale(
                  onTap: () => setState(() => _tab = i),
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
                        Icon(
                          active ? item.$1 : item.$2,
                          size: 21,
                          color: active ? kBlue : kMuted,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.$3,
                          style: TextStyle(
                            fontSize: 10,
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
          final products = <String, (String, int)>{};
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
                              )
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
                  const SizedBox(height: 12),
                  const Text(
                      'شهر = آخر ٣٠ يوم، سنة = آخر ٣٦٥ يوم. القيم تشمل التوصيل والخصم وليست صافي ربح. الإحصائيات من الطلبات المحمّلة على الجهاز.',
                      style:
                          TextStyle(fontSize: 10, color: kMuted, height: 1.6)),
                ])),
          );
        },
      );
  Widget _demandGroup(String title, List<(String, int)> items, String rule) =>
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
                            Text('${item.$2} قطعة',
                                style: const TextStyle(
                                    color: kBlue, fontWeight: FontWeight.w800))
                          ])),
                    if (items.length > 10)
                      Text('و ${items.length - 10} منتج آخر',
                          style: const TextStyle(color: kMuted, fontSize: 10))
                  ]))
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
