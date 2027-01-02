import 'dart:async';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/save_error.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// Promo codes: the merchant writes a code, picks what it does (a percentage,
/// a fixed amount, or free delivery), and limits it by minimum order, end date
/// and number of uses. The discount itself is computed on the server from this
/// row, so nothing here can be used to invent a discount.
class MerchantPromoCodesPage extends StatefulWidget {
  const MerchantPromoCodesPage({super.key});

  @override
  State<MerchantPromoCodesPage> createState() => _MerchantPromoCodesPageState();
}

class _Promo {
  _Promo(Map<String, dynamic> row)
      : id = (row['id'] ?? '').toString(),
        code = (row['code'] ?? '').toString(),
        kind = (row['kind'] ?? 'percent').toString(),
        value = (row['value'] as num?)?.toDouble() ?? 0,
        minOrder = (row['min_order'] as num?)?.toDouble() ?? 0,
        endsAt = row['ends_at'] == null
            ? null
            : DateTime.tryParse(row['ends_at'].toString()),
        usageLimit = (row['usage_limit'] as num?)?.toInt(),
        usedCount = (row['used_count'] as num?)?.toInt() ?? 0,
        active = row['active'] != false;

  final String id;
  final String code;
  final String kind;
  final double value;
  final double minOrder;
  final DateTime? endsAt;
  final int? usageLimit;
  final int usedCount;
  final bool active;

  String get kindLabel => switch (kind) {
        'percent' => 'نسبة ${value.toStringAsFixed(0)}%',
        'amount' => '${egp(value)} خصم',
        _ => 'توصيل مجاني',
      };
}

