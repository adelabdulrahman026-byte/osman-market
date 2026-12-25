import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';

/// «نظرة على متجرك» — the shop's numbers, from the server.
///
/// Every figure on this screen comes from `merchant_stats`, which reads the
/// live orders, order lines, payments and zones for the chosen period. Nothing
/// is computed from the orders this phone happens to have loaded: that is what
/// made the screen look invented, because the phone's list is nearly empty.
///
/// A figure with no data shows zero with its label — never a blank, never a
/// guess — and a payment method with no orders still gets its row, because a
/// missing row reads as "we do not track this" instead of "nobody paid this way
/// yet".
class MerchantStatsData {
  MerchantStatsData(this.raw);

  final Map<String, dynamic> raw;

  int get days => _int(raw['days']);
  Map<String, dynamic> get _orders => _map(raw['orders']);
  Map<String, dynamic> get _money => _map(raw['money']);
  Map<String, dynamic> get _products => _map(raw['products']);
  Map<String, dynamic> get _zones => _map(raw['zones']);

  int get ordersTotal => _int(_orders['total']);
  int get delivered => _int(_orders['delivered']);
  int get cancelled => _int(_orders['cancelled']);
  int get awaiting => _int(_orders['awaiting']);
  int get active => _int(_orders['active']);

  double get revenue => _num(_money['revenue']);
  double get average => _num(_money['average']);
  double get deliveryFees => _num(_money['delivery_fees']);
  double get discounts => _num(_money['discounts']);

  int get soldProducts => _int(_products['sold_products']);
  int get neverSold => _int(_products['never_sold']);
  int get midCount => _int(_products['mid_count']);

  List<Map<String, dynamic>> get top => _list(_products['top']);
  List<Map<String, dynamic>> get mid => _list(_products['mid']);
  List<Map<String, dynamic>> get low => _list(_products['low']);

  List<Map<String, dynamic>> get payments => _list(raw['payments']);
  Map<String, dynamic> get paymentsTotal => _map(raw['payments_total']);

  List<Map<String, dynamic>> get votedZones => _list(_zones['voted']);
  List<Map<String, dynamic>> get zonesByOrders => _list(_zones['by_orders']);
  List<Map<String, dynamic>> get zonesLeastOrders =>
      _list(_zones['least_orders']);

  /// One payment row per method, always all four, in the order the owner says
  /// them: visa, cash on delivery, wallet, then fawry.
  List<({String method, String label, int orders, double total})> get byMethod {
    const order = <(String, String)>[
      ('card', 'فيزا / كارت'),
      ('cash', 'كاش عند الاستلام'),
      ('wallet', 'محفظة عثمان'),
      ('fawry', 'فوري'),
    ];
    return [
      for (final entry in order)
        (
          method: entry.$1,
          label: entry.$2,
          orders: _int(_findPayment(entry.$1)['orders']),
          total: _num(_findPayment(entry.$1)['total']),
        ),
    ];
  }

  Map<String, dynamic> _findPayment(String method) {
    for (final row in payments) {
      if (row['method']?.toString() == method) return row;
    }
    return const {};
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : const {};

  static List<Map<String, dynamic>> _list(Object? value) => value is List
      ? [
          for (final item in value)
            if (item is Map) Map<String, dynamic>.from(item),
        ]
      : const [];

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('${value ?? ''}') ?? 0;
  }

  static double _num(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse('${value ?? ''}') ?? 0;
  }
}

/// How the same numbers are laid out. The owner picks one; the difference is
/// organisation and density, not colour.
enum StatsLayout {
  /// Numbers in a strip at the top, then small cards side by side.
  cards,

  /// One sheet: a section header and its rows, no separate cards, tightest.
  statement,

  /// Rows with bars: each figure drawn against the biggest one, so the shape of
  /// the period reads before the numbers do.
  bars,
}

class MerchantStatsPage extends StatefulWidget {
  const MerchantStatsPage({
    super.key,
    this.debugData,
    this.debugLayout,
    this.debugSave,
  });

  /// Test seam: draw the screen from a stats payload without a server.
  final Map<String, dynamic>? debugData;

  /// Test seam: which of the three layouts to draw.
  final StatsLayout? debugLayout;

  /// Test seam: the export call, so a render never reaches the network.
  final Future<String?> Function(String report, int days)? debugSave;

  @override
  State<MerchantStatsPage> createState() => _MerchantStatsPageState();
}

