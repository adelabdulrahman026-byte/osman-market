import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import 'state.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';

/// رسوم طرق الدفع: لكل طريقة، التاجر يختار نسبة أو مبلغ ثابت يتضاف على الطلب.
///
/// الرسوم بتتخزن في `payment_fee_settings` وبتتحسب على السيرفر نفسه وقت
/// إنشاء الطلب (migration 20270360)، فالرقم اللي العميل شايفه هو اللي بيتحاسب
/// عليه. الطريقة اللي ملهاش رسوم مفعّلة مبيظهرش جنبها أي حاجة في الشيك أوت.
class MerchantPaymentFeesPage extends StatefulWidget {
  const MerchantPaymentFeesPage({super.key});

  @override
  State<MerchantPaymentFeesPage> createState() =>
      _MerchantPaymentFeesPageState();
}

class _FeeRow {
  _FeeRow(this.method, {this.saveKey, this.label, this.icon});
  final PaymentMethod method;

  /// The row in `payment_fee_settings` this card writes. Defaults to the
  /// payment method's own name; «حفظ الكارت» is not a way of paying, it is
  /// something the shop does, so it carries its own key.
  final String? saveKey;
  final String? label;
  final IconData? icon;

  String get rowKey => saveKey ?? method.name;
  String get rowLabel => label ?? method.label;
  IconData get rowIcon => icon ?? method.icon;
  bool active = false;
  String kind = 'percent';
  final TextEditingController value = TextEditingController(text: '0');
}

class _MerchantPaymentFeesPageState extends State<MerchantPaymentFeesPage> {
  final Map<PaymentMethod, _FeeRow> _rows = {
    for (final m in const [
      PaymentMethod.cash,
      PaymentMethod.card,
      PaymentMethod.wallet,
      PaymentMethod.osmanPay,
    ])
      m: _FeeRow(m),
  };

  /// Saving a card is not a way of paying: it is the shop's own charge for
  /// keeping a card on file, so it sits in the same table under its own key.
  final _FeeRow _cardSave = _FeeRow(
    PaymentMethod.card,
    saveKey: 'cardSave',
    label: 'حفظ الكارت',
    icon: Icons.credit_card_rounded,
  )..kind = 'fixed';

  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final row in _rows.values) {
      row.value.dispose();
    }
    _cardSave.value.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rows = await SupabaseService.instance
        .selectOrNull('payment_fee_settings', limit: 20);
    if (!mounted) return;
    setState(() {
      _loading = false;
      for (final raw in rows ?? const []) {
        final key = raw['method']?.toString() ?? '';
        final row = key == 'cardSave'
            ? _cardSave
            : _rows[PaymentMethod.values.firstWhere(
                (m) => m.name == key,
                orElse: () => PaymentMethod.cash,
              )];
        if (row == null) continue;
        row.active = raw['active'] == true;
        row.kind = raw['kind']?.toString() == 'fixed' ? 'fixed' : 'percent';
        final value = (raw['value'] as num?)?.toDouble() ?? 0;
        row.value.text = value == value.roundToDouble()
            ? value.toStringAsFixed(0)
            : value.toStringAsFixed(2);
      }
    });
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final supabase = SupabaseService.instance;
    var ok = true;
    for (final row in [..._rows.values, _cardSave]) {
      final value = double.tryParse(row.value.text.trim()) ?? 0;
      ok = await supabase.upsert(
            'payment_fee_settings',
            {
              'method': row.rowKey,
              'kind': row.kind,
              'value': value < 0 ? 0 : value,
              'active': row.active,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            },
            onConflict: 'method',
          ) &&
          ok;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      // سطر واحد في سجل الحركة: رسوم طرق الدفع اتغيّرت، وباسم مين.
      final changed = <String>[
        for (final row in [..._rows.values, _cardSave])
          if (row.active && (double.tryParse(row.value.text.trim()) ?? 0) > 0)
            '${row.rowLabel}: ${row.value.text.trim()}${row.kind == 'percent' ? '٪' : ' ج.م'}',
      ];
      await MerchantState.instance.logActivity(
        action: 'settings.fee',
        entity: 'settings',
        entityLabel: 'رسوم طرق الدفع',
        details: changed.isEmpty
            ? 'كل الرسوم اتوقفت'
            : 'الشغّال دلوقتي — ${changed.join(' · ')}',
      );
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(ok ? 'اتحفظت الرسوم ✅' : 'مقدرناش نحفظ. جرّب تاني.'),
        backgroundColor: ok ? kMint : kRose,
      ));
  }

  String _example(_FeeRow row) {
    final value = double.tryParse(row.value.text.trim()) ?? 0;
    if (row.saveKey != null) {
      if (!row.active || value <= 0) return 'مفيش رسوم على حفظ الكارت';
      return 'العميل بيدفع ${egp(value)} على الكارت وقت حفظه';
    }
    if (!row.active || value <= 0) return 'مفيش رسوم على الطريقة دي';
    final fee = row.kind == 'percent' ? 100 * value / 100 : value;
    final total = 100 + fee;
    return 'طلب ١٠٠ ج.م هيبقى ${egp(total)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('رسوم طرق الدفع',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                const Text(
                  'الرسوم دي بتتضاف على إجمالي الطلب وبتظهر للعميل جنب طريقة '
                  'الدفع. لو الطريقة ملهاش رسوم، مفيش أي حاجة بتظهر.',
                  style: TextStyle(fontSize: 11.5, height: 1.6, color: kMuted),
                ),
                const SizedBox(height: 12),
                for (final row in _rows.values) ...[
                  _feeCard(row),
                  const SizedBox(height: 10),
                ],
                const Padding(
                  padding: EdgeInsets.only(top: 4, bottom: 6),
                  child: Text(
                    'رسوم إضافية',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: kInk),
                  ),
                ),
                _feeCard(_cardSave),
                const SizedBox(height: 6),
                const Text(
                  'رسوم حفظ الكارت بتتحدد هنا، وبتظهر للعميل في شاشة حفظ '
                  'الكارت، وبتتحصل على الكارت نفسه وقت الحفظ — مش على الطلب.',
                  style: TextStyle(fontSize: 11, height: 1.6, color: kMuted),
                ),
                const SizedBox(height: 12),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(_error!,
                        style: const TextStyle(fontSize: 11, color: kRose)),
                  ),
                SoftButton(
                  label: _saving ? 'بيتحفظ…' : 'احفظ الرسوم',
                  icon: Icons.save_rounded,
                  color: kBlue,
                  onTap: _saving ? null : _save,
                ),
              ],
            ),
    );
  }

  Widget _feeCard(_FeeRow row) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(row.rowIcon, size: 18, color: kBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  row.rowLabel,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w900, color: kInk),
                ),
              ),
              Switch(
                value: row.active,
                activeThumbColor: kBlue,
                onChanged: (v) => setState(() => row.active = v),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (row.saveKey != null)
                // A card save has no amount for a percentage to take a share
                // of, so this row is an amount and nothing else.
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text('ج.م',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                )
              else
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'percent', label: Text('٪')),
                    ButtonSegment(value: 'fixed', label: Text('ج.م')),
                  ],
                  selected: {row.kind},
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 11)),
                  ),
                  onSelectionChanged: (s) => setState(() => row.kind = s.first),
                ),
              const SizedBox(width: 10),
              SizedBox(
                width: 90,
                child: TextField(
                  controller: row.value,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800),
                  decoration:
                      const InputDecoration(isDense: true, labelText: 'القيمة'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _example(row),
            style: const TextStyle(fontSize: 10.5, color: kMuted),
          ),
        ],
      ),
    );
  }
}
