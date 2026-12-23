import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/format.dart';
import '../core/save_error.dart';

import '../core/theme.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'state.dart';

/// One catalog row as the merchant search sees it: the product plus the
/// merchant lock (fields he set by hand) and whether it is hidden.
class CatalogHit {
  CatalogHit(this.raw);

  final Map<String, dynamic> raw;

  String get id => raw['id']?.toString() ?? '';
  String get name => raw['name']?.toString() ?? '';
  String get barcode => raw['barcode']?.toString() ?? '';
  String get imageUrl => raw['image_url']?.toString() ?? '';
  String get categoryId => raw['category_id']?.toString() ?? '';

  /// The department the app shows this product in, and the one the merchant
  /// edits: his override when there is one, the till's group otherwise.
  String get categoryOverride => raw['category_override']?.toString() ?? '';
  String get effectiveCategoryId =>
      categoryOverride.trim().isEmpty ? categoryId : categoryOverride;
  String get brandId => raw['brand_id']?.toString() ?? '';
  double get price => (raw['price'] as num?)?.toDouble() ?? 0;
  double get stock => (raw['stock'] as num?)?.toDouble() ?? 0;
  bool get active => raw['is_active'] != false;

  /// The single unit's word as the shop uses it: the merchant's own word when
  /// he set one, the till's unit otherwise.
  String get unitLabel {
    final manual = raw['unit_label_override']?.toString().trim() ?? '';
    return manual.isNotEmpty ? manual : (raw['unit']?.toString() ?? '');
  }

  /// The name of the second unit as it is stored: the merchant's own word once
  /// he has set one, the till's u2name otherwise.
  String get unit2Label => raw['unit2_label']?.toString() ?? '';
  double get unit2Price => (raw['unit2_price'] as num?)?.toDouble() ?? 0;
  List<String> get locked => [
        for (final f in (raw['merchant_locked'] as List? ?? const []))
          f.toString(),
      ];
  bool isLocked(String field) => locked.contains(field);
}

/// Server calls for merchant catalog editing. All of them are database
/// functions that check the caller is a merchant; the lock lives in the
/// database so the catalog sync cannot overwrite a hand edit.
class CatalogEditApi {
  CatalogEditApi._();

  static final instance = CatalogEditApi._();

  String lastError = '';

  String _clean(Object error) {
    final text = error.toString();
    final m = RegExp(r'message[:=]\s*([^,}]+)').firstMatch(text);
    return (m?.group(1) ?? text).trim();
  }

  /// Search by name (Arabic-tolerant, every word must match) or barcode.
  /// Returns null on failure (see [lastError]).
  Future<List<CatalogHit>?> search(String q, {int offset = 0}) async {
    final client = SupabaseService.instance.client;
    if (client == null) {
      lastError = 'مفيش اتصال بالسيرفر';
      return null;
    }
    try {
      final rows = await client.rpc('merchant_search_products', params: {
        'q': q,
        'lim': 40,
        'off': offset
      }).timeout(const Duration(seconds: 20));
      return [
        for (final r in (rows as List).whereType<Map>())
          CatalogHit(Map<String, dynamic>.from(r)),
      ];
    } catch (error) {
      lastError = _clean(error);
      return null;
    }
  }

  Future<String?> editProduct(String id, Map<String, dynamic> patch,
      {List<String> unlock = const []}) async {
    final client = SupabaseService.instance.client;
    if (client == null) return 'مفيش اتصال بالسيرفر';
    try {
      final res = await client.rpc('merchant_edit_product', params: {
        'p_id': id,
        'p_patch': patch,
        'p_unlock': unlock
      }).timeout(const Duration(seconds: 20));
      if (res is Map && res['ok'] == true) return null;
      return res is Map
          ? (res['error']?.toString() ?? 'مقدرناش نحفظ')
          : 'مقدرناش نحفظ';
    } catch (error) {
      return saveFailedText(error: error, action: 'نحفظ');
    }
  }

