import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/restock.dart';
import '../core/theme.dart';
import '../models.dart';
import 'ui.dart';

/// «اللي ناقصك»: one row per product this customer rebuys, with a plus on it
/// and one button that puts the whole list in the cart.
///
/// It is drawn as a list of rows, not a shelf of cards: the question it answers
/// is "what do I need to add", and that reads best as a short list.
class RestockSection extends StatelessWidget {
  const RestockSection({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onAddAll,
  });

  final List<RestockItem> items;
  final void Function(Product product) onAdd;
  final VoidCallback onAddAll;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final total = restockTotal(items);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items) ...[
            _RestockRow(item: item, onAdd: () => onAdd(item.product)),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 4),
          SizedBox(
            height: 52,
            child: Material(
              color: kBlue,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onAddAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      const Icon(Icons.add_shopping_cart_rounded,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tr('home.restockAddAll'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        money(total),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestockRow extends StatelessWidget {
  const _RestockRow({required this.item, required this.onAdd});

  final RestockItem item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    return Container(
      height: 74,
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kLine),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 12, 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 54,
              height: 54,
              child: ProductImage(product: product, emojiFontSize: 26, padding: 2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: kInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  // Bought today has no number to print: «آخر مرة قبل ٠ أيام»
                  // is not something the shop says.
                  item.daysAgo < 1
                      ? tr('home.restockToday')
                      : tr('home.restockLast',
                          vars: {'ago': trAgo('daysAgo', item.daysAgo)}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: kInkSoft,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                money(product.price),
                style: const TextStyle(
                  color: kInk,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                product.unit,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: kInkSoft,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 34,
            height: 34,
            child: Material(
              color: kBlue,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onAdd,
                child: const Center(
                  child: Icon(Icons.add_rounded, color: Colors.white, size: 20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
