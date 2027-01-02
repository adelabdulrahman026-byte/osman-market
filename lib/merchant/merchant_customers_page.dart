import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'data_export.dart';
import 'merchant_art.dart';
import 'state.dart';

/// عميل واحد في الفترة المختارة.
class _CustomerTotals {
  const _CustomerTotals({
    required this.id,
    required this.name,
    required this.phone,
    required this.orders,
    required this.total,
    this.lastOrderAt,
  });

  final String id;
  final String name;
  final String phone;
  final int orders;
  final double total;
  final DateTime? lastOrderAt;

  /// الاسم اللي يتعرض: اسم العميل، وإلا رقمه، وإلا كلمة مفهومة.
  ///
  /// قاعدة البيانات بترجّع أحيانًا معرّف الحساب في خانة الاسم لما العميل
  /// مسجّلش اسم، وده مش اسم يتعرض لحد — بنعتبره فاضي وننزل على الموبايل.
  String get label {
    final shown = name.trim();
    if (shown.isNotEmpty && !_looksLikeId(shown)) return shown;
    final phoneShown = phone.trim();
    if (phoneShown.isNotEmpty && !_looksLikeId(phoneShown)) return phoneShown;
    return 'عميل';
  }
}

/// هل النص ده معرّف حساب (UUID) مش اسم؟ المستخدم ميشوفش حاجة زي كده.
bool _looksLikeId(String value) => RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
        r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$')
    .hasMatch(value.trim());

/// شاشة العملاء: منتقي فترة فوق، وتحته كارت لكل عميل فيه اسمه ورقمه وعدد
/// طلباته وإجمالي اللي صرفه في الفترة. الدوسة على العميل تفتح معاملاته هو بس
/// في نفس الفترة.
class MerchantCustomersPage extends StatefulWidget {
  const MerchantCustomersPage({super.key});

  @override
  State<MerchantCustomersPage> createState() => _MerchantCustomersPageState();
}

class _MerchantCustomersPageState extends State<MerchantCustomersPage> {
  late DateTimeRange _range = _defaultRange();
  List<_CustomerTotals> _rows = const [];
  bool _loading = true;
  String? _error;

