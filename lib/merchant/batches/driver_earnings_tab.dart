import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../services/supabase_service.dart';
import '../../widgets/ui.dart';

/// The driver's earnings account: what he is owed from delivery fees and
/// bonuses, and the payouts the merchant has already handed over.
class DriverEarningsTab extends StatefulWidget {
  const DriverEarningsTab({super.key});
  @override
  State<DriverEarningsTab> createState() => _DriverEarningsTabState();
}

class _DriverEarningsTabState extends State<DriverEarningsTab> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<dynamic> _rpc(String fn, [Map<String, dynamic>? params]) async {
    final client = SupabaseService.instance.client;
    if (client == null) return null;
    return await client.rpc(fn, params: params ?? const <String, dynamic>{});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (AppConfig.isDemo) {
      setState(() => _loading = false);
      return;
    }
    try {
      final raw = await _rpc('merchant_earnings_report');
      if (!mounted) return;
      final drivers = (raw is Map ? raw['drivers'] : null) as List?;
      setState(() {
        _rows = (drivers ?? const [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'مقدرناش نحمّل حسابات الكباتن.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// The payout covers everything earned up to today, so the merchant never
  /// pays a period twice.
  static String _today() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  static String _monday() {
    final n = DateTime.now();
    final monday = DateTime(n.year, n.month, n.day)
        .subtract(Duration(days: n.weekday - 1));
    return '${monday.year.toString().padLeft(4, '0')}-'
        '${monday.month.toString().padLeft(2, '0')}-'
        '${monday.day.toString().padLeft(2, '0')}';
  }

  Future<void> _markPaid(Map<String, dynamic> row) async {
    final balance = (row['balance_egp'] as num?) ?? 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تم دفع الحساب؟'),
        content: Text(
            'هيتسجل إنك دفعت ${egp(balance)} لـ ${row['name']}. '
            'الفلوس مش بتتحرك من التطبيق، ده إثبات إنك سلمتها.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('لسه')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('تم الدفع')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    try {
      final raw = await _rpc('merchant_mark_payout_paid', {
        'p_driver': row['driver_id'],
        'p_period_start': _monday(),
        'p_period_end': _today(),
      });
      final paid = raw is Map && raw['paid'] == true;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(paid
                ? 'اتسجل الدفع لـ ${row['name']}'
                : 'مفيش مستحقات لـ ${row['name']}')));
      }
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('مقدرناش نسجل الدفع')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setPeriod(Map<String, dynamic> row, String period) async {
    setState(() => _busy = true);
    try {
      await _rpc('merchant_set_payout_period',
          {'p_driver': row['driver_id'], 'p_period': period});
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('مقدرناش نحفظ ميعاد الدفع')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openDetails(Map<String, dynamic> row) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EarningsSheet(
        driverId: row['driver_id'].toString(),
        name: row['name']?.toString() ?? 'كابتن',
        rpc: _rpc,
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (AppConfig.isDemo) {
      return const EmptyState(
        emoji: '💵',
        title: 'وضع التجربة',
        body: 'حسابات الكباتن بتشتغل لما التطبيق يوصل بقاعدة البيانات.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!, style: const TextStyle(color: kRose)),
            ),
          AppCard(
            gradient: kMintGradient,
            padding: const EdgeInsets.all(18),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('حسابات الكباتن',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900)),
                  SizedBox(height: 6),
                  Text(
                    'لكل كابتن رصيد من سعر التوصيل لكل أوردر متسلّم، وزايد أي بونص. '
                    'لما تسلمه فلوسه دوس «تم الدفع» فيشوفها في تطبيقه.',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 12, height: 1.6),
                  ),
                ]),
          ),
          const SizedBox(height: 16),
          if (_rows.isEmpty)
            const EmptyState(
                emoji: '💵', title: 'مفيش كباتن', body: 'ضيف كابتن الأول.'),
          for (final row in _rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                padding: const EdgeInsets.all(15),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(row['name']?.toString() ?? 'كابتن',
                                    style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w900)),
                                Text(row['phone']?.toString() ?? '',
                                    style: const TextStyle(
                                        fontSize: 11, color: kMuted)),
                              ]),
                        ),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(egp((row['balance_egp'] as num?) ?? 0),
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: kMint)),
                              const Text('مستحق',
                                  style: TextStyle(
                                      fontSize: 10, color: kMuted)),
                            ]),
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        const Text('ميعاد الدفع:',
                            style:
                                TextStyle(fontSize: 11.5, color: kMuted)),
                        const SizedBox(width: 8),
                        for (final p in const ['weekly', 'monthly'])
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: ChoiceChip(
                              label: Text(p == 'weekly' ? 'أسبوعي' : 'شهري',
                                  style: const TextStyle(fontSize: 11)),
                              selected: (row['payout_period'] ?? 'weekly') == p,
                              onSelected: _busy
                                  ? null
                                  : (_) => _setPeriod(row, p),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 6),
                      Text(
                        'اتدفع قبل كده: ${egp((row['paid_total_egp'] as num?) ?? 0)}'
                        '${row['last_payout_at'] != null ? ' • آخر دفعة ${_date(row['last_payout_at'])}' : ''}',
                        style:
                            const TextStyle(fontSize: 11, color: kMuted),
                      ),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'تم الدفع',
                            icon: Icons.payments_outlined,
                            height: 46,
                            loading: _busy,
                            onTap: _busy ||
                                    ((row['balance_egp'] as num?) ?? 0) <= 0
                                ? null
                                : () => _markPaid(row),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SoftButton(
                            label: 'التفاصيل',
                            icon: Icons.receipt_long_outlined,
                            onTap: () => _openDetails(row)),
                      ]),
                    ]),
              ),
            ),
        ],
      ),
    );
  }

  static String _date(Object? iso) {
    final t = DateTime.tryParse(iso?.toString() ?? '');
    return t == null ? '—' : shortDate(t.toLocal());
  }
}

