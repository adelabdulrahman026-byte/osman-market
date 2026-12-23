import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// What a home banner's button does when the customer taps it.
///
/// Three things a shop actually wants: show a product, open a screen in the
/// app, or send him to a link. Empty means the old behaviour - the sheet
/// closes - so every banner written before this keeps working.
class BannerActionField extends StatefulWidget {
  const BannerActionField({
    super.key,
    required this.action,
    required this.value,
    required this.onChanged,
  });

  /// 'product', 'page', 'link', or '' for nothing.
  final String action;

  /// The product id, the page name, or the URL.
  final String value;

  final void Function(String action, String value) onChanged;

  @override
  State<BannerActionField> createState() => _BannerActionFieldState();
}

/// The screens a banner can open, with the name the customer app knows them
/// by and the label the merchant reads.
const List<(String, String)> kBannerPages = [
  ('home', 'الرئيسية'),
  ('categories', 'الأقسام'),
  ('cart', 'السلة'),
  ('orders', 'طلباتي'),
  ('pay', 'عثمان باي'),
  ('offers', 'العروض'),
  ('account', 'حسابي'),
];

class _BannerActionFieldState extends State<BannerActionField> {
  late String _action = widget.action;
  late String _value = widget.value;
  final TextEditingController _link = TextEditingController();
  String _productName = '';

  @override
  void initState() {
    super.initState();
    if (_action == 'link') _link.text = _value;
    if (_action == 'product') {
      _productName = _nameOfProduct(_value);
      if (_productName.isEmpty) _loadProductName(_value);
    }
  }

  /// The loaded catalogue may not hold this product (it is paged), so the name
  /// comes from the server. The id is never shown: he reads names.
  Future<void> _loadProductName(String id) async {
    if (id.isEmpty) return;
    final name = await MerchantState.instance.productNameById(id);
    if (!mounted || name == null) return;
    setState(() => _productName = name);
  }

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  String _nameOfProduct(String id) {
    for (final p in MerchantState.instance.products) {
      if (p.id == id) return p.name;
    }
    return '';
  }

  void _pick(String action, String value) {
    setState(() {
      _action = action;
      _value = value;
    });
    widget.onChanged(action, value);
  }

  Future<void> _chooseProduct() async {
    final products = MerchantState.instance.products;
    final picked = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        var query = '';
        return StatefulBuilder(builder: (context, setSheet) {
          final shown = [
            for (final p in products)
              if (query.trim().isEmpty || p.name.contains(query.trim())) p,
          ];
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: SizedBox(
              height: 460,
              child: Column(
                children: [
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'دوّر على المنتج',
                      isDense: true,
                    ),
                    onChanged: (v) => setSheet(() => query = v),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: shown.isEmpty
                        ? const Center(
                            child: Text(
                              'مفيش منتج بالاسم ده',
                              style: TextStyle(fontSize: 12, color: kMuted),
                            ),
                          )
                        : ListView.builder(
                            itemCount: shown.length > 200 ? 200 : shown.length,
                            itemBuilder: (context, i) {
                              final p = shown[i];
                              return ListTile(
                                dense: true,
                                title: Text(
                                  p.name,
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                                subtitle: Text(
                                  p.id,
                                  style: const TextStyle(fontSize: 10),
                                ),
                                onTap: () => Navigator.of(sheetContext).pop(p),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
    if (picked == null) return;
    _productName = picked.name;
    _pick('product', picked.id);
  }

  Future<void> _choosePage() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final (name, label) in kBannerPages)
              ListTile(
                dense: true,
                title: Text(label),
                trailing: _value == name
                    ? const Icon(Icons.check_rounded, color: kMint, size: 18)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(name),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    _pick('page', picked);
  }

  /// One choice in the 2x2 block: the four options share two rows, so the
  /// group reads as one control instead of wrapping.
  Widget _choice(
    String value,
    String label,
    bool selected,
    FutureOr<void> Function() onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: kMint,
        labelStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: selected ? Colors.white : kInk,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pageLabel =
        kBannerPages.where((p) => p.$1 == _value).map((p) => p.$2).join();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'الزر بيعمل إيه؟',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: kInk,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
                child:
                    _choice('', 'مفيش', _action.isEmpty, () => _pick('', ''))),
            const SizedBox(width: 8),
            Expanded(
              child: _choice(
                  'product', 'يفتح منتج', _action == 'product', _chooseProduct),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child:
                  _choice('page', 'يفتح صفحة', _action == 'page', _choosePage),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _choice('link', 'يفتح لينك', _action == 'link',
                  () => _pick('link', _link.text.trim())),
            ),
          ],
        ),
        if (_action == 'product') ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  _value.isEmpty
                      ? 'لسه مختارش منتج'
                      : _productName.isEmpty
                          ? 'منتج محدد — بنجيب اسمه…'
                          : 'المنتج: $_productName',
                  style: const TextStyle(fontSize: 11.5, color: kMuted),
                ),
              ),
              TextButton(
                onPressed: _chooseProduct,
                child: const Text('غيّر'),
              ),
            ],
          ),
        ],
        if (_action == 'page') ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  _value.isEmpty
                      ? 'لسه مختارش صفحة'
                      : 'الصفحة: ${pageLabel.isEmpty ? _value : pageLabel}',
                  style: const TextStyle(fontSize: 11.5, color: kMuted),
                ),
              ),
              TextButton(
                onPressed: _choosePage,
                child: const Text('غيّر'),
              ),
            ],
          ),
        ],
        if (_action == 'link') ...[
          const SizedBox(height: 8),
          TextField(
            controller: _link,
            keyboardType: TextInputType.url,
            style: const TextStyle(fontSize: 12),
            decoration: const InputDecoration(
              labelText: 'اللينك (https://...)',
              isDense: true,
            ),
            onChanged: (v) => _pick('link', v.trim()),
          ),
        ],
        const SizedBox(height: 4),
        const Text(
          'من غير اختيار، الضغط على البانر بيفتح صفحة العروض زي الأول.',
          style: TextStyle(fontSize: 10.5, color: kMuted),
        ),
      ],
    );
  }
}
