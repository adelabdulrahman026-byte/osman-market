import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// The driver's own screen: whether he is available, his score and batch, his
/// bonus progress and his earnings.
class DriverScorePage extends StatefulWidget {
  const DriverScorePage({super.key});
  @override
  State<DriverScorePage> createState() => _DriverScorePageState();
}

const _driverMetrics = <String, String>{
  'acceptance': 'نسبة القبول',
  'on_time': 'الالتزام بالوقت',
  'rating': 'تقييم العملاء',
  'completion': 'إتمام الطلبات',
  'attendance': 'الحضور',
  'productivity': 'الإنتاجية',
};

class _DriverScorePageState extends State<DriverScorePage> {
  bool _loading = true;
  String? _error;
  bool _busy = false;
  Map<String, dynamic>? _score;
  Map<String, dynamic>? _bonus;
  Map<String, dynamic>? _earnings;
  Map<String, dynamic>? _shift;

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
      final score = await _rpc('driver_score_me');
      final bonus = await _rpc('driver_bonus_me');
      final earnings = await _rpc('driver_earnings_me');
      final shift = await _rpc('driver_shift_status');
      if (!mounted) return;
      setState(() {
        _score = score is Map ? Map<String, dynamic>.from(score) : null;
        _bonus = bonus is Map ? Map<String, dynamic>.from(bonus) : null;
        _earnings = earnings is Map ? Map<String, dynamic>.from(earnings) : null;
        _shift = shift is Map ? Map<String, dynamic>.from(shift) : null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'مقدرناش نحمّل بياناتك. اسحب لتحديث.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleDuty(bool on) async {
    setState(() => _busy = true);
    try {
      final error = await DeliveryState.instance.setOnline(on);
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      }
      await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool get _onShift => _shift?['on_shift'] == true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('درجتي وحسابي',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_error!,
                          style: const TextStyle(color: kRose)),
                    ),
                  _dutyCard(),
                  const SizedBox(height: 14),
                  _scoreCard(),
                  const SizedBox(height: 14),
                  _bonusCard(),
                  const SizedBox(height: 14),
                  _earningsCard(),
                ],
              ),
            ),
    );
  }

  Widget _dutyCard() {
    final started = _shift?['shift']?['started_at'];
    final workMessage = DeliveryState.instance.workApprovalMessage;
    return AppCard(
      gradient: _onShift ? kMintGradient : kHeroGradient,
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_onShift && workMessage == null ? 'أنت متاح' : 'أنت غير متاح',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(
                    workMessage ?? (_onShift
                        ? 'الشيفت بدأ ${started != null ? clockTime(DateTime.parse(started.toString()).toLocal()) : 'دلوقتي'}'
                        : 'لما تبقى متاح، الطلبات تيجي عليك والشيفت يبدأ.'),
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 12, height: 1.5),
                  ),
                ]),
          ),
          Switch.adaptive(
            value: _onShift,
            activeTrackColor: Colors.white,
            onChanged: _busy ? null : _toggleDuty,
          ),
        ]),
      ]),
    );
  }

  Widget _scoreCard() {
    final score = _score?['score'];
    final batch = _score?['batch_label']?.toString();
    final components = (_score?['components'] as Map?) ?? const {};
    final available = ((_score?['available'] as List?) ?? const [])
        .map((e) => e.toString())
        .toSet();
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(
            child: Text('درجتي',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
          ),
          if (batch != null)
            TagChip(
                label: batch,
                emoji: '🏅',
                bg: kMint.withValues(alpha: .12),
                fg: kMint),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(score == null ? '—' : '$score',
              style: const TextStyle(
                  fontSize: 34, fontWeight: FontWeight.w900, color: kBlue)),
          const Padding(
            padding: EdgeInsets.only(bottom: 6, right: 6),
            child: Text('من ١٠٠',
                style: TextStyle(fontSize: 11, color: kMuted)),
          ),
        ]),
        if (score != null) ...[
          const SizedBox(height: 8),
          LinearProgressBar(value: (score as num).toDouble() / 100),
        ],
        if (score == null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'لسه محتاج ${_score?['min_orders_for_score'] ?? 5} أوردرات مكتملة عشان تظهر درجتك.',
              style: const TextStyle(
                  fontSize: 11.5, color: kAmber, height: 1.5),
            ),
          ),
        const SizedBox(height: 12),
        for (final entry in _driverMetrics.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Expanded(
                child: Text(entry.value,
                    style: const TextStyle(fontSize: 12, color: kInkSoft)),
              ),
              Text(
                available.contains(entry.key)
                    ? '${(components[entry.key] as Map?)?['value'] ?? 0}%'
                    : 'لسه مش متاح',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: available.contains(entry.key) ? kInk : kMuted),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _bonusCard() {
    final rules = (_bonus?['rules'] as List?) ?? const [];
    final due = (_bonus?['due_egp'] as num?) ?? 0;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(
            child: Text('البونص',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
          ),
          TagChip(
              label: 'مستحق ${egp(due)}',
              bg: kViolet.withValues(alpha: .12),
              fg: kViolet),
        ]),
        if (rules.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('مفيش بونص شغال دلوقتي.',
                style: TextStyle(fontSize: 12, color: kMuted)),
          ),
        for (final r in rules)
          if (r is Map)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text(r['title']?.toString() ?? 'بونص',
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w700)),
                      ),
                      Text('${r['reward_egp']} ج.م',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 6),
                    LinearProgressBar(
                      value: (((r['state'] as Map?)?['percent'] as num?)
                                  ?.toDouble() ??
                              0) /
                          100,
                      colors: const [Color(0xFFB794FF), Color(0xFF7C4DFF)],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(r['state'] as Map?)?['value'] ?? 0} من ${(r['state'] as Map?)?['target'] ?? 0}',
                      style: const TextStyle(fontSize: 10.5, color: kMuted),
                    ),
                  ]),
            ),
      ]),
    );
  }

  Widget _earningsCard() {
    final balance = (_earnings?['balance_egp'] as num?) ?? 0;
    final paid = (_earnings?['paid_total_egp'] as num?) ?? 0;
    final period = _earnings?['payout_period'] == 'monthly' ? 'شهري' : 'أسبوعي';
    final payouts = (_earnings?['payouts'] as List?) ?? const [];
    final entries = (_earnings?['entries'] as List?) ?? const [];
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('حسابي',
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(egp(balance),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: kMint)),
                  const Text('مستحق ليك',
                      style: TextStyle(fontSize: 11, color: kMuted)),
                ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(egp(paid),
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: kInkSoft)),
            Text('اتدفع • $period',
                style: const TextStyle(fontSize: 10.5, color: kMuted)),
          ]),
        ]),
        if (payouts.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text('آخر الدفعات',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: kInk)),
          for (final p in payouts.take(4))
            if (p is Map)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(children: [
                  const Icon(Icons.check_circle_rounded,
                      size: 15, color: kMint),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'اتدفع ${shortDate(DateTime.tryParse(p['paid_at']?.toString() ?? '')?.toLocal() ?? DateTime.now())}',
                      style: const TextStyle(fontSize: 11.5, color: kInkSoft),
                    ),
                  ),
                  Text(egp((p['amount_egp'] as num?) ?? 0),
                      style: const TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.w800)),
                ]),
              ),
        ],
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text('آخر الحركة',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: kInk)),
          for (final e in entries.take(6))
            if (e is Map)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Row(children: [
                  Icon(
                      e['kind'] == 'bonus'
                          ? Icons.card_giftcard_rounded
                          : Icons.delivery_dining_rounded,
                      size: 14,
                      color: e['kind'] == 'bonus' ? kViolet : kBlue),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('${e['note'] ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(fontSize: 11.5, color: kInkSoft)),
                  ),
                  Text(egp((e['amount_egp'] as num?) ?? 0),
                      style: const TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.w700)),
                ]),
              ),
        ],
      ]),
    );
  }
}