  Future<String?> editCategory(String id, Map<String, dynamic> patch,
      {List<String> unlock = const []}) async {
    final client = SupabaseService.instance.client;
    if (client == null) return 'مفيش اتصال بالسيرفر';
    try {
      final res = await client.rpc('merchant_edit_category', params: {
        'p_id': id,
        'p_patch': patch,
        'p_unlock': unlock
      }).timeout(const Duration(seconds: 20));
      if (res is Map && res['ok'] == true) return null;
      return res is Map
          ? (res['error']?.toString() ?? 'مقدرناش نحفظ')
          : 'مقدرناش نحفظ';
    } catch (error) {
      return saveFailedText(error: error, action: 'نحفظ');
    }
  }
}

/// Search any product by name or barcode, tap it, edit it.
class MerchantCatalogEditPage extends StatefulWidget {
  const MerchantCatalogEditPage({super.key});

  @override
  State<MerchantCatalogEditPage> createState() => _CatalogEditState();
}

class _CatalogEditState extends State<MerchantCatalogEditPage> {
  final _query = TextEditingController();
  Timer? _debounce;
  List<CatalogHit> _hits = [];
  bool _loading = false;
  bool _more = false;
  String? _error;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _run(reset: true);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce =
        Timer(const Duration(milliseconds: 350), () => _run(reset: true));
  }

  Future<void> _run({required bool reset}) async {
    final seq = ++_seq;
    setState(() {
      _loading = true;
      if (reset) _error = null;
    });
    final offset = reset ? 0 : _hits.length;
    final result = await CatalogEditApi.instance
        .search(_query.text.trim(), offset: offset);
    if (!mounted || seq != _seq) return;
    setState(() {
      _loading = false;
      if (result == null) {
        _error = CatalogEditApi.instance.lastError;
      } else {
        _hits = reset ? result : [..._hits, ...result];
        _more = result.length >= 40;
      }
    });
  }

  Future<void> _open(CatalogHit hit) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductEditSheet(hit: hit),
    );
    if (changed == true && mounted) {
      await _run(reset: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: const [
          Padding(padding: EdgeInsets.all(8), child: OthmanLogo(size: 40))
        ],
        title: const Text('بحث وتعديل المنتجات'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _query,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _run(reset: true),
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو الباركود',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _query.clear();
                          _run(reset: true);
                        },
                      ),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('مقدرناش نبحث: $_error',
                  style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: _hits.isEmpty && !_loading && _error == null
                ? const EmptyState(
                    emoji: '🔎',
                    title: 'مفيش نتيجة',
                    body: 'جرّب كلمة تانية أو الباركود')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: _hits.length + 1,
                    itemBuilder: (_, i) {
                      if (i == _hits.length) {
                        if (_loading) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        if (_more) {
                          return TextButton(
                            onPressed: () => _run(reset: false),
                            child: const Text('عرض المزيد'),
                          );
                        }
                        return const SizedBox.shrink();
                      }
                      final h = _hits[i];
                      return _HitRow(hit: h, onTap: () => _open(h));
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _HitRow extends StatelessWidget {
  const _HitRow({required this.hit, required this.onTap});

  final CatalogHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kLine),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: kInk)),
                    const SizedBox(height: 4),
                    Wrap(spacing: 8, runSpacing: 2, children: [
                      Text(
                          '${hit.price.toStringAsFixed(hit.price % 1 == 0 ? 0 : 2)} ج',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w800)),
                      Text('الكمية ${stockText(hit.stock)}',
                          style: const TextStyle(fontSize: 11.5)),
                      if (hit.barcode.isNotEmpty)
                        Text(hit.barcode,
                            style: const TextStyle(fontSize: 11.5)),
                      if (!hit.active)
                        const Text('مخفي',
                            style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.red,
                                fontWeight: FontWeight.w800)),
                      if (hit.locked.isNotEmpty)
                        const Text('معدّل بإيدك 🔒',
                            style: TextStyle(
                                fontSize: 11.5,
                                color: kBlue,
                                fontWeight: FontWeight.w800)),
                    ]),
                  ],
                ),
              ),
              const Icon(Icons.edit_rounded, size: 18, color: kBlue),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductEditSheet extends StatefulWidget {
  const ProductEditSheet({super.key, required this.hit});

  final CatalogHit hit;

  @override
  State<ProductEditSheet> createState() => _ProductEditSheetState();
}

