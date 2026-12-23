import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../services/supabase_service.dart';
import '../../widgets/ui.dart';

/// The merchant's control room for the driver batches: the six weights, the
/// six bands, and every driver's score and batch right now.
class DriverScoresTab extends StatefulWidget {
  const DriverScoresTab({super.key});
  @override
  State<DriverScoresTab> createState() => _DriverScoresTabState();
}

class _Metric {
  const _Metric(this.key, this.label, this.hint);
  final String key;
  final String label;
  final String hint;
}

const _metrics = <_Metric>[
  _Metric('acceptance', 'نسبة القبول', 'من الطلبات اللي اتعرضت عليه'),
  _Metric('on_time', 'الالتزام بالوقت', 'الطلبات اللي وصلت في وقتها'),
  _Metric('rating', 'تقييم العميل', 'متوسط تقييم العملاء له'),
  _Metric('completion', 'إتمام الطلبات', 'الطلبات اللي خلّصها من اللي اتاخدت'),
  _Metric('attendance', 'الحضور', 'أيام الشغل مقابل المستهدف'),
  _Metric('productivity', 'الإنتاجية', 'أوردرات في ساعة الشغل'),
  _Metric('complaints', 'الشكاوى', 'بتخصم من الدرجة، مش وزن موجب'),
];

const _headStyle =
    TextStyle(fontSize: 10.5, color: kMuted, fontWeight: FontWeight.w700);

