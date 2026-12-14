import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../services/supabase_service.dart';
import '../../widgets/ui.dart';

/// Bonus rules the merchant owns: he writes the condition and the reward,
/// switches them on and off, and sees who reached them this week.
class DriverBonusTab extends StatefulWidget {
  const DriverBonusTab({super.key});
  @override
  State<DriverBonusTab> createState() => _DriverBonusTabState();
}

const _bonusMetrics = <String, List<String>>{
  'orders_count': ['عدد الأوردرات', 'أوردر'],
  'on_time_rate': ['الالتزام بالوقت', '٪'],
  'rating': ['تقييم العملاء', 'نجوم'],
  'completion_rate': ['إتمام الطلبات', '٪'],
  'attendance': ['الحضور', '٪'],
  'productivity': ['أوردرات في الساعة', 'أوردر'],
  'batch': ['يوصل لباتش رقم', 'أو أقل'],
};

class _DriverBonusTabState extends State<DriverBonusTab> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rules = [];
  Map<String, dynamic>? _report;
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
      final rulesRaw = await _rpc('merchant_bonus_rules_list');
      final reportRaw = await _rpc('merchant_bonus_report');
      if (!mounted) return;
      setState(() {
        _rules = rulesRaw is List
            ? rulesRaw
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList()
            : [];
        _report = reportRaw is Map ? Map<String, dynamic>.from(reportRaw) : null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'مقدرناش نحمّل البونص. جرب تحديث الصفحة.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveRule(Map<String, dynamic> rule) async {
    setState(() => _busy = true);
    try {
      await _rpc('merchant_save_bonus_rule', {'p_rule': rule});
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('مقدرناش نحفظ البونص')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteRule(Map<String, dynamic> rule) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تحذف البونص؟'),
        content: Text('${rule['title']} هيتشال، والكباتن مش هيشوفوه تاني.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('لا')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('احذف', style: TextStyle(color: kRose))),
        ],
      ),
    );
    if (ok != true) return;
    await _saveRule({'id': rule['id'], 'deleted': true});
  }

  Future<void> _openEditor([Map<String, dynamic>? existing]) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BonusEditor(rule: existing),
    );
    if (result != null) await _saveRule(result);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (AppConfig.isDemo) {
      return const EmptyState(
        emoji: '🎁',
        title: 'وضع التجربة',
        body: 'البونص بيشتغل لما التطبيق يوصل بقاعدة البيانات.',
      );
    }
    final drivers = (_report?['drivers'] as List?) ?? const [];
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
            gradient: kVioletGradient,
            padding: const EdgeInsets.all(18),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('بونص الكباتن',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900)),
                  SizedBox(height: 6),
                  Text(
                    'أنت اللي بتكتب الشرط والمكافأة، وتقدر توقفه في أي وقت. '
                    'البونص بيتسجل مستحق للكابتن ويتدفع مع حسابه.',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 12, height: 1.6),
                  ),
                ]),
          ),
          const SizedBox(height: 16),
          SectionHeader(
            title: 'قواعد البونص',
            emoji: '🎁',
            actionLabel: 'أضف',
            onAction: () => _openEditor(),
          ),
          if (_rules.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('مفيش قواعد بونص لحد الآن.',
                  style: TextStyle(color: kMuted, fontSize: 12)),
            ),
          for (final rule in _rules)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ruleCard(rule),
            ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'اللي وصله الأسبوع ده', emoji: '✅'),
          for (final d in drivers)
            if (d is Map) _driverProgressCard(Map<String, dynamic>.from(d)),
        ],
      ),
    );
  }

  Widget _ruleCard(Map<String, dynamic> rule) {
    final metric = rule['metric']?.toString() ?? 'orders_count';
    final labels = _bonusMetrics[metric] ?? const ['شرط', ''];
    final active = rule['active'] == true;
    final scope = (rule['batch_scope'] as List?) ?? const [];
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(rule['title']?.toString() ?? 'بونص',
                style: const TextStyle(
                    fontSize: 14.5, fontWeight: FontWeight.w900, color: kInk)),
          ),
          Switch.adaptive(
            value: active,
            activeTrackColor: kMint,
            onChanged: _busy
                ? null
                : (v) => _saveRule({'id': rule['id'], 'active': v}),
          ),
        ]),
        const SizedBox(height: 4),
        Text(
          '${labels[0]}: ${rule['threshold']} ${labels[1]}'
          ' • ${rule['period'] == 'monthly' ? 'شهري' : 'أسبوعي'}'
          ' • ${egp((rule['reward_egp'] as num?) ?? 0)}',
          style: const TextStyle(fontSize: 12, color: kInkSoft, height: 1.6),
        ),
        if (scope.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('لباتشات: ${scope.join(' • ')}',
                style: const TextStyle(fontSize: 11, color: kMuted)),
          ),
        const SizedBox(height: 8),
        Row(children: [
          SoftButton(
              label: 'تعديل',
              icon: Icons.edit_outlined,
              onTap: _busy ? null : () => _openEditor(rule)),
          const SizedBox(width: 8),
          SoftButton(
              label: 'حذف',
              icon: Icons.delete_outline,
              color: kRose,
              onTap: _busy ? null : () => _deleteRule(rule)),
        ]),
      ]),
    );
  }

  Widget _driverProgressCard(Map<String, dynamic> d) {
    final rules = (d['rules'] as List?) ?? const [];
    final due = (d['due_egp'] as num?) ?? 0;
    final paid = (d['paid_egp'] as num?) ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(d['name']?.toString() ?? 'كابتن',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w900)),
            ),
            TagChip(
                label: 'مستحق ${egp(due)}',
                bg: kMint.withValues(alpha: .12),
                fg: kMint),
          ]),
          if (paid > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('اتدفع قبل كده: ${egp(paid)}',
                  style: const TextStyle(fontSize: 11, color: kMuted)),
            ),
          if (rules.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('مفيش قواعد تنطبق عليه',
                  style: TextStyle(fontSize: 11.5, color: kMuted)),
            ),
          for (final r in rules)
            if (r is Map)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r['title']?.toString() ?? 'بونص',
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      LinearProgressBar(
                        value: (((r['state'] as Map?)?['percent'] as num?)
                                    ?.toDouble() ??
                                0) /
                            100,
                        colors: const [Color(0xFFB794FF), Color(0xFF7C4DFF)],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${(r['state'] as Map?)?['value'] ?? 0} من ${(r['state'] as Map?)?['target'] ?? 0}'
                        ' • ${r['reward_egp']} ج.م',
                        style:
                            const TextStyle(fontSize: 10.5, color: kMuted),
                      ),
                    ]),
              ),
        ]),
      ),
    );
  }
}