class _ProductEditSheetState extends State<ProductEditSheet> {
  @override
  void initState() {
    super.initState();
    // The brand picker needs the list even when the content tab was never
    // opened on this phone.
    if (MerchantState.instance.brands.isEmpty) {
      unawaited(MerchantState.instance.refreshBrands());
    }
  }

  late final _name = TextEditingController(text: widget.hit.name);
  late final _price = TextEditingController(
      text: widget.hit.price % 1 == 0
          ? widget.hit.price.toStringAsFixed(0)
          : widget.hit.price.toString());
  late final _stock = TextEditingController(text: stockText(widget.hit.stock));
  late final _unit2 = TextEditingController(text: widget.hit.unit2Label);
  late final _unit = TextEditingController(text: widget.hit.unitLabel);
  late String _category = widget.hit.effectiveCategoryId;
  late String _brand = widget.hit.brandId;
  late String _image = widget.hit.imageUrl;
  late bool _active = widget.hit.active;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _unit2.dispose();
    _unit.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1024, imageQuality: 82);
    if (file == null) return;
    final url = await MerchantState.instance.uploadProductImage(
        await file.readAsBytes(), file.name.split('.').last,
        localPath: file.path);
    if (!mounted) return;
    if (url == null) {
      setState(() => _error = 'تعذر رفع الصورة');
      return;
    }
    setState(() => _image = url);
  }

  Future<void> _save() async {
    if (_busy) return;
    final h = widget.hit;
    final name = _name.text.trim();
    final price = double.tryParse(_price.text.trim());
    final stock = double.tryParse(
        normalizeDigits(_stock.text.trim()).replaceAll(',', '.'));
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسم المنتج');
      return;
    }
    if (price == null || !price.isFinite || price <= 0) {
      setState(() => _error = 'اكتب سعر أكبر من صفر');
      return;
    }
    if (stock == null || stock < 0) {
      setState(() => _error = 'اكتب كمية صحيحة');
      return;
    }
    // Both unit words are the shop's own, and both are emptied to hand them
    // back to the till. The single one is saved in unit_label_override, not in
    // products.unit: the till rewrites products.unit on every sync, so an edit
    // there would not survive even with the lock.
    final unit = _unit.text.trim();
    final unitChanged = unit != h.unitLabel.trim();
    final unit2 = _unit2.text.trim();
    final unit2Changed = unit2 != h.unit2Label.trim();
    final unlock = <String>[
      if (unitChanged && unit.isEmpty) 'unit_label_override',
      if (unit2Changed && unit2.isEmpty) 'unit2_label',
    ];
    // Only what actually changed is sent, so only that becomes locked.
    final patch = <String, dynamic>{
      if (name != h.name) 'name': name,
      if (price != h.price) 'price': price,
      if (stock != h.stock) 'stock': stock,
      // A product that already carries an override is edited on the override,
      // because the next till sync would overwrite category_id. Everything
      // else keeps writing category_id, so nothing changes for those rows.
      if (_category != h.effectiveCategoryId)
        (h.categoryOverride.trim().isEmpty
            ? 'category_id'
            : 'category_override'): _category,
      if (_brand != h.brandId) 'brand_id': _brand,
      if (_image != h.imageUrl) 'image_url': _image,
      if (_active != h.active) 'is_active': _active,
      if (unitChanged) 'unit_label_override': unit,
      if (unit2Changed) 'unit2_label': unit2,
    };
    if (patch.isEmpty) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final error =
        await CatalogEditApi.instance.editProduct(h.id, patch, unlock: unlock);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  /// Hand the price back to the site: clears the lock; the next sync pass
  /// (within about 10 minutes) puts the site price back.
  Future<void> _backToSite(String field) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await CatalogEditApi.instance.editProduct(
        widget.hit.id, const {},
        unlock: field == '*' ? widget.hit.locked : [field]);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = error;
      });
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('رجّعناه للموقع. هيتحدّث في خلال حوالي ١٠ دقايق')));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.hit;
    final cats = MerchantState.instance.categories;
    final hasCat = cats.any((c) => c.id == _category);
    final hasBrand = MerchantState.instance.brands
        .any((b) => (b['id']?.toString() ?? '') == _brand);
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('تعديل المنتج',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w900, color: kInk)),
              const SizedBox(height: 10),
              TextField(
                controller: _name,
                decoration: InputDecoration(
                    labelText: 'الاسم${h.isLocked('name') ? '  🔒' : ''}'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _unit,
                decoration: InputDecoration(
                  labelText:
                      'اسم الوحدة${h.isLocked('unit_label_override') ? '  🔒' : ''}',
                  helperText: 'سيبها فاضية وترجع لاسم الموقع',
                ),
              ),
              if (h.unit2Price > 0 || h.unit2Label.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _unit2,
                  decoration: InputDecoration(
                    labelText:
                        'اسم الوحدة التانية${h.isLocked('unit2_label') ? '  🔒' : ''}',
                    helperText: 'سيبها فاضية وترجع لاسم الموقع',
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                        labelText: 'السعر${h.isLocked('price') ? '  🔒' : ''}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                        labelText:
                            'الكمية${h.isLocked('stock') ? '  🔒' : ''}'),
                  ),
                ),
              ]),
              if (h.isLocked('price'))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _busy ? null : () => _backToSite('price'),
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: const Text('رجّع لسعر الموقع'),
                  ),
                ),
              if (h.locked.any((f) => f != 'price'))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _busy ? null : () => _backToSite('*'),
                    icon: const Icon(Icons.lock_open_rounded, size: 18),
                    label: const Text('فك القفل عن كل الحقول'),
                  ),
                ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: hasCat ? _category : null,
                isExpanded: true,
                decoration: InputDecoration(
                    labelText:
                        'القسم${h.isLocked('category_id') ? '  🔒' : ''}'),
                items: [
                  for (final c in cats)
                    DropdownMenuItem(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _category = v ?? ''),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: hasBrand ? _brand : null,
                isExpanded: true,
                decoration: InputDecoration(
                    labelText:
                        'الماركة${h.isLocked('brand_id') ? '  🔒' : ''}'),
                items: [
                  const DropdownMenuItem(value: '', child: Text('بدون ماركة')),
                  for (final b in MerchantState.instance.brands)
                    DropdownMenuItem(
                        value: b['id']?.toString() ?? '',
                        child: Text(b['name']?.toString() ?? '',
                            overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _brand = v ?? ''),
              ),
              if (MerchantState.instance.brands.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                      'مفيش ماركات لسه — ضيفها من تبويب المحتوى ← الماركات.',
                      style: TextStyle(fontSize: 11, color: kMuted)),
                ),
              const SizedBox(height: 4),
              Row(children: [
                TextButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(_image == h.imageUrl
                      ? 'تغيير الصورة'
                      : 'تم اختيار صورة جديدة ✓'),
                ),
                if (h.isLocked('image_url'))
                  const Text('🔒', style: TextStyle(fontSize: 14)),
              ]),
              // The sheet's own container paints the background, so the tile
              // needs its own transparent Material or it trips the assert
              // about invisible ink splashes.
              Material(
                type: MaterialType.transparency,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                  title: Text(_active ? 'ظاهر للعملاء' : 'مخفي عن العملاء',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ),
              if (h.locked.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                      '🔒 اللي عدّلته بإيدك بيفضل زي ما هو، والمزامنة مش هتغيّره.',
                      style: TextStyle(fontSize: 11.5, color: kBlue)),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red, fontSize: 12)),
                ),
              SoftButton(
                label: _busy ? 'جاري الحفظ...' : 'حفظ',
                icon: Icons.check_rounded,
                color: kBlue,
                expand: true,
                onTap: _busy ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
