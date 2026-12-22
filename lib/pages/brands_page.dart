import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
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
          brand.name.isEmpty ? '🏷️' : brand.name.substring(0, 1),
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
              brand.name,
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
            const AppPageHeader(
              title: 'تسوق حسب الماركة',
              subtitle: 'اختار الشركة وشوف كل منتجاتها',
            ),
            Expanded(
              child: brands.isEmpty
                  ? const EmptyState(
                      emoji: '🏷️',
                      title: 'الماركات لسه بتتنزل',
                      body: 'أول ما تتوفر ماركات الشركات هتلاقيها هنا.',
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
class BrandProductsPage extends StatelessWidget {
  const BrandProductsPage({super.key, required this.brand});

  final Brand brand;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final products = state.productsForBrand(brand.id);
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            AppPageHeader(title: brand.name, subtitle: 'منتجات الماركة'),
            Expanded(
              child: products.isEmpty
                  ? const EmptyState(
                      emoji: '📦',
                      title: 'مفيش منتجات للماركة دي',
                      body: 'المنتجات بتتحدث من كتالوج الماركت.',
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      physics: const BouncingScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 262,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return ProductCard(
                          product: product,
                          isFavorite: state.favorites.contains(product.id),
                          quantity: state.quantityOf(product.id),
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
