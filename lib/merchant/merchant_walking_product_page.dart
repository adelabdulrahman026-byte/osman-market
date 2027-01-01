import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;

import '../core/image_upload.dart';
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
  String? _imageUrl;
  bool _loading = true;
  bool _saving = false;
  bool _uploading = false;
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
      final image = row?['image_url']?.toString().trim() ?? '';
      _imageUrl = image.isEmpty ? null : image;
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

  /// «ارفع صورة بمية شفافة»: the shop's own picture, not a catalogue photo.
  /// It goes to the public `walking` bucket under a new name every time, so a
  /// phone that cached the last picture never shows it again.
  Future<void> _pickImage() async {
    setState(() {
      _uploading = true;
      _note = '';
    });
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null) {
        if (mounted) setState(() => _uploading = false);
        return;
      }
      final bytes = await picked.readAsBytes();
      if (!_isPng(bytes)) {
        if (mounted) {
          setState(() {
            _uploading = false;
            _note = 'الصورة لازم تكون PNG بخلفية شفافة';
          });
        }
        return;
      }
      final supabase = SupabaseService.instance;
      final client = supabase.client;
      if (client == null) {
        if (mounted) {
          setState(() {
            _uploading = false;
            _note = 'محتاج نت وصل قبل ما ترفع الصورة';
          });
        }
        return;
      }
      // The walking product is a cut-out, so the alpha has to survive: WebP
      // keeps it, and a failed conversion uploads the original PNG.
      final prepared = await prepareImageForUpload(
        bytes,
        originalExtension: 'png',
        maxWidth: kProductImageWidth,
      );
      final path =
          'walking/walk-${DateTime.now().millisecondsSinceEpoch}.${prepared.extension}';
      await client.storage.from('walking').uploadBinary(
            path,
            prepared.bytes,
            fileOptions: FileOptions(
              upsert: false,
              contentType: prepared.contentType,
            ),
          );
      final url = client.storage.from('walking').getPublicUrl(path);
      if (!mounted) return;
      setState(() {
        _imageUrl = url;
        _uploading = false;
        _note = 'الصورة اترفعت. احفظ عشان تظهر للعميل';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _note = 'الرفع ماحصلش. جرّب تاني';
      });
      debugPrint('walking image upload failed: $error');
    }
  }

  /// A real PNG, checked by its first eight bytes: a JPEG renamed to .png would
  /// upload and then walk as a white box.
  static bool _isPng(List<int> bytes) {
    const signature = [137, 80, 78, 71, 13, 10, 26, 10];
    if (bytes.length < signature.length) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[i] != signature[i]) return false;
    }
    return true;
  }

  Future<void> _save() async {
    if (_enabled && _productId == null && _imageUrl == null) {
      setState(() => _note = 'اختار منتج أو ارفع صورة الأول');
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
        'p_image_url': _imageUrl,
      },
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (answer == null || answer['ok'] != true) {
      final error = answer?['error']?.toString() ?? '';
      setState(() {
        _note = switch (error) {
          'no_product' => 'المنتج ده مش موجود في الكتالوج',
          'bad_image' => 'الصورة دي مش من عندنا. ارفعها تاني',
          'not_the_shop' => 'الحساب ده مش بتاع المتجر',
          _ => 'ماتحفظش. جرّب تاني.',
        };
      });
      return;
    }
    setState(() {
      final what = _imageUrl != null
          ? 'الصورة اللي رفعتها'
          : (_productName ?? 'المنتج');
      _note = _enabled
          ? 'شغال: $what هيمشي على شاشة العميل'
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
                      const Text('صورتك انت',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      const Text(
                        'ارفع صورة PNG بخلفية شفافة، ودي اللي بتمشي بدل صورة '
                        'المنتج. لو رفعتها، هي اللي تظهر.',
                        style:
                            TextStyle(fontSize: 11.5, color: kMuted, height: 1.5),
                      ),
                      const SizedBox(height: 10),
                      if (_imageUrl != null) ...[
                        Container(
                          height: 96,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: kBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Image.network(
                            _imageUrl!,
                            height: 88,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Text(
                              'الصورة مش ظاهرة هنا',
                              style: TextStyle(fontSize: 11, color: kMuted),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed:
                                    _uploading || _saving ? null : _pickImage,
                                icon: const Icon(Icons.swap_horiz_rounded,
                                    size: 16),
                                label: const Text('غيّر الصورة'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: (_uploading || _saving)
                                    ? null
                                    : () => setState(() => _imageUrl = null),
                                icon: const Icon(Icons.delete_outline_rounded,
                                    size: 16),
                                label: const Text('شيلها'),
                              ),
                            ),
                          ],
                        ),
                      ] else
                        PrimaryButton(
                          label: _uploading ? 'بيرفع...' : 'ارفع صورة PNG',
                          icon: Icons.upload_rounded,
                          height: 44,
                          onTap: (_uploading || _saving) ? null : _pickImage,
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
                      const SizedBox(height: 4),
                      const Text(
                        'لو مفيش صورة مرفوعة، صورة المنتج هي اللي بتمشي.',
                        style: TextStyle(fontSize: 11.5, color: kMuted),
                      ),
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
