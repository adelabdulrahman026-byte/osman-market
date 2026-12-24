import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/motion_extra.dart';
import '../widgets/ui.dart';
import 'product_page.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();
  String _query = '';
  String? _loadedFor;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  /// Near the bottom of the grid, ask for the next page of this category.
  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels < _scroll.position.maxScrollExtent - 700) {
      return;
    }
    final state = AppScope.of(context, listen: false);
    state.loadMoreCategory(state.selectedCategory);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final selected = state.selectedCategory;
    // Opening the tab, or picking another category, loads that category's
    // first page. The grid is never asked to wait for the whole catalogue.
    if (_loadedFor != selected) {
      _loadedFor = selected;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppScope.of(context, listen: false).loadCategory(selected);
      });
    }
    var products = state.productsForCategory(selected);
    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      products = products
          .where(
            (product) =>
                product.displayName.toLowerCase().contains(q) ||
                product.subtitle.toLowerCase().contains(q),
          )
          .toList();
    }
    final gridArts = assignGridArts(products);
    final all = <Category>[
      Category(
        id: 'all',
        name: tr('sections.all'),
        emoji: '🛍️',
        colors: [Color(0xFF6FD4FF), Color(0xFF1F5EFF)],
      ),
      ...state.categoriesWithProducts,
    ];

    final labels = AppState.categoryLabels(all);

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          controller: _scroll,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: kBlueGradient,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: kShadowBlue,
                      ),
                      child: const Icon(
                        Icons.grid_view_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
                    ),
                    SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr('sections.title'),
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              color: kInk,
                            ),
                          ),
                          Text(
                            tr('sections.subtitle'),
                            style: TextStyle(fontSize: 10.5, color: kMuted),
                          ),
                        ],
                      ),
                    ),
                    CircleIconButton(
                      icon: Icons.favorite_border_rounded,
                      foreground: kRose,
                      onTap: () => state.openCategory('all'),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: AppSearchBar(
                  controller: _search,
                  hint: tr('sections.searchHint'),
                  onChanged: (value) => setState(() => _query = value),
                  onClear: () {
                    _search.clear();
                    setState(() => _query = '');
                  },
                  elevated: false,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 104,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  itemCount: all.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final category = all[index];
                    final isSelected = category.id == selected;
                    return PressableScale(
                      onTap: () => state.openCategory(category.id),
                      child: SizedBox(
                        width: 68,
                        // The strip has a fixed height, so the label takes
                        // what is left and shrinks to it. At a large system
                        // font it used to overflow the tile by a couple of
                        // pixels and paint outside it.
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CategoryImage(
                                category: category,
                                size: 56,
                                selected: isSelected),
                            const SizedBox(height: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  labels[category.id] ?? category.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: isSelected
                                        ? FontWeight.w900
                                        : FontWeight.w600,
                                    color: isSelected ? kBlue : kMuted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        _query.isEmpty
                            ? tr('sections.allProducts')
                            : tr('sections.results', vars: {'query': _query}),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: kInk,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // The server's active total for this category. Until it
                    // arrives nothing is shown: a zero that only means "not
                    // loaded yet" reads as an empty shop.
                    if (state.categoryTotal(selected) != null)
                      TagChip(
                        label: '${state.categoryTotal(selected)}',
                        bg: const Color(0xFFEAF1FF),
                        fg: kBlue,
                        fontSize: 9,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                      ),
                    const Spacer(),
                    SoftButton(
                      label: tr('sections.cheapest'),
                      icon: Icons.swap_vert_rounded,
                      height: 34,
                      onTap: () {
                        setState(() {
                          products = [...products]
                            ..sort((a, b) => a.price.compareTo(b.price));
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (products.isEmpty && state.categoryLoading(selected))
              const SliverToBoxAdapter(
                child: ProductGridSkeleton(count: 4),
              )
            else if (products.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  emoji: '🧺',
                  title: tr('sections.emptyTitle'),
                  body: tr('sections.emptyBody'),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 268,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final product = products[index];
                    return ProductCard(
                      product: product,
                      art: gridArts[index],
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
                  }, childCount: products.length),
                ),
              ),
            if (products.isNotEmpty && state.categoryHasMore(selected))
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Center(
                    child: state.categoryLoading(selected)
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: kBlue,
                            ),
                          )
                        : SoftButton(
                            label: tr('sections.loadMore'),
                            icon: Icons.expand_more_rounded,
                            height: 38,
                            onTap: () =>
                                state.loadMoreCategory(state.selectedCategory),
                          ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(height: shellBottomRoom(context)),
            ),
          ],
        ),
      ),
    );
  }
}
