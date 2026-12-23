import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/theme.dart';
import '../models.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'state.dart';
import 'catalog_edit.dart';
import 'merchant_reorder_page.dart';

/// Manage the market's catalog categories: add, rename, delete.
class MerchantCategoriesPage extends StatefulWidget {
  const MerchantCategoriesPage({super.key});

  @override
  State<MerchantCategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<MerchantCategoriesPage> {
  final _name = TextEditingController();
  final _emoji = TextEditingController(text: '🛒');
  bool _busy = false;
  String _imageUrl = '';
  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
    if (file == null) return;
    final url = await MerchantState.instance.uploadProductImage(
        await file.readAsBytes(), file.name.split('.').last,
        localPath: file.path);
    if (!mounted) return;
    if (url == null) {
      _toast('تعذر رفع الصورة');
      return;
    }
    setState(() => _imageUrl = url);
  }

  @override
  void initState() {
    super.initState();
    MerchantState.instance.refreshCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _emoji.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add() async {
    if (_busy) return;
    final name = _name.text.trim();
    if (name.isEmpty) {
      _toast('اكتب اسم التصنيف');
      return;
    }
    setState(() => _busy = true);
    try {
      final category = Category(
        id: 'c_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        imageUrl: _imageUrl,
        emoji: _emoji.text.trim().isEmpty ? '🛒' : _emoji.text.trim(),
        colors: const [kSky, kBlue],
      );
      final error = await MerchantState.instance.upsertCategory(category);
      if (!mounted) return;
      if (error != null) {
        _toast(error);
      } else {
        setState(() {
          _name.clear();
          _imageUrl = '';
        });
        _toast('تم إضافة $name ✅');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename(Category c) async {
    final raw = MerchantState.instance.categoryRaw[c.id] ?? const {};
    final locked = [
      for (final f in (raw['merchant_locked'] as List? ?? const []))
        f.toString()
    ];
    final oldSort = (raw['sort'] as num?)?.toInt() ?? 0;
    final name = TextEditingController(text: c.name);
    final emoji = TextEditingController(text: c.emoji);
    final sort = TextEditingController(text: '$oldSort');
    var imageUrl = c.imageUrl;
    var unlockAll = false;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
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
                  Text('تعديل ${c.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: kInk)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: name,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700),
                    decoration: const InputDecoration(
                      labelText: 'اسم التصنيف',
                      prefixIcon: Icon(Icons.edit_rounded, size: 16),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: sort,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700),
                    decoration: const InputDecoration(
                      labelText: 'الترتيب (الأصغر الأول)',
                      prefixIcon: Icon(Icons.sort_rounded, size: 16),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () async {
                      final file = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 1200,
                          imageQuality: 85);
                      if (file == null) return;
                      final url = await MerchantState.instance
                          .uploadProductImage(await file.readAsBytes(),
                              file.name.split('.').last,
                              localPath: file.path);
                      if (url != null) setSheet(() => imageUrl = url);
                    },
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: Text(imageUrl == c.imageUrl
                        ? 'تغيير صورة التصنيف'
                        : 'تم اختيار صورة جديدة ✓'),
                  ),
                  TextField(
                    controller: emoji,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700),
                    decoration: const InputDecoration(
                      labelText: 'رمز التصنيف',
                      prefixIcon: Icon(Icons.emoji_emotions_outlined, size: 16),
                    ),
                  ),
                  if (locked.isNotEmpty)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: unlockAll,
                      onChanged: (v) => setSheet(() => unlockAll = v),
                      title: const Text(
                          '🔒 معدّل بإيدك. فك القفل ورجّعه للموقع',
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                  const SizedBox(height: 10),
                  SoftButton(
                    label: 'ترتيب الأقسام',
                    icon: Icons.swap_vert_rounded,
                    color: kViolet,
                    expand: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MerchantReorderPage(
                          title: 'ترتيب الأقسام',
                          subtitle:
                              'اللي تحطه الأول يظهر الأول في تطبيق العميل',
                          table: 'categories',
                          items: [
                            for (final c in MerchantState.instance.categories)
                              (id: c.id, name: c.name),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftButton(
                    label: 'حفظ التعديل',
                    icon: Icons.check_rounded,
                    color: kBlue,
                    expand: true,
                    onTap: () => Navigator.of(sheetContext).pop(true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (saved != true || !mounted) return;
    final newName = name.text.trim();
    if (newName.isEmpty) {
      _toast('اكتب اسم التصنيف');
      return;
    }
    final newSort = int.tryParse(sort.text.trim());
    if (newSort == null) {
      _toast('الترتيب لازم يكون رقم');
      return;
    }
    final newEmoji = emoji.text.trim().isEmpty ? c.emoji : emoji.text.trim();
    // Only what changed is sent, so only that becomes locked.
    final patch = <String, dynamic>{
      if (newName != c.name) 'name': newName,
      if (newSort != oldSort) 'sort': newSort,
      if (imageUrl != c.imageUrl) 'image_url': imageUrl,
      if (newEmoji != c.emoji) 'emoji': newEmoji,
    };
    if (patch.isEmpty && !unlockAll) return;
    final error = await CatalogEditApi.instance
        .editCategory(c.id, patch, unlock: unlockAll ? locked : const []);
    if (!mounted) return;
    if (error == null) await MerchantState.instance.refreshCategories();
    _toast(error ?? 'تم حفظ $newName ✅');
  }

  Future<void> _remove(Category c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مسح التصنيف؟'),
        content: Text(
            'هتمسح «${c.name}». المنتجات اللي فيه هتفضل موجودة من غير تصنيف.'),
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
    final error = await MerchantState.instance.deleteCategory(c.id);
    if (!mounted) return;
    _toast(error ?? 'تم مسح ${c.name}');
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (_, __) => Scaffold(
        appBar: AppBar(actions: const [
          Padding(padding: EdgeInsets.all(8), child: OthmanLogo(size: 40))
        ], title: const Text('التصنيفات'), centerTitle: true),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text(_imageUrl.isEmpty
                          ? 'رفع صورة التصنيف'
                          : 'تم رفع الصورة ✓')),
                  const Text('إضافة تصنيف',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: kInk)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _name,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700),
                    decoration: const InputDecoration(
                      labelText: 'اسم التصنيف',
                      hintText: 'مثال: خضار وفاكهة',
                      prefixIcon: Icon(Icons.category_rounded, size: 16),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _emoji,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w700),
                    decoration: const InputDecoration(
                      labelText: 'رمز التصنيف',
                      hintText: '🥦',
                      prefixIcon: Icon(Icons.emoji_emotions_outlined, size: 16),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SoftButton(
                    label: _busy ? 'جاري الإضافة...' : 'إضافة',
                    icon: Icons.add_circle_rounded,
                    color: kBlue,
                    onTap: _add,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (state.categories.isEmpty)
              const EmptyState(
                  emoji: '🗂️',
                  title: 'مفيش تصنيفات',
                  body: 'أضف أول تصنيف للمتجر')
            else
              for (final c in state.categories)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: kLine),
                    ),
                    child: Row(
                      children: [
                        CategoryImage(category: c, size: 44),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            c.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: kInk),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _rename(c),
                          icon: const Icon(Icons.edit_rounded,
                              size: 18, color: kBlue),
                          tooltip: 'تعديل',
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          onPressed: () => _remove(c),
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18, color: Colors.redAccent),
                          tooltip: 'مسح',
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
