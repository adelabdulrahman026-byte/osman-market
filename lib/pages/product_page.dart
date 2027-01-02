import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/weight.dart';
import '../core/theme.dart';
import '../data/server_catalog.dart' show packSizeFromName;
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/review_carousel.dart';
import '../widgets/ui.dart';
import '../widgets/weight_sheet.dart';

/// The product page he picked on Dec 21: a spec sheet. The photo sits in a
/// white card with the price in a navy badge on it, the name under it, the
/// three facts in one strip, the availability bar, the store row and the
/// reviews row, over a navy bar that carries the price and the action.
class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.product, this.startByUnit2 = false});

  final Product product;

  /// True when the customer arrived by asking for the carton: the page opens
  /// on that unit instead of the piece price.
  final bool startByUnit2;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  Product get product => widget.product;

  final GlobalKey _reviewsKey = GlobalKey();

  /// True when the customer picked the product's second unit (a carton) on
  /// this page. The card in the grid always shows the base price.
  bool _byUnit2 = false;

  /// The price on this page is the price of the unit being sold: the shelf
  /// price, or the till's price for the carton when that unit is picked.
  ///
  /// It is what the customer actually pays, so a discount the shop switched on
  /// shows here exactly as it does on the card: the till's online price wins
  /// while it is lower, and `discount_active` off means the shelf price.
  double get _price => _priced.sellingPrice;

  /// The price to strike through, when there is a real discount behind it.
  double? get _compareAt => _priced.compareAtPrice;

  /// How much one saves, in pounds.
  double get _savings => _priced.savingsAmount;

  /// The shop's discount on this row, as a percentage.
  int get _percent => _priced.discountPercent;

  /// False only when the catalogue row itself says there is none left.
  bool get _available => _priced.stock > 0;

  /// The product the cart takes: the row the card handed over, or the same
  /// row priced and labelled as its second unit.
  Product get _priced =>
      _byUnit2 && product.hasUnit2 ? product.asUnit2() : product;

  bool _watching = false;
  bool _watchBusy = false;

  @override
  void initState() {
    super.initState();
    // Arrived by asking for the carton: open on that unit.
    _byUnit2 = widget.startByUnit2 && product.hasUnit2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppScope.of(context, listen: false);
      state.loadStockWatches([product.id]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final quantity = state.quantityOf(_priced.id, unit: _priced.unit);
    final isFavorite = state.favorites.contains(product.id);
    _watching = state.isWatchingStock(product.id);
    String? category;
    for (final item in state.categories) {
      if (item.id == product.categoryId) {
        category = item.displayName;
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
    final heroArt =
        (category == null ? null : categoryArtFor(category, product.id)) ??
            categoryArtFor(product.displayName, product.id);
    final relatedArts = assignGridArts(relatedPicks, seed: heroArt);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FE),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _topBar(context, state, isFavorite),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                physics: const BouncingScrollPhysics(),
                children: [
                  _hero(context, isFavorite),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.displayName,
                          style: const TextStyle(
                            fontSize: 19,
                            height: 1.45,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                        // The same line the card carries: the price it was,
                        // struck through, beside what one saves on it.
                        if (_compareAt case final was?) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                money(was),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: kMuted,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (_savings > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: kSavingsGreen,
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    tr('ui.savedAmount', vars: {
                                      'amount':
                                          trNum(_savings.roundToDouble()),
                                    }),
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      height: 1.15,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                        if (product.hasUnit2) ...[
                          const SizedBox(height: 14),
                          _unitCards(context),
                        ],
                        const SizedBox(height: 14),
                        _factsStrip(category),
                        if (!_available) ...[
                          const SizedBox(height: 14),
                          _availabilityBar(context, state),
                        ],
                        const SizedBox(height: 14),
                        _storeRow(state),
                        const SizedBox(height: 12),
                        _reviewsRow(),
                        ..._aboutBlock(category),
                        ..._featureLines(),
                      ],
                    ),
                  ),
                  Padding(
                    key: _reviewsKey,
                    padding: const EdgeInsets.only(top: 18),
                    child: ReviewCarousel(
                      productId: product.id,
                      productName: product.displayName,
                    ),
                  ),
                  if (relatedPicks.isNotEmpty) ...[
                    SectionHeader(
                      title: !_available
                          ? tr('product.alternatives')
                          : tr('product.mightLike'),
                      subtitle: !_available
                          ? tr('product.closestPrice')
                          : tr('product.sameSection'),
                      emoji: '💡',
                      padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                    ),
                    SizedBox(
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
                            quantityUnit2: item.hasUnit2
                                ? state.quantityOf(item.id,
                                    unit: item.unit2Label)
                                : 0,
                            onAddUnit2: item.hasUnit2
                                ? () => state.increment(item.asUnit2())
                                : null,
                            onRemoveUnit2: item.hasUnit2
                                ? () => state.decrement(item.asUnit2())
                                : null,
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
                  ],
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _bottomBar(context, state, quantity),
        ],
      ),
    );
  }

  // ── top bar ────────────────────────────────────────────────────────────
  Widget _topBar(BuildContext context, AppState state, bool isFavorite) {
    // Solid, not transparent: the page scrolls under it, and a name half
    // showing through the bar reads as a clipped title.
    return Container(
      decoration: const BoxDecoration(
        color: kBg,
        border: Border(bottom: BorderSide(color: kLine)),
      ),
      child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(
        children: [
          CircleIconButton(
            icon: backArrow(context),
            size: 38,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          SizedBox(width: 12),
          Text(
            tr('product.details'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          const Spacer(),
          CircleIconButton(
            icon: Icons.ios_share_rounded,
            size: 38,
            onTap: () {
              Clipboard.setData(
                ClipboardData(
                  text: tr('product.share', vars: {'name': product.displayName}),
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr('product.linkCopied'))),
              );
            },
          ),
        ],
      ),
      ),
    );
  }

  // ── hero ───────────────────────────────────────────────────────────────
  Widget _hero(BuildContext context, bool isFavorite) {
    final state = AppScope.of(context, listen: false);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Stack(
        children: [
          Container(
            height: 268,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFEDF1FA)),
            ),
            child: Center(
              child: SizedBox(
                width: 230,
                height: 230,
                child: product.imageUrl.isEmpty
                    ? ProductArt(product: product, size: 230, radius: 18)
                    : ProductImage(product: product, padding: 0),
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                  decoration: BoxDecoration(
                    color: kBlueDeep,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    money(_price),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                // The card's red corner badge, on the page too, so a discount
                // reads the same wherever the customer meets it.
                if (_percent > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.fromLTRB(11, 5, 11, 7),
                    decoration: BoxDecoration(
                      color: kDiscountRed,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          tr('ui.discountWord'),
                          style: const TextStyle(
                            fontSize: 10,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          tr('ui.percentOnly',
                              vars: {'percent': trNum(_percent)}),
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            top: 14,
            right: 14,
            child: GestureDetector(
              onTap: () => state.toggleFavorite(product.id),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE6ECF8)),
                ),
                child: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 17,
                  color: kRose,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 14,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 18,
                  height: 6,
                  decoration: BoxDecoration(
                    color: kBlueDeep,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── the three facts ────────────────────────────────────────────────────
  Widget _factsStrip(String? category) {
    final unitWord = product.unit.trim();
    // A piece is a unit, not a weight: only a weighed item gets the weight
    // label, everything else says what one of it is.
    final weighed = unitWord.contains('كجم') ||
        unitWord.contains('كيلو') ||
        unitWord.contains('جم') ||
        unitWord.toLowerCase().contains('kg');
    final size = unitWord.isNotEmpty
        ? unitWord
        : (packSizeFromName(product.displayName) ?? '—');
    // An empty cell reads as missing data, so the department we know by id
    // still names itself when the category list has not loaded.
    final section = (category != null && category.isNotEmpty)
        ? category
        : (product.effectiveCategoryId == kHanyDepartment
            ? tr('category.baladi')
            : '—');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF1FA)),
      ),
      child: Row(
        children: [
          _fact(weighed ? tr('product.weight') : tr('product.unitLabel'),
              displayUnitWord(size)),
          Container(width: 1, height: 30, color: const Color(0xFFEDF1FA)),
          _fact(tr('product.section'), section),
          Container(width: 1, height: 30, color: const Color(0xFFEDF1FA)),
          _fact(
            tr('product.state'),
            _available ? tr('product.available') : tr('product.unavailable'),
            valueColor: _available ? kMint : kRose,
          ),
        ],
      ),
    );
  }

  Widget _fact(String label, String value, {Color valueColor = kInk}) =>
      Expanded(
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 9.5, color: kMuted)),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: valueColor,
              ),
            ),
          ],
        ),
      );

  // ── availability and the watch ─────────────────────────────────────────
  Widget _availabilityBar(BuildContext context, AppState state) {
    final signedIn = state.profile != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_active_outlined, size: 18, color: kRose),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              tr('product.outNow'),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFB4263F),
              ),
            ),
          ),
          GestureDetector(
            onTap: _watchBusy
                ? null
                : () async {
                    if (_watching) return;
                    if (!signedIn) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(tr('product.signInToNotify')),
                          ),
                        );
                      return;
                    }
                    setState(() => _watchBusy = true);
                    final ok = await state.watchStock(product.id);
                    if (!mounted) return;
                    setState(() => _watchBusy = false);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? tr('product.notifySet')
                                : tr('product.notifyFailed'),
                          ),
                        ),
                      );
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                _watching ? tr('product.watching') : tr('product.notifyMe'),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: kRose,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── the store ──────────────────────────────────────────────────────────
  Widget _storeRow(AppState state) {
    return GestureDetector(
      onTap: () => state.selectTab(1),
      child: Row(
        children: [
          const Icon(Icons.storefront_rounded, size: 17, color: kBlue),
          const SizedBox(width: 8),
          Text(
            product.shopName,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: kInk,
            ),
          ),
          SizedBox(width: 6),
          Icon(Icons.verified_rounded, size: 13, color: kMint),
          const Spacer(),
          Text(
            tr('product.visit'),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: kBlue,
            ),
          ),
          Icon(forwardChevron(context), size: 18, color: kBlue),
        ],
      ),
    );
  }

  // ── reviews, as a row that leads to them ───────────────────────────────
  Widget _reviewsRow() {
    return GestureDetector(
      onTap: () {
        final ctx = _reviewsKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOut,
            alignment: .05,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEDF1FA)),
        ),
        child: Row(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 1; i <= 5; i++)
                  Icon(
                    i <= product.rating.round()
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 16,
                    color: kAmber,
                  ),
              ],
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                tr('product.reviews'),
                style: TextStyle(fontSize: 11, color: kMuted),
              ),
            ),
            Icon(forwardChevron(context), size: 18, color: kMuted),
          ],
        ),
      ),
    );
  }

  /// "About" block: the written description when the catalog has one,
  /// otherwise only real facts (department and pack size), never the product
  /// name again. Nothing at all when there is nothing true to say.
  List<Widget> _aboutBlock(String? category) {
    final written = product.description.trim();
    final facts = <String>[
      // Everything in this department is Hany's, so the line is the same for
      // every item in it and reads in the customer's own language.
      if (product.effectiveCategoryId == kHanyDepartment)
        tr('product.hanySource'),
      if (category != null && category.isNotEmpty)
        tr('product.category', vars: {'c': category}),
    ];
    if (written.isEmpty && facts.isEmpty) return const [];
    return [
      SizedBox(height: 24),
      Text(
        tr('product.about'),
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: kInk,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        [if (written.isNotEmpty) written, ...facts].join('\n'),
        style: const TextStyle(
          fontSize: 11.5,
          color: kMuted,
          height: 1.8,
        ),
      ),
    ];
  }

  List<Widget> _featureLines() {
    if (product.features.isEmpty) return const [];
    return [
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
    ];
  }

  // ── the unit choice ────────────────────────────────────────────────────
  /// The chooser he picked on Dec 22: two large cards side by side, one per
  /// unit the till prices. The chosen card carries the blue border, the tick
  /// and the tint; the other stays white. Only shown when the till actually
  /// prices a second unit, so a plain product page is untouched.
  Widget _unitCards(BuildContext context) {
    final factor = product.unit2Factor;
    final pieces = factor != null && factor > 1 ? factor : 1.0;
    final pieceLabel = product.unit.trim().isEmpty ? 'قطعة' : product.unit;
    final unitWord = product.unit.trim();
    // «كبير» is a size, not a second unit: the pair reads «وسط» and «كبير»
    // rather than «قطعة» and «الوحدة» side by side.
    final isSizePair =
        const {'كبير', 'وسط', 'صغير'}.contains(product.unit2Label.trim());
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _UnitCard(
              title: isSizePair
                  ? tr('product.sizeMedium')
                  : displayUnitWord(pieceLabel),
              inside: _insideWord(unitWord),
              price: product.price,
              selected: !_byUnit2,
              note: isSizePair ? '' : tr('product.perUnit'),
              onTap: () => setState(() => _byUnit2 = false),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: _UnitCard(
              title: displayUnitWord(product.unit2Label),
              inside: pieces > 1
                  ? packSizeText(pieces, unitWord)
                  : _insideWord(unitWord),
              price: product.unit2Price ?? 0,
              selected: _byUnit2,
              note: isSizePair ? '' : tr('product.perUnit'),
              onTap: () => setState(() => _byUnit2 = true),
            ),
          ),
        ],
      ),
    );
  }

  /// The line under a card's title: «القطعة» in Arabic, the plain word in the
  /// other two languages, where an article would read as broken English.
  String _insideWord(String unit) =>
      LanguageController.instance.lang == AppLang.ar
          ? unitInsideLabel(unit)
          : displayUnitWord(unit);

  // ── the navy bar ───────────────────────────────────────────────────────
  Widget _bottomBar(BuildContext context, AppState state, double quantity) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
      decoration: const BoxDecoration(
        color: kBlueDeep,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tr('product.price'),
                  style: TextStyle(fontSize: 10, color: Color(0xFF9DB0DE)),
                ),
                Text(
                  money(_price),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            if (quantity > 0) ...[
              QtyStepper(
                quantity: quantity,
                size: 44,
                light: true,
                label: product.soldByWeight ? weightLabel(quantity) : null,
                // The same wall as the cart, but here, while the customer is
                // still choosing: at the last unit the + closes, and pressing
                // it says how many the shop has.
                atLimit: _priced.stock > 0 && quantity >= _priced.stock,
                onLimitTap: () {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text(state.stockLimitNote(_priced)),
                      duration: const Duration(milliseconds: 1600),
                    ));
                },
                onAdd: () {
                  final added = product.soldByWeight
                      ? state.addToCart(_priced,
                          quantity: 0.25, requested: 0.25)
                      : state.increment(_priced);
                  if (!added) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        content: Text(state.stockLimitNote(_priced)),
                        duration: const Duration(milliseconds: 1600),
                      ));
                  }
                },
                onRemove: () => product.soldByWeight
                    ? state.addToCart(_priced,
                        quantity: -0.25, requested: -0.25)
                    : state.decrement(product),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: GestureDetector(
                onTap: _available
                    ? () {
                        if (product.soldByWeight) {
                          showWeightSheet(context, _priced,
                              pricePerKilo: _price);
                          return;
                        }
                        final added = state.increment(_priced);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(added
                                  ? tr('product.addedToCart',
                                      vars: {'name': product.displayName})
                                  : state.stockLimitNote(_priced)),
                              duration: const Duration(milliseconds: 1400),
                              action: SnackBarAction(
                                label: tr('nav.cart'),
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
                      }
                    : null,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: _available ? Colors.white : const Color(0xFF22366F),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  // The label shrinks rather than clipping when the quantity
                  // stepper takes part of the bar.
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 17,
                            color: _available
                                ? kBlueDeep
                                : const Color(0xFF9DB0DE),
                          ),
                          SizedBox(width: 8),
                          Text(
                            !_available
                                ? tr('product.outNowShort')
                                : product.soldByWeight
                                    ? (quantity > 0
                                        ? tr('product.moreWeight')
                                        : tr('product.setWeight'))
                                    : quantity > 0
                                        ? tr('product.addOneMore')
                                        : tr('product.addToCart'),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: _available
                                  ? kBlueDeep
                                  : const Color(0xFF9DB0DE),
                            ),
                          ),
                        ],
                      ),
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

/// One card of the unit chooser: the unit's name, what is inside it, its own
/// price and «للوحدة» under the number. The chosen card is tinted, bordered in
/// blue and ticked; the other stays white.
class _UnitCard extends StatelessWidget {
  const _UnitCard({
    required this.title,
    required this.inside,
    required this.price,
    required this.selected,
    required this.onTap,
    this.note = '',
  });

  final String title;
  final String inside;
  final double price;
  final bool selected;
  final VoidCallback onTap;

  /// The small line under the price. A size card leaves it empty: «للوحدة»
  /// under «كبير» says nothing true about the choice.
  final String note;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
        decoration: BoxDecoration(
          color: selected ? kBlue.withValues(alpha: .07) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? kBlue : const Color(0xFFE3E6EF),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: selected ? kBlue : kInk,
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: selected ? kBlue : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? kBlue : const Color(0xFFCBD3E3),
                      width: 1.6,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check_rounded,
                          size: 13, color: Colors.white)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              inside,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                color: kMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                money(price),
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                  height: 1.1,
                ),
              ),
            ),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 1),
              Text(
                note,
                style: TextStyle(
                  fontSize: 9.5,
                  color: kMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