class _MerchantStatsPageState extends State<MerchantStatsPage> {
  static const periods = <(String, int)>[
    ('النهارده', 1),
    ('يومين', 2),
    ('٣ أيام', 3),
    ('أسبوع', 7),
    ('شهر', 30),
    ('سنة', 365),
  ];

  int _days = 1;
  StatsLayout _layout = StatsLayout.cards;
  MerchantStatsData? _data;
  bool _loading = true;
  bool _failed = false;
  String _busyReport = '';
  String _note = '';

  @override
  void initState() {
    super.initState();
    _layout = widget.debugLayout ?? StatsLayout.cards;
    final seed = widget.debugData;
    if (seed != null) {
      _data = MerchantStatsData(seed);
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    final rows = await SupabaseService.instance
        .rpcRows('merchant_stats', {'p_days': _days});
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failed = rows == null || rows.isEmpty;
      if (rows != null && rows.isNotEmpty) {
        _data = MerchantStatsData(rows.first);
      }
    });
  }

  Future<void> _export(String report) async {
    if (_busyReport.isNotEmpty) return;
    setState(() {
      _busyReport = report;
      _note = '';
    });
    final seam = widget.debugSave;
    final saved = seam != null
        ? await seam(report, _days)
        : await _exportThroughServer(report);
    if (!mounted) return;
    setState(() {
      _busyReport = '';
      _note = saved == null
          ? 'الملف ماتعملش. جرّب تاني.'
          : saved.isEmpty
              ? 'مفيش بيانات تتصدّر في الفترة دي.'
              : 'تم التصدير: $saved';
    });
  }

  /// Asks the server for the workbook, then writes it where the merchant picks.
  /// The sheet is built server-side so the file and the screen always agree.
  Future<String?> _exportThroughServer(String report) async {
    final response = await SupabaseService.instance
        .invoke('merchant-export', {'report': report, 'days': _days});
    if (response == null) return null;
    final base64Body = response['base64']?.toString() ?? '';
    if (base64Body.isEmpty) return null;
    final filename = response['filename']?.toString() ??
        'osman_$report.xlsx';
    final bytes = base64Decode(base64Body);
    final location = await getSaveLocation(suggestedName: filename);
    if (location == null) return '';
    final file = XFile.fromData(
      Uint8List.fromList(bytes),
      name: filename,
      mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
    await file.saveTo(location.path);
    return location.path;
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text(
          'نظرة على متجرك',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'تصدير إكسيل',
            icon: _busyReport.isNotEmpty
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.download_rounded),
            onSelected: _export,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'stats', child: Text('تصدير الإحصائيات')),
              PopupMenuItem(value: 'zones', child: Text('تصدير المناطق')),
              PopupMenuItem(value: 'customers', child: Text('تصدير العملاء')),
            ],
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
          _periodBar(),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: _failed || data == null
                ? _failedBody()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
                    children: [
                      switch (_layout) {
                        StatsLayout.cards => _cardsLayout(data),
                        StatsLayout.statement => _statementLayout(data),
                        StatsLayout.bars => _barsLayout(data),
                      },
                      if (_note.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          _note,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: kMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      const Text(
                        'الأرقام من قاعدة البيانات للفترة المختارة، مش من الطلبات '
                        'المحمّلة على الجهاز. المسلّم هو اللي بيحسب فلوس، والملغي '
                        'بيتحسب في عدّاد الطلبات وبس. القيم تشمل التوصيل والخصم '
                        'وليست صافي ربح.',
                        style: TextStyle(fontSize: 10, color: kMuted, height: 1.6),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _failedBody() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 34, color: kMuted),
              const SizedBox(height: 10),
              const Text(
                'مش عارفين نجيب أرقام المتجر دلوقتي.',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'الأرقام دي بتيجي من السيرفر، مش من الجهاز، فلو النت وقع مش '
                'بنعرض رقم قديم على إنه جديد.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: kMuted, height: 1.5),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: const Text('جرّب تاني')),
            ],
          ),
        ),
      );

  Widget _periodBar() => Container(
        color: kBlueDeep,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final period in periods) ...[
                _periodChip(period.$1, period.$2),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
      );

  Widget _periodChip(String label, int days) {
    final active = _days == days;
    return GestureDetector(
      onTap: () {
        if (_days == days) return;
        setState(() => _days = days);
        if (widget.debugData == null) _load();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.white.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: active ? kBlueDeep : Colors.white,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────  A: numbers, then cards  ─────────────────────

  Widget _cardsLayout(MerchantStatsData data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _kpiStrip(data),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _paymentsCard(data, compact: true)),
              const SizedBox(width: 10),
              Expanded(child: _zonesCard(data, compact: true)),
            ],
          ),
          const SizedBox(height: 10),
          _productsCard(data, compact: true),
        ],
      );

  Widget _kpiStrip(MerchantStatsData data) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [kBlue, Color(0xFF1345C2)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'قيمة الطلبات المسلّمة',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  'من ${trNum(data.delivered)} طلب مسلّم',
                  style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              egp(data.revenue),
              style: const TextStyle(
                fontSize: 26,
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _miniKpi('${trNum(data.ordersTotal)}', 'كل الطلبات'),
                _miniKpi('${trNum(data.awaiting)}', 'بانتظار القبول'),
                _miniKpi('${trNum(data.cancelled)}', 'ملغية'),
                _miniKpi(egp(data.average), 'متوسط الطلب'),
              ],
            ),
          ],
        ),
      );

  Widget _miniKpi(String value, String label) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 9.5),
            ),
          ],
        ),
      );

  Widget _paymentsCard(MerchantStatsData data, {bool compact = false}) {
    final total = data.paymentsTotal;
    return _section(
      icon: Icons.credit_card_rounded,
      title: 'الدفع',
      trailing: '${trNum(total['orders'])} طلب',
      children: [
        for (final row in data.byMethod)
          _kvRow(
            row.label,
            row.orders == 0
                ? '٠ طلب'
                : '${trNum(row.orders)} · ${egp(row.total)}',
            dim: row.orders == 0,
          ),
        const Divider(height: 14),
        _kvRow(
          'الإجمالي',
          '${trNum(total['orders'])} · ${egp(total['total'] ?? 0)}',
          strong: true,
        ),
      ],
    );
  }

  Widget _zonesCard(MerchantStatsData data, {bool compact = false}) {
    final voted = data.votedZones;
    return _section(
      icon: Icons.how_to_vote_rounded,
      title: 'المناطق',
      trailing: voted.isEmpty ? 'مفيش تصويت' : '${trNum(voted.length)} متصوّت',
      children: [
        if (voted.isEmpty)
          const Text(
            'مفيش منطقة متصوّت عليها لسه.',
            style: TextStyle(fontSize: 11, color: kMuted),
          )
        else
          for (final zone in voted.take(compact ? 4 : 10))
            _kvRow(
              '${zone['name']}',
              '${trNum(zone['votes'])} صوت · ${trNum(zone['orders'])} طلب',
              strong: false,
            ),
        if (voted.length > (compact ? 4 : 10))
          Text(
            'و ${trNum(voted.length - (compact ? 4 : 10))} منطقة كمان',
            style: const TextStyle(fontSize: 10, color: kMuted),
          ),
        const Divider(height: 14),
        for (final zone in data.zonesByOrders.take(compact ? 2 : 5))
          _kvRow(
            '${zone['name']}',
            '${trNum(zone['orders'])} طلب · ${egp(zone['total'] ?? 0)}',
            dim: true,
          ),
      ],
    );
  }

  Widget _productsCard(MerchantStatsData data, {bool compact = false}) {
    // All three groups at once, two rows each: the owner asked for the product
    // name in the best, the middle and the least selling, and a tab that hides
    // two of them answers a different question than the one he asked.
    Widget group(String label, List<Map<String, dynamic>> items, String empty) =>
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: kMuted,
                ),
              ),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    empty,
                    style: const TextStyle(fontSize: 10.5, color: kMuted),
                  ),
                )
              else
                for (var i = 0; i < items.length && i < 2; i++)
                  _kvRow(
                    '${items[i]['name']}',
                    '${trNum(items[i]['qty'])} قطعة',
                    strong: label == 'الأكثر مبيعًا' && i == 0,
                  ),
            ],
          ),
        );

    return _section(
      icon: Icons.inventory_2_rounded,
      title: 'المنتجات',
      trailing:
          '${trNum(data.soldProducts)} اتباع · ${trNum(data.neverSold)} بدون مبيعات',
      children: [
        group('الأكثر مبيعًا', data.top, 'مفيش منتج اتباع في الفترة دي لسه.'),
        group('طلب متوسط', data.mid, 'بتظهر لما يبقى فيه منتجات مباعة كفاية.'),
        group('طلب قليل', data.low, 'مفيش منتج بمبيعات قليلة في الفترة دي.'),
        if (data.midCount > data.mid.length)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'و ${trNum(data.midCount - data.mid.length)} منتج في المجموعة المتوسطة',
              style: const TextStyle(fontSize: 10, color: kMuted),
            ),
          ),
      ],
    );
  }

  // ─────────────────────────  B: one statement sheet  ─────────────────────

  Widget _statementLayout(MerchantStatsData data) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(
                children: [
                  Text(
                    egp(data.revenue),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'قيمة الطلبات المسلّمة',
                    style: TextStyle(fontSize: 10.5, color: kMuted),
                  ),
                  const Spacer(),
                  Text(
                    '${trNum(data.delivered)} مسلّم / ${trNum(data.ordersTotal)} طلب',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: kBlueDeep,
                    ),
                  ),
                ],
              ),
            ),
            _sheetDivider(),
            _sheetSection('الطلبات', [
              _kvRow('كل الطلبات', trNum(data.ordersTotal)),
              _kvRow('مسلّمة', trNum(data.delivered)),
              _kvRow('شغالة', trNum(data.active)),
              _kvRow('بانتظار القبول', trNum(data.awaiting)),
              _kvRow('ملغية', trNum(data.cancelled)),
              _kvRow('متوسط الطلب المسلّم', egp(data.average)),
              _kvRow('التوصيل', egp(data.deliveryFees)),
              _kvRow('الخصومات', egp(data.discounts)),
            ]),
            _sheetDivider(),
            _sheetSection('الدفع', [
              for (final row in data.byMethod)
                _kvRow(
                  row.label,
                  row.orders == 0
                      ? 'مفيش طلبات'
                      : '${trNum(row.orders)} طلب · ${egp(row.total)}',
                  dim: row.orders == 0,
                ),
              _kvRow(
                'الإجمالي',
                '${trNum(data.paymentsTotal['orders'])} طلب · '
                    '${egp(data.paymentsTotal['total'] ?? 0)}',
                strong: true,
              ),
            ]),
            _sheetDivider(),
            _sheetSection('المنتجات', [
              _kvRow('منتجات اتباعت', trNum(data.soldProducts)),
              _kvRow('بدون مبيعات', trNum(data.neverSold)),
              for (final group in <(String, List<Map<String, dynamic>>)>[
                ('الأكثر مبيعًا', data.top),
                ('طلب متوسط', data.mid),
                ('طلب قليل', data.low),
              ]) ...[
                _groupHeader(group.$1),
                if (group.$2.isEmpty)
                  _kvRow('—', 'مفيش منتجات', dim: true)
                else
                  for (final item in group.$2.take(3))
                    _kvRow('${item['name']}', '${trNum(item['qty'])} قطعة'),
              ],
            ]),
            _sheetDivider(),
            _sheetSection('المناطق', [
              if (data.votedZones.isEmpty)
                _kvRow('متصوّت عليها', 'مفيش تصويت لسه', dim: true)
              else
                for (final zone in data.votedZones.take(6))
                  _kvRow(
                    '${zone['name']}',
                    '${trNum(zone['votes'])} صوت · ${trNum(zone['orders'])} طلب',
                  ),
              _groupHeader('حسب الطلبات'),
              if (data.zonesByOrders.isEmpty)
                _kvRow('—', 'مفيش طلبات', dim: true)
              else
                for (final zone in data.zonesByOrders.take(3))
                  _kvRow(
                    '${zone['name']}',
                    '${trNum(zone['orders'])} طلب · ${egp(zone['total'] ?? 0)}',
                  ),
            ]),
          ],
        ),
      );

  Widget _sheetSection(String title, List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 2),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: kBlueDeep,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Column(children: children),
          ),
        ],
      );

  Widget _sheetDivider() =>
      const Divider(height: 1, thickness: 1, color: kLine);

  Widget _groupHeader(String title) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 2),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: kMuted,
          ),
        ),
      );

  // ─────────────────────────  C: rows with bars  ──────────────────────────

  Widget _barsLayout(MerchantStatsData data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kLine),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      egp(data.revenue),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text('قيمة المسلّم',
                        style: TextStyle(fontSize: 10.5, color: kMuted)),
                    const Spacer(),
                    _pill('${trNum(data.ordersTotal)} طلب'),
                    const SizedBox(width: 6),
                    _pill('${trNum(data.delivered)} مسلّم', color: kMint),
                  ],
                ),
                const SizedBox(height: 10),
                _barRow('مسلّمة', data.delivered, data.ordersTotal, kMint),
                _barRow('شغالة', data.active, data.ordersTotal, kBlue),
                _barRow('بانتظار القبول', data.awaiting, data.ordersTotal, kViolet),
                _barRow('ملغية', data.cancelled, data.ordersTotal, kRose),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _barSection(
            title: 'الدفع',
            note: 'الإجمالي ${egp(data.paymentsTotal['total'] ?? 0)}',
            rows: [
              for (final row in data.byMethod)
                (
                  label: row.label,
                  value: row.total,
                  caption: row.orders == 0
                      ? 'مفيش طلبات'
                      : '${trNum(row.orders)} طلب · ${egp(row.total)}',
                  color: const [kBlue, kMint, kViolet, kAmber][
                      data.byMethod.indexOf(row) % 4],
                ),
            ],
          ),
          const SizedBox(height: 10),
          _barSection(
            title: 'المناطق',
            note: data.votedZones.isEmpty
                ? 'مفيش تصويت لسه'
                : '${trNum(data.votedZones.length)} منطقة متصوّت عليها',
            rows: [
              for (final zone in data.votedZones.take(6))
                (
                  label: '${zone['name']}',
                  value: (zone['votes'] as num?)?.toDouble() ?? 0,
                  caption: '${trNum(zone['votes'])} صوت · '
                      '${trNum(zone['orders'])} طلب',
                  color: kAmber,
                ),
              for (final zone in data.zonesByOrders.take(3))
                (
                  label: '${zone['name']}',
                  value: (zone['orders'] as num?)?.toDouble() ?? 0,
                  caption: '${trNum(zone['orders'])} طلب · ${egp(zone['total'] ?? 0)}',
                  color: kBlue,
                ),
            ],
          ),
          const SizedBox(height: 10),
          _barSection(
            title: 'المنتجات',
            note: '${trNum(data.soldProducts)} اتباع · ${trNum(data.neverSold)} بدون مبيعات',
            rows: [
              for (final item in data.top.take(5))
                (
                  label: '${item['name']}',
                  value: (item['qty'] as num?)?.toDouble() ?? 0,
                  caption: '${trNum(item['qty'])} قطعة',
                  color: kMint,
                ),
              for (final item in data.low.take(3))
                (
                  label: '${item['name']}',
                  value: (item['qty'] as num?)?.toDouble() ?? 0,
                  caption: '${trNum(item['qty'])} قطعة',
                  color: kRose,
                ),
            ],
          ),
        ],
      );

  Widget _pill(String text, {Color color = kBlue}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      );

  Widget _barRow(String label, int value, int max, Color color) {
    final ratio = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 7,
                backgroundColor: kLine,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 26,
            child: Text(
              trNum(value),
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                color: kInk,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barSection({
    required String title,
    required String note,
    required List<({String label, double value, String caption, Color color})> rows,
  }) {
    final max = rows.fold<double>(0, (m, r) => r.value > m ? r.value : m);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const Spacer(),
              Text(
                note,
                style: const TextStyle(fontSize: 10, color: kMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            const Text('مفيش بيانات في الفترة دي.',
                style: TextStyle(fontSize: 11, color: kMuted))
          else
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            row.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          row.caption,
                          style: const TextStyle(fontSize: 10, color: kMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: max <= 0 ? 0 : (row.value / max).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: kLine,
                        valueColor: AlwaysStoppedAnimation<Color>(row.color),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  // ─────────────────────────  shared pieces  ──────────────────────────────

  Widget _section({
    required IconData icon,
    required String title,
    String? trailing,
    required List<Widget> children,
  }) =>
      Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: kBlueDeep),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                const Spacer(),
                if (trailing != null)
                  Text(
                    trailing,
                    style: const TextStyle(fontSize: 9.5, color: kMuted),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      );

  Widget _kvRow(String label, String value,
      {bool strong = false, bool dim = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
                color: dim ? kMuted : kInk,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w800,
              color: dim ? kMuted : kBlueDeep,
            ),
          ),
        ],
      ),
    );
  }
}
