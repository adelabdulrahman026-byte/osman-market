import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import '../widgets/ui.dart';
import 'split_plan.dart';
import 'state.dart';

/// Everything the merchant can change about the order split, without anyone
/// deploying anything: the on/off switch, how much one load of each vehicle
/// carries, the weight of a category and the weight of a single product.
class SplitSettingsView extends StatefulWidget {
  const SplitSettingsView({super.key});

  @override
  State<SplitSettingsView> createState() => _SplitSettingsViewState();
}

class _SplitSettingsViewState extends State<SplitSettingsView> {
  final Map<String, TextEditingController> _capacity = {};
  final TextEditingController _search = TextEditingController();
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    for (final vehicle in kSplitVehicles) {
      _capacity[vehicle] = TextEditingController();
    }
    _load();
  }

  @override
  void dispose() {
    for (final controller in _capacity.values) {
      controller.dispose();
    }
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = MerchantState.instance;
    await state.refreshSplitSettings();
    if (state.categories.isEmpty) await state.refreshCategories();
    if (!mounted) return;
    _fillCapacity(state.splitSettings);
    setState(() => _loading = false);
  }

  void _fillCapacity(SplitSettings settings) {
    for (final vehicle in kSplitVehicles) {
      final grams = settings.capacityFor(vehicle);
      final controller = _capacity[vehicle];
      if (controller == null) continue;
      controller.text = grams > 0 ? _kgText(grams) : '';
    }
  }

  static String _kgText(int grams) {
    final kg = grams / 1000;
    return kg == kg.roundToDouble()
        ? kg.round().toString()
        : kg.toStringAsFixed(2);
  }

  static int? _gramsFromKg(String text) {
    final value =
        double.tryParse(text.trim().replaceAll('٫', '.').replaceAll(',', '.'));
    if (value == null || value <= 0) return null;
    return (value * 1000).round();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setEnabled(bool value) async {
    final error = await MerchantState.instance.saveSplitSettings(
        MerchantState.instance.splitSettings.copyWith(enabled: value));
    if (!mounted) return;
    if (error != null) {
      _toast(error);
      return;
    }
    setState(() {});
  }

  Future<void> _saveCapacity() async {
    final caps = <String, int>{};
    for (final vehicle in kSplitVehicles) {
      final grams = _gramsFromKg(_capacity[vehicle]?.text ?? '');
      if (grams == null) {
        _toast('اكتب سعة ${splitVehicleLabel(vehicle)} بالكيلو');
        return;
      }
      caps[vehicle] = grams;
    }
    final settings = MerchantState.instance.splitSettings;
    final error = await MerchantState.instance
        .saveSplitSettings(settings.copyWith(capacityGrams: caps));
    if (!mounted) return;
    if (error != null) {
      _toast(error);
      return;
    }
    _toast('اتحفظت السعة');
    setState(() {});
  }

  Future<void> _editCategory(Category category) async {
    final state = MerchantState.instance;
    final current = state.categoryWeights[category.id];
    final controller =
        TextEditingController(text: current == null ? '' : current.toString());
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(splitArabicCategoryName(category.name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'وزن القطعة الواحدة في القسم ده، بالجرام. '
              'مثال: 800 يعني كل صنف في القسم بيتحسب 800 جرام.',
              style: TextStyle(fontSize: 12, color: kInk),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'الوزن بالجرام',
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('clear'),
            child: const Text('امسح الوزن'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('cancel'),
            child: const Text('رجوع'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (result == null || result == 'cancel') return;
    if (result == 'clear') {
      final error = await state.saveCategoryWeight(category.id, null);
      if (error != null) {
        _toast(error);
      } else if (mounted) {
        setState(() {});
      }
      return;
    }
    final grams = int.tryParse(result.trim());
    if (grams == null || grams <= 0) {
      _toast('اكتب وزن صحيح بالجرام');
      return;
    }
    final error = await state.saveCategoryWeight(category.id, grams);
    if (error != null) {
      _toast(error);
    } else if (mounted) {
      setState(() {});
    }
  }

  /// A catch-all category is not a category to get right: it is where products
  /// with no real category land. Saying that plainly, and keeping the weight
  /// lever one tap away, is better than a pencil that leads nowhere.
  Future<void> _explainCatchAll(Category category) async {
    final name = splitArabicCategoryName(category.name);
    final edit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(name),
        content: const Text(
          'ده مش قسم حقيقي، ده مكان بتتجمع فيه الأصناف اللي ملهاش قسم. '
          'الوزن اللي هنا بيتحسب لكل صنف جوّاه لحد ما تحدد وزنه بنفسه من '
          '«وزن منتج معيّن».',
          style: TextStyle(fontSize: 12.5, color: kInk, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('تمام'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حدّد الوزن'),
          ),
        ],
      ),
    );
    if (edit == true && mounted) await _editCategory(category);
  }

  Future<void> _editProductWeight(Product product) async {
    final saved = await showProductWeightDialog(
      context,
      productId: product.id,
      productName: product.name,
    );
    if (saved && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    final settings = state.splitSettings;
    final categories = state.categories;
    final refundNote = MerchantState.splitRefundsEnabled
        ? 'مفعّل: الفرق بيترجع للعميل تلقائي بعد الحفظ.'
        : 'مش مفعّل لسه: التقسيم بيتحفظ والفرق مايترجعش لحد ما يتفعّل.';
    final query = _query.trim();
    final matches = query.isEmpty
        ? const <Product>[]
        : [
            for (final product in state.products)
              if (product.name.contains(query)) product,
          ].take(25).toList();
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        if (_loading) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'تقسيم الطلبات الكبيرة أوتوماتيك',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                      ),
                      Switch(
                        value: settings.enabled,
                        onChanged: _setEnabled,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'لما الطلب يبقى أكبر من حمولة كابتن واحد، السيستم يقسّمه على كذا '
                    'كابتن حسب الوزن، والعميل يشوف الإجمالي كامل قبل ما يدفع.',
                    style: TextStyle(fontSize: 11.5, color: kInk, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'حمولة الكابتن',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'أقصى وزن يقدر الكابتن يشيله في لود واحد، بالكيلوجرام.',
                    style: TextStyle(fontSize: 11.5, color: kInk),
                  ),
                  const SizedBox(height: 12),
                  for (final vehicle in kSplitVehicles)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 90,
                            child: Text(
                              splitVehicleLabel(vehicle),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: kInk,
                              ),
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _capacity[vehicle],
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontSize: 13),
                              decoration: const InputDecoration(
                                suffixText: 'كجم',
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 4),
                  SoftButton(
                    label: 'حفظ السعة',
                    icon: Icons.save_rounded,
                    expand: true,
                    onTap: _saveCapacity,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'الوزن الافتراضي للصنف اللي مالوش وزن: '
                    '${settings.fallbackItemGrams} جرام',
                    style: const TextStyle(fontSize: 11, color: kInk),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'وزن الأقسام',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'لو المنتج نفسه مالوش وزن، بنستخدم وزن قسمه. دوس على القسم عشان '
                    'تغيّره.',
                    style: TextStyle(fontSize: 11.5, color: kInk),
                  ),
                  const SizedBox(height: 10),
                  if (categories.isEmpty)
                    const Text(
                      'مفيش أقسام متحمّلة',
                      style: TextStyle(fontSize: 12, color: kInk),
                    )
                  else
                    for (final category in categories)
                      Builder(builder: (_) {
                        // Catch-all categories are not real categories to tune:
                        // they are greyed out with a word saying so, instead of
                        // being presented as something the merchant got wrong.
                        final isCatchAll =
                            state.categoryFallbackIds.contains(category.id);
                        final grams = state.categoryWeights[category.id];
                        return InkWell(
                          onTap: () => isCatchAll
                              ? _explainCatchAll(category)
                              : _editCategory(category),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                Opacity(
                                  opacity: isCatchAll ? .5 : 1,
                                  child: Text(
                                    category.emoji,
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    splitArabicCategoryName(category.name),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isCatchAll ? kMuted : kInk,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                TagChip(
                                  label: isCatchAll
                                      ? 'مش قسم حقيقي${grams == null ? '' : ' • $grams جم'}'
                                      : grams == null
                                          ? 'افتراضي'
                                          : '$grams جم',
                                  bg: isCatchAll
                                      ? const Color(0xFFF1F3F9)
                                      : grams == null
                                          ? const Color(0xFFF1F3F9)
                                          : const Color(0xFFEAF1FF),
                                  fg: isCatchAll
                                      ? kMuted
                                      : grams == null
                                          ? kInk
                                          : kBlue,
                                ),
                                Icon(
                                  isCatchAll
                                      ? Icons.info_outline_rounded
                                      : Icons.edit_rounded,
                                  size: 15,
                                  color: isCatchAll ? kMuted : kInk,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'وزن منتج معيّن',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'دوّر على المنتج وحطّ وزنه بالجرام. لو مسحته، يرجع لوزن قسمه.',
                    style: TextStyle(fontSize: 11.5, color: kInk),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _search,
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'اسم المنتج...',
                      prefixIcon: Icon(Icons.search_rounded, size: 18),
                      isDense: true,
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  if (query.isNotEmpty && matches.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text(
                        'مفيش منتج بالاسم ده',
                        style: TextStyle(fontSize: 12, color: kInk),
                      ),
                    ),
                  for (final product in matches)
                    InkWell(
                      onTap: () => _editProductWeight(product),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: kInk,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const TagChip(label: 'حدّد الوزن'),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              color: const Color(0xFFFFF6E5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_rounded, size: 16, color: kAmber),
                      const SizedBox(width: 6),
                      const Text(
                        'رد فرق التوصيل',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: kInk,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'العميل بيدفع توصيل الزون مضروب في عدد اللودز، فالفرق بيتحسب من '
                    'اللي اتدفع فعلاً على نسبة اللودز اللي اتشالت، مش رقم جديد '
                    'محتاج تحديث.\n'
                    '$refundNote',
                    style: const TextStyle(
                        fontSize: 11.5, color: kInk, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A short message on the screen the merchant is looking at.
void showSplitToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Shows one product's own weight and saves a new one, or clears it so the
/// product falls back to its category. Returns true when something was saved,
/// so the caller can reload the numbers it is showing.
Future<bool> showProductWeightDialog(
  BuildContext context, {
  required String productId,
  required String productName,
  String? categoryHint,
}) async {
  final state = MerchantState.instance;
  final current = await state.loadProductWeight(productId);
  if (!context.mounted) return false;
  final controller =
      TextEditingController(text: current == null ? '' : current.toString());
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(productName, maxLines: 2, overflow: TextOverflow.ellipsis),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            current == null
                ? 'مفيش وزن للمنتج ده، بيتحسب بوزن القسم'
                    '${categoryHint == null || categoryHint.isEmpty ? '' : ' ($categoryHint)'}'
                : 'الوزن الحالي: $current جرام للقطعة',
            style: const TextStyle(fontSize: 12, color: kInk, height: 1.5),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'وزن القطعة بالجرام',
              isDense: true,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop('clear'),
          child: const Text('رجّعه لوزن القسم'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop('cancel'),
          child: const Text('رجوع'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(controller.text),
          child: const Text('حفظ'),
        ),
      ],
    ),
  );
  if (result == null || result == 'cancel') return false;
  if (result == 'clear') {
    final error = await state.saveProductWeight(productId, null);
    if (error != null) {
      if (context.mounted) showSplitToast(context, error);
      return false;
    }
    return true;
  }
  final grams = int.tryParse(result.trim());
  if (grams == null || grams <= 0) {
    if (context.mounted) showSplitToast(context, 'اكتب وزن صحيح بالجرام');
    return false;
  }
  final error = await state.saveProductWeight(productId, grams);
  if (error != null) {
    if (context.mounted) showSplitToast(context, error);
    return false;
  }
  return true;
}