class _EarningsSheet extends StatefulWidget {
  const _EarningsSheet(
      {required this.driverId, required this.name, required this.rpc});
  final String driverId;
  final String name;
  final Future<dynamic> Function(String, [Map<String, dynamic>?]) rpc;
  @override
  State<_EarningsSheet> createState() => _EarningsSheetState();
}

class _EarningsSheetState extends State<_EarningsSheet> {
  bool _loading = true;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw =
          await widget.rpc('merchant_driver_earnings', {'p_driver': widget.driverId});
      if (!mounted) return;
      setState(
          () => _data = raw is Map ? Map<String, dynamic>.from(raw) : null);
    } catch (_) {
      if (mounted) setState(() => _data = null);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = (_data?['entries'] as List?) ?? const [];
    final payouts = (_data?['payouts'] as List?) ?? const [];
    return Container(
      height: MediaQuery.of(context).size.height * .78,
      decoration: const BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('حساب ${widget.name}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text(
                'المستحق: ${egp((_data?['balance_egp'] as num?) ?? 0)}'
                ' • اتدفع: ${egp((_data?['paid_total_egp'] as num?) ?? 0)}',
                style: const TextStyle(fontSize: 12, color: kInkSoft),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(children: [
                  const SectionHeader(title: 'الدفعات', emoji: '💵'),
                  if (payouts.isEmpty)
                    const Text('مفيش دفعات لسه.',
                        style: TextStyle(fontSize: 12, color: kMuted)),
                  for (final p in payouts)
                    if (p is Map)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          padding: const EdgeInsets.all(12),
                          child: Row(children: [
                            Expanded(
                              child: Text(
                                'دفعة ${shortDate(DateTime.tryParse(p['paid_at']?.toString() ?? '')?.toLocal() ?? DateTime.now())}',
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(egp((p['amount_egp'] as num?) ?? 0),
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: kMint)),
                          ]),
                        ),
                      ),
                  const SizedBox(height: 8),
                  const SectionHeader(title: 'الحركة', emoji: '📄'),
                  if (entries.isEmpty)
                    const Text('مفيش حركة لسه.',
                        style: TextStyle(fontSize: 12, color: kMuted)),
                  for (final e in entries)
                    if (e is Map)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(children: [
                          Icon(
                              e['kind'] == 'bonus'
                                  ? Icons.card_giftcard_rounded
                                  : Icons.delivery_dining_rounded,
                              size: 16,
                              color: e['kind'] == 'bonus' ? kViolet : kBlue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${e['note'] ?? ''}',
                              style: const TextStyle(
                                  fontSize: 12, color: kInkSoft),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (e['paid'] == true)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Text('مدفوع',
                                  style: TextStyle(
                                      fontSize: 10, color: kMint)),
                            ),
                          Text(egp((e['amount_egp'] as num?) ?? 0),
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                        ]),
                      ),
                ]),
              ),
            ]),
    );
  }
}
