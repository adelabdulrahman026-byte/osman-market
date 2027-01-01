import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// «الخصومات»: every product the shop has a discount on, with a switch for
/// each one and a pair of buttons for the whole list.
///
/// Turning a discount off never touches its value: the till's online price
/// stays on the row, so switching it back on shows the same number again.
class MerchantDiscountsPage extends StatefulWidget {
  const MerchantDiscountsPage({super.key});

  @override
  State<MerchantDiscountsPage> createState() => _MerchantDiscountsPageState();
}

class _MerchantDiscountsPageState extends State<MerchantDiscountsPage> {
  final _search = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) MerchantState.instance.loadDiscounts();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggle(Product product, bool active) async {
    final error =
        await MerchantState.instance.setDiscountActive(product.id, active);
    if (error != null) _toast(error);
  }

  /// Turning the whole list off is one tap away from losing every running
  /// offer, so it asks first. Turning them all on asks nothing: it is the
  /// direction the merchant wants.
  Future<void> _setAll(bool active) async {
    final state = MerchantState.instance;
    final targets = state.discountedProducts;
    if (targets.isEmpty) return;
    if (!active) {
      final count = targets.where((p) => p.discountActive).length;
      if (count == 0) {
        _toast('كل الخصومات مقفولة خلاص');
        return;
      }
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('نقفل كل الخصومات؟'),
          content: Text(
              'هيتقفل الخصم على ${toArabicDigits('$count')} صنف. '
              'السعر القديم مش هيتمسح — تقدر تشغّله تاني في أي وقت.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('رجوع')),
            FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('اقفل الكل')),
          ],
        ),
      );
      if (ok != true) return;
    }
    setState(() => _busy = true);
    final error = await state.setDiscountActiveForAll(
        [for (final p in targets) p.id], active);
    if (!mounted) return;
    setState(() => _busy = false);
    _toast(error ??
        (active
            ? 'الخصم شغال على ${toArabicDigits('${targets.length}')} صنف'
            : 'اتقفل الخصم على ${toArabicDigits('${targets.length}')} صنف'));
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (_, __) {
        final all = state.discountedProducts;
        final on = all.where((p) => p.discountActive).length;
        final query = _search.text.trim();
        final rows = query.isEmpty
            ? all
            : [
                for (final p in all)
                  if (p.displayName.contains(query) ||
                      p.barcode.contains(query) ||
                      p.id.contains(query))
                    p
              ];
        return Scaffold(
          appBar: AppBar(
            leading: const Padding(
                padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
            title: const Text('الخصومات'),
            centerTitle: true,
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: kDiscountRed.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.percent_rounded,
                                color: kDiscountRed, size: 22),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${toArabicDigits('${all.length}')} صنف عليه خصم',
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: kInk),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'شغال ${toArabicDigits('$on')} · '
                                  'مقفول ${toArabicDigits('${all.length - on}')}',
                                  style: const TextStyle(
                                      fontSize: 11.5, color: kMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: SoftButton(
                              label: _busy ? '...' : 'شغّل الكل',
                              icon: Icons.play_circle_fill_rounded,
                              color: kSavingsGreen,
                              height: 42,
                              expand: true,
                              onTap: _busy ? () {} : () => _setAll(true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SoftButton(
                              label: 'اقفل الكل',
                              icon: Icons.pause_circle_filled_rounded,
                              color: kMuted,
                              height: 42,
                              expand: true,
                              onTap: _busy ? () {} : () => _setAll(false),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'إلغاء الخصم ميمسحش سعره: القيمة بتفضل محفوظة وترجع زي ما هي لما تشغّله تاني.',
                        style: TextStyle(fontSize: 10.5, color: kMuted),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    hintText: 'دوّر على منتج',
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                ),
              ),
              if (state.discountsError case final message?)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(message,
                      style: const TextStyle(fontSize: 11, color: kRose)),
                ),
              Expanded(
                child: state.discountsLoading && all.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : all.isEmpty
                    ? const EmptyState(
                        emoji: '٪',
                        title: 'مفيش منتجات عليها خصم',
                        body:
                            'الخصم بييجي من سعر الأونلاين بتاع الكاشير. '
                            'أول ما يبقى فيه صنف بسعر أونلاين أقل من سعره، هيتظهر هنا.',
                      )
                    : rows.isEmpty
                        ? const EmptyState(
                            emoji: '🔍',
                            title: 'مفيش نتايج',
                            body: 'جرّب اسم تاني')
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                            itemCount: rows.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) => _DiscountRow(
                              product: rows[i],
                              onChanged: (value) => _toggle(rows[i], value),
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DiscountRow extends StatelessWidget {
  const _DiscountRow({required this.product, required this.onChanged});

  final Product product;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final active = product.discountActive;
    final compare = product.compareAtPrice;
    final percent = product.discountPercent;
    final saving = product.savingsAmount;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active ? kLine : kLine.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 46,
              height: 46,
              child: ProductImage(product: product),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: active ? kInk : kMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      egpAr(product.sellingPrice),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: active ? kInk : kMuted,
                      ),
                    ),
                    if (active && compare != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        egpAr(compare),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: kMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    if (!active)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: kBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('الخصم مقفول',
                            style: TextStyle(fontSize: 9.5, color: kMuted)),
                      )
                    else if (percent > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: kDiscountRed,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${toArabicDigits('$percent')}٪',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                if (active && saving > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'وفّرت ${egpAr(saving.roundToDouble())} للعميل',
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: kSavingsGreen),
                    ),
                  ),
              ],
            ),
          ),
          Switch.adaptive(
            value: active,
            activeTrackColor: kSavingsGreen,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
