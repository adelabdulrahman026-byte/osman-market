import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../core/format.dart';
import '../data/price_lock.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/review_carousel.dart';
import '../widgets/ui.dart';
import '../data/server_catalog.dart' show packSizeFromName;

class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.product});

  final Product product;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class LiveStock {
  const LiveStock({required this.price, required this.inStock});

  final double price;
  final bool inStock;
}

class _ProductPageState extends State<ProductPage> {
  Product get product => widget.product;

  LiveStock? _live;
  bool _liveLoading = true;

  /// The merchant's locked price when the products table pins it, else null.
  double? _lockedPrice;

  /// True once the lock read has answered, so a lock is only trusted when the
  /// table actually said so.
  bool _lockKnown = false;

  /// The price the customer is shown and the price the cart takes. A locked
  /// price wins over the market site; otherwise the live market price once it
  /// lands, and the catalog price until then.
  double get _price => resolvePrice(
        catalogPrice: product.price,
        livePrice: _live?.price,
        lockKnown: _lockKnown,
        lockedPrice: _lockedPrice,
        rowLocked: product.priceLocked,
      );

  /// The locked price to show, or null when this product's price is not locked.
  double? get _shownLock {
    if (_lockKnown) return _lockedPrice;
    return product.priceLocked ? product.price : null;
  }

  /// False only when the market site itself says the item is unavailable.
  bool get _available => (product.stock > 0) && (_live?.inStock ?? true);

  /// The product carrying [_price], so the cart holds what was displayed.
  Product get _priced =>
      _price == product.price ? product : product.withPrice(_price);

  @override
  void initState() {
    super.initState();
    _loadLive();
  }