class _DriverScoresTabState extends State<DriverScoresTab> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _board;
  final Map<String, TextEditingController> _weights = {};
  final Map<String, TextEditingController> _targets = {};
  final Map<int, Map<String, TextEditingController>> _bands = {};
  bool _saving = false;

  static const _targetLabels = <String, List<String>>{
    'window_days': ['مدة الحساب', 'كام يوم ترجع لورا'],
    'min_orders_for_score': ['أقل عدد أوردرات', 'تحت كده مفيش درجة'],
    'attendance_target_days': ['أيام الحضور المستهدفة', 'في الأسبوع'],
    'productivity_target': ['هدف الأوردرات في الساعة', 'اللي بياخد ١٠٠٪'],
    'min_shift_minutes': ['أقل مدة شيفت', 'بالدقايق، أقل من كده مش بيتحسب'],
    'max_shift_hours': ['أقصى مدة شيفت', 'بالساعات، عشان الشيفت المنسي'],
    'on_time_grace_minutes': ['سماحية التأخير', 'بالدقايق'],
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _weights.values) {
      c.dispose();
    }
    for (final c in _targets.values) {
      c.dispose();
    }
    for (final row in _bands.values) {
      for (final c in row.values) {
        c.dispose();
      }
    }
    super.dispose();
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
      setState(() {
        _loading = false;
        _board = null;
      });
      return;
    }
    try {
      final raw = await _rpc('merchant_driver_scoreboard');
      final board = raw is Map ? Map<String, dynamic>.from(raw) : null;
      if (!mounted) return;
      setState(() {
        _board = board;
        _fillControllers(board);
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'مقدرناش نحمّل درجات الكباتن. اتأكد إن قاعدة البيانات محدّثة.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _fillControllers(Map<String, dynamic>? board) {
    final settings = (board?['settings'] as Map?) ?? const {};
    for (final m in _metrics) {
      final c = _weights.putIfAbsent(m.key, () => TextEditingController());
      c.text = _numText(settings['w_${m.key}']);
    }
    for (final k in _targetLabels.keys) {
      final c = _targets.putIfAbsent(k, () => TextEditingController());
      c.text = _numText(settings[k]);
    }
    final tiers = (board?['tiers'] as List?) ?? const [];
    for (final t in tiers) {
      if (t is! Map) continue;
      final no = (t['batch_no'] as num).toInt();
      final row = _bands.putIfAbsent(no, () => {});
      for (final field in const [
        'min_score',
        'priority',
        'incentive_egp',
        'delivery_fee_delta'
      ]) {
        final c = row.putIfAbsent(field, () => TextEditingController());
        c.text = _numText(t[field]);
      }
    }
  }

  static String _numText(Object? v) {
    if (v == null) return '';
    if (v is num) {
      return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
    }
    return v.toString();
  }

  double? _parse(String? s) {
    if (s == null || s.trim().isEmpty) return null;
    return double.tryParse(s.trim().replaceAll(',', '.'));
  }

  Future<void> _saveSettings() async {
    final settings = <String, dynamic>{};
    for (final m in _metrics) {
      final v = _parse(_weights[m.key]?.text);
      if (v != null) settings['w_${m.key}'] = v;
    }
    for (final k in _targetLabels.keys) {
      final v = _parse(_targets[k]?.text);
      if (v == null) continue;
      settings[k] =
          k == 'productivity_target' || k == 'max_shift_hours' ? v : v.toInt();
    }
    final tiers = <Map<String, dynamic>>[];
    for (final entry in _bands.entries) {
      final row = entry.value;
      tiers.add({
        'batch_no': entry.key,
        'min_score': _parse(row['min_score']?.text),
        'priority': _parse(row['priority']?.text)?.toInt(),
        'incentive_egp': _parse(row['incentive_egp']?.text),
        'delivery_fee_delta': _parse(row['delivery_fee_delta']?.text),
      });
    }
    await _save({'settings': settings, 'tiers': tiers});
  }

  Future<void> _save(Map<String, dynamic> payload) async {
    setState(() => _saving = true);
    try {
      await _rpc('merchant_save_score_settings', {'p_payload': payload});
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('اتحفظت الإعدادات')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('مقدرناش نحفظ. راجع الأرقام وجرب تاني')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _archiveWeek() async {
    setState(() => _saving = true);
    try {
      final raw = await _rpc('merchant_archive_week');
      final n = raw is Map ? raw['archived'] : null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('اتأرشف الأسبوع لـ ${n ?? 0} كابتن')));
      }
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('مقدرناش نأرشف الأسبوع')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (AppConfig.isDemo) {
      return const EmptyState(
        emoji: '📊',
        title: 'وضع التجربة',
        body: 'درجات الكباتن بتظهر لما التطبيق يشتغل على قاعدة البيانات.',
      );
    }
    final board = _board;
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
          _introCard(board),
          const SizedBox(height: 16),
          const SectionHeader(title: 'درجات الكباتن', emoji: '🏅'),
          ..._driverCards(board),
          const SizedBox(height: 16),
          const SectionHeader(
              title: 'الأوزان', subtitle: 'مجموعها لازم يكون ١٠٠'),
          _weightsCard(),
          const SizedBox(height: 16),
          const SectionHeader(title: 'المعايير', subtitle: 'أرقام الحساب'),
          _targetsCard(),
          const SizedBox(height: 16),
          const SectionHeader(
              title: 'الباتشات',
              subtitle: 'حد أدنى لكل باتش، وأولوية وبونص وفرق سعر التوصيل'),
          _bandsCard(),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'احفظ كل الإعدادات',
            icon: Icons.save_rounded,
            loading: _saving,
            onTap: _saving ? null : _saveSettings,
          ),
          const SizedBox(height: 10),
          SoftButton(
            label: 'أرشف درجات الأسبوع',
            icon: Icons.inventory_2_outlined,
            onTap: _saving ? null : _archiveWeek,
          ),
        ],
      ),
    );
  }

  Widget _introCard(Map<String, dynamic>? board) {
    final week = board?['week_start']?.toString() ?? '';
    return AppCard(
      gradient: kHeroGradient,
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('نظام الباتشات',
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(
          'كل كابتن بياخد درجة من ١٠٠ من ست معايير، والدرجة بتحدد الباتش. '
          'الأسبوع بيبدأ ${week.isEmpty ? 'الاثنين' : week}.',
          style:
              const TextStyle(color: Colors.white70, fontSize: 12, height: 1.6),
        ),
      ]),
    );
  }

  List<Widget> _driverCards(Map<String, dynamic>? board) {
    final drivers = (board?['drivers'] as List?) ?? const [];
    if (drivers.isEmpty) {
      return [
        const EmptyState(
          emoji: '🛵',
          title: 'مفيش كباتن',
          body: 'ضيف كابتن من شاشة الكباتن عشان يبدأ ياخد درجة.',
        )
      ];
    }
    return [
      for (final d in drivers)
        if (d is Map)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _driverCard(Map<String, dynamic>.from(d)),
          ),
    ];
  }

  Widget _driverCard(Map<String, dynamic> d) {
    final score = d['score'];
    final batchLabel = d['batch_label']?.toString();
    final needsMore = d['needs_more_orders'] == true;
    final available = ((d['available'] as List?) ?? const [])
        .map((e) => e.toString())
        .toSet();
    final components = (d['components'] as Map?) ?? const {};
    final metrics = (d['metrics'] as Map?) ?? const {};
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d['name']?.toString() ?? 'كابتن',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
              const SizedBox(height: 2),
              Text(d['phone']?.toString() ?? '',
                  style: const TextStyle(fontSize: 11, color: kMuted)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(score == null ? '—' : _numText(score),
                style: const TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w900, color: kBlue)),
            const Text('من ١٠٠', style: TextStyle(fontSize: 10, color: kMuted)),
          ]),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (batchLabel != null)
            TagChip(
                label: batchLabel,
                emoji: '🏅',
                bg: kMint.withValues(alpha: .12),
                fg: kMint)
          else if (needsMore)
            TagChip(
                label: 'محتاج ${d['min_orders_for_score'] ?? 5} أوردرات مكتملة',
                bg: kAmber.withValues(alpha: .16),
                fg: kInk),
          if (d['active'] == false)
            const TagChip(label: 'موقوف', bg: Color(0xFFFFE9EE), fg: kRose),
        ]),
        if (score != null) ...[
          const SizedBox(height: 12),
          LinearProgressBar(value: (score as num).toDouble() / 100),
        ],
        const SizedBox(height: 12),
        for (final m in _metrics)
          _componentRow(m, components[m.key], available.contains(m.key)),
        const SizedBox(height: 6),
        Text(
          'أوردرات: ${metrics['resolved_count'] ?? 0} مكتملة من ${metrics['orders_count'] ?? 0}'
          ' • تقييمات: ${metrics['ratings_count'] ?? 0}'
          ' • شيفتات: ${metrics['shifts_count'] ?? 0}',
          style: const TextStyle(fontSize: 10.5, color: kMuted),
        ),
      ]),
    );
  }

  Widget _componentRow(_Metric m, Object? raw, bool available) {
    final map = raw is Map ? raw : const {};
    final value = map['value'];
    final weight = map['weight'];
    final shown = available && value != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(
          child: Text(m.label,
              style: TextStyle(
                  fontSize: 12,
                  color: shown ? kInkSoft : kMuted,
                  fontWeight: FontWeight.w600)),
        ),
        Text(
          shown ? '${_numText(value)}%' : 'لسه مش متاح',
          style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: shown ? kInk : kMuted),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 34,
          child: Text('×${_numText(weight)}',
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 10.5, color: kMuted)),
        ),
      ]),
    );
  }

  Widget _weightsCard() {
    final positives = _metrics.fold<double>(0, (sum, m) {
      final v = _parse(_weights[m.key]?.text) ?? 0;
      return sum + (v < 0 ? 0 : v);
    });
    final penalty = _metrics.fold<double>(0, (sum, m) {
      final v = _parse(_weights[m.key]?.text) ?? 0;
      return sum + (v < 0 ? v : 0);
    });
    final total = positives + penalty;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final m in _metrics)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.label,
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w700)),
                      Text(m.hint,
                          style: const TextStyle(fontSize: 10, color: kMuted)),
                    ]),
              ),
              SizedBox(
                width: 64,
                child: TextField(
                  controller: _weights[m.key],
                  textAlign: TextAlign.center,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[-0-9.]'))
                  ],
                  decoration: const InputDecoration(
                      isDense: true, border: OutlineInputBorder()),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ]),
          ),
        const SoftDivider(height: 18),
        Row(children: [
          const Expanded(
              child: Text('الأوزان الموجبة',
                  style:
                      TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800))),
          Text(_numText(positives),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: positives > 0 ? kMint : kAmber)),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          const Expanded(
              child: Text('خصم الشكاوى',
                  style:
                      TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800))),
          Text(_numText(penalty),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: penalty < 0 ? kRose : kMuted)),
        ]),
        const SizedBox(height: 6),
        Text(
            'الدرجة من 100: الأوزان الموجبة بتتقسم على مجموعها، وبعدها الشكاوى '
            'بتخصم لحد ${_numText(-penalty)} درجة. الكابتن اللي من غير شكاوى في '
            'المدة بياخد الدرجة كاملة.',
            style: const TextStyle(fontSize: 10.5, color: kMuted, height: 1.5)),
        if ((total - 100).abs() >= 0.01)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'المجموع مش ١٠٠. الدرجة بتتحسب على المتاح بس، لكن الأنسب إن المجموع يبقى ١٠٠.',
              style: TextStyle(fontSize: 10.5, color: kAmber, height: 1.5),
            ),
          ),
      ]),
    );
  }

  Widget _targetsCard() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final entry in _targetLabels.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.value[0],
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w700)),
                      Text(entry.value[1],
                          style: const TextStyle(fontSize: 10, color: kMuted)),
                    ]),
              ),
              SizedBox(
                width: 64,
                child: TextField(
                  controller: _targets[entry.key],
                  textAlign: TextAlign.center,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))
                  ],
                  decoration: const InputDecoration(
                      isDense: true, border: OutlineInputBorder()),
                ),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _bandsCard() {
    final rows = _bands.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          SizedBox(width: 52, child: Text('باتش', style: _headStyle)),
          Expanded(child: Text('من درجة', style: _headStyle)),
          Expanded(child: Text('أولوية', style: _headStyle)),
          Expanded(child: Text('بونص', style: _headStyle)),
          Expanded(child: Text('فرق التوصيل', style: _headStyle)),
        ]),
        for (final entry in rows)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: [
              SizedBox(
                  width: 52,
                  child: Text('${entry.key}',
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w900))),
              for (final field in const [
                'min_score',
                'priority',
                'incentive_egp',
                'delivery_fee_delta'
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: TextField(
                      controller: entry.value[field],
                      textAlign: TextAlign.center,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.\-]'))
                      ],
                      decoration: const InputDecoration(
                          isDense: true,
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          border: OutlineInputBorder()),
                    ),
                  ),
                ),
            ]),
          ),
        const Padding(
          padding: EdgeInsets.only(top: 10),
          child: Text(
            'البونص وفرق التوصيل بيتخزنوا هنا، ولسه مش مربوطين بحساب الفلوس أو ترتيب الطلبات.',
            style: TextStyle(fontSize: 10.5, color: kMuted, height: 1.5),
          ),
        ),
      ]),
    );
  }
}
