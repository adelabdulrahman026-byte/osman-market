import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/format.dart';
import '../core/save_error.dart';

import '../core/theme.dart';
import '../models.dart';
import '../widgets/ui.dart';
import 'merchant_art.dart';
import '../widgets/othman_logo.dart';
import 'scan_page.dart';
import 'merchant_categories_page.dart';
import 'catalog_edit.dart';
import 'merchant_discounts_page.dart';
import 'merchant_reorder_page.dart';
import 'state.dart';

class MerchantProductsPage extends StatefulWidget {
  const MerchantProductsPage({super.key, this.initialProduct});

  /// When set, the page opens straight into this product's editor. The
  /// shortage list uses it so one tap lands on the stock field.
  final Product? initialProduct;

  @override
  State<MerchantProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<MerchantProductsPage> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _unit = TextEditingController();
  final _emoji = TextEditingController(text: '🛒');
  final _shop = TextEditingController();
  final _stock = TextEditingController(text: '100');
  final _threshold = TextEditingController();
  final _vat = TextEditingController(text: '0');
  bool _vatIncluded = true;
  String _category = '';
  Product? _editing;

  /// Picked-but-not-yet-saved photo for the product being added.
  XFile? _photo;
  Uint8List? _photoBytes;
  bool _busy = false;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _shop.text = MerchantState.instance.merchantName;
    final first = widget.initialProduct;
    if (first != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _edit(first);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _code.dispose();
    _name.dispose();
    _price.dispose();
    _unit.dispose();
    _emoji.dispose();
    _shop.dispose();
    _stock.dispose();
    _threshold.dispose();
    _vat.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 82,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photo = picked;
        _photoBytes = bytes;
      });
    } catch (error) {
      _toast('مقدرناش نفتح الصور: $error');
    }
  }

  Future<void> _scanCode() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (code != null && mounted) {
      setState(() => _code.text = code);
    }
  }

  Future<void> _add() async {
    if (_busy) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      _toast('اكتب اسم المنتج');
      return;
    }
    final price = double.tryParse(_price.text);
    final stock = double.tryParse(
        normalizeDigits(_stock.text.trim()).replaceAll(',', '.'));
    if (price == null ||
        !price.isFinite ||
        price <= 0 ||
        stock == null ||
        stock < 0) {
      _toast('اكتب سعر صحيح أكبر من صفر وكمية صحيحة');
      return;
    }
    final threshold =
        _threshold.text.trim().isEmpty ? 5 : int.tryParse(_threshold.text);
    if (threshold == null || threshold < 0) {
      _toast('اكتب حد تنبيه صحيح أو سيبه فاضي للحد الافتراضي ٥');
      return;
    }
    final vat = double.tryParse(_vat.text);
    if (vat == null || !vat.isFinite || vat < 0 || vat > 100) {
      _toast('اكتب نسبة ضريبة من صفر إلى ١٠٠');
      return;
    }
    final wasEditing = _editing != null;
    setState(() => _busy = true);
    try {
      final code = _code.text.trim().isEmpty ? 'p_$name' : _code.text.trim();

      // Photo: upload to Storage in live mode, keep the local path in demo.
      var imageUrl = _editing?.imageUrl ?? '';
      final photo = _photo;
      final photoBytes = _photoBytes;
      if (photo != null && photoBytes != null) {
        final ext =
            photo.name.contains('.') ? photo.name.split('.').last : 'jpg';
        final uploaded = await MerchantState.instance.uploadProductImage(
          photoBytes,
          ext,
          localPath: photo.path,
        );
        if (uploaded == null) {
          _toast('الصورة مترفعتش، جرّب تاني قبل الحفظ');
          return;
        } else {
          imageUrl = uploaded;
        }
      }

      final product = Product(
        id: _editing?.id ?? 'p_$code',
        name: name,
        subtitle: '',
        barcode: code,
        imageUrl: imageUrl,
        price: price,
        unit: _unit.text.trim(),
        categoryId: _category,
        stock: stock.toDouble(),
        lowStockThreshold: threshold,
        vatPercent: vat,
        vatIncluded: _vatIncluded,
        emoji: _emoji.text.trim().isEmpty ? '🛒' : _emoji.text.trim(),
        tint: kBlue,
        shopName: _shop.text.trim().isEmpty
            ? MerchantState.instance.merchantName
            : _shop.text.trim(),
      );
      final error = await MerchantState.instance.upsertProducts([product]);
      if (!mounted) return;
      if (error != null) {
        _toast(error);
      } else {
        setState(() {
          _name.clear();
          _code.clear();
          _price.clear();
          _photo = null;
          _photoBytes = null;
          _editing = null;
        });
        _toast(wasEditing ? 'تم تعديل $name ✅' : 'تم إضافة $name ✅');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Pick an .xlsx (or legacy .csv) of products and push it to the market.
  Future<void> _edit(Product p) async {
    setState(() {
      _editing = p;
      _name.text = p.name;
      _price.text = p.price.toString();
      _unit.text = p.unit;
      _emoji.text = p.emoji;
      _code.text = p.barcode;
      _stock.text = stockText(p.stock);
      _threshold.text = p.lowStockThreshold.toString();
      _vat.text = p.vatPercent.toString();
      _vatIncluded = p.vatIncluded;
      _shop.text = p.shopName;
      _category = p.categoryId;
      _photo = null;
      _photoBytes = null;
    });
    _scroll.animateTo(0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic);
  }

  Future<void> _remove(Product p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مسح المنتج؟'),
        content: Text('هتمسح «${p.name}» نهائي من المتجر.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('امسح', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final error = await MerchantState.instance.deleteProduct(p.id);
    if (!mounted) return;
    _toast(error ?? 'تم مسح ${p.name}');
  }

  Future<void> _import() async {
    final file = await openFile(
      acceptedTypeGroups: [
        const XTypeGroup(label: 'إكسيل', extensions: ['xlsx', 'csv']),
      ],
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final extension =
        file.name.contains('.') ? file.name.split('.').last : 'csv';
    final products = MerchantState.instance.productsFromFile(bytes, extension);
    if (products.isEmpty) {
      _toast(
        extension.toLowerCase() == 'xlsx'
            ? 'مفيش منتجات في الملف — تأكد إن أول صف هو الترويسة (name, code, price, ...)'
            : 'مفيش منتج في الملف',
      );
      return;
    }
    final error = await MerchantState.instance.upsertProducts(products);
    if (mounted) {
      _toast(
        error == null
            ? 'تم رفع ${products.length} منتج 🎉'
            : saveFailedText(error: error, action: 'نرفع المنتجات'),
      );
    }
  }

  /// Generates the .xlsx template and lets the merchant save it anywhere.
  Future<void> _downloadTemplate() async {
    try {
      final bytes = MerchantState.instance.buildProductsTemplate();
      if (bytes.isEmpty) {
        _toast('مقدرناش نجهّز القالب');
        return;
      }
      const fileName = 'othman_products_template.xlsx';
      final location = await getSaveLocation(suggestedName: fileName);
      if (location == null) return; // cancelled
      final file = XFile.fromData(
        Uint8List.fromList(bytes),
        name: fileName,
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      await file.saveTo(location.path);
      _toast('تم حفظ القالب — املأه في إكسيل وارجع ارفعه 📄');
    } catch (error) {
      _toast(saveFailedText(error: error, action: 'نحفظ القالب'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (_, __) => Scaffold(
        appBar: AppBar(
          leading: const Padding(
              padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
          title: const Text('المنتجات'),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const MerchantCatalogEditPage()),
              ),
              icon: const Icon(Icons.manage_search_rounded),
              tooltip: 'بحث وتعديل المنتجات',
            ),
            IconButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const MerchantCategoriesPage()),
              ),
              icon: const Icon(Icons.category_rounded),
              tooltip: 'إدارة التصنيفات',
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scroll,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  const MerchantArtHeader(
                    art: MerchantArt.products,
                    title: 'المنتجات',
                    body: 'الأسعار والمخزون والصور، من مكان واحد',
                    height: 84,
                  ),
                  const SizedBox(height: 8),
                  AppCard(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      controller: _shop,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                      decoration: const InputDecoration(hintText: 'اسم المتجر'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            _editing == null
                                ? 'إضافة منتج'
                                : 'تعديل ${_editing!.name}',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: kInk)),
                        const SizedBox(height: 8),
                        if (_editing != null)
                          TextButton(
                              onPressed: () => setState(() {
                                    _editing = null;
                                    _name.clear();
                                    _code.clear();
                                    _price.clear();
                                    _unit.clear();
                                    _stock.text = '100';
                                    _category = '';
                                    _photo = null;
                                    _photoBytes = null;
                                  }),
                              child: const Text('إلغاء التعديل')),
                        _photoPicker(),
                        const SizedBox(height: 8),
                        _P(
                            title: 'اسم المنتج',
                            ctrl: _name,
                            hint: 'مثال: موز طازج'),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _P(
                                title: 'الكود/الباركود',
                                ctrl: _code,
                                hint: 'امسح أو اكتب',
                              ),
                            ),
                            const SizedBox(width: 6),
                            IconButton.filledTonal(
                              onPressed: _scanCode,
                              icon: const Icon(Icons.qr_code_scanner_rounded),
                              tooltip: 'امسح الباركود بالكاميرا',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _P(title: 'السعر (ج.م)', ctrl: _price, hint: '50'),
                        const SizedBox(height: 6),
                        _P(title: 'وحدة', ctrl: _unit, hint: 'كيلو/قطعة'),
                        const SizedBox(height: 6),
                        _P(title: 'الكمية المتاحة', ctrl: _stock, hint: '100'),
                        const SizedBox(height: 10),
                        _P(
                            title: 'تنبيه عند (الافتراضي ٥)',
                            ctrl: _threshold,
                            hint: 'مثال: 10'),
                        const SizedBox(height: 10),
                        _P(
                            title: 'ضريبة القيمة المضافة %',
                            ctrl: _vat,
                            hint: '0'),
                        Material(
                            color: Colors.transparent,
                            child: SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('السعر المكتوب شامل الضريبة',
                                    style: TextStyle(fontSize: 12)),
                                value: _vatIncluded,
                                onChanged: (value) =>
                                    setState(() => _vatIncluded = value))),
                        DropdownButtonFormField<String>(
                          initialValue:
                              state.categories.any((c) => c.id == _category)
                                  ? _category
                                  : '',
                          key: ValueKey('${_editing?.id}_$_category'),
                          decoration:
                              const InputDecoration(labelText: 'التصنيف'),
                          items: [
                            const DropdownMenuItem(
                                value: '', child: Text('بدون تصنيف')),
                            for (final c in state.categories)
                              DropdownMenuItem(
                                  value: c.id, child: Text(c.name)),
                          ],
                          onChanged: (value) =>
                              setState(() => _category = value ?? ''),
                        ),
                        const SizedBox(height: 10),
                        SoftButton(
                          label: _busy
                              ? 'جاري الحفظ...'
                              : (_editing == null
                                  ? 'إضافة المنتج'
                                  : 'حفظ التعديل'),
                          icon: Icons.add_circle_rounded,
                          color: kBlue,
                          onTap: _add,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftButton(
                    label: 'رفع منتجات بملف إكسيل (xlsx)',
                    icon: Icons.upload_file_rounded,
                    color: kBlue,
                    expand: true,
                    height: 50,
                    onTap: _import,
                  ),
                  const SizedBox(height: 8),
                  SoftButton(
                    label: 'تحميل قالب الإكسيل الجاهز',
                    icon: Icons.download_rounded,
                    color: kMint,
                    expand: true,
                    height: 46,
                    onTap: _downloadTemplate,
                  ),
                  const SizedBox(height: 8),
                  SoftButton(
                    label: 'ترتيب الماركات',
                    icon: Icons.swap_vert_rounded,
                    color: kBlue,
                    expand: true,
                    height: 46,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MerchantReorderPage(
                          title: 'ترتيب الماركات',
                          subtitle:
                              'اللي تحطه الأول يظهر الأول في تطبيق العميل',
                          table: 'brands',
                          items: [],
                          loadBrands: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (state.can('coupons'))
                    SoftButton(
                      label:
                          'الخصومات (${toArabicDigits('${state.discountedProducts.length}')})',
                      icon: Icons.percent_rounded,
                      color: kDiscountRed,
                      expand: true,
                      height: 46,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const MerchantDiscountsPage()),
                      ),
                    ),
                  const SizedBox(height: 12),
                  if (state.products.isEmpty)
                    const EmptyState(
                        emoji: '🧾',
                        title: 'المنتجات فارغة',
                        body: 'أضف منتج لأول مرة')
                  else
                    for (final p in state.products)
                      _ProductRow(
                        product: p,
                        onEdit: () => _edit(p),
                        onDelete: () => _remove(p),
                      ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoPicker() {
    final bytes = _photoBytes;
    return Row(
      children: [
        InkWell(
          onTap: _pickPhoto,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: kBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kLine),
            ),
            child: bytes == null
                ? (_editing?.imageUrl.isNotEmpty == true
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: ProductImage(product: _editing!))
                    : const Icon(Icons.add_a_photo_rounded, color: kMuted))
                : ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(bytes, fit: BoxFit.cover),
                  ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            bytes == null
                ? 'صورة المنتج (اختياري)'
                : 'الصورة جاهزة ✅ دوس للتغيير',
            style: const TextStyle(fontSize: 11.5, color: kMuted),
          ),
        ),
      ],
    );
  }
}

class _P extends StatelessWidget {
  const _P({required this.title, required this.ctrl, required this.hint});

  final String title;
  final TextEditingController ctrl;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
          labelText: title,
          hintText: hint,
          prefixIcon: const Icon(Icons.edit_rounded, size: 16)),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow(
      {required this.product, required this.onEdit, required this.onDelete});

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final code = product.barcode.isNotEmpty
        ? product.barcode
        : (product.subtitle.isNotEmpty ? product.subtitle : product.id);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine)),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child:
                  ProductImage(product: product, emojiFontSize: 20, padding: 2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: kInk)),
                Text(code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9, color: kMuted)),
                const SizedBox(height: 2),
                Text('${egp(product.price)} • ${product.shopName}',
                    style: const TextStyle(fontSize: 10, color: kBlue)),
                Text(
                    'المخزون: ${stockText(product.stock)} ${product.unit.isEmpty ? 'قطعة' : product.unit}',
                    style: const TextStyle(fontSize: 10, color: kMuted)),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded, size: 18, color: kBlue),
            tooltip: 'تعديل',
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded,
                size: 18, color: Colors.redAccent),
            tooltip: 'مسح',
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
