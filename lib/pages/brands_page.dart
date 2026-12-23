import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/motion_extra.dart';
import '../widgets/remote_image.dart';
import '../widgets/ui.dart';
import 'product_page.dart';

/// Square brand logo with the name underneath.
class BrandTile extends StatelessWidget {
  const BrandTile({
    super.key,
    required this.brand,
    required this.onTap,
    this.size = 62,
  });

  final Brand brand;
  final VoidCallback onTap;
  final double size;

  Widget _fallback() => Center(
        child: Text(
          brand.displayName.isEmpty ? '🏷️' : brand.displayName.substring(0, 1),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: kBlue,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final provider = remoteImage(brand.logoUrl);
    return SizedBox(
      width: size + 34,
      child: PressableScale(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kLine),
                boxShadow: kShadowSoft,
              ),
              child: provider == null
                  ? _fallback()
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image(
                        image: provider,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stack) => _fallback(),
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              brand.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: kInkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Every brand in the catalog, as a grid of logos.
class BrandsPage extends StatelessWidget {
  const BrandsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final brands = state.brandsWithProducts;
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            AppPageHeader(
              title: tr('brands.title'),
              subtitle: tr('brands.subtitle'),
            ),
            Expanded(
              child: brands.isEmpty
                  ? EmptyState(
                      emoji: '🏷️',
                      title: tr('brands.comingSoon'),
                      body: tr('brands.comingSoonBody'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                      physics: const BouncingScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 8,
                        mainAxisExtent: 104,
                      ),
                      itemCount: brands.length,
                      itemBuilder: (context, index) => BrandTile(
                        brand: brands[index],
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                BrandProductsPage(brand: brands[index]),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One brand's products.
///
/// The grid pages the server by brand id, the same way a category does. It
/// used to filter the first page of the catalogue that the phone already
/// held, and that page is 60 rows out of thousands, so a brand with 127
/// products opened empty.
class BrandProductsPage extends StatefulWidget {
  const BrandProductsPage({super.key, required this.brand});

  final Brand brand;

  @override
  State<BrandProductsPage> createState() => _BrandProductsPageState();
}

class _BrandProductsPageState extends State<BrandProductsPage> {
  late final ScrollController _scroll = ScrollController();
  bool _asked = false;

  String get _key => AppState.brandProductsKey(widget.brand.id);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels < _scroll.position.maxScrollExtent - 600) {
      return;
    }
    final state = AppScope.of(context, listen: false);
    state.loadMoreCategory(_key);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    final state = AppScope.of(context, listen: false);
    state.loadCategory(_key);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final products = state.productsForBrand(widget.brand.id);
    final total = state.categoryTotal(_key);
    final loading = state.categoryLoading(_key);
    final hasMore = state.categoryHasMore(_key);
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            AppPageHeader(
              title: widget.brand.displayName,
              subtitle: total != null
                  ? tr('brands.productsOfCount', vars: {'count': trNum(total)})
                  : tr('brands.productsOf'),
            ),
            Expanded(
              child: products.isEmpty
                  ? (loading
                      ? Padding(
                          padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
                          child: ProductGridSkeleton(count: 4),
                        )
                      : EmptyState(
                          emoji: '📦',
                          title: tr('brands.none'),
                          body: tr('brands.note'),
                        ))
                  : GridView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      physics: const BouncingScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 262,
                      ),
                      itemCount: products.length + (hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= products.length) {
                          return Center(
                            child: loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: kBlue,
                                    ),
                                  )
                                : SoftButton(
                                    label: tr('brands.more'),
                                    icon: Icons.expand_more_rounded,
                                    height: 38,
                                    onTap: () => state.loadMoreCategory(_key),
                                  ),
                          );
                        }
                        final product = products[index];
                        return ProductCard(
                          product: product,
                          isFavorite: state.favorites.contains(product.id),
                          quantity: state.quantityOf(product.id),
                          quantityUnit2: product.hasUnit2
                              ? state.quantityOf(product.id,
                                  unit: product.unit2Label)
                              : 0,
                          onAddUnit2: product.hasUnit2
                              ? () => state.increment(product.asUnit2())
                              : null,
                          onRemoveUnit2: product.hasUnit2
                              ? () => state.decrement(product.asUnit2())
                              : null,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProductPage(product: product),
                            ),
                          ),
                          onAdd: () => state.increment(product),
                          onRemove: () => state.decrement(product),
                          onFavorite: () => state.toggleFavorite(product.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