  static DateTimeRange _defaultRange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTimeRange(
        start: today.subtract(const Duration(days: 6)),
        end: today.add(const Duration(days: 1)));
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final from = _range.start;
    final to = _range.end;
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final rows = await supabase.rpcRows('merchant_customer_totals', {
        'p_from': from.toUtc().toIso8601String(),
        'p_to': to.toUtc().toIso8601String(),
      });
      if (!mounted) return;
      if (rows != null) {
        setState(() {
          _rows = [
            for (final row in rows)
              _CustomerTotals(
                id: row['customer_id']?.toString() ?? '',
                name: row['customer_name']?.toString() ?? '',
                phone: row['customer_phone']?.toString() ?? '',
                orders: (row['orders_count'] as num?)?.toInt() ?? 0,
                total: (row['total_spent'] as num?)?.toDouble() ?? 0,
                lastOrderAt:
                    DateTime.tryParse(row['last_order_at']?.toString() ?? '')
                        ?.toLocal(),
              ),
          ];
          _loading = false;
        });
        return;
      }
    }
    // الاحتياطي: لو الدالة لسه مش موجودة على السيرفر، اجمع من الطلبات اللي
    // على الجهاز في نفس الفترة — نفس الأرقام، بس على اللي اتحمّل بس.
    final byCustomer = <String, _CustomerTotals>{};
    for (final order in MerchantState.instance.orders) {
      final at = order.createdAt;
      if (at.isBefore(from) || !at.isBefore(to)) continue;
      if (order.status == OrderStatus.cancelled) continue;
      final key = order.customerDisplayPhone.trim().isNotEmpty
          ? order.customerDisplayPhone.trim()
          : order.customerDisplayName.trim();
      final previous = byCustomer[key];
      byCustomer[key] = _CustomerTotals(
        id: key,
        name: order.customerDisplayName,
        phone: order.customerDisplayPhone,
        orders: (previous?.orders ?? 0) + 1,
        total: (previous?.total ?? 0) + order.total,
        lastOrderAt: previous?.lastOrderAt == null ||
                at.isAfter(previous!.lastOrderAt!)
            ? at
            : previous.lastOrderAt,
      );
    }
    final list = byCustomer.values.toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    if (!mounted) return;
    setState(() {
      _rows = list;
      _loading = false;
      if (list.isEmpty && !supabase.isReady) {
        _error = 'محتاج نت وصل بالإنترنت عشان نجيب معاملات العملاء';
      }
    });
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: DateTimeRange(
          start: _range.start, end: _range.end.subtract(const Duration(days: 1))),
      locale: const Locale('ar'),
      helpText: 'اختار الفترة',
      saveText: 'تم',
    );
    if (picked == null) return;
    setState(() {
      _range = DateTimeRange(
          start: picked.start,
          end: picked.end.add(const Duration(days: 1)));
    });
    await _load();
  }

  String get _rangeLabel {
    String d(DateTime x) => '${trNum(x.day)}/${trNum(x.month)}/${trNum(x.year)}';
    final lastDay = _range.end.subtract(const Duration(days: 1));
    return '${d(_range.start)} ← ${d(lastDay)}';
  }

  double get _grandTotal =>
      _rows.fold<double>(0, (sum, row) => sum + row.total);

  bool _exporting = false;

  /// تصدير العملاء ومعاملاتهم في نفس الفترة المختارة على الشاشة.
  Future<void> _export() async {
    if (_exporting || _rows.isEmpty) return;
    setState(() => _exporting = true);
    try {
      final path = await exportCustomersToFile(
        from: _range.start,
        to: _range.end.subtract(const Duration(seconds: 1)),
        customers: [
          for (final row in _rows)
            CustomerExportRow(
              name: row.label,
              phone: row.phone,
              orders: row.orders,
              total: row.total,
              lastOrderAt: row.lastOrderAt,
            ),
        ],
      );
    if (!mounted) return;
    if (path == null) return; // cancelled
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(path.isEmpty ? 'مفيش عملاء في الفترة دي' : 'تم التصدير لإكسيل — $path')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('مقدرناش نصدّر: $error')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text(
          'العملاء',
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'تصدير لإكسيل',
            icon: const Icon(Icons.table_view_rounded),
            onPressed: _exporting || _rows.isEmpty ? null : _export,
          ),
          IconButton(
              tooltip: 'تحديث',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _load),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
          children: [
            MerchantArtHeader(
              art: MerchantArt.customers,
              title: 'العملاء',
              body: 'مين بيشتري منك، بكام، وآخر مرة امتى',
              stats: [
                MerchantArtStat('${trNum(_rows.length)} عميل', kBlue),
                MerchantArtStat(
                    '${trNum(_rows.fold<int>(0, (a, r) => a + r.orders))} طلب',
                    kMint),
              ],
            ),
            const SizedBox(height: 10),
            _rangeCard(),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              EmptyState(emoji: '⚠️', title: _error!, body: '')
            else if (_rows.isEmpty)
              const EmptyState(
                emoji: '👥',
                title: 'مفيش معاملات في الفترة دي',
                body: 'جرّب توسّع الفترة أو اختار أيام تانية',
              )
            else
              for (final row in _rows) _customerCard(row),
          ],
        ),
      ),
    );
  }

  Widget _rangeCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: _pickRange,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الفترة',
              style: TextStyle(
                  fontSize: 10.5, fontWeight: FontWeight.w800, color: kMuted),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: kBlue.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      _rangeLabel,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: kBlue),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.calendar_month_rounded,
                    size: 18, color: kBlue),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${trNum(_rows.length)} عميل',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: kMuted)),
                Text('إجمالي ${trNum(_grandTotal.round())} ج.م',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: kBlue)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _customerCard(_CustomerTotals row) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MerchantCustomerOrdersPage(
              customer: row,
              from: _range.start,
              to: _range.end,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                  color: Color(0xFFEDF3FF), shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text(
                row.label.characters.first,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w900, color: kBlue),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.label,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w900, color: kInk),
                  ),
                  if (row.phone.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(row.phone,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                              fontSize: 10, color: kMuted)),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${trNum(row.orders)} طلب',
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w800, color: kInk)),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('${trNum(row.total.round())} ج.م',
                      style: const TextStyle(
                          fontSize: 10, fontWeight: FontWeight.w800,
                          color: kMuted)),
                ),
              ],
            ),
            const Icon(Icons.chevron_left_rounded, size: 18, color: kMuted),
          ],
        ),
      ),
    );
  }
}