  /// Live price and stock from the market site through the product-live
  /// edge function. Silent on failure: the catalog price stays.
  Future<void> _loadLive() async {
    await _loadLock();
    if (!mounted) return;
    final digits = product.barcode.replaceAll(RegExp(r'[^0-9]'), '');
    final siteId = int.tryParse(digits);
    if (!AppConfig.hasSupabase || siteId == null) {
      _liveLoading = false;
      return;
    }
    try {
      final uri = Uri.parse(
          '${AppConfig.supabaseUrl}/functions/v1/product-live?id=$siteId');
      final response = await http.get(uri, headers: {
        'apikey': AppConfig.supabaseAnonKey,
        'Authorization': 'Bearer ${AppConfig.supabaseAnonKey}',
      }).timeout(const Duration(seconds: 12));
      if (!mounted) return;
      if (response.statusCode != 200) {
        setState(() => _liveLoading = false);
        return;
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final map = decoded is Map ? decoded : const {};
      final price = (map['price'] as num?)?.toDouble();
      final availability =
          (map['availability'] ?? '').toString().toLowerCase();
      setState(() {
        _liveLoading = false;
        _live = LiveStock(
          price: price ?? product.price,
          inStock: availability.contains('instock') ||
              availability.contains('in stock') ||
              availability.contains('available'),
        );
      });
    } catch (error) {
      if (mounted) setState(() => _liveLoading = false);
    }
  }

  /// Reads the merchant lock from the products table. Silent on failure: the
  /// catalog row's own flag stays in charge.
  Future<void> _loadLock() async {
    if (!AppConfig.hasSupabase) return;
    final locks = await fetchLockedPrices([product.id]);
    if (!mounted) return;
    setState(() {
      _lockKnown = locks != null;
      _lockedPrice = locks?[product.id];
    });
  }

  /// Only says something when the market site reports the item unavailable.
  /// The price is shown once, in the blue price above, never repeated here.
  Widget _liveStrip() {
    final live = _live;
    if (live == null || live.inStock) return const SizedBox.shrink();
    return const Row(
      children: [
        Icon(Icons.cancel_rounded, color: kRose, size: 15),
        SizedBox(width: 6),
        Expanded(
          child: Text(
            'غير متوفر حاليًا',
            style: TextStyle(
                fontSize: 10.5, fontWeight: FontWeight.w800, color: kRose),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final quantity = state.quantityOf(product.id);
    final isFavorite = state.favorites.contains(product.id);
    String? category;
    for (final item in state.categories) {
      if (item.id == product.categoryId) {
        category = item.name;
        break;
      }
    }
    // Only things the market actually has, and the nearest in price first, so
    // the row is a way forward when the product above it is sold out.
    final related = state.products
        .where(
          (item) =>
              item.categoryId == product.categoryId &&
              item.id != product.id &&
              item.inStock,
        )
        .toList()
      ..sort((a, b) => (a.price - product.price)
          .abs()
          .compareTo((b.price - product.price).abs()));
    final relatedPicks = related.take(6).toList();
    // One drawing per card, and never the same as the big one above the row.
    final heroArt = (category == null ? null : categoryArtFor(category, product.id)) ??
        categoryArtFor(product.name, product.id);
    final relatedArts = assignGridArts(relatedPicks, seed: heroArt);
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: kBg,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 66,
        leading: Padding(
          padding: const EdgeInsets.only(right: 14, top: 6, bottom: 6),
          child: CircleIconButton(
            icon: Icons.arrow_forward_rounded,
            size: 42,
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ),
        actions: [
          CircleIconButton(
            icon: isFavorite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            foreground: isFavorite ? kRose : kInk,
            onTap: () => state.toggleFavorite(product.id),
          ),
          const SizedBox(width: 8),
          CircleIconButton(
            icon: Icons.ios_share_rounded,
            onTap: () {
              Clipboard.setData(
                ClipboardData(
                  text: 'شوف ${product.name} على عثمان ماركت 🛒',
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ لينك المنتج')),
              );
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _hero(context, top)),
          SliverToBoxAdapter(child: _details(state, category, isFavorite)),
          // What customers said about this product, and the way to add to it.
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 18),
              child: ReviewCarousel(
                productId: product.id,
                productName: product.name,
              ),
            ),
          ),
          if (relatedPicks.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                title: !_available
                    ? 'بدائل متوفرة من نفس القسم'
                    : 'حاجات ممكن تعجبك',
                subtitle: !_available ? 'الأقرب في السعر' : 'من نفس القسم',
                emoji: '💡',
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 264,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: relatedPicks.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final item = relatedPicks[index];
                    return ProductCard(
                      product: item,
                      width: 152,
                      isFavorite: state.favorites.contains(item.id),
                      quantity: state.quantityOf(item.id),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductPage(product: item),
                        ),
                      ),
                      onAdd: () => state.increment(item),
                      onRemove: () => state.decrement(item),
                      onFavorite: () => state.toggleFavorite(item.id),
                      art: relatedArts[index],
                    );
                  },
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 130)),
        ],
      ),
      bottomNavigationBar: _bottomBar(context, state, quantity),
    );
  }

  /// The pack size, shown under the title so it can never be read as a second
  /// price next to the number. Left out when the name already says it.
  String? get _sizeLabel {
    final size = product.unit.isNotEmpty
        ? product.unit
        : packSizeFromName(product.name);
    if (size == null) return null;
    final digits = RegExp(r'[0-9]+([.,][0-9]+)?').firstMatch(size)?.group(0);
    if (digits != null && product.name.contains(digits)) return null;
    return size;
  }

  /// One quiet line under the title: the catalog subtitle and the pack size,
  /// whichever of them is real and not already in the name.
  String? get _subtitleLine {
    final parts = <String>[
      if (product.subtitle.isNotEmpty) product.subtitle,
      if (_sizeLabel != null) _sizeLabel!,
    ];
    return parts.isEmpty ? null : parts.join(' • ');
  }

  /// "About" block: the written description when the catalog has one,
  /// otherwise only real facts (department and pack size), never the product
  /// name again. Nothing at all when there is nothing true to say.
  List<Widget> _aboutBlock(String? category) {
    final written = product.description.trim();
    // The pack size already shows next to the price, so it is not repeated.
    final facts = <String>[
      if (category != null && category.isNotEmpty) 'القسم: $category',
    ];
    if (written.isEmpty && facts.isEmpty) return const [];
    return [
      const SizedBox(height: 24),
      const Text(
        'عن المنتج',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: kInk,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        written.isNotEmpty ? written : facts.join('\n'),
        style: const TextStyle(
          fontSize: 11.5,
          color: kMuted,
          height: 1.8,
        ),
      ),
    ];
  }

  Widget _hero(BuildContext context, double top) {
    final tint = product.tint;
    // With a real photo the picture gets the room. With none, the area shrinks
    // so the top of the page is not a large empty block of colour.
    final hasPhoto = product.imageUrl.isNotEmpty;
    final heroHeight = hasPhoto ? 356.0 : 250.0;
    return Container(
      height: heroHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color.lerp(tint, Colors.white, .6)!,
            tint,
            Color.lerp(tint, kInk, .12)!,
          ],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(38),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            left: -60,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .25),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .12),
              ),
            ),
          ),
          Positioned(
            top: top + (hasPhoto ? 70 : 46),
            left: 0,
            right: 0,
            child: Center(
              child: ProductArt(
                product: product,
                size: hasPhoto ? 232 : 158,
                radius: hasPhoto ? 44 : 34,
              ),
            ),
          ),
          if (product.discountPercent > 0)
            Positioned(
              top: top + 82,
              right: 24,
              child: TagChip(
                label: '-${product.discountPercent}%',
                bg: kRose,
                fg: Colors.white,
                fontSize: 11,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _details(AppState state, String? category, bool isFavorite) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (category != null)
                TagChip(
                  label: category,
                  icon: Icons.category_rounded,
                  fontSize: 9.5,
                ),
              const Spacer(),
              if (isFavorite)
                const Icon(Icons.favorite_rounded, color: kRose, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 25,
              height: 1.25,
              fontWeight: FontWeight.w900,
              color: kInk,
              letterSpacing: -.4,
            ),
          ),
          if (_subtitleLine != null) ...[
            const SizedBox(height: 5),
            Text(
              _subtitleLine!,
              style: const TextStyle(fontSize: 11.5, color: kMuted),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                egp(_price),
                style: const TextStyle(
                  fontSize: 27,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: kBlue,
                ),
              ),
              if (product.oldPrice != null && product.oldPrice! > _price)
                Text(
                  egp(product.oldPrice!),
                  style: const TextStyle(
                    fontSize: 13,
                    color: kMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (product.oldPrice != null && product.oldPrice! > _price)
                TagChip(
                  label: 'وفّر ${egp(product.oldPrice! - _price)}',
                  bg: const Color(0xFFE7FBF3),
                  fg: kMint,
                  fontSize: 9.5,
                ),
            ],
          ),
          const SizedBox(height: 14),
          _liveStrip(),
          ..._aboutBlock(category),
          const SizedBox(height: 16),
          ...product.features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: kMint.withValues(alpha: .1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: kMint,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: const TextStyle(
                        fontSize: 11,
                        color: kInkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                ProductArt(
                  product: product,
                  size: 48,
                  radius: 14,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Row(
                        children: [
                          Icon(Icons.verified_rounded, size: 12, color: kBlue),
                          SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              'بائع موثّق في عثمان ماركت',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 9, color: kMuted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SoftButton(
                  label: 'زيارة',
                  height: 36,
                  onTap: () => state.selectTab(1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context, AppState state, int quantity) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A0A1433),
            blurRadius: 28,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              if (quantity > 0) ...[
                QtyStepper(
                  quantity: quantity,
                  size: 46,
                  onAdd: () => state.increment(_priced),
                  onRemove: () => state.decrement(product),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: PrimaryButton(
                  // No price on the button: the page shows one price, in the
                  // blue line above, and nowhere else.
                  label: !_available
                      ? 'غير متوفر حاليًا'
                      : quantity > 0
                          ? 'أضف واحدة كمان'
                          : 'أضف للسلة',
                  icon: Icons.shopping_bag_rounded,
                  height: 52,
                  enabled: _available,
                  onTap: () {
                    state.increment(_priced);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('تمت إضافة ${product.name} للسلة'),
                          duration: const Duration(milliseconds: 1400),
                          action: SnackBarAction(
                            label: 'السلة',
                            textColor: kSky,
                            onPressed: () {
                              state.selectTab(2);
                              Navigator.of(context).popUntil(
                                (route) => route.isFirst,
                              );
                            },
                          ),
                        ),
                      );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
