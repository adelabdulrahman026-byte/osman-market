import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../widgets/ui.dart';
import 'product_page.dart';

/// "العروض" tab: every product that has an old price / discount.
class OffersPage extends StatelessWidget {
  const OffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final offers =
        state.products.where((Product p) => p.discountPercent > 0).toList();
    final offerArts = assignGridArts(offers);
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Text(tr('offers.title'),
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: kBlueDeep)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 262,
              ),
              delegate: SliverChildBuilderDelegate((context, i) {
                final product = offers[i];
                return ProductCard(
                  product: product,
                  art: offerArts[i],
                  isFavorite: state.favorites.contains(product.id),
                  quantity: state.quantityOf(product.id),
                  quantityUnit2: product.hasUnit2
                      ? state.quantityOf(product.id, unit: product.unit2Label)
                      : 0,
                  onAddUnit2: product.hasUnit2
                      ? () => state.increment(product.asUnit2())
                      : null,
                  onRemoveUnit2: product.hasUnit2
                      ? () => state.decrement(product.asUnit2())
                      : null,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ProductPage(product: product))),
                  onAdd: () => state.increment(product),
                  onRemove: () => state.decrement(product),
                  onFavorite: () => state.toggleFavorite(product.id),
                );
              }, childCount: offers.length),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 150)),
        ],
      ),
    );
  }
}