class _BonusEditor extends StatefulWidget {
  const _BonusEditor({this.rule});
  final Map<String, dynamic>? rule;
  @override
  State<_BonusEditor> createState() => _BonusEditorState();
}

class _BonusEditorState extends State<_BonusEditor> {
  late final TextEditingController _title;
  late final TextEditingController _threshold;
  late final TextEditingController _reward;
  late String _metric;
  late String _period;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    final r = widget.rule ?? const <String, dynamic>{};
    _title = TextEditingController(text: r['title']?.toString() ?? '');
    _threshold =
        TextEditingController(text: r['threshold']?.toString() ?? '100');
    _reward =
        TextEditingController(text: r['reward_egp']?.toString() ?? '300');
    _metric = r['metric']?.toString() ?? 'orders_count';
    _period = r['period']?.toString() ?? 'week';
    _active = r['active'] != false;
  }

  @override
  void dispose() {
    _title.dispose();
    _threshold.dispose();
    _reward.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.rule?['id'] != null;
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 12),
      child: Container(
        decoration: const BoxDecoration(
          color: kBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
        child: SingleChildScrollView(
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isEdit ? 'تعديل بونص' : 'بونص جديد',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 14),
                const Text('اسم البونص',
                    style: TextStyle(fontSize: 12, color: kMuted)),
                TextField(
                  controller: _title,
                  decoration: const InputDecoration(
                      hintText: 'مثال: ١٠٠ أوردر في الأسبوع'),
                ),
                const SizedBox(height: 12),
                const Text('الشرط',
                    style: TextStyle(fontSize: 12, color: kMuted)),
                DropdownButtonFormField<String>(
                  initialValue: _metric,
                  items: [
                    for (final entry in _bonusMetrics.entries)
                      DropdownMenuItem(
                          value: entry.key, child: Text(entry.value[0])),
                  ],
                  onChanged: (v) => setState(() => _metric = v ?? _metric),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الحد (${_bonusMetrics[_metric]?[1] ?? ''})',
                              style: const TextStyle(
                                  fontSize: 12, color: kMuted)),
                          TextField(
                            controller: _threshold,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'))
                            ],
                          ),
                        ]),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('المكافأة (ج.م)',
                              style:
                                  TextStyle(fontSize: 12, color: kMuted)),
                          TextField(
                            controller: _reward,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'))
                            ],
                          ),
                        ]),
                  ),
                ]),
                const SizedBox(height: 12),
                const Text('الفترة',
                    style: TextStyle(fontSize: 12, color: kMuted)),
                DropdownButtonFormField<String>(
                  initialValue: _period,
                  items: const [
                    DropdownMenuItem(value: 'week', child: Text('أسبوعي')),
                    DropdownMenuItem(value: 'monthly', child: Text('شهري')),
                  ],
                  onChanged: (v) => setState(() => _period = v ?? _period),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('مفعّل',
                      style: TextStyle(fontSize: 13, color: kInk)),
                  value: _active,
                  activeTrackColor: kMint,
                  onChanged: (v) => setState(() => _active = v),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'احفظ البونص',
                  icon: Icons.check_rounded,
                  onTap: () {
                    final title = _title.text.trim();
                    final threshold =
                        double.tryParse(_threshold.text.trim()) ?? 0;
                    final reward = double.tryParse(_reward.text.trim()) ?? 0;
                    Navigator.pop(context, <String, dynamic>{
                      if (widget.rule?['id'] != null) 'id': widget.rule!['id'],
                      'title': title.isEmpty ? 'بونص' : title,
                      'metric': _metric,
                      'threshold': threshold,
                      'period': _period,
                      'reward_egp': reward,
                      'active': _active,
                    });
                  },
                ),
              ]),
        ),
      ),
    );
  }
}
