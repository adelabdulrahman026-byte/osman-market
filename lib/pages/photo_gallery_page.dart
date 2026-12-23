import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../widgets/motion_extra.dart';
import '../widgets/ui.dart';
import 'product_page.dart';

/// Every product that carries a photo, in one place, paged as
/// the customer scrolls. A tile is the product: tapping it opens that product
/// by id, so the picture and the page can never drift apart.
class PhotoGalleryPage extends StatefulWidget {
  const PhotoGalleryPage({super.key});

  @override
  State<PhotoGalleryPage> createState() => _PhotoGalleryPageState();
}

class _PhotoGalleryPageState extends State<PhotoGalleryPage> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppScope.of(context, listen: false).loadPhotoGallery();
    });
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels < _scroll.position.maxScrollExtent - 700) {
      return;
    }
    AppScope.of(context, listen: false).loadMorePhotoGallery();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _open(String productId) async {
    final state = AppScope.of(context, listen: false);
    final product = await state.productById(productId);
    if (!mounted) return;
    if (product == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(tr('gallery.unavailable'))),
        );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductPage(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.photoGallery;
    final total = state.photoGalleryTotal;
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: backArrow(context),
                    size: 38,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tr('gallery.tagline'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                  ),
                  if (total != null && total > 0)
                    Text(
                      tr('gallery.count', vars: {'n': trNum(total)}),
                      style: const TextStyle(fontSize: 11, color: kMuted),
                    ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty && state.photoGalleryLoading
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: ProductGridSkeleton(count: 6),
                    )
                  : items.isEmpty
                      ? EmptyState(
                          emoji: '🖼️',
                          title: tr('gallery.empty'),
                          body: tr('gallery.emptyBody'),
                        )
                      : GridView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            mainAxisExtent: 176,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final product = items[index];
                            return _PhotoTile(
                              product: product,
                              onTap: () => _open(product.id),
                            );
                          },
                        ),
            ),
            if (state.photoGalleryLoading && items.isNotEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: kBlue,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEDF1FA)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ProductImage(product: product, padding: 6),
                    if (!product.inStock)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            tr('gallery.outOfStock'),
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              color: kMuted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            product.displayName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 9.5,
              height: 1.3,
              fontWeight: FontWeight.w700,
              color: kInkSoft,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            money(product.price),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: kBlueDeep,
            ),
          ),
        ],
      ),
    );
  }
}