/// معاملات عميل واحد في نفس الفترة.
class MerchantCustomerOrdersPage extends StatefulWidget {
  const MerchantCustomerOrdersPage({
    super.key,
    required this.customer,
    required this.from,
    required this.to,
  });

  final _CustomerTotals customer;
  final DateTime from;
  final DateTime to;

  @override
  State<MerchantCustomerOrdersPage> createState() =>
      _MerchantCustomerOrdersPageState();
}

class _MerchantCustomerOrdersPageState
    extends State<MerchantCustomerOrdersPage> {
  List<Map<String, dynamic>> _rows = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (supabase.isReady && client != null && widget.customer.id.isNotEmpty) {
      try {
        final rows = await client
            .from('orders')
            .select('id,code,status,total,created_at')
            .eq('user_id', widget.customer.id)
            .gte('created_at', widget.from.toUtc().toIso8601String())
            .lt('created_at', widget.to.toUtc().toIso8601String())
            .order('created_at', ascending: false)
            .limit(200);
        if (!mounted) return;
        setState(() {
          _rows = [for (final row in rows) Map<String, dynamic>.from(row)];
          _loading = false;
        });
        return;
      } catch (_) {
        // يقع على طلبات الجهاز تحت.
      }
    }
    final phone = widget.customer.phone.trim();
    final local = [
      for (final order in MerchantState.instance.orders)
        if ((phone.isEmpty || order.customerDisplayPhone.trim() == phone) &&
            !order.createdAt.isBefore(widget.from) &&
            order.createdAt.isBefore(widget.to))
          {
            'code': order.code,
            'status': order.status.name,
            'total': order.total,
            // مفتاح محلي للعرض بس — مش بيتكتب على السيرفر.
            'at': order.createdAt.toIso8601String(),
          }
    ];
    if (!mounted) return;
    setState(() {
      _rows = local;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final customer = widget.customer;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: Text(
          customer.label,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${trNum(customer.orders)} طلب في الفترة',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w900)),
                Text('${trNum(customer.total.round())} ج.م',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: kBlue)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_rows.isEmpty)
            const EmptyState(
                emoji: '🧾', title: 'مفيش معاملات في الفترة دي', body: '')
          else
            for (final row in _rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(row['code']?.toString() ?? '',
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w900)),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                _dateLabel((row['at'] ?? row['created_at'])
                                        ?.toString() ??
                                    ''),
                                style: const TextStyle(
                                    fontSize: 10, color: kMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${trNum(((row['total'] as num?)?.toDouble() ?? 0).round())} ج.م',
                        style: const TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  static String _dateLabel(String iso) {
    final at = DateTime.tryParse(iso)?.toLocal();
    if (at == null) return '';
    final hour = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final suffix = at.hour < 12 ? 'ص' : 'م';
    return '${trNum(at.day)}/${trNum(at.month)} · ${trNum(hour)}:'
        '${at.minute.toString().padLeft(2, '0')} $suffix';
  }
}
