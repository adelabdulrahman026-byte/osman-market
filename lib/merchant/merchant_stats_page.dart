import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';

/// «نظرة على متجرك» — the shop's numbers, from the server.
///
/// Every figure here comes from `merchant_stats`, which reads the live orders,
/// order lines, payments and zones for the chosen period. Nothing is computed
/// from the orders this phone happens to have loaded: that is what made the
/// screen look invented, because the phone's list is nearly empty.
///
/// A figure with no data shows zero with its label — never a blank, never a
/// guess — and a payment method with no orders still gets its slice of the
/// legend, because a missing slice reads as "we do not track this".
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

  /// The last seven days, oldest first: the week's rhythm under the hero number.
  List<Map<String, dynamic>> get daily => _list(raw['daily']);

  List<Map<String, dynamic>> get payments => _list(raw['payments']);
  Map<String, dynamic> get paymentsTotal => _map(raw['payments_total']);

  List<Map<String, dynamic>> get votedZones => _list(_zones['voted']);
  List<Map<String, dynamic>> get zonesByOrders => _list(_zones['by_orders']);
  List<Map<String, dynamic>> get zonesLeastOrders =>
      _list(_zones['least_orders']);

  /// The areas customers asked for that the shop does not cover: votes on a
  /// zone that is not open, and requests for an area with no zone at all.
  List<Map<String, dynamic>> get uncoveredZones => _list(_zones['uncovered']);

  int get zoneOrdersTotal => _int(_zones['orders_total']);

  /// Products customers asked to be told about («بلّغني»), with how many are
  /// waiting and the stock right now.
  List<Map<String, dynamic>> get watchlist => _list(raw['watchlist']);

  /// The day of the shop's last order, so zeros can say what they are.
  String get lastOrderDay {
    final value = raw['last_order_day']?.toString() ?? '';
    return value.length >= 10 ? value.substring(0, 10) : '';
  }

  /// One payment row per method, always all four, in the order the owner says
  /// them: visa, cash on delivery, wallet, then fawry.
  List<({String method, String label, int orders, double total, Color color})>
      get byMethod {
    const order = <(String, String, Color)>[
      ('card', 'فيزا / كارت', kBlue),
      ('cash', 'كاش عند الاستلام', kMint),
      ('wallet', 'محفظة عثمان', kViolet),
      ('fawry', 'فوري', kAmber),
    ];
    return [
      for (final entry in order)
        (
          method: entry.$1,
          label: entry.$2,
          color: entry.$3,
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

/// How the same numbers are drawn. The owner picks one.
enum StatsLayout {
  /// Colour blocks: a deep-blue hero with the week drawn under it, then solid
  /// colour tiles for the counters and coloured sections for everything else.
  blocks,

  /// Photo-led: the best sellers as pictures across the top, the money as one
  /// strong band under them, everything else compact beneath.
  photo,

  /// Control room: a dark page, big figures with thin dividers, and one bar per
  /// payment method and per zone.
  control,
}

/// What a stats response means.
///
/// One jsonb object is an answer, not the absence of one. The screen used to
/// read the call through a row-reader that treats a single object as "nothing
/// came back", so a perfectly good payload landed on the failure screen; this
/// keeps the two apart and is what the test pins down.
@visibleForTesting
({bool failed, MerchantStatsData? data}) readStatsResponse(
  Map<String, dynamic>? payload,
) =>
    payload == null
        ? (failed: true, data: null)
        : (failed: false, data: MerchantStatsData(payload));

class MerchantStatsPage extends StatefulWidget {
  const MerchantStatsPage({
    super.key,
    this.debugData,
    this.debugLayout,
    this.debugSave,
    this.debugImage,
    this.debugPhoto,
  });

  /// Test seam: draw the screen from a stats payload without a server.
  final Map<String, dynamic>? debugData;

  /// Test seam: which of the three layouts to draw.
  final StatsLayout? debugLayout;

  /// Test seam: the export call, so a render never reaches the network.
  final Future<String?> Function(String report, int days)? debugSave;

  /// Test seam: product pictures, so a render shows real thumbnails instead of
  /// the harness's broken-network placeholder.
  final ImageProvider Function(String url)? debugImage;

  /// Test seam: an already-decoded picture to draw in every product slot, so a
  /// render shows a real thumbnail without the test's network or asset pipeline.
  final ui.Image? debugPhoto;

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
  /// A range the owner picked himself. When it is set it is the period: the
  /// quick chips go dark and the range pill says which days the numbers are.
  DateTime? _from;
  DateTime? _to;
  StatsLayout _layout = StatsLayout.blocks;
  MerchantStatsData? _data;
  bool _loading = true;
  bool _failed = false;
  String _busyReport = '';
  String _note = '';

  @override
  void initState() {
    super.initState();
    _layout = widget.debugLayout ?? StatsLayout.blocks;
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
    // The tab is only reachable once the merchant is signed in, so the client
    // is there; a call with no client still answers null and the screen says so
    // rather than pretending the shop earned nothing.
    // merchant_stats answers one jsonb object, not a list of rows. rpcRows
    // treats anything that is not a list as "nothing came back", which turned a
    // good answer into the failure screen: the shop saw «مش عارفين نجيب أرقام
    // المتجر» while the function was returning its figures correctly. rpc()
    // returns the object as it is.
    final payload = await SupabaseService.instance.rpc('merchant_stats', {
      'p_days': _days,
      // Sent every time, null when no range is picked: the function's own
      // defaults are then not in play and the call matches its signature.
      'p_from': _from == null ? null : _isoDate(_from!),
      'p_to': _to == null ? null : _isoDate(_to!),
    });
    if (!mounted) return;
    final read = readStatsResponse(payload);
    setState(() {
      _loading = false;
      _failed = read.failed;
      if (read.data != null) _data = read.data;
    });
  }

  Future<void> _export(String report) async {
    if (_busyReport.isNotEmpty) return;
    setState(() {
      _busyReport = report;
      _note = '';
    });
    final seam = widget.debugSave;
    String? saved;
    try {
      saved = seam != null
          ? await seam(report, _days)
          : await _exportThroughServer(report);
    } catch (error) {
      debugPrint('export $report threw: $error');
      saved = null;
    }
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

  /// Asks the server for the workbook, writes it on the phone, and hands it to
  /// the system share sheet so it can go to Files, Drive, WhatsApp or mail.
  ///
  /// It used to ask for a save location with the desktop file dialog, which
  /// Android does not implement: the call threw, the button spun for ever and
  /// no file was ever written — which is exactly «تصدير مش بيحصل». Nothing in
  /// this path can throw out of here now: every failure becomes a sentence.
  Future<String?> _exportThroughServer(String report) async {
    try {
      final response = await SupabaseService.instance
          .invoke('merchant-export', {
        'report': report,
        'days': _days,
        if (_from != null && _to != null) ...{
          'from': _isoDate(_from!),
          'to': _isoDate(_to!),
        },
      });
      if (response == null) return null;
      final ok = response['ok'] == true;
      final base64Body = response['base64']?.toString() ?? '';
      if (!ok || base64Body.isEmpty) return null;
      final filename = response['filename']?.toString() ?? 'osman_$report.xlsx';
      final bytes = base64Decode(base64Body);

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$filename');
      await file.writeAsBytes(bytes, flush: true);

      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        subject: filename,
      ));
      return file.path;
    } catch (error) {
      debugPrint('export $report failed: $error');
      return null;
    }
  }

  bool get _dark => _layout == StatsLayout.control;

  @override
  Widget build(BuildContext context) {
    final data = _data;
    final background = _dark ? kBlueDeep : kBg;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: _dark ? kBlueDeep : kBlueDeep,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Image.asset('assets/demo/logo.png', height: 26),
            const SizedBox(width: 8),
            const Text(
              'نظرة على متجرك',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'تصدير إكسيل',
            icon: _busyReport.isNotEmpty
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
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
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 22),
                    children: [
                      switch (_layout) {
                        StatsLayout.blocks => _blocksLayout(data),
                        StatsLayout.photo => _photoLayout(data),
                        StatsLayout.control => _controlLayout(data),
                      },
                      if (_note.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          _note,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _dark ? Colors.white70 : kMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        'الأرقام من قاعدة البيانات للفترة المختارة، مش من الطلبات '
                        'المحمّلة على الجهاز. المسلّم هو اللي بيحسب فلوس، والملغي '
                        'بيتحسب في عدّاد الطلبات وبس.',
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.6,
                          color: _dark ? Colors.white38 : kMuted,
                        ),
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
              Image.asset('assets/demo/mascot.png', height: 92),
              const SizedBox(height: 12),
              Text(
                'مش عارفين نجيب أرقام المتجر دلوقتي.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _dark ? Colors.white : kInk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'الأرقام بتيجي من السيرفر مش من الجهاز، فلو النت وقع مش بنعرض '
                'رقم قديم على إنه جديد.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: _dark ? Colors.white60 : kMuted,
                ),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // A picked range replaces the chips, so the chips go visibly dim
            // while it is in force: otherwise «النهارده» still looks selected
            // on a screen that is showing November and December.
            Opacity(
              opacity: _from != null && _to != null ? 0.45 : 1,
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
            ),
            // The range control is not inside the scrolling chip row: it is the
            // way to see any other days, and it must be on screen without
            // scrolling for it.
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [_rangeChip(), const Spacer()]),
            ),
            if (_data != null && _data!.ordersTotal == 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 13, color: kAmber),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        _data!.lastOrderDay.isEmpty
                            ? 'مفيش طلبات في المدة دي — المتجر لسه مجاش له طلب.'
                            : 'مفيش طلبات في المدة دي. آخر طلب كان '
                                '${_dateLabel(DateTime.parse(_data!.lastOrderDay))}.',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (_data!.lastOrderDay.isNotEmpty)
                      GestureDetector(
                        onTap: _jumpToPeriodWithOrders,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: kSky,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'شوف الفترة اللي فيها طلبات',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              color: kBlueDeep,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            if (_from != null && _to != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(Icons.event_available_rounded,
                        size: 13, color: kSky),
                    const SizedBox(width: 5),
                    Text(
                      'الأرقام من ${_dateLabel(_from!)} إلى ${_dateLabel(_to!)}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _from = null;
                          _to = null;
                        });
                        if (widget.debugData == null) _load();
                      },
                      child: const Text(
                        'رجّع للفترات السريعة',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          color: kSky,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );

  /// «من تاريخ … إلى تاريخ»: the owner picks the days himself.
  Widget _rangeChip() {
    final custom = _from != null && _to != null;
    return GestureDetector(
      onTap: _pickRange,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: custom ? kSky : Colors.white.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: custom ? kSky : Colors.white.withValues(alpha: .35),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.date_range_rounded,
              size: 13,
              color: custom ? kBlueDeep : Colors.white,
            ),
            const SizedBox(width: 5),
            Text(
              custom
                  ? '${_dateLabel(_from!)} — ${_dateLabel(_to!)}'
                  : 'من تاريخ … إلى تاريخ',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: custom ? kBlueDeep : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final first = DateTime(now.year - 3);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: now,
      initialDateRange: _from != null && _to != null
          ? DateTimeRange(start: _from!, end: _to!)
          : DateTimeRange(
              start: now.subtract(const Duration(days: 6)),
              end: now,
            ),
      helpText: 'اختار المدة اللي عايز تشوفها',
      saveText: 'اعرض',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _from = DateTime(picked.start.year, picked.start.month, picked.start.day);
      _to = DateTime(picked.end.year, picked.end.month, picked.end.day);
    });
    if (widget.debugData == null) _load();
  }

  static String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String _dateLabel(DateTime date) =>
      '${trNum(date.day)}/${trNum(date.month)}/${trNum(date.year)}';

  Widget _periodChip(String label, int days) {
    final active = _from == null && _days == days;
    return GestureDetector(
      onTap: () {
        if (_days == days && _from == null) return;
        setState(() {
          _days = days;
          // A chip is a period: picking one gives up the custom range.
          _from = null;
          _to = null;
        });
        if (widget.debugData == null) _load();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? kSky : Colors.white.withValues(alpha: .12),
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

  // ─────────────────────────  A: colour blocks  ──────────────────────────

  Widget _blocksLayout(MerchantStatsData data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _hero(data),
          const SizedBox(height: 10),
          Row(
            children: [
              _tile('${trNum(data.ordersTotal)}', 'كل الطلبات', kBlue),
              const SizedBox(width: 8),
              _tile('${trNum(data.delivered)}', 'مسلّمة', kMint),
              const SizedBox(width: 8),
              _tile('${trNum(data.awaiting)}', 'بانتظار', kViolet),
              const SizedBox(width: 8),
              _tile('${trNum(data.cancelled)}', 'ملغية', kRose),
            ],
          ),
          const SizedBox(height: 12),
          _paymentsBlock(data),
          const SizedBox(height: 12),
          _zonesBlock(data),
          const SizedBox(height: 12),
          _productsBlock(data, photoFirst: true),
          const SizedBox(height: 12),
          _watchlistBlock(data),
        ],
      );

  /// «بلّغني»: the products customers asked to be told about, with how many are
  /// waiting and what is on the shelf right now. This is demand the shop was
  /// never shown anywhere.
  Widget _watchlistBlock(MerchantStatsData data) => _panel(
        background: const Color(0xFFF3EEFF),
        border: const Color(0xFFDFD3FF),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHead(
              'الناس مستنية',
              '${trNum(data.watchlist.length)} منتج',
              kViolet,
            ),
            const SizedBox(height: 2),
            const Text(
              'منتجات العملاء داسوا عليها «بلّغني» لما خلصت.',
              style: TextStyle(fontSize: 10, color: kMuted),
            ),
            const SizedBox(height: 8),
            if (data.watchlist.isEmpty)
              const Text(
                'مفيش حد داس «بلّغني» لسه. أول ما حد يطلب منتج خلصان هيبان هنا، '
                'ومعاه عدد اللي مستنيينه.',
                style: TextStyle(fontSize: 10, color: kMuted, height: 1.4),
              ),
            for (final item in data.watchlist.take(5))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: _thumb(
                            '${item['image_url'] ?? ''}', item['name']),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${item['name']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: kViolet.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _waitingLabel(item['watchers']),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: kViolet,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (data.watchlist.length > 5)
              _moreLink(
                shown: 5,
                total: data.watchlist.length,
                onTap: () => _openFullList(
                  'الناس مستنية',
                  [
                    for (final item in data.watchlist)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: _thumb(
                                    '${item['image_url'] ?? ''}', item['name']),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${item['name']}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: kInk,
                                ),
                              ),
                            ),
                            Text(
                              '${_waitingLabel(item['watchers'])} · '
                              'مخزون ${trNum(item['stock'] ?? 0)}',
                              style: const TextStyle(
                                  fontSize: 10.5, color: kMuted),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const Color(0xFFF3EEFF),
                ),
              ),
          ],
        ),
      );

  Widget _hero(MerchantStatsData data) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0B2A8C), kBlue, Color(0xFF7A5CFF)],
            begin: Alignment.bottomRight,
            end: Alignment.topLeft,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: kBlue.withValues(alpha: .25),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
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
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'آخر ٧ أيام',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              egp(data.revenue),
              style: const TextStyle(
                fontSize: 34,
                height: 1.1,
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'من ${trNum(data.delivered)} طلب مسلّم · متوسط ${egp(data.average)}',
              style: const TextStyle(color: Colors.white70, fontSize: 10.5),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 54,
              child: _WeekChart(days: data.daily, color: kSky),
            ),
          ],
        ),
      );

  Widget _tile(String value, String label, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  height: 1.1,
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9.5,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _paymentsBlock(MerchantStatsData data) {
    final methods = data.byMethod;
    final total = data.paymentsTotal;
    return _panel(
      background: const Color(0xFFEFF4FF),
      border: const Color(0xFFD8E4FF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHead('الدفع', 'الإجمالي ${egp(total['total'] ?? 0)}', kBlue),
          const SizedBox(height: 8),
          _segmentedBar(methods),
          const SizedBox(height: 10),
          for (final method in methods)
            _legendRow(
              method.label,
              method.color,
              method.orders == 0
                  ? '٠ طلب'
                  : '${trNum(method.orders)} طلب · ${egp(method.total)}',
            ),
          const Divider(height: 16),
          Row(
            children: [
              Text(
                '${trNum(total['orders'] ?? 0)} طلب مدفوع',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: kBlueDeep,
                ),
              ),
              const Spacer(),
              Text(
                egp(total['total'] ?? 0),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: kBlueDeep,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _zonesBlock(MerchantStatsData data) {
    final worked = data.zonesByOrders;
    final uncovered = data.uncoveredZones;
    final maxOrders = worked.fold<int>(
      0,
      (m, z) => math.max(m, (z['orders'] as num?)?.toInt() ?? 0),
    );
    return _panel(
      background: const Color(0xFFFFF6E8),
      border: const Color(0xFFF6E3C4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHead(
            'المناطق',
            worked.isEmpty
                ? 'مفيش طلبات في الفترة'
                : '${trNum(data.zoneOrdersTotal)} طلب على ${trNum(worked.length)} منطقة',
            kAmber,
          ),
          const SizedBox(height: 8),
          if (worked.isEmpty)
            const Text(
              'مفيش منطقة اشتغلت في الفترة دي. أول ما ييجي طلب هتلاقي هنا كل منطقة '
              'ونسبتها من الشغل.',
              style: TextStyle(fontSize: 11, color: kMuted, height: 1.5),
            )
          else
            for (final zone in worked.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${zone['name']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: kInk,
                            ),
                          ),
                        ),
                        Text(
                          '${trNum(zone['orders'] ?? 0)} طلب · '
                          '${_pct(zone['share'])} · '
                          '${egp(zone['total'] ?? 0)}',
                          style: const TextStyle(fontSize: 10, color: kMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: maxOrders == 0
                            ? 0
                            : ((zone['orders'] as num?)?.toDouble() ?? 0) /
                                maxOrders,
                        minHeight: 7,
                        backgroundColor: Colors.white,
                        valueColor: const AlwaysStoppedAnimation<Color>(kAmber),
                      ),
                    ),
                  ],
                ),
              ),
          if (worked.length > 6)
            _moreLink(
              shown: 6,
              total: worked.length,
              onTap: () => _openFullList(
                'المناطق',
                _allZoneRows(data),
                const Color(0xFFFFF6E8),
              ),
            ),
          // The section stays on the screen even with nothing in it: a section
          // that disappears reads as broken, and the owner cannot tell "nobody
          // asked" from "the screen lost it".
          const Divider(height: 18),
          const Text(
            'مناطق خارج التغطية والناس طلبتها',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: kRose,
            ),
          ),
          const SizedBox(height: 4),
          if (uncovered.isEmpty)
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'مفيش مناطق مطلوبة لسه. أي حد يصوّت لمنطقة مقفولة أو يطلب '
                    'منطقة جديدة هتلاقيها هنا.',
                    style: TextStyle(fontSize: 10, color: kMuted, height: 1.4),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${trNum(0)} صوت · ${trNum(0)} طلب إضافة',
                  style: const TextStyle(fontSize: 9.5, color: kMuted),
                ),
              ],
            )
          else
            for (final zone in uncovered.take(5))
              _legendRow(
                '${zone['name']}',
                kRose,
                [
                  if (((zone['votes'] as num?)?.toInt() ?? 0) > 0)
                    '${trNum(zone['votes'] ?? 0)} صوت',
                  if (((zone['requests'] as num?)?.toInt() ?? 0) > 0)
                    '${trNum(zone['requests'] ?? 0)} طلب إضافة',
                ].join(' · '),
              ),
        ],
      ),
    );
  }

  Widget _productsBlock(MerchantStatsData data, {bool photoFirst = false}) {
    final items = <(String, List<Map<String, dynamic>>, Color)>[
      ('الأكثر مبيعًا', data.top, kMint),
      ('طلب متوسط', data.mid, kBlue),
      ('طلب قليل', data.low, kRose),
    ];
    // The header, the rows under it and the «بيعرض» line all count the same
    // thing. The server's own count wins when it is there; the rows it sent
    // are the floor, so a header can never say zero over three products —
    // which is exactly what he read as «بيانات غلط».
    final listed = data.top.length + data.mid.length + data.low.length;
    final soldCount = math.max(data.soldProducts, listed);
    return _panel(
      background: const Color(0xFFEDFBF4),
      border: const Color(0xFFCFEFDF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHead(
            'المنتجات',
            soldCount == 0
                ? 'مفيش مبيعات في الفترة دي'
                : '${trNum(soldCount)} منتج اتباع في الفترة',
            kMint,
          ),
          // No sales at all in the period is one sentence. Three empty groups
          // repeated the same line three times and read as broken figures.
          if (soldCount == 0)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'مفيش منتج اتباع في الفترة دي.',
                style: TextStyle(fontSize: 10.5, color: kMuted),
              ),
            )
          else
            for (final group in items.where((g) => g.$2.isNotEmpty)) ...[
              const SizedBox(height: 8),
              Text(
                group.$1,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: group.$3,
                ),
              ),
              for (final item in group.$2.take(3)) _productRow(item, group.$3),
            ],
          if (soldCount > 0)
            _moreLink(
              shown: math.min(3, soldCount),
              total: soldCount,
              onTap: () => _openFullList(
                'المنتجات المباعة',
                _allProductRows(data),
                const Color(0xFFEDFBF4),
              ),
            )
          else if (data.lastOrderDay.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _jumpLink('شوف آخر فترة فيها مبيعات'),
            ),
        ],
      ),
    );
  }

  /// One obvious way out of a screen of zeros: the shop's own last order day is
  /// the period that has numbers, so a tap moves the screen there instead of
  /// leaving the owner to guess which chip to press.
  void _jumpToPeriodWithOrders() {
    final day = DateTime.tryParse(_data?.lastOrderDay ?? '');
    if (day == null) return;
    final to = DateTime(day.year, day.month, day.day);
    final from = to.subtract(const Duration(days: 29));
    setState(() {
      _from = from;
      _to = to;
      _note = '';
    });
    if (widget.debugData == null) _load();
  }

  /// «٥٠٪»، «١٢٫٥٪»: a whole share is never written «٥٠.٠».
  String _pct(Object? value) {
    final n = (value as num?)?.toDouble() ?? 0;
    final text =
        n == n.roundToDouble() ? n.toInt().toString() : n.toStringAsFixed(1);
    return '${trNum(text).replaceAll('.', '٫')}٪';
  }

  /// «١ مستني»، «٣ مستنيين»، «١٢ مستني»: the count says it the way a person
  /// would, not «٣ مستني».
  String _waitingLabel(Object? value) {
    final n = (value as num?)?.toInt() ?? 0;
    if (n == 1) return '١ مستني';
    if (n >= 2 && n <= 10) return '${trNum(n)} مستنيين';
    return '${trNum(n)} مستني';
  }

  Widget _jumpLink(String label) => InkWell(
        onTap: _jumpToPeriodWithOrders,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kLine),
          ),
          child: Row(
            children: [
              const Icon(Icons.history_rounded, size: 15, color: kBlueDeep),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: kBlueDeep,
                  ),
                ),
              ),
              const Icon(Icons.chevron_left_rounded, size: 16, color: kBlueDeep),
            ],
          ),
        ),
      );

  /// «بيعرض ٥ من ١١ — اعرض الكل»: a link that says how much is behind it, and
  /// opens a screen with all of it rather than a sheet that shows a few more.
  Widget _moreLink({
    required int shown,
    required int total,
    required VoidCallback onTap,
  }) =>
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kLine),
            ),
            child: Row(
              children: [
                Text(
                  'بيعرض ${trNum(shown)} من ${trNum(total)}',
                  style: const TextStyle(fontSize: 10.5, color: kMuted),
                ),
                const Spacer(),
                const Text(
                  'اعرض الكل',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: kBlueDeep,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_left_rounded,
                    size: 16, color: kBlueDeep),
              ],
            ),
          ),
        ),
      );

  List<Widget> _allZoneRows(MerchantStatsData data) {
    final worked = data.zonesByOrders;
    final maxOrders = worked.fold<int>(
      0,
      (m, z) => math.max(m, (z['orders'] as num?)?.toInt() ?? 0),
    );
    return [
      const Text('المناطق اللي حصل فيها شغل',
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w900, color: kInk)),
      const SizedBox(height: 6),
      if (worked.isEmpty)
        const Text(
          'مفيش منطقة اشتغلت في الفترة دي.',
          style: TextStyle(fontSize: 11, color: kMuted),
        )
      else
        for (final zone in worked)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${zone['name']}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: kInk,
                        ),
                      ),
                    ),
                    Text(
                      '${trNum(zone['orders'] ?? 0)} طلب · '
                      '${_pct(zone['share'])} · '
                      '${egp(zone['total'] ?? 0)}',
                      style: const TextStyle(fontSize: 10, color: kMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: maxOrders == 0
                        ? 0
                        : ((zone['orders'] as num?)?.toDouble() ?? 0) / maxOrders,
                    minHeight: 7,
                    backgroundColor: Colors.white,
                    valueColor: const AlwaysStoppedAnimation<Color>(kAmber),
                  ),
                ),
              ],
            ),
          ),
      if (data.uncoveredZones.isNotEmpty) ...[
        const SizedBox(height: 4),
        const Text('خارج التغطية والناس طلبتها',
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w900, color: kInk)),
        const SizedBox(height: 4),
        for (final zone in data.uncoveredZones)
          _legendRow(
            '${zone['name']}',
            kRose,
            [
              if (((zone['votes'] as num?)?.toInt() ?? 0) > 0)
                '${trNum(zone['votes'] ?? 0)} صوت',
              if (((zone['requests'] as num?)?.toInt() ?? 0) > 0)
                '${trNum(zone['requests'] ?? 0)} طلب إضافة',
            ].join(' · '),
          ),
      ],
    ];
  }

  List<Widget> _allProductRows(MerchantStatsData data) {
    final groups = <(String, List<Map<String, dynamic>>, Color)>[
      ('الأكثر مبيعًا', data.top, kMint),
      ('طلب متوسط', data.mid, kBlue),
      ('طلب قليل', data.low, kRose),
    ];
    return [
      for (final group in groups) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            group.$1,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: group.$3,
            ),
          ),
        ),
        if (group.$2.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'مفيش منتجات في المجموعة دي في الفترة.',
              style: TextStyle(fontSize: 11, color: kMuted),
            ),
          )
        else
          for (final item in group.$2) _productRow(item, group.$3),
        const SizedBox(height: 6),
      ],
    ];
  }

  void _openFullList(String title, List<Widget> children, Color background) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: kBlueDeep,
            foregroundColor: Colors.white,
            title: Text(
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
            children: children,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────  B: photo-led  ──────────────────────────────

  Widget _photoLayout(MerchantStatsData data) {
    final hero = data.top.isNotEmpty ? data.top : data.low;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A shop with one or two sellers would show one card and a lot of
        // empty strip, so few sellers are drawn as wide rows instead. The
        // picture stays the same size on the screen either way.
        if (hero.isEmpty)
          _photoEmpty()
        else if (hero.length <= 2)
          for (var i = 0; i < hero.length; i++) ...[
            _photoRow(hero[i], i == 0),
            if (i < hero.length - 1) const SizedBox(height: 8),
          ]
        else
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: hero.take(6).length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) =>
                  _photoCard(hero[index], index == 0),
            ),
          ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [kBlue, Color(0xFF5B7BFF)],
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'المسلّم في الفترة',
                    style: TextStyle(color: Colors.white70, fontSize: 10.5),
                  ),
                  Text(
                    egp(data.revenue),
                    style: const TextStyle(
                      fontSize: 27,
                      height: 1.15,
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${trNum(data.delivered)} طلب · متوسط ${egp(data.average)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 120,
                height: 56,
                child: _WeekChart(days: data.daily, color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _panel(
          background: Colors.white,
          border: kLine,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHead('الدفع', '${trNum(data.paymentsTotal['orders'] ?? 0)} طلب',
                  kBlue),
              const SizedBox(height: 8),
              _segmentedBar(data.byMethod),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final method in data.byMethod)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _dot(method.color),
                        const SizedBox(width: 4),
                        Text(
                          '${method.label} ${method.orders == 0 ? '٠' : trNum(method.orders)}',
                          style: const TextStyle(fontSize: 10, color: kInkSoft),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _zonesBlock(data),
        const SizedBox(height: 12),
        _productsBlock(data),
      ],
    );
  }

  Widget _photoRow(Map<String, dynamic> item, bool first) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: first ? kMint : kLine, width: first ? 2 : 1),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 78,
                height: 78,
                child: _thumb('${item['image_url'] ?? ''}', item['name']),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item['name']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.3,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${trNum(item['qty'] ?? 0)} قطعة اتباعت',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: kMint,
                    ),
                  ),
                ],
              ),
            ),
            Image.asset('assets/demo/mascot.png', height: 44),
          ],
        ),
      );

  Widget _photoCard(Map<String, dynamic> item, bool first) => Container(
        width: 132,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: first ? kMint : kLine, width: first ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: SizedBox(
                height: 96,
                child: _thumb('${item['image_url'] ?? ''}', item['name']),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item['name']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${trNum(item['qty'] ?? 0)} قطعة',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: kMint,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _photoEmpty() => Container(
        height: 130,
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            Image.asset('assets/demo/mascot.png', height: 90),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'لسه مفيش منتج اتباع في الفترة دي.\nأول طلب مسلّم هتلاقي صور المنتجات هنا.',
                style: TextStyle(fontSize: 11, height: 1.5, color: kInkSoft),
              ),
            ),
          ],
        ),
      );

  // ─────────────────────────  C: control room  ───────────────────────────

  Widget _controlLayout(MerchantStatsData data) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The money and its week in one dark tile, then the counters in rows
          // of equal tiles: nothing is squeezed into a column beside a big one.
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kSky.withValues(alpha: .45)),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'قيمة الطلبات المسلّمة',
                      style: TextStyle(fontSize: 10.5, color: Colors.white60),
                    ),
                    Text(
                      egp(data.revenue),
                      style: const TextStyle(
                        fontSize: 28,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        color: kSky,
                      ),
                    ),
                    Text(
                      '${trNum(data.delivered)} مسلّم · متوسط ${egp(data.average)}',
                      style: const TextStyle(fontSize: 10, color: Colors.white54),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: 130,
                  height: 54,
                  child: _WeekChart(days: data.daily, color: kSky, dark: true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _controlTile('${trNum(data.ordersTotal)}', 'كل الطلبات', Colors.white)),
              const SizedBox(width: 8),
              Expanded(child: _controlTile('${trNum(data.delivered)}', 'مسلّمة', kMint)),
              const SizedBox(width: 8),
              Expanded(child: _controlTile('${trNum(data.awaiting)}', 'بانتظار', kAmber)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _controlTile('${trNum(data.cancelled)}', 'ملغية', kRose)),
              const SizedBox(width: 8),
              Expanded(child: _controlTile('${trNum(data.active)}', 'شغالة', kBlue)),
            ],
          ),
          const SizedBox(height: 14),
          _controlSection(
            'الدفع',
            children: [
              _segmentedBar(data.byMethod, dark: true),
              const SizedBox(height: 10),
              for (final method in data.byMethod)
                _controlRow(
                  method.label,
                  method.orders == 0
                      ? '٠'
                      : '${trNum(method.orders)} · ${egp(method.total)}',
                  method.color,
                ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    'الإجمالي',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${trNum(data.paymentsTotal['orders'] ?? 0)} طلب · '
                    '${egp(data.paymentsTotal['total'] ?? 0)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: kSky,
                    ),
                  ),
                ],
              ),
            ],
          ),
          _controlSection(
            'المناطق',
            children: [
              if (data.zonesByOrders.isEmpty)
                const Text(
                  'مفيش منطقة اشتغلت في الفترة دي',
                  style: TextStyle(fontSize: 11, color: Colors.white54),
                )
              else
                for (final zone in data.zonesByOrders.take(4))
                  _controlRow(
                    '${zone['name']}',
                    '${trNum(zone['orders'] ?? 0)} طلب · ${_pct(zone['share'])}',
                    kAmber,
                  ),
              if (data.uncoveredZones.isNotEmpty)
                _controlRow(
                  'خارج التغطية',
                  data.uncoveredZones.map((z) => '${z['name']}').join(' · '),
                  kRose,
                ),
            ],
          ),
          _controlSection(
            'المنتجات',
            children: [
              if (data.top.isEmpty)
                const Text(
                  'مفيش منتج اتباع في الفترة دي',
                  style: TextStyle(fontSize: 11, color: Colors.white54),
                )
              else
                for (final item in data.top.take(4)) _controlProduct(item),
              if (data.watchlist.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '${trNum(data.watchlist.length)} منتج الناس مستنياها',
                  style: const TextStyle(fontSize: 10, color: Colors.white54),
                ),
              ],
            ],
          ),
        ],
      );

  Widget _controlTile(String value, String label, Color color,
          {bool big = false}) =>
      Container(
        padding: EdgeInsets.symmetric(vertical: big ? 16 : 10, horizontal: 10),
        decoration: BoxDecoration(
          color: color == Colors.white
              ? Colors.white.withValues(alpha: .08)
              : color.withValues(alpha: .22),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: color == Colors.white
                ? Colors.white.withValues(alpha: .16)
                : color.withValues(alpha: .55),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: big ? 24 : 17,
                height: 1.1,
                fontWeight: FontWeight.w900,
                color: color == Colors.white ? Colors.white : color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 9.5, color: Colors.white60),
            ),
          ],
        ),
      );

  Widget _controlSection(String title, {required List<Widget> children}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: .12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      );

  Widget _controlRow(String label, String value, Color color) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            _dot(color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      );

  Widget _controlProduct(Map<String, dynamic> item) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 38,
                height: 38,
                child: _thumb('${item['image_url'] ?? ''}', item['name']),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${item['name']}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${trNum(item['qty'] ?? 0)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: kSky,
              ),
            ),
          ],
        ),
      );

  // ─────────────────────────  shared pieces  ─────────────────────────────

  Widget _panel({
    required Color background,
    required Color border,
    required Widget child,
  }) =>
      Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
        ),
        child: child,
      );

  Widget _sectionHead(String title, String trailing, Color color) => Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          const Spacer(),
          Text(
            trailing,
            style: const TextStyle(fontSize: 9.5, color: kMuted),
          ),
        ],
      );

  Widget _dot(Color color) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _legendRow(String label, Color color, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            _dot(color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: kInkSoft,
              ),
            ),
          ],
        ),
      );

  /// One bar split by method, each slice as wide as its share of the money.
  /// When nothing has been paid yet the bar is drawn as four equal faint
  /// segments, so the legend still has something to point at.
  Widget _segmentedBar(
    List<({String method, String label, int orders, double total, Color color})>
        methods, {
    bool dark = false,
  }) {
    final sum = methods.fold<double>(0, (s, m) => s + m.total);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 14,
        child: Row(
          children: [
            for (final method in methods)
              Expanded(
                flex: sum <= 0
                    ? 1
                    : math.max(1, ((method.total / sum) * 1000).round()),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: .5),
                  color: sum <= 0
                      ? (dark
                          ? Colors.white.withValues(alpha: .10)
                          : method.color.withValues(alpha: .18))
                      : method.color,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _productRow(Map<String, dynamic> item, Color accent) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: SizedBox(
                width: 32,
                height: 32,
                child: _thumb('${item['image_url'] ?? ''}', item['name']),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${item['name']}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${trNum(item['qty'] ?? 0)} قطعة',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
      );

  /// The product's own picture. A URL the phone cannot load falls back to the
  /// name's first letter on the accent colour, so a row is never a broken box.
  Widget _thumb(String url, Object? name) {
    final fallback = Container(
      color: const Color(0xFFE6EEFF),
      alignment: Alignment.center,
      child: Text(
        '${name ?? ''}'.characters.isEmpty
            ? '؟'
            : '${name ?? ''}'.characters.first,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: kBlue,
        ),
      ),
    );
    final photo = widget.debugPhoto;
    if (photo != null) {
      return _PaintedThumb(image: photo);
    }
    if (url.isEmpty) return fallback;
    final provider = widget.debugImage?.call(url);
    if (provider != null) {
      return Image(image: provider, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback);
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
    );
  }
}

/// Seven bars, one per day: the week's rhythm under the hero number. Drawn, not
/// a library, so it costs nothing and matches the accent it is given.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.color, this.dark = false});

  final List<Map<String, dynamic>> days;
  final Color color;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WeekPainter(days: days, color: color, dark: dark),
      child: const SizedBox.expand(),
    );
  }
}

