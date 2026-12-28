import 'dart:async';

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// «المنتج اللي بيمشي»: the shop turns the walking product on or off, picks the
/// product from the real catalogue and writes the word on its pill.
///
/// One screen, three controls. The setting is one row in the database with a
/// public read, so the customer app sees the change on its next open without a
/// build. Nothing here is a settings panel: what he can change is what the
/// screen shows.
class MerchantWalkingProductPage extends StatefulWidget {
  const MerchantWalkingProductPage({super.key});

  @override
  State<MerchantWalkingProductPage> createState() =>
      _MerchantWalkingProductPageState();
}

class _MerchantWalkingProductPageState extends State<MerchantWalkingProductPage> {
  final _search = TextEditingController();
  final _pill = TextEditingController(text: 'عرض');

  bool _enabled = false;
  String? _productId;
  String? _productName;
  bool _loading = true;
  bool _saving = false;
  String _note = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _search.dispose();
    _pill.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final rows = await supabase.select('walking_product', limit: 1);
    if (!mounted) return;
    final row = rows.isEmpty ? null : rows.first;
    setState(() {
      _loading = false;
      _enabled = row?['enabled'] == true;
      _productId = row?['product_id']?.toString();
      _productName = _nameOf(_productId);
      final pill = row?['pill']?.toString().trim() ?? '';
      _pill.text = pill.isEmpty ? 'عرض' : pill;
    });
  }

  String? _nameOf(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final product in MerchantState.instance.products) {
      if (product.id == id) return product.displayName;
    }
    return null;
  }

  List<Product> get _products {
    final query = _search.text.trim();
    final all = MerchantState.instance.products;
    if (query.isEmpty) return all.take(10).toList();
    return all
        .where((p) => p.name.contains(query) || p.displayName.contains(query))
        .take(10)
        .toList();
  }

  Future<void> _save() async {
    if (_enabled && _productId == null) {
      setState(() => _note = 'اختار المنتج اللي هيمشي الأول');
      return;
    }
    setState(() {
      _saving = true;
      _note = '';
    });
    final answer = await SupabaseService.instance.rpc(
      'merchant_set_walking_product',
      {
        'p_enabled': _enabled,
        'p_product_id': _productId,
        'p_pill': _pill.text.trim().isEmpty ? 'عرض' : _pill.text.trim(),
      },
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (answer == null || answer['ok'] != true) {
      final error = answer?['error']?.toString() ?? '';
      setState(() {
        _note = switch (error) {
          'no_product' => 'المنتج ده مش موجود في الكتالوج',
          'not_the_shop' => 'الحساب ده مش بتاع المتجر',
          _ => 'ماتحفظش. جرّب تاني.',
        };
      });
      return;
    }
    setState(() {
      _note = _enabled
          ? 'شغال: ${_productName ?? ''} هيمشي على شاشة العميل'
          : 'مقفول: مفيش حاجة هتمشي';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text(
          'المنتج اللي بيمشي',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'المنتج بيمشي على الشاشة',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w900),
                            ),
                          ),
                          Switch(
                            value: _enabled,
                            activeThumbColor: kBlue,
                            onChanged: (value) => setState(() => _enabled = value),
                          ),
                        ],
                      ),
                      const Text(
                        'لما العميل يفتح الرئيسية، المنتج بيمشي على شريط العروض '
                        'ويقف على الشمال. لو مفيش شريط عروض بيمشي على شريط التنقل.',
                        style: TextStyle(
                            fontSize: 11.5, color: kMuted, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('المنتج',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      if (_productId != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'المختار: ${_productName ?? _productId}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: kBlueDeep),
                          ),
                        ),
                      TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'دوّر على المنتج',
                          prefixIcon: Icon(Icons.search_rounded, size: 18),
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final product in _products)
                        InkWell(
                          onTap: () => setState(() {
                            _productId = product.id;
                            _productName = product.displayName;
                          }),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                Icon(
                                  _productId == product.id
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  size: 16,
                                  color: _productId == product.id
                                      ? kBlue
                                      : kMuted,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    product.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: _productId == product.id
                                          ? FontWeight.w900
                                          : FontWeight.w600,
                                      color: kInk,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('كلمة اللافتة',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _pill,
                        maxLength: 12,
                        decoration: const InputDecoration(
                          hintText: 'عرض',
                          helperText: 'الكلمة اللي بتظهر جنب المنتج',
                        ),
                      ),
                    ],
                  ),
                ),
                if (_note.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(_note,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: kBlueDeep)),
                ],
                const SizedBox(height: 12),
                PrimaryButton(
                  label: _saving ? 'بيحفظ...' : 'احفظ',
                  icon: Icons.check_rounded,
                  height: 50,
                  onTap: _saving ? null : _save,
                ),
                const SizedBox(height: 12),
                Text(
                  'العميل بيشوف التغيير أول ما يفتح التطبيق تاني.',
                  style: const TextStyle(fontSize: 11, color: kMuted),
                ),
              ],
            ),
    );
  }
}