class _MerchantPromoCodesPageState extends State<MerchantPromoCodesPage> {
  List<_Promo> codes = const [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) {
      setState(() => loading = false);
      return;
    }
    try {
      final rows = await supabase.select(
        'promo_codes',
        columns:
            'id,code,kind,value,min_order,ends_at,usage_limit,used_count,active,created_at',
        orderBy: 'created_at',
        ascending: false,
        limit: 200,
      );
      if (!mounted) return;
      setState(() {
        codes = [
          for (final row in rows) _Promo(Map<String, dynamic>.from(row)),
        ];
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = 'مقدرناش نحمّل الكوبونات: $e';
        loading = false;
      });
    }
  }

  Future<void> _save({_Promo? existing}) async {
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    final valueCtrl = TextEditingController(
        text: existing == null ? '' : existing.value.toStringAsFixed(0));
    final minCtrl = TextEditingController(
        text: existing == null || existing.minOrder == 0
            ? ''
            : existing.minOrder.toStringAsFixed(0));
    final limitCtrl =
        TextEditingController(text: existing?.usageLimit?.toString() ?? '');
    var kind = existing?.kind ?? 'percent';
    var ends = existing?.endsAt;

    final save = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 14,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(existing == null ? 'كوبون جديد' : 'تعديل الكوبون',
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kInk)),
                const SizedBox(height: 12),
                TextField(
                  controller: codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'الكود',
                    hintText: 'RAMADAN10',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: kind,
                  decoration: const InputDecoration(
                    labelText: 'الكوبون بيعمل إيه',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'percent', child: Text('نسبة خصم %')),
                    DropdownMenuItem(value: 'amount', child: Text('مبلغ ثابت')),
                    DropdownMenuItem(
                        value: 'free_delivery', child: Text('توصيل مجاني')),
                  ],
                  onChanged: (v) => setSheet(() => kind = v ?? 'percent'),
                ),
                if (kind != 'free_delivery') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: valueCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: kind == 'percent'
                          ? 'نسبة الخصم (١ إلى ١٠٠)'
                          : 'قيمة الخصم بالجنيه',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: minCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'أقل مبلغ للأوردر (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: limitCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'أقصى عدد استخدامات (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  const Expanded(
                    child: Text('آخر ميعاد للكوبون',
                        style: TextStyle(fontSize: 12)),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: sheetContext,
                        initialDate: ends ?? DateTime.now(),
                        firstDate:
                            DateTime.now().subtract(const Duration(days: 1)),
                        lastDate: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (picked != null) setSheet(() => ends = picked);
                    },
                    child: Text(ends == null
                        ? 'اختار تاريخ'
                        : '${ends!.year}-${ends!.month.toString().padLeft(2, '0')}-${ends!.day.toString().padLeft(2, '0')}'),
                  ),
                ]),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: existing == null ? 'اعمل الكوبون' : 'احفظ التعديل',
                  height: 44,
                  onTap: () => Navigator.of(sheetContext).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (save != true || !mounted) return;

    final code = codeCtrl.text.trim().toUpperCase();
    if (code.isEmpty) {
      _toast('اكتب الكود الأول');
      return;
    }
    final value = double.tryParse(valueCtrl.text.trim()) ?? 0;
    if (kind == 'percent' && (value <= 0 || value > 100)) {
      _toast('النسبة لازم تكون بين ١ و ١٠٠');
      return;
    }
    if (kind == 'amount' && value <= 0) {
      _toast('اكتب قيمة الخصم');
      return;
    }
    final limit = int.tryParse(limitCtrl.text.trim());
    final payload = <String, dynamic>{
      'code': code,
      'kind': kind,
      'value': kind == 'free_delivery' ? 0 : value,
      'min_order': double.tryParse(minCtrl.text.trim()) ?? 0,
      'ends_at': ends == null
          ? null
          : DateTime(ends!.year, ends!.month, ends!.day, 23, 59, 59)
              .toUtc()
              .toIso8601String(),
      'usage_limit': limit,
    };
    final supabase = SupabaseService.instance;
    try {
      if (existing == null) {
        await supabase.client!
            .from('promo_codes')
            .insert({...payload, 'active': true});
      } else {
        await supabase.client!
            .from('promo_codes')
            .update(payload)
            .eq('id', existing.id);
      }
      if (!mounted) return;
      await MerchantState.instance.logActivity(
        action: 'coupon.save',
        entity: 'coupon',
        entityId: existing?.id ?? (payload['code']?.toString() ?? ''),
        entityLabel: payload['code']?.toString() ?? '',
        details: existing == null ? 'أنشأ كوبون' : 'عدّل كوبون',
      );
      _toast(existing == null ? 'الكوبون اتعمل' : 'التعديل اتحفظ');
      await _load();
    } catch (e) {
      if (mounted) _toast(saveFailedText(error: e, action: 'نحفظ'));
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggle(_Promo promo) async {
    try {
      await SupabaseService.instance.client!
          .from('promo_codes')
          .update({'active': !promo.active}).eq('id', promo.id);
      await MerchantState.instance.logActivity(
        action: 'coupon.save',
        entity: 'coupon',
        entityId: promo.id,
        entityLabel: promo.code,
        details: promo.active ? 'وقّف الكوبون' : 'شغّل الكوبون',
      );
      await _load();
    } catch (e) {
      if (mounted) _toast(saveFailedText(error: e, action: 'نغيّر الحالة'));
    }
  }

  Future<void> _delete(_Promo promo) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تمسح الكوبون؟'),
        content: Text('الكود ${promo.code} مش هيشتغل تاني.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('رجوع')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('امسح')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await SupabaseService.instance.client!
          .from('promo_codes')
          .delete()
          .eq('id', promo.id);
      await MerchantState.instance.logActivity(
        action: 'coupon.save',
        entity: 'coupon',
        entityId: promo.id,
        entityLabel: promo.code,
        details: 'مسح الكوبون',
      );
      await _load();
    } catch (e) {
      if (mounted) _toast(saveFailedText(error: e, action: 'نمسح'));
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
        title: const Text('كوبونات الخصم',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
        actions: [
          IconButton(
            tooltip: 'كوبون جديد',
            onPressed: () => _save(),
            icon: const Icon(Icons.add_rounded),
          ),
          IconButton(
            tooltip: 'تحديث',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const Text(
                    'الخصم بيتحسب على السيرفر من الكوبون نفسه، والكوبون بيتحسب '
                    'استخدامه لما الطلب يتأكد، ويرجع لو الطلب اتلغى.',
                    style: TextStyle(fontSize: 11, color: kMuted, height: 1.6),
                  ),
                  const SizedBox(height: 14),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(error!,
                          style: const TextStyle(fontSize: 12, color: kRose)),
                    ),
                  if (codes.isEmpty && error == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Text(
                          'مفيش كوبونات لسه. اضغط + فوق واعمل أول واحد.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: kMuted)),
                    ),
                  for (final promo in codes)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: kLine),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(promo.code,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          color: kInk)),
                                  Text(
                                    '${promo.kindLabel} • استُخدم ${promo.usedCount}'
                                    '${promo.usageLimit == null ? '' : ' من ${promo.usageLimit}'}',
                                    style: const TextStyle(
                                        fontSize: 10.5, color: kMuted),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                                value: promo.active,
                                onChanged: (_) => _toggle(promo)),
                          ]),
                          if (promo.minOrder > 0 || promo.endsAt != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                [
                                  if (promo.minOrder > 0)
                                    'أقل أوردر ${egp(promo.minOrder)}',
                                  if (promo.endsAt != null)
                                    'لحد ${promo.endsAt!.year}-${promo.endsAt!.month.toString().padLeft(2, '0')}-${promo.endsAt!.day.toString().padLeft(2, '0')}',
                                ].join(' • '),
                                style: const TextStyle(
                                    fontSize: 10, color: kMuted),
                              ),
                            ),
                          Row(children: [
                            TextButton(
                                onPressed: () => _save(existing: promo),
                                child: const Text('تعديل')),
                            const Spacer(),
                            TextButton(
                                onPressed: () => _delete(promo),
                                child: const Text('امسح',
                                    style: TextStyle(color: kRose))),
                          ]),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