class _WeekPainter extends CustomPainter {
  _WeekPainter({required this.days, required this.color, required this.dark});

  final List<Map<String, dynamic>> days;
  final Color color;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final values = [
      for (final day in days)
        ((day['revenue'] as num?)?.toDouble() ?? 0),
    ];
    final maxValue = values.fold<double>(0, (m, v) => v > m ? v : m);
    final slot = size.width / values.length;
    final barWidth = math.min(slot * .56, 18.0);
    final base = Paint()..color = Colors.white.withValues(alpha: dark ? .10 : .22);
    for (var i = 0; i < values.length; i++) {
      final left = i * slot + (slot - barWidth) / 2;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 0, barWidth, size.height),
        const Radius.circular(6),
      );
      canvas.drawRRect(rrect, base);
      final ratio = maxValue <= 0 ? 0.0 : (values[i] / maxValue).clamp(0.0, 1.0);
      // A day with nothing still shows a floor of colour, so the week reads as
      // seven days and not as five.
      final height = math.max(size.height * (maxValue <= 0 ? .12 : .12),
          size.height * ratio);
      final filled = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, size.height - height, barWidth, height),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        filled,
        Paint()..color = values[i] == 0 ? color.withValues(alpha: .35) : color,
      );
    }
  }

  @override
  bool shouldRepaint(_WeekPainter old) =>
      old.days != days || old.color != color || old.dark != dark;
}


/// A product picture drawn straight onto a canvas.
///
/// The render tests hand in a decoded image instead of a URL: an Image widget
/// in a widget test waits on the engine's image pipeline, which never finishes
/// inside the fake clock, and the screenshot then catches an empty slot.
class _PaintedThumb extends StatelessWidget {
  const _PaintedThumb({required this.image});

  final ui.Image image;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ThumbPainter(image), child: const SizedBox.expand());
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter(this.image);

  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    paintImage(
      canvas: canvas,
      rect: Rect.fromLTWH(0, 0, size.width, size.height),
      image: image,
      fit: BoxFit.cover,
      alignment: Alignment.center,
    );
  }

  @override
  bool shouldRepaint(_ThumbPainter old) => old.image != image;
}
