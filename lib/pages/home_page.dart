import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../widgets/motion_extra.dart';
import '../state/app_state.dart';
import '../widgets/current_place_banner.dart';
import '../widgets/lottie_art.dart';
import '../widgets/auto_scroll_row.dart';
import '../widgets/remote_image.dart';
import '../widgets/zone_status_strip.dart';
import '../widgets/motion.dart';
import '../services/storage_service.dart';
import '../widgets/ui.dart';
import '../widgets/walking_product.dart';
import '../widgets/home_reviews.dart';
import '../widgets/othman_logo.dart';
import 'ask_osman_page.dart';
import 'brands_page.dart';
import 'notifications_page.dart';
import 'order_detail_page.dart';
import 'photo_gallery_page.dart';
import 'product_page.dart';
import 'zone_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _search = TextEditingController();
  final PageController _bannerController = PageController(
    viewportFraction: .92,
  );
  final ScrollController _scroll = ScrollController();
  String _query = '';
  bool _showSuggest = false;
  int _bannerIndex = 0;

  // The promo banner moves on its own, the same way the offers and review rows
  // drift: it advances every few seconds, loops, and holds still while a finger
  // is on it. It does not run under widget tests, which would otherwise never
  // settle.
  Timer? _bannerTimer;
  Timer? _bannerResume;
  bool _bannerHeld = false;
  int _bannerCount = 0;
  static const Duration _bannerEvery = Duration(seconds: 4);
  static const _kRecent = 'recent_searches';

  static bool get _driftEnabled {
    final env = Platform.environment;
    // A screenshot harness can switch the drift back on inside a test run.
    if (env['OSMAN_DRIFT'] == '1') return true;
    return env['FLUTTER_TEST'] == null || env['FLUTTER_TEST'] == 'false';
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    if (_driftEnabled) {
      _bannerTimer = Timer.periodic(_bannerEvery, (_) => _advanceBanner());
    }
  }

  void _advanceBanner() {
    if (!mounted || _bannerHeld) return;
    if (!_bannerController.hasClients) return;
    if (_bannerCount <= 1) return;
    final next = (_bannerIndex + 1) % _bannerCount;
    _bannerController.animateToPage(
      next,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeInOut,
    );
  }

  bool _onBannerScroll(ScrollNotification note) {
    if (note is ScrollStartNotification && note.dragDetails != null) {
      _bannerHeld = true;
      _bannerResume?.cancel();
    } else if (note is ScrollEndNotification) {
      _bannerResume?.cancel();
      _bannerResume = Timer(const Duration(seconds: 3), () {
        if (mounted) _bannerHeld = false;
      });
    }
    return false;
  }

  List<String> _recent() {
    final raw = StorageService.read(_kRecent) ?? '';
    return raw.split('\n').where((e) => e.trim().isNotEmpty).toList();
  }

  void _rememberSearch() {
    final q = _query.trim();
    if (q.length < 2) return;
    final list = _recent()..remove(q);
    list.insert(0, q);
    StorageService.write(_kRecent, list.take(6).join('\n'));
  }

  void _useSuggestion(String text) {
    _search.text = text;
    _search.selection = TextSelection.collapsed(offset: text.length);
    AppScope.of(context, listen: false).searchCatalog(text);
    setState(() {
      _query = text;
      _showSuggest = false;
    });
  }

  Widget _suggestions(AppState state) {
    final recent = _recent();
    final popular = [
      for (final c in state.categoriesWithProducts) c.displayName
    ].take(8).toList();
    Widget chip(String t, IconData icon) => PressableScale(
          onTap: () => _useSuggestion(t),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE3ECFA)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 14, color: kMuted),
              const SizedBox(width: 6),
              Text(t,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, color: kInk)),
            ]),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (recent.isNotEmpty) ...[
          Text(tr('home.recentSearches'),
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w900, color: kInk)),
          SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in recent) chip(t, Icons.history_rounded),
          ]),
          SizedBox(height: 14),
        ],
        Text(tr('home.topSearches'),
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w900, color: kInk)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in popular) chip(t, Icons.trending_up_rounded),
        ]),
      ]),
    );
  }

  /// Near the bottom of a result list, ask for the next page. The list is the
  /// only thing that grows, so nothing else is affected.
  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels < _scroll.position.maxScrollExtent - 600) {
      return;
    }
    final state = AppScope.of(context, listen: false);
    if (state.searchText.trim().isEmpty) return;
    state.searchMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _bannerTimer?.cancel();
    _bannerResume?.cancel();
    _search.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  void _openProduct(Product product, {bool byUnit2 = false}) {
    _rememberSearch();
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: ProductPage(product: product, startByUnit2: byUnit2),
        ),
      ),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotificationsPage()),
    );
  }

  void _openZone() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ZonePage()),
    );
  }

  void _openOrder(Order order) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderDetailPage(orderId: order.id),
      ),
    );
  }

  /// What the banner's button does.
  ///
  /// A product opens that product's page, a page switches to that tab, a link
  /// leaves the app. A banner whose action is empty, or whose target no longer
  /// exists, keeps the old behaviour: apply the code, then land on the offers.
  void _applyBanner(PromoBanner banner) {
    final state = AppScope.of(context, listen: false);
    final target = banner.actionValue.trim();
    if (target.isNotEmpty) {
      if (banner.action == 'product') {
        for (final product in state.products) {
          if (product.id == target) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ProductPage(product: product)),
            );
            return;
          }
        }
      } else if (banner.action == 'page') {
        final tab = _tabForPage(target);
        if (tab != null) {
          state.selectTab(tab);
          return;
        }
      } else if (banner.action == 'link' &&
          (target.startsWith('http://') || target.startsWith('https://'))) {
        unawaited(launchUrl(
          Uri.parse(target),
          mode: LaunchMode.externalApplication,
        ));
        return;
      }
    }
    if (banner.code != null) {
      final result = state.applyPromo(banner.code!);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
      if (result.ok) state.selectTab(2);
    } else {
      state.selectTab(1);
    }
  }

  /// The tab a banner page name means, or null when the name is not one the
  /// app knows - then the banner falls back to its old behaviour.
  int? _tabForPage(String name) {
    switch (name) {
      case 'home':
        return 0;
      case 'categories':
        return 1;
      case 'cart':
        return 2;
      case 'orders':
        return 3;
      case 'pay':
        return 4;
      case 'offers':
        return 5;
      case 'account':
        return 6;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final results = state.searchHits;
    // The × sets this false for the session, so the home reads the flag and
    // not only the product: before that, tapping × left the pack on screen.
    final walkingOn = state.walkingVisible;
    final walkingProduct = state.walkingProduct;
    return Stack(
      children: [
        RefreshIndicator(
      color: kBlue,
      onRefresh: () async {
        await state.detectZone(silent: true);
      },
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(child: _header(state)),
          if (state.activeOrders.isNotEmpty)
            SliverToBoxAdapter(
              child: _activeOrderStrip(state, state.activeOrders.first),
            ),
          if (_showSuggest && _query.trim().isEmpty)
            SliverToBoxAdapter(child: _suggestions(state)),
          if (_query.trim().isEmpty &&
              state.catalogBusy &&
              state.products.isEmpty)
            // Cold start: the shape of the feed with a light band sweeping
            // across it, never a blank screen.
            const SliverToBoxAdapter(child: ProductGridSkeleton(count: 4))
          else if (_query.trim().isNotEmpty)
            ..._searchSlivers(state, results)
          else
            ..._feedSlivers(state),
          // The bar floats over the feed. This is the one gap that clears it:
          // the last row ends where the bar begins, with no empty band between.
          SliverToBoxAdapter(
            child: SizedBox(
              height: 12 + MediaQuery.paddingOf(context).bottom,
            ),
          ),
        ],
      ),
        ),
        // «زي فل»: the product the shop picked walks in along the top edge of
        // the offers strip — or of the bottom bar when there is no strip — and
        // stops at the left with its pill and its ×.
        if (walkingOn)
          WalkingProduct(
            key: ValueKey('walking-${state.walkingImageUrl ?? walkingProduct?.id}'),
            product: walkingProduct,
            imageUrl: state.walkingImageUrl,
            pill: state.walkingPill,
            bottomInset: kNavBarHeight +
                4 +
                MediaQuery.viewPaddingOf(context).bottom +
                (state.activeOffers.isNotEmpty ? kOfferBarHeight : 0),
            onOpen: walkingProduct == null
                ? null
                : () => _openProduct(walkingProduct),
            onClose: state.hideWalkingProduct,
          ),
      ],
    );
  }

  // ─────────────────────────────  Header  ─────────────────────────────

  Widget _header(AppState state) {
    final firstName = state.profile?.firstName;
    // The gradient runs behind the status bar; the logo starts below it.
    final topInset = MediaQuery.paddingOf(context).top;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 10 + topInset, 16, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB9E2FD), Color(0xFFDCEEFE), Color(0xFFF4F8FF)],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // The logo gives up the slack the header had and sits right, so
              // the assistant entry has a pill of its own beside the bell
              // instead of floating over the logo.
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset('assets/demo/logo.png',
                      height: 62, fit: BoxFit.contain),
                ),
              ),
              // The assistant entry. One tap, one destination: «اسأل عثمان».
              Container(
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: kShadowSoft,
                ),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AskOsmanPage(),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE3EEFB)),
                      ),
                      child: const Text(
                        'اسألني',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: kBlueDeep,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: kShadowSoft,
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    size: 21, color: kBlue),
              ),
              const SizedBox(width: 8),
              CircleIconButton(
                icon: Icons.notifications_none_rounded,
                background: Colors.white,
                foreground: kBlue,
                badgeCount: state.unreadNotifications,
                onTap: _openNotifications,
              ),
            ],
          ),
          SizedBox(height: 12),
          const ZoneStatusStrip(),
          SizedBox(height: 12),
          AppSearchBar(
            controller: _search,
            hint: tr('home.searchHint'),
            onTap: () => setState(() => _showSuggest = true),
            onChanged: (value) {
              setState(() => _query = value);
              state.searchCatalog(value);
            },
            onClear: () {
              _search.clear();
              state.clearSearch();
              setState(() {
                _query = '';
                _showSuggest = false;
              });
            },
            onFilter: () => state.selectTab(1),
          ),
        ],
      ),
    );
  }

  Widget _welcomeCard(String? firstName) {
    return Container(
      height: 176,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFBDE4FD), Color(0xFFBBE2FE)],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              bottom: 0,
              top: 0,
              width: 170,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.black, Colors.black, Colors.transparent],
                  stops: [0, .8, 1],
                ).createShader(rect),
                child: Image.asset('assets/demo/mascot.png',
                    fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
            ),
            Positioned(
              right: 20,
              top: 0,
              bottom: 0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('home.welcomeTo'),
                    style: TextStyle(
                      color: Color(0xFF0B2A7A),
                      fontSize: 25,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    tr('shop.name'),
                    style: TextStyle(
                      color: Color(0xFF0B2A7A),
                      fontSize: 30,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    tr('home.easyNeeds'),
                    style: TextStyle(
                      color: kInkSoft,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    width: 120,
                    height: 4,
                    decoration: BoxDecoration(
                      color: kAmber,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _zonePrompt(AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF1FF), Color(0xFFF7FAFF)],
        ),
        shadow: kShadowSoft,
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
                Icons.my_location_rounded,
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
                    tr('home.setZone'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    tr('home.zoneDiffers'),
                    style: TextStyle(fontSize: 9.5, color: kMuted),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            SoftButton(
              label: state.locating ? tr('home.locating') : tr('home.locate'),
              icon: Icons.gps_fixed_rounded,
              onTap: state.locating
                  ? null
                  : () async {
                      final ok = await state.detectZone();
                      if (!mounted) return;
                      if (!ok && context.mounted) {
                        _openZone();
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _activeOrderStrip(AppState state, Order order) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        gradient: kBlueGradient,
        onTap: () => _openOrder(order),
        child: Row(
          children: [
            // On the way: the owner's scooter animation sits where the static
            // icon sat, on a solid white disc so its blue body stays visible on
            // the blue strip. Every other status keeps the icon and the tile.
            Container(
              width: 42,
              height: 42,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: order.status == OrderStatus.onTheWay
                    ? Colors.white
                    : Colors.white.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: order.status == OrderStatus.onTheWay
                  ? Transform.scale(
                      scale: 1.35,
                      child: const LottieArt(
                        'assets/lottie/scooter_delivery.json',
                        size: 42,
                        fallback: Icon(Icons.delivery_dining_rounded,
                            color: kBlue, size: 21),
                      ),
                    )
                  : Icon(order.status.icon, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.status.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '${order.code} • ${tr('orders.items', vars: {
                          'count': order.itemCount
                        })} • ${money(order.total)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .75),
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              forwardChevron(context),
              color: Colors.white,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  /// The feed loaded and there is nothing in it: say so, and offer the way
  /// back. Never drawn while the catalogue is still loading or after an error,
  /// which has its own banner.
  Widget _emptyFeed(BuildContext context, AppState state) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
        child: Column(
          children: [
            const Icon(Icons.storefront_outlined, size: 40, color: kMuted),
            const SizedBox(height: 10),
            Text(
              tr('home.emptyFeed'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: kMuted, height: 1.6),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: state.retryCatalog,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(tr('home.retry')),
            ),
          ],
        ),
      );

  Widget _catalogErrorBanner(BuildContext context, AppState state) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(Icons.cloud_off_rounded,
                size: 20, color: scheme.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                state.catalogError ?? '',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(
              onPressed: state.retryCatalog,
              child: Text(tr('home.retry')),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _feedSlivers(AppState state) {
    var i = 0;
    return [
      for (final w in _feedSlivers0(state))
        if (w is SliverToBoxAdapter && w.child != null && w.child is! SizedBox)
          SliverToBoxAdapter(
              child: FadeSlideIn(
                  delay: Duration(milliseconds: 90 * (i++ < 7 ? i : 7)),
                  child: w.child!))
        else
          w
    ];
  }

  List<Widget> _feedSlivers0(AppState state) {
    final topBanners = state.bannersFor(BannerSlot.top);
    _bannerCount = topBanners.length;
    final midBanners = state.bannersFor(BannerSlot.middle);
    final bottomBanners = state.bannersFor(BannerSlot.bottom);
    final popular = state.mostOrdered;
    final offers = state.offerProducts;
    final offerArts = assignGridArts(offers);

    // Products that carry a real picture, for the gallery cards at the bottom.
    // Pictures that ship inside the app come first, so the strip is never
    // waiting on the network to fill up.
    // Only pictures the app already holds: the ones shipped inside it and the
    // ones the merchant picked, which arrive as data URLs. A remote URL is left
    // out on purpose so the strip never waits on the network to fill up.
    final pictured = state.photoProducts.take(10).toList();

    return [
      const SliverToBoxAdapter(child: SizedBox(height: 14)),
      if (state.catalogError != null)
        SliverToBoxAdapter(child: _catalogErrorBanner(context, state)),
      // A first page that came back with nothing used to leave a blank grey
      // body with no words and no way back. This says what happened and gives
      // him the button; it changes nothing while there are products.
      if (state.catalogError == null &&
          !state.catalogBusy &&
          state.products.isEmpty)
        SliverToBoxAdapter(child: _emptyFeed(context, state)),
      // Categories first, in the calm order the reference uses: big rounded
      // tiles, one word each, then the wide promo banner under them.
      SliverToBoxAdapter(child: _categories(state)),
      if (_quickRow(state) is! SizedBox)
        SliverToBoxAdapter(child: _quickRow(state)),
      const SliverToBoxAdapter(child: SizedBox(height: 16)),
      if (topBanners.isNotEmpty)
        SliverToBoxAdapter(
          child: Column(
            children: [
              SizedBox(
                height: 186,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onBannerScroll,
                  child: PageView.builder(
                    controller: _bannerController,
                    itemCount: topBanners.length,
                    onPageChanged: (index) {
                      _bannerCount = topBanners.length;
                      setState(() => _bannerIndex = index);
                    },
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: BannerCard(
                        banner: topBanners[index],
                        onTap: () => _applyBanner(topBanners[index]),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  topBanners.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _bannerIndex == index ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _bannerIndex == index
                          ? kBlue
                          : const Color(0xFFD3DDF3),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      if (state.brandsWithProducts.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SizedBox(height: 22)),
        SliverToBoxAdapter(child: _brands(state)),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: 26)),
      // Real customer reviews, low enough that they never crowd the top.
      const SliverToBoxAdapter(child: HomeReviewsStrip()),
      const SliverToBoxAdapter(child: SizedBox(height: 26)),
      // A section with nothing in it is not drawn at all: a title over an
      // empty space reads as a broken screen.
      if (offers.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: tr('home.specialOffers'),
            actionLabel: tr('home.seeAll'),
            onAction: () => state.openCategory('all'),
          ),
        ),
        SliverToBoxAdapter(
          child: AutoScrollRow(
            height: 300,
            itemWidth: 168,
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final product = offers[index];
              return ProductCard(
                product: product,
                width: 168,
                art: offerArts[index % offerArts.length],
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
                // Arrived by asking for the carton: the page opens on it.
                onTap: () => _openProduct(product,
                    byUnit2: state.searchUnitFor(product.id).isNotEmpty),
                onAdd: () => state.increment(product),
                onRemove: () => state.decrement(product),
                onFavorite: () => state.toggleFavorite(product.id),
              );
            },
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
      if (popular.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeader(
            title: tr('home.mostOrdered'),
            subtitle: tr('home.mostOrderedSub'),
            emoji: '✨',
            actionLabel: tr('home.showAll'),
            onAction: () => state.selectTab(1),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 300,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: popular.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final product = popular[index];
                return ProductCard(
                  product: product,
                  width: 164,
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
                  onTap: () => _openProduct(product),
                  onAdd: () => state.increment(product),
                  onRemove: () => state.decrement(product),
                  onFavorite: () => state.toggleFavorite(product.id),
                );
              },
            ),
          ),
        ),
      ],
      if (midBanners.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: BannerCard(
              banner: midBanners.first,
              height: 178,
              onTap: () => _applyBanner(midBanners.first),
            ),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
      if (bottomBanners.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
            child: BannerCard(
              banner: bottomBanners.first,
              height: 176,
              onTap: () => _applyBanner(bottomBanners.first),
            ),
          ),
        ),
      if (pictured.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SizedBox(height: 26)),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: tr('home.allInOne'),
            titleMaxLines: 2,
            subtitle: tr('home.productsAsIs'),
            emoji: '🖼️',
            actionLabel: tr('home.showAll'),
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const PhotoGalleryPage(),
              ),
            ),
          ),
        ),
        // The gallery is the last section. On a shop with few pictures the page
        // ends above the strip and everything under it is empty page, which
        // reads as a broken screen. The rail takes the room that is left over,
        // less what the bar and the strip need, so the cards reach the strip.
        // SliverLayoutBuilder, not LayoutBuilder: a sliver can be asked for its
        // intrinsic height, and a LayoutBuilder inside one throws.
        SliverLayoutBuilder(
          builder: (context, constraints) {
            final room = shellBottomRoom(context, offerBar: true);
            final spare = constraints.remainingPaintExtent - room;
            final height = spare.clamp(190.0, 330.0);
            return SliverToBoxAdapter(
              child: AutoScrollRow(
                height: height,
                itemWidth: 148,
                itemCount: pictured.length,
                itemBuilder: (context, index) =>
                    _PictureCard(product: pictured[index]),
              ),
            );
          },
        ),
      ],
      // The bar floats over the page, and on this tab it carries the offers
      // strip as well: the last row needs room for both, or it ends up behind
      // them.
      SliverToBoxAdapter(
        child: SizedBox(height: shellBottomRoom(context, offerBar: true)),
      ),
    ];
  }

  List<Widget> _searchSlivers(AppState state, List<Product> results) {
    final resultArts = assignGridArts(results);
    return [
      const SliverToBoxAdapter(child: SizedBox(height: 20)),
      SliverToBoxAdapter(
        child: SectionHeader(
          title: results.isEmpty
              ? tr('home.noResultsShort')
              : tr('home.searchResults',
                  vars: {'count': state.searchTotal ?? results.length}),
          subtitle:
              results.isEmpty ? tr('home.tryOtherWord') : tr('home.foundThese'),
          emoji: '🔎',
          actionLabel: tr('home.clearSearch'),
          onAction: () {
            _search.clear();
            state.clearSearch();
            setState(() => _query = '');
          },
        ),
      ),
      if (results.isEmpty)
        SliverToBoxAdapter(
          child: EmptyState(
            emoji: '🕵️',
            title: tr('home.noResults', vars: {'query': _query}),
            body: tr('home.maybeWeBring'),
            actionLabel: tr('home.sections'),
            onAction: () => state.selectTab(1),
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
              mainAxisExtent: 270,
            ),
            delegate: SliverChildBuilderDelegate((context, index) {
              final product = results[index];
              return ProductCard(
                product: product,
                art: resultArts[index],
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
                onTap: () => _openProduct(product),
                onAdd: () => state.increment(product),
                onRemove: () => state.decrement(product),
                onFavorite: () => state.toggleFavorite(product.id),
              );
            }, childCount: results.length),
          ),
        ),
      if (state.searchRunning && results.isNotEmpty)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child:
                    CircularProgressIndicator(strokeWidth: 2.4, color: kBlue),
              ),
            ),
          ),
        ),
    ];
  }

  Widget _brands(AppState state) {
    // The shelf is curated on the brand rows; the last tile opens the rest.
    final shown = state.featuredBrands;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: tr('home.byBrand'),
          subtitle: tr('home.byBrandSub'),
          emoji: '🏷️',
          actionLabel: tr('home.allBrands'),
          onAction: _openBrands,
        ),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: shown.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) => index == shown.length
                ? _MoreBrandsTile(size: 60, onTap: _openBrands)
                : BrandTile(
                    brand: shown[index],
                    size: 60,
                    onTap: () => _openBrandProducts(shown[index]),
                  ),
          ),
        ),
      ],
    );
  }

  void _openBrands() {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: const BrandsPage(),
        ),
      ),
    );
  }

  void _openBrandProducts(Brand brand) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: BrandProductsPage(brand: brand),
        ),
      ),
    );
  }

  /// Shortcut cards under the promo banner. A card that could only say
  /// «nothing here» is left out instead of advertising an empty shelf.
  Widget _quickRow(AppState state) {
    final offers =
        state.products.where((product) => product.discountPercent > 0).length;
    final cards = <Widget>[
      if (offers > 0)
        _QuickCard(
          icon: Icons.local_offer_rounded,
          label: tr('home.todayOffers'),
          note: tr('home.offersNote', vars: {'count': trNum(offers)}),
          color: kBlue,
          onTap: () => state.selectTab(5),
        ),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: cards[i]),
          ],
        ],
      ),
    );
  }

  /// His own mascot, drawn on the same cream as the category tiles, so the
  /// «الكل» tile reads as one of them rather than a special button.
  static const String _kAllTileArt = 'assets/dept3d/all_mascot.png';

  Widget _categories(AppState state) {
    final items = <Category>[
      Category(
        id: 'all',
        name: tr('home.allItem'),
        emoji: '🛍️',
        colors: [Color(0xFF6FD4FF), Color(0xFF1F5EFF)],
      ),
      // Every department that holds products, fullest first.
      ...state.categoriesWithProducts,
    ];
    final labels = AppState.categoryLabels(items);
    const pad = 20.0;
    const gap = 12.0;
    const rows = 3;
    const columns = 4;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A way through to the whole الفئات page from the section itself.
        SectionHeader(
          title: tr('home.sections'),
          emoji: '🧺',
          actionLabel: tr('home.allCategories'),
          onAction: () => state.selectTab(1),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            // Three rows one below the other, scrolling sideways, four tiles
            // across: enough of them on screen without crowding the row.
            final tile =
                ((constraints.maxWidth - pad * 2 - gap * (columns - 1)) /
                        columns)
                    .clamp(60.0, 124.0);
            // The tile's cell holds the picture, the gap and up to two lines
            // of the label. The label grows with the system font, so the cell
            // has to grow with it; a fixed 34 px cut the label off at a large
            // font size.
            final labelHeight =
                MediaQuery.textScalerOf(context).scale(11) * 1.12 * 2 + 10;
            final cell = tile + labelHeight;
            final tiles = <Widget>[
              for (final category in items)
                Builder(builder: (context) {
                  final look = category.id == 'all'
                      ? (icon: Icons.grid_view_rounded, color: kBlue)
                      : categoryLook(category.displayName, category.id);
                  return PressableScale(
                    onTap: () => state.openCategory(category.id),
                    child: Column(
                      children: [
                        CategoryTile(
                          icon: look.icon,
                          color: look.color,
                          size: tile,
                          fill: true,
                          art: category.id == 'all'
                              ? _kAllTileArt
                              : _categoryArt(category),
                          artScale: 1,
                          selected: false,
                        ),
                        const SizedBox(height: 7),
                        Text(
                          labels[category.id] ?? category.displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            color: kBlueDeep,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ];
            return _CategoryPager(
              tiles: tiles,
              rows: rows,
              gap: gap,
              pad: pad,
              width: constraints.maxWidth,
              height: cell * rows + gap * (rows - 1),
              cell: cell,
              tile: tile,
            );
          },
        ),
      ],
    );
  }

  /// The catalog repeats the same departments under several ids and mixes an
  /// English tail into the name. The row shows one clean Arabic word per
  /// department, deduplicated, and drops the catch-all bucket.
  /// The picture on a category tile: the category's own picture when the
  /// catalogue carries one, then a keyword picture, and nothing when neither
  /// matches - the tile then shows the icon for its name, never a borrowed
  /// subject from another department.
  String? _categoryArt(Category category) {
    final url = category.imageUrl;
    if (url.startsWith('asset:')) return url.substring(6);
    if (url.startsWith('http') || url.startsWith('data:')) return url;
    if (url.isNotEmpty) return null;
    return categoryArtFor(category.displayName, category.id);
  }

  String _shortName(String name) => _nameWords(name).first;

  /// The Arabic part of a name, as words.
  List<String> _nameWords(String name) {
    final arabic = name.split(RegExp(r'[A-Za-z]')).first.trim();
    final source = arabic.isEmpty ? name.trim() : arabic;
    return source.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  }
}

/// The last tile on the brand shelf: it opens every brand.
class _MoreBrandsTile extends StatelessWidget {
  const _MoreBrandsTile({required this.size, required this.onTap});

  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kLine),
              ),
              child:
                  const Icon(Icons.grid_view_rounded, color: kBlue, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              tr('home.otherBrands'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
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

/// One gallery card: the product's own picture, its name under it.
class _PictureCard extends StatelessWidget {
  const _PictureCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.all(10),
                child: _picture(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            // Two lines reserved for every tile, so long catalogue names read
            // in full and every picture keeps the same height in the row.
            child: SizedBox(
              height: 30,
              child: Text(
                product.displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The picture itself, read straight from the URL. A plain NetworkImage is
  /// used on purpose: the gallery is decoration, and it must not leave a cache
  /// manager timer running behind the screen.
  Widget _picture() {
    final url = product.imageUrl.trim();
    if (url.startsWith('asset:')) {
      return Image.asset(url.substring(6),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _fallback());
    }
    final provider = remoteImage(url);
    if (provider == null) return _fallback();
    return Image(
      image: provider,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) => _fallback(),
    );
  }

  Widget _fallback() => GeneratedProductTile(product: product, radius: 12);
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.label,
    required this.note,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String note;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine),
          boxShadow: kShadowSoft,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10.5, color: kMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The categories grid. When it overflows, a small dot per screenful sits under
/// it, the filled one where the customer is, and the row slides toward the
/// start once as the home screen opens before settling back where it started.
/// A row that fits gets neither - it is exactly as it was, and the tiles are
/// always full width.
class _CategoryPager extends StatefulWidget {
  const _CategoryPager({
    required this.tiles,
    required this.rows,
    required this.gap,
    required this.pad,
    required this.width,
    required this.height,
    required this.cell,
    required this.tile,
  });

  final List<Widget> tiles;
  final int rows;
  final double gap;
  final double pad;
  final double width;
  final double height;
  final double cell;
  final double tile;

  @override
  State<_CategoryPager> createState() => _CategoryPagerState();
}

class _CategoryPagerState extends State<_CategoryPager>
    with SingleTickerProviderStateMixin {
  final ScrollController _controller = ScrollController();
  AnimationController? _hint;

  /// The nudge plays once per app open, not on every rebuild of the home tab.
  static bool _hintPlayed = false;

  /// How far the row travels, and for how long, on that one nudge.
  static const double _hintDistance = 64;
  static const Duration _hintDuration = Duration(milliseconds: 800);

  int _pages = 1;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_measure);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeHint();
      _measure();
    });
  }

  /// One dot per screenful, the filled one where the customer is.
  void _measure() {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    final viewport = position.viewportDimension;
    if (viewport <= 0) return;
    final pages = (position.maxScrollExtent / viewport).ceil() + 1;
    final page = (position.pixels / viewport).round().clamp(0, pages - 1);
    if (pages != _pages || page != _page) {
      setState(() {
        _pages = pages;
        _page = page;
      });
    }
  }

  /// Slides the row toward the start and brings it back, so the eye sees that
  /// it moves. Skipped when the row fits, when it already played this app open,
  /// and when the customer is already touching the row.
  void _maybeHint() {
    if (_hintPlayed || !mounted || !_controller.hasClients) return;
    final position = _controller.position;
    if (position.maxScrollExtent <= 1) return;
    if (position.isScrollingNotifier.value) return;
    _hintPlayed = true;
    final travel = position.maxScrollExtent < _hintDistance
        ? position.maxScrollExtent
        : _hintDistance;
    final controller =
        AnimationController(vsync: this, duration: _hintDuration);
    _hint = controller;
    final slide = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: travel)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: travel, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(controller);
    controller.addListener(() {
      if (!_controller.hasClients) return;
      final live = _controller.position;
      // A finger on the row takes over; the nudge stops where it is.
      if (live.isScrollingNotifier.value) {
        controller.stop();
        return;
      }
      _controller.jumpTo(slide.value.clamp(0.0, live.maxScrollExtent));
    });
    controller.forward().whenComplete(() {
      if (!mounted || !_controller.hasClients) return;
      if (!_controller.position.isScrollingNotifier.value) {
        _controller.jumpTo(0);
      }
    });
  }

  @override
  void dispose() {
    _hint?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: SizedBox(
            width: widget.width,
            child: GridView.builder(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: widget.pad),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: widget.rows,
                mainAxisSpacing: widget.gap,
                crossAxisSpacing: widget.gap,
                childAspectRatio: widget.cell / widget.tile,
              ),
              itemCount: widget.tiles.length,
              itemBuilder: (context, index) => widget.tiles[index],
            ),
          ),
        ),
        if (_pages > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: i == _page ? 16 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _page ? kBlue : kBlue.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
