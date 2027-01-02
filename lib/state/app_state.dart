import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:supabase_flutter/supabase_flutter.dart'
    show RealtimeChannel, FileOptions, UserAttributes;

import '../core/order_reconcile.dart';
import '../core/config.dart';
import '../core/l10n.dart';
import '../core/payment_copy.dart';
import '../core/format.dart';
import '../core/search_query.dart';
import '../core/unpaid_orders.dart';
import '../core/weight.dart';
import '../data/demo_data.dart';
import '../data/server_catalog.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/push_service.dart';
import '../services/payment_service.dart';
import '../services/storage_service.dart';
import '../services/secure_session_storage.dart';
import '../services/split_service.dart';
import '../services/supabase_service.dart';
import 'order_payload.dart';
import '../services/order_chat_badges.dart';

enum AppPhase { booting, auth, ready }

class PromoResult {
  const PromoResult({required this.ok, required this.message});
  final bool ok;
  final String message;
}

class ZoneVoteResult {
  const ZoneVoteResult({required this.ok, required this.message, this.zone});
  final bool ok;
  final String message;
  final Zone? zone;
}

/// The single source of truth for the demo + production-ready app.
class AppState extends ChangeNotifier {
  /// Live server→app order/payment events (substitution offers, capture
  /// confirmations...). Wired in boot() and finishAuth().
  RealtimeChannel? _serverNotificationsChannel;

  AppState();

  static const _kProfile = 'osman.profile';
  static const _kCart = 'osman.cart';
  static const _kFavorites = 'osman.favorites';
  static const _kOrders = 'osman.orders';

  /// Where a customer's own picture is kept on the account.

  /// Which account the local order list belongs to. Empty means the list is
  /// from guest orders placed before anyone signed in on this phone.
  static const _kOrdersOwner = 'osman.orders.owner';
  static const _kNotifications = 'osman.notifications';
  static const _kZone = 'osman.zone';
  static const _kAddress = 'osman.address';
  static const _kVotes = 'osman.votes';
  static const _kZoneVotes = 'osman.zone_votes';
  static const _kCustomZones = 'osman.custom_zones';
  static const _kPromo = 'osman.promo';
  static const _kDismissedOffers = 'osman.dismissed_offers';
  static const _kNotificationsEnabled = 'osman.notifications_enabled';
  static const _kSequence = 'osman.sequence';
  static const _kUnsent = 'osman.unsent_orders';

  AppPhase phase = AppPhase.booting;

  /// True while the signed-in app waits behind the biometric lock screen.
  bool locked = false;
  bool initialized = false;

  UserProfile? profile;
  bool serverPointsVerified = false;

  /// A Google or Facebook account carries no mobile number until the customer
  /// gives one. The sign-in screen asks for it as soon as the app opens.
  bool needsMobileNumber = false;

  int tab = 0;
  String selectedCategory = 'all';

  final List<CartLine> cart = [];
  final Set<String> favorites = {};

  final List<Order> orders = [];
  final List<AppNotification> notifications = [];

  final List<Zone> zones = List.of(demoZones);
  final List<Zone> _customZones = [];
  final Map<String, int> _zoneVotes = {};
  /// The zones this customer has voted for, as the server reports them. It used
  /// to be local storage that the app wrote itself, which is how a phone ended
  /// up believing in a vote the server had never received: the old build made
  /// up a `custom-<micros>` id, sent it to vote_zone, which takes a uuid, the
  /// error was swallowed, and the local "already voted" flag stayed behind for
  /// ever. Nothing may be written here except an answer from the server or a
  /// vote this build just watched succeed.
  final Set<String> votedZoneIds = {};
  /// The areas this customer asked the shop to cover, by name, from the
  /// server. A requested area is not a zone: it has no id to vote on, so the
  /// only honest record of it is its name in zone_requests.
  final Set<String> _requestedAreas = {};

  Zone? zone;
  GeoPoint? currentPoint;

  /// Neighbourhood name for [currentPoint], filled after the fix.
  String? placeLabel;

  /// Closest zone when the fix lands outside every delivery zone.
  Zone? nearestZone;

  bool locating = false;
  String? locationError;
  bool locationPermissionDenied = false;
  bool locationServiceDisabled = false;

  Address address = demoAddress;
  final List<Address> savedAddresses = [];

  String? _promoCode;
  double _promoRate = 0;

  /// What the server said the code is worth for the current basket, and
  /// whether an answer is still on its way.
  PromoPreview? _promoPreview;
  bool _promoPreviewLoading = false;
  Timer? _promoPreviewTimer;

  /// True when a real build cannot reach the market at all. The shell shows the
  /// offline page instead of the shop, and the app keeps retrying quietly.
  bool offline = false;
  Timer? _offlineRetryTimer;

  /// One order-history pull at a time.
  bool _ordersPullInFlight = false;

  /// Set while the one cold-start retry of the order pull is pending.
  bool _ordersRetryScheduled = false;

  /// Watches the phone's own connection state, so the offline page appears the
  /// moment the network drops instead of after a request times out.
  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  String? paymentError;

  /// Last order-sync problem, surfaced in the orders screen. `null` when the
  /// latest sync succeeded (or nothing was synced yet).
  String? syncError;

  /// Server-loaded catalog sections. Each falls back to the bundled demo
  /// data until the server returns rows for it.
  List<Product> _serverProducts = const [];

  /// Products named by the customer's own orders that the page of the
  /// catalogue held in memory does not contain. «اللي ناقصك» reads the orders,
  /// and only the first page of the catalogue is loaded at launch, so without
  /// this the section could only ever show what happens to be on that page.
  final Map<String, Product> _orderProducts = <String, Product>{};

  /// Ids already asked for, so an id the server no longer has is not asked for
  /// again on every orders load.
  final Set<String> _orderProductsTried = <String>{};

  /// The catalogue the «اللي ناقصك» section reads: the loaded page plus the
  /// products his own orders name.
  List<Product> get restockCatalog => _orderProducts.isEmpty
      ? _serverProducts
      : <Product>[..._serverProducts, ..._orderProducts.values];
  List<Category> _serverCategories = const [];
  List<Shop> _serverShops = const [];
  List<Brand> _serverBrands = const [];
  List<PromoBanner> _serverBanners = const [];

  /// Active popup offers curated by the market (newest first).
  List<Map<String, dynamic>> _serverOffers = const [];

  /// Orders created on this device that never reached the server. They are
  /// kept so a retry can still send them, but they are never shown as live
  /// orders.
  final Set<String> _unsentOrderIds = <String>{};

  List<Order> get unsentOrders => [
        for (final order in orders)
          if (_unsentOrderIds.contains(order.id)) order
      ];

  List<Order> get syncedOrders => [
        for (final order in orders)
          if (!_unsentOrderIds.contains(order.id)) order
      ];

  bool isUnsent(String orderId) => _unsentOrderIds.contains(orderId);

  void _markUnsent(String orderId) {
    if (_unsentOrderIds.add(orderId)) _persistUnsent();
  }

  void _markSynced(String orderId) {
    if (_unsentOrderIds.remove(orderId)) _persistUnsent();
  }

  void _persistUnsent() {
    unawaited(StorageService.write(_kUnsent, _unsentOrderIds.join(',')));
  }

  /// Turns the offline state on or off. Coming back online stops the retry
  /// loop; going offline starts one, so the shop returns by itself.
  void _setOffline(bool value) {
    if (value && AppConfig.isDemo) return;
    if (offline == value) return;
    offline = value;
    _offlineRetryTimer?.cancel();
    _offlineRetryTimer = value
        ? Timer.periodic(const Duration(seconds: 5), (_) {
            unawaited(loadServerCatalog());
          })
        : null;
    notifyListeners();
  }

  /// Starts watching the connection. The page reacts to a drop immediately and
  /// comes back by itself when the network returns, with no restart.
  void watchConnectivity() {
    if (_connectivitySub != null || AppConfig.isDemo) return;
    try {
      _connectivitySub = Connectivity().onConnectivityChanged.listen(
        (results) {
          final lost = results.isEmpty ||
              results.every((r) => r == ConnectivityResult.none);
          _setOffline(lost);
          if (!lost) unawaited(retryConnection());
        },
        onError: (Object _) {},
      );
    } catch (_) {
      // A phone with no connectivity plugin still works: the request timeouts
      // and the catalog retry keep the app honest.
    }
  }

  /// The customer's own retry from the offline page.
  Future<void> retryConnection() async {
    if (_catalogLoading) return;
    catalogError = null;
    notifyListeners();
    await loadServerCatalog();
  }

  /// Set when a catalog request failed. The home screen shows a retry
  /// strip while this is non-null, so a half-filled list never looks
  /// finished.
  String? catalogError;

  bool _catalogLoading = false;
  List<Product>? _popularCache;
  int _popularCacheKey = -1;

  /// One page of the catalogue. Small enough that the first screen is quick on
  /// a phone connection and big enough to fill a grid twice over.
  static const int _kProductPage = 60;

  /// True while the catalog is being fetched (first page or a page behind
  /// it). The poll skips a tick while this is true so downloads never stack
  /// up on a phone connection.
  bool get catalogBusy => _catalogLoading || _pagingCategory.isNotEmpty;

  int _orderSequence = 0;

  // ─────────────────────────────  Boot  ─────────────────────────────

  Future<void> boot() async {
    if (initialized) return;
    // The launch animation is 1.6 s. Give boot exactly that long, then let the
    // app through: a slow network must never hold the splash on screen.
    final capped = _bootWork();
    await Future.any([
      capped,
      Future<void>.delayed(const Duration(milliseconds: 1600)),
    ]);
    if (phase == AppPhase.booting) {
      initialized = true;
      locked = false;
      phase = (AppConfig.isDemo && profile == null)
          ? AppPhase.auth
          : AppPhase.ready;
      notifyListeners();
    }
  }

  Future<void> _bootWork() async {
    await StorageService.init();
    await SupabaseService.instance.init(customerAuth: true);
    await NotificationService.instance.init();
    unawaited(PushService.init(appVariant: 'customer'));
    _restore();
    if (!AppConfig.isDemo &&
        (!SupabaseService.instance.hasSession ||
            !StorageService.readFlag('customer.remember', fallback: true))) {
      profile = null;
      // No session means no account on this phone: whatever the cache still
      // holds belonged to whoever was signed in last. Orders, the address
      // book, the profile and the notifications go; the cart stays, because
      // it belongs to the device and not to the account.
      await _clearAccountCache();
    }
    if (!AppConfig.isDemo && profile != null) {
      profile = profile!.copyWith(points: 0);
      await refreshServerProfile();
    }
    // The phone can be killed while the customer is in the browser picking a
    // Google account. He comes back holding a session but with no profile on
    // the device, and without this he would open the shop as a guest.
    if (!AppConfig.isDemo &&
        profile == null &&
        SupabaseService.instance.hasSession) {
      await _adoptServerSession();
    }
    // A saved address from before the placeholder was removed gets the
    // customer's own name and number the moment we know who he is.
    healAddressContacts();
    // Guest browsing: the catalog opens without an account; sign-in is
    // requested only when the customer places an order.
    if (AppConfig.isDemo) {
      // Demo/preview keeps the welcome-first boot so the auth flow stays
      // covered by the suite.
      phase = profile == null ? AppPhase.auth : AppPhase.ready;
    } else {
      phase = AppPhase.ready;
      // A signed-in customer goes straight to the shop. Biometric belongs to
      // order confirmation only, so nothing ever locks the app at launch.
      locked = false;
      // Legacy builds could switch biometric on at sign-in; that stored value
      // is cleared here so it can never raise a prompt when the app opens.
      await StorageService.writeFlag('customer.biometric', false);
    }
    initialized = true;
    // A social account still owes us a mobile number: ask now, not at the
    // first order.
    if (needsMobileNumber) phase = AppPhase.auth;
    notifyListeners();
    if (profile != null) {
      unawaited(detectZone(silent: true));
    }
    // The market's split settings, read once. A failed read leaves the app on
    // one driver and says so rather than guessing a capacity.
    unawaited(loadSplit());
    unawaited(loadWalkingProduct());
    // A remembered session still has to register its push token: without this
    // a phone that never signs in again keeps an expired token, and a missing
    // push looks exactly like a quiet day.
    final me = profile;
    if (!AppConfig.isDemo && me != null) {
      unawaited(PushService.sync(me.phone));
    }
    if (SupabaseService.instance.isReady) {
      unawaited(loadServerCatalog());
      startCatalogPolling();
      unawaited(_adoptLocalOrders());
      unawaited(loadOrdersFromServer());
      unawaited(loadAddressBookFromAccount());
      watchConnectivity();
      unawaited(syncOrdersToServer());
      unawaited(recheckCartPrices());
      _subscribeServerNotifications();
    }
  }

  /// Pulls products, categories, shops, banners and zones from Supabase.
  /// Any section that comes back empty keeps the bundled demo data, so the
  /// app stays browsable while the market fills its catalog.
  bool _offersLoadedOnce = false;
  Timer? _catalogPoll;

  /// Keeps offers fresh while the app is open: offers alone every minute
  /// (one small request), the whole catalog every five minutes.
  int _pollTick = 0;
  void startCatalogPolling() {
    _catalogPoll?.cancel();
    _pollTick = 0;
    _catalogPoll = Timer.periodic(const Duration(seconds: 60), (_) {
      if (!SupabaseService.instance.isReady) return;
      if (catalogBusy) return;
      _pollTick++;
      if (_pollTick % 5 == 0) {
        unawaited(loadServerCatalog());
      } else {
        unawaited(loadServerCatalog(offersOnly: true));
      }
    });
  }

  /// One page of active products for a category. `all` pages the whole
  /// catalogue; any other id pages that category alone. `null` means the
  /// request failed.
  ///
  /// Ordered by id, which is unique, so a page boundary can never repeat or
  /// skip a row the way ordering by name could when two products share one.
  /// A product row as the app holds it, with the «الأوزان» department marked
  /// so a product in it is sold by weight even when its unit says otherwise.
  Product _productFromServerRow(Map<String, dynamic> row) {
    final override = (row['category_override'] as String?)?.trim() ?? '';
    final categoryId =
        override.isNotEmpty ? override : (row['category_id'] as String? ?? '');
    final categoryName = _serverCategories
        .where((category) => category.id == categoryId)
        .map((category) => category.name)
        .firstOrNull;
    return productFromRow(row,
        weighedByCategory: isWeightsCategory(categoryName));
  }

  /// The paged-grid key for one brand's products. A brand page pages the
  /// server exactly the way a category grid does, so it only has to name
  /// itself and the same first-page/next-page machinery serves it.
  static String brandProductsKey(String brandId) => 'brand:$brandId';

  /// What a paged key filters the products table on: `all` is the whole
  /// catalogue, `brand:<id>` is one brand's products, and anything else is a
  /// category id.
  static ({String? column, String? value}) _pageFilter(String key) {
    if (key == 'all') return (column: null, value: null);
    if (key.startsWith('brand:')) {
      return (column: 'brand_id', value: key.substring('brand:'.length));
    }
    return (column: 'category_id', value: key);
  }

  Future<List<Map<String, dynamic>>?> _productPageFor(
    SupabaseService supabase,
    String categoryId,
    int page,
  ) {
    final filter = _pageFilter(categoryId);
    // A product's department is the override when it has one and the till's
    // group otherwise, so a category page asks for both.
    final orFilter = filter.column == 'category_id'
        ? 'category_override.eq.${filter.value},category_id.eq.${filter.value}'
        : null;
    return supabase.selectOrNull(
      'products',
      eqColumn: orFilter == null ? filter.column : null,
      eqValue: orFilter == null ? filter.value : null,
      orFilter: orFilter,
      notFalseColumn: 'is_active',
      orderBy: 'id',
      ascending: true,
      limit: _kProductPage,
      offset: page * _kProductPage,
      timeoutSeconds: 20,
    );
  }

  // ── The paged catalogue ──────────────────────────────────────────────
  //
  // The catalogue is thousands of rows, and nothing loads it whole any more.
  // The first screen takes one page; every other page arrives when the
  // customer scrolls to it. A category keeps its own rows and its own cursor,
  // so going back to one never downloads what is already there.

  final Map<String, List<Product>> _pagedRows = <String, List<Product>>{};
  final Map<String, int> _pagedNextPage = <String, int>{};
  final Map<String, bool> _pagedEnded = <String, bool>{};
  final Map<String, int?> _pagedTotal = <String, int?>{};
  final Set<String> _pagingCategory = <String>{};

  /// The exact number of products behind a category, once the server has
  /// answered. Null until then.
  int? categoryTotal(String categoryId) => _pagedTotal[categoryId];

  bool categoryLoading(String categoryId) =>
      _pagingCategory.contains(categoryId);

  /// True while the grid may still have rows to fetch. Before anything is
  /// known about a category, only a live server makes that true; without one
  /// the grid offers no button it cannot honour.
  bool categoryHasMore(String categoryId) {
    if (!_pagedRows.containsKey(categoryId)) {
      return SupabaseService.instance.isReady;
    }
    return !(_pagedEnded[categoryId] ?? false);
  }

  /// The first page of a category (or of the whole catalogue for `all`). The
  /// grid calls this when it opens and whenever the customer picks another
  /// category; [refresh] re-reads one that is already on screen.
  Future<void> loadCategory(String categoryId, {bool refresh = false}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    if (_pagingCategory.contains(categoryId)) return;
    if (!refresh && (_pagedRows[categoryId]?.isNotEmpty ?? false)) return;
    _pagingCategory.add(categoryId);
    if (refresh) {
      _pagedRows.remove(categoryId);
      _pagedNextPage.remove(categoryId);
      _pagedEnded.remove(categoryId);
    }
    notifyListeners();
    final rowsF = _productPageFor(supabase, categoryId, 0);
    final filter = _pageFilter(categoryId);
    final totalF = supabase.countExact(
      'products',
      eqColumn: filter.column,
      eqValue: filter.value,
      notFalseColumn: 'is_active',
    );
    final rows = await rowsF;
    final total = await totalF;
    _pagingCategory.remove(categoryId);
    if (rows == null) {
      // Keep whatever the grid already shows; it offers a retry of its own.
      notifyListeners();
      return;
    }
    _pagedRows[categoryId] = [
      for (final row in rows) _productFromServerRow(row)
    ];
    _pagedNextPage[categoryId] = 1;
    _pagedEnded[categoryId] = rows.length < _kProductPage;
    if (total != null) _pagedTotal[categoryId] = total;
    notifyListeners();
  }

  /// The next page of a category, appended to what is already there. Safe to
  /// call from a scroll listener: it does nothing while a page is in flight or
  /// once the server has run out.
  Future<void> loadMoreCategory(String categoryId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    if (_pagingCategory.contains(categoryId)) return;
    if (_pagedEnded[categoryId] ?? true) return;
    if (!_pagedRows.containsKey(categoryId)) {
      await loadCategory(categoryId);
      return;
    }
    final page = _pagedNextPage[categoryId] ?? 1;
    _pagingCategory.add(categoryId);
    notifyListeners();
    final rows = await _productPageFor(supabase, categoryId, page);
    _pagingCategory.remove(categoryId);
    if (rows == null) {
      notifyListeners();
      return;
    }
    final existing = _pagedRows[categoryId] ?? <Product>[];
    final seen = {for (final product in existing) product.id};
    final grown = <Product>[...existing];
    for (final row in rows) {
      final product = _productFromServerRow(row);
      if (seen.add(product.id)) grown.add(product);
    }
    _pagedRows[categoryId] = grown;
    _pagedNextPage[categoryId] = page + 1;
    _pagedEnded[categoryId] = rows.length < _kProductPage;
    notifyListeners();
  }

  // ── Search ───────────────────────────────────────────────────────────
  //
  // Search used to run over the whole catalogue in memory. It cannot any more,
  // so it asks the server, debounced, and the grid pages the rest.

  String _searchText = '';
  List<Product> _searchHits = const <Product>[];

  /// The unit the server's search matched, per product id: «كرتونة» when the
  /// customer asked for the carton. Empty for an ordinary answer.
  final Map<String, String> _searchUnitById = <String, String>{};

  /// The unit word the search answered with for [id], empty when it did not
  /// name one.
  String searchUnitFor(String id) => _searchUnitById[id] ?? '';
  int? _searchTotal;
  bool _searchRunning = false;
  bool _searchEnded = true;
  int _searchNextPage = 0;
  Timer? _searchDebounce;

  List<Product> get searchHits => _searchHits;
  int? get searchTotal => _searchTotal;
  bool get searchRunning => _searchRunning;
  String get searchText => _searchText;

  /// Called on every keystroke. Answers instantly from what is already in
  /// memory, then replaces that answer with the server's.
  void searchCatalog(String text) {
    _searchText = text;
    _searchDebounce?.cancel();
    final query = text.trim();
    if (query.isEmpty) {
      _searchHits = const <Product>[];
      _searchTotal = null;
      _searchRunning = false;
      _searchEnded = true;
      notifyListeners();
      return;
    }
    _searchHits = search(query);
    _searchRunning = true;
    notifyListeners();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      unawaited(_runSearch(query));
    });
  }

  /// The PostgREST expression for a search: one group per word, every column
  /// and every spelling of that word inside it, and the groups ANDed together
  /// so the order of the words does not matter.
  String _searchFilter(String query) => searchFilter(
        query,
        brandIdsFor: _brandIdsForWord,
        categoryIdsFor: _categoryIdsForWord,
      );

  /// The looser expression, used only if the server refuses the precise one.
  /// The rows it returns are narrowed here with the same word rule.
  String _searchFilterBroad(String query) => searchFilterBroad(query);

  Future<void> _runSearch(String query) async {
    final supabase = SupabaseService.instance;

    // The ranked server search first: it folds the Arabic spellings, reads the
    // customer's word through the family map («تركي» is «رومي», «رز» is
    // «ارز»), tolerates a swapped letter and puts the exact match on top. The
    // ilike filter below never knew any of that, which is why «بيض أبيض»
    // answered nothing while the server already knew how to answer it.
    final ranked = await searchNear(query);
    if (query != _searchText.trim()) return; // a newer query won
    if (ranked == null) {
      // The server could not answer. The old word filter cannot either: it
      // looks for every word inside the name, so «جبنه تركي» would come back
      // empty and the customer would be told the shop has no cheese. Keep
      // what the phone already found and say the search did not finish,
      // rather than answering "nothing" for a question nobody answered.
      _searchRunning = false;
      _searchEnded = true;
      _searchTotal = _searchHits.isEmpty ? null : _searchHits.length;
      notifyListeners();
      return;
    }
    if (ranked.isNotEmpty) {
      _searchRunning = false;
      _searchHits = ranked;
      _searchNextPage = 1;
      // The ranked answer is a single page of the best rows, so there is no
      // more to scroll for: the filter's paging cannot continue it.
      _searchEnded = true;
      _searchTotal = ranked.length;
      notifyListeners();
      return;
    }

    final filter = _searchFilter(query);
    if (!supabase.isReady || filter.isEmpty) {
      _searchRunning = false;
      notifyListeners();
      return;
    }
    var rows = await supabase.selectOrNull(
      'products',
      notFalseColumn: 'is_active',
      orFilter: filter,
      orderBy: 'id',
      ascending: true,
      limit: _kProductPage,
      timeoutSeconds: 20,
    );
    if (rows == null) {
      // The precise expression was refused (an older PostgREST that will not
      // nest `and` inside `or`). Ask the looser question and narrow it here,
      // so a search never dies because of the filter's grammar.
      final broad = _searchFilterBroad(query);
      if (broad.isNotEmpty) {
        rows = await supabase.selectOrNull(
          'products',
          notFalseColumn: 'is_active',
          orFilter: broad,
          orderBy: 'id',
          ascending: true,
          limit: _kProductPage * 4,
          timeoutSeconds: 20,
        );
        if (rows != null) {
          rows = [
            for (final row in rows)
              if (matchesSearchWords([
                row['name']?.toString() ?? '',
                row['subtitle']?.toString() ?? '',
                row['barcode']?.toString() ?? '',
                _brandNameOfId(row['brand_id']?.toString() ?? ''),
                _categoryNameOfId(row['category_id']?.toString() ?? ''),
              ], query))
                row,
          ];
        }
      }
    }
    final total = await supabase.countExact(
      'products',
      notFalseColumn: 'is_active',
      orFilter: filter,
    );
    if (query != _searchText.trim()) return; // a newer query won
    _searchRunning = false;
    final local = _searchHits;
    if (rows == null) {
      notifyListeners();
      return;
    }
    final fromServer = [for (final row in rows) _productFromServerRow(row)];
    if (fromServer.isEmpty) {
      // The server answered with nothing, but the phone had already found
      // matches in the pages it holds. Keep them instead of telling the
      // customer the product does not exist.
      _searchHits = local;
      _searchNextPage = 1;
      _searchEnded = true;
      _searchTotal = local.isEmpty ? total : local.length;
      notifyListeners();
      return;
    }
    _searchHits = fromServer;
    _searchNextPage = 1;
    _searchEnded = rows.length < _kProductPage;
    _searchTotal = total;
    notifyListeners();
  }

  String _brandNameOfId(String id) {
    if (id.isEmpty) return '';
    for (final brand in brands) {
      if (brand.id == id) return brand.name;
    }
    return '';
  }

  String _categoryNameOfId(String id) {
    if (id.isEmpty) return '';
    for (final category in categories) {
      if (category.id == id) return category.name;
    }
    return '';
  }

  /// More results for the search grid's scroll.
  Future<void> searchMore() async {
    final supabase = SupabaseService.instance;
    final query = _searchText.trim();
    final filter = _searchFilter(query);
    if (!supabase.isReady || filter.isEmpty) return;
    if (_searchRunning || _searchEnded) return;
    _searchRunning = true;
    notifyListeners();
    final rows = await supabase.selectOrNull(
      'products',
      notFalseColumn: 'is_active',
      orFilter: filter,
      orderBy: 'id',
      ascending: true,
      limit: _kProductPage,
      offset: _searchNextPage * _kProductPage,
      timeoutSeconds: 20,
    );
    if (query != _searchText.trim()) return;
    _searchRunning = false;
    if (rows == null) {
      notifyListeners();
      return;
    }
    final seen = {for (final product in _searchHits) product.id};
    final grown = <Product>[..._searchHits];
    for (final row in rows) {
      final product = _productFromServerRow(row);
      if (seen.add(product.id)) grown.add(product);
    }
    _searchHits = grown;
    _searchNextPage++;
    _searchEnded = rows.length < _kProductPage;
    notifyListeners();
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    _searchText = '';
    _searchHits = const <Product>[];
    _searchTotal = null;
    _searchRunning = false;
    _searchEnded = true;
    notifyListeners();
  }

  // ── The two strips that need rows the first page may not hold ─────────

  List<Product> _offerRail = const <Product>[];
  List<Product> _photoRail = const <Product>[];

  /// The offers strip. Its own small read, so it never depends on which page
  /// of the catalogue happens to be loaded.
  List<Product> get offerProducts {
    if (_offerRail.isNotEmpty) return _offerRail;
    return products.where((product) => product.discountPercent > 0).toList();
  }

  // ── «صور من السوق»: the one place for the product photos ─────────────
  //
  // Every active product that has a picture, paged, so the section covers the
  // catalogue instead of a decorative handful. Each tile keeps its product id,
  // and tapping it opens that product.

  List<Product> _photoGallery = const <Product>[];
  int _photoGalleryPage = 0;
  bool _photoGalleryEnded = true;
  bool _photoGalleryLoading = false;
  int? _photoGalleryTotal;

  List<Product> get photoGallery => _photoGallery;
  int? get photoGalleryTotal => _photoGalleryTotal;
  bool get photoGalleryLoading => _photoGalleryLoading;
  bool get photoGalleryHasMore => !_photoGalleryEnded;

  Future<void> loadPhotoGallery({bool refresh = false}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    if (_photoGalleryLoading) return;
    if (!refresh && _photoGallery.isNotEmpty) return;
    _photoGalleryLoading = true;
    if (refresh) {
      _photoGallery = const <Product>[];
      _photoGalleryPage = 0;
    }
    notifyListeners();
    final rowsF = supabase.selectOrNull(
      'products',
      notFalseColumn: 'is_active',
      notEmptyColumn: 'image_url',
      orderBy: 'id',
      ascending: true,
      limit: _kProductPage,
      timeoutSeconds: 20,
    );
    final totalF = supabase.countExact(
      'products',
      notFalseColumn: 'is_active',
      notEmptyColumn: 'image_url',
    );
    final rows = await rowsF;
    final total = await totalF;
    _photoGalleryLoading = false;
    if (rows == null) {
      notifyListeners();
      return;
    }
    _photoGallery = [for (final row in rows) _productFromServerRow(row)];
    _photoGalleryPage = 1;
    _photoGalleryEnded = rows.length < _kProductPage;
    if (total != null) _photoGalleryTotal = total;
    notifyListeners();
  }

  Future<void> loadMorePhotoGallery() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    if (_photoGalleryLoading || _photoGalleryEnded) return;
    _photoGalleryLoading = true;
    notifyListeners();
    final rows = await supabase.selectOrNull(
      'products',
      notFalseColumn: 'is_active',
      notEmptyColumn: 'image_url',
      orderBy: 'id',
      ascending: true,
      limit: _kProductPage,
      offset: _photoGalleryPage * _kProductPage,
      timeoutSeconds: 20,
    );
    _photoGalleryLoading = false;
    if (rows == null) {
      notifyListeners();
      return;
    }
    final seen = {for (final product in _photoGallery) product.id};
    final grown = <Product>[..._photoGallery];
    for (final row in rows) {
      final product = _productFromServerRow(row);
      if (seen.add(product.id)) grown.add(product);
    }
    _photoGallery = grown;
    _photoGalleryPage++;
    _photoGalleryEnded = rows.length < _kProductPage;
    notifyListeners();
  }

  /// One product by id, from what the phone already holds, or from the row
  /// itself. This is how a photo opens its product: by id, never by name and
  /// never by where the tile sat in a list.
  Future<Product?> productById(String id) async {
    final wanted = id.trim();
    if (wanted.isEmpty) return null;
    for (final product in products) {
      if (product.id == wanted) return product;
    }
    for (final rows in _pagedRows.values) {
      for (final product in rows) {
        if (product.id == wanted) return product;
      }
    }
    for (final product in _photoGallery) {
      if (product.id == wanted) return product;
    }
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final rows = await supabase.selectOrNull(
      'products',
      eqColumn: 'id',
      eqValue: wanted,
      limit: 1,
      timeoutSeconds: 12,
    );
    if (rows == null || rows.isEmpty) return null;
    return _productFromServerRow(rows.first);
  }

  /// The photo strip: the rows that actually carry a picture.
  List<Product> get photoProducts {
    if (_photoRail.isNotEmpty) return _photoRail;
    return products.where((product) {
      final url = product.imageUrl.trim();
      return url.startsWith('asset:') || url.startsWith('data:');
    }).toList();
  }

  static const int _kLookupPage = 300;
  static const int _kMaxLookupPages = 20;

  /// Every row of a lookup table, paged. Nothing in the catalog is read with
  /// a hidden ceiling: a table that outgrows one page keeps arriving instead
  /// of being cut off at 100 rows. A later page that fails keeps what already
  /// arrived; a failed first page returns null like the single-shot read did.
  Future<List<Map<String, dynamic>>?> _allRows(
    SupabaseService supabase,
    String table, {
    String? eqColumn,
    Object? eqValue,
    String? notFalseColumn,
    String? orderBy,
    bool ascending = false,
  }) async {
    final rows = <Map<String, dynamic>>[];
    for (var page = 0; page < _kMaxLookupPages; page++) {
      final batch = await supabase.selectOrNull(
        table,
        eqColumn: eqColumn,
        eqValue: eqValue,
        notFalseColumn: notFalseColumn,
        orderBy: orderBy,
        ascending: ascending,
        limit: _kLookupPage,
        offset: page * _kLookupPage,
        timeoutSeconds: 30,
      );
      if (batch == null) return page == 0 ? null : rows;
      rows.addAll(batch);
      if (batch.length < _kLookupPage) break;
    }
    return rows;
  }

  /// Loads the catalog without ever blocking the first screen on the whole
  /// thing. The first page of products and the small sections are requested
  /// together, each section paints the moment it lands, and the remaining
  /// product pages stream in behind the first screen.
  Future<void> loadServerCatalog({bool offersOnly = false}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    if (_catalogLoading) return;
    _catalogLoading = true;
    try {
      final offerRowsF = supabase.select(
        'offers',
        eqColumn: 'active',
        eqValue: true,
        orderBy: 'created_at',
        ascending: false,
        limit: 20,
      );
      if (!offersOnly) {
        final categoriesF =
            _allRows(supabase, 'categories', orderBy: 'sort', ascending: true);
        final shopsF = _allRows(supabase, 'shops');
        final bannersF = _allRows(supabase, 'banners',
            eqColumn: 'active',
            eqValue: true,
            orderBy: 'sort',
            ascending: true);
        final zonesF = _allRows(supabase, 'zones');
        final brandsF =
            _allRows(supabase, 'brands', orderBy: 'name', ascending: true);
        final firstPageF = _productPageFor(supabase, 'all', 0);
        // Two strips need rows the first page may not hold, so they are read
        // on their own, small and cheap: the offers, and the few products that
        // carry a real picture.
        // Anything the shop has marked down, whether the till sent an online
        // price or the merchant set a struck-through one.
        final offerRailF = supabase.selectOrNull('products',
            notFalseColumn: 'is_active',
            orFilter:
                'online_price.not.is.null,old_price.not.is.null',
            orderBy: 'id',
            ascending: true,
            limit: 40,
            timeoutSeconds: 20);
        final photoRailF = supabase.selectOrNull('products',
            notFalseColumn: 'is_active',
            notEmptyColumn: 'image_url',
            orderBy: 'id',
            ascending: true,
            limit: 24,
            timeoutSeconds: 20);

        // The small sections paint as they arrive; none of them waits for
        // the product pages.
        unawaited(categoriesF.then((rows) {
          if (rows == null || rows.isEmpty) return;
          // A department the office hides stays out of the customer's rows.
          // Filtered here rather than in the query, so the app keeps working
          // against a database where the column has not landed yet.
          _serverCategories = [
            for (final row in rows)
              if (row['is_hidden'] != true) categoryFromRow(row)
          ];
          notifyListeners();
        }));
        // Which categories hold something. Without it the row falls back to
        // showing every category, which is what it did before this read.
        unawaited(supabase.categoryActiveCounts().then((counts) {
          if (counts == null || counts.isEmpty) return;
          _categoryCounts = counts;
          notifyListeners();
        }));
        unawaited(shopsF.then((rows) {
          if (rows == null || rows.isEmpty) return;
          _serverShops = [for (final row in rows) shopFromRow(row)];
          notifyListeners();
        }));
        unawaited(bannersF.then((rows) {
          if (rows == null) return;
          if (rows.isEmpty && AppConfig.isDemo) return;
          _serverBanners = [for (final row in rows) bannerFromRow(row)];
          notifyListeners();
        }));
        unawaited(brandsF.then((rows) {
          if (rows == null || rows.isEmpty) return;
          _serverBrands = [for (final row in rows) brandFromRow(row)];
          notifyListeners();
        }));
        // Which brands hold something. Without it the shelf falls back to
        // showing every brand, which is what it did before this read.
        unawaited(supabase.brandActiveCounts().then((counts) {
          if (counts == null || counts.isEmpty) return;
          _brandCounts = counts;
          notifyListeners();
        }));
        unawaited(zonesF.then(_applyZoneRows));
        // The shop's points rate. Read here so the conversion sheet shows the
        // number the server will actually divide by, instead of the default.
        unawaited(supabase
            .selectOrNull('store_settings',
                eqColumn: 'id', eqValue: 1, limit: 1)
            .then((rows) {
          if (rows == null || rows.isEmpty) return;
          final row = rows.first;
          final rate = (row['points_per_pound'] as num?)?.toInt();
          if (rate != null && rate > 0) pointsPerPound = rate;
          minOrderEgp = (row['min_order_egp'] as num?)?.toDouble() ?? 0;
          notifyListeners();
          unawaited(supabase
              .selectOrNull('payment_fee_settings',
                  eqColumn: 'active', eqValue: true)
              .then((feeRows) {
            if (feeRows == null) return;
            paymentFees
              ..clear()
              ..addEntries(feeRows.map((f) => MapEntry(
                    f['method'].toString(),
                    (
                      kind: f['kind'].toString(),
                      value: (f['value'] as num?)?.toDouble() ?? 0,
                    ),
                  )));
            notifyListeners();
          }));
          // The open/closed question is answered by the server, which owns the
          // hours, the manual switch and the Cairo clock. A database without
          // the functions yet simply answers nothing, and the shop stays open.
          final rawClient = supabase.client;
          if (rawClient != null) {
            // These two answer with a single value, not a row, so they are
            // called directly: the wrapper only unwraps maps and lists.
            unawaited(rawClient.rpc('store_open_now').then((open) {
              storeOpen = open is bool ? open : true;
              notifyListeners();
            }).catchError((_) {}));
            unawaited(rawClient.rpc('store_next_open').then((next) {
              final at = DateTime.tryParse(next?.toString() ?? '');
              if (at != null) {
                storeOpensAt = at;
                notifyListeners();
              }
            }).catchError((_) {}));
          }
        }));
        unawaited(offerRailF.then((rows) {
          if (rows == null) return;
          final picked = <Product>[];
          for (final row in rows) {
            final product = _productFromServerRow(row);
            if (product.discountPercent > 0) picked.add(product);
            if (picked.length >= 12) break;
          }
          _offerRail = picked;
          notifyListeners();
        }));
        unawaited(loadMostOrdered());
        unawaited(photoRailF.then((rows) {
          if (rows == null) return;
          final picked = <Product>[];
          for (final row in rows) {
            final product = _productFromServerRow(row);
            if (product.imageUrl.trim().isEmpty) continue;
            picked.add(product);
            if (picked.length >= 10) break;
          }
          _photoRail = picked;
          notifyListeners();
        }));

        final firstPage = await firstPageF.timeout(const Duration(seconds: 6),
            onTimeout: () => null);
        if (firstPage == null) {
          catalogError =
              'مش قادرين نحمّل المنتجات. اتأكد من الإنترنت وجرّب تاني.';
          // Nothing came back at all: this is the offline page, not a shop.
          _setOffline(_serverProducts.isEmpty);
          notifyListeners();
        } else if (firstPage.isNotEmpty) {
          _setOffline(false);
          final fresh = [
            for (final row in firstPage) _productFromServerRow(row)
          ];
          _serverProducts = fresh;
          _popularCache = null;
          catalogError = null;
          // The first page is the whole catalogue in memory now: the rest is
          // fetched only when the customer scrolls to it. Streaming every page
          // in at launch is what made a 7,879-row catalogue hang the phone.
          final scrolled = _pagedRows['all'];
          if (scrolled == null || scrolled.length <= fresh.length) {
            _pagedRows['all'] = fresh;
            _pagedNextPage['all'] = 1;
            _pagedEnded['all'] = firstPage.length < _kProductPage;
          } else {
            // A refresh while the customer is deep in the grid: keep every page
            // already loaded and update the rows the first page covers, in
            // place, so the list never jumps back to the top.
            final byId = {for (final product in fresh) product.id: product};
            _pagedRows['all'] = [
              for (final product in scrolled) byId[product.id] ?? product,
            ];
          }
          notifyListeners();
        }
      }

      final offerRows = await offerRowsF;
      final previousOfferIds =
          _serverOffers.map((o) => o['id']?.toString() ?? '').toSet();
      final firstLoad = !_offersLoadedOnce;
      _offersLoadedOnce = true;
      _serverOffers = [
        for (final row in offerRows) Map<String, dynamic>.from(row),
      ];
      notifyListeners();
      if (!firstLoad && profile != null) {
        final dismissed =
            (StorageService.read(_kDismissedOffers) ?? '').split(',').toSet();
        for (final offer in _serverOffers.reversed) {
          final id = offer['id']?.toString() ?? '';
          if (id.isEmpty || previousOfferIds.contains(id)) continue;
          if (dismissed.contains(id)) continue;
          pushNotification(
            title: offer['title']?.toString() ?? 'عرض جديد 🎁',
            body: offer['body']?.toString() ?? '',
            kind: NotificationKind.offer,
            showSystem: true,
            persistServer: false,
          );
        }
      }
    } finally {
      _catalogLoading = false;
    }
  }

  void _applyZoneRows(List<Map<String, dynamic>>? rows) {
    if (rows == null || rows.isEmpty) return;
    // The zone list and the customer's own votes arrive together: a list that
    // says "not voted" next to a server that says otherwise is the bug this
    // whole path exists to prevent.
    unawaited(syncZoneVotes());
    final loaded = [for (final row in rows) zoneFromRow(row)];
    // Keep locally collected votes when they are ahead of the server.
    for (var i = 0; i < loaded.length; i++) {
      final localVotes = _zoneVotes[loaded[i].id];
      if (localVotes != null && localVotes > loaded[i].votes) {
        loaded[i] = loaded[i].copyWith(votes: localVotes);
      }
    }
    zones
      ..clear()
      ..addAll(loaded)
      ..addAll(_customZones);
    final currentZone = zone;
    if (currentZone != null) {
      for (final candidate in zones) {
        if (candidate.id == currentZone.id) {
          zone = candidate;
          break;
        }
      }
    }
    notifyListeners();
  }

  /// User-driven retry from the home screen.
  Future<void> retryCatalog() async {
    catalogError = null;
    notifyListeners();
    await loadServerCatalog();
  }

  void _restore() {
    try {
      final rawProfile = StorageService.read(_kProfile);
      if (rawProfile != null) {
        profile = UserProfile.fromJson(
          jsonDecode(rawProfile) as Map<String, dynamic>,
        );
      }

      final rawCart = StorageService.read(_kCart);
      if (rawCart != null) {
        final list = jsonDecode(rawCart) as List;
        for (final item in list) {
          if (item is! Map) continue;
          final id = item['product_id'] as String?;
          final qty = (item['quantity'] as num?)?.toDouble() ?? 0;
          final storedUnit = (item['unit'] as String? ?? '').trim();
          var product = _productById(id);
          // The catalogue row is the base product. A cart line that was bought
          // as its carton must come back as that carton - same label, same
          // price, same pieces - not as the piece row the catalogue holds.
          if (product == null ||
              (storedUnit.isNotEmpty && product.unit.trim() != storedUnit)) {
            product = _productFromCartRow(item) ?? product;
          }
          if (product != null && qty > 0) {
            cart.add(CartLine(product: product, quantity: qty));
          }
        }
      }

      final rawFavorites = StorageService.read(_kFavorites);
      if (rawFavorites != null) {
        favorites.addAll((jsonDecode(rawFavorites) as List).cast<String>());
      }

      final rawOrders = StorageService.read(_kOrders);
      if (rawOrders != null) {
        for (final item in jsonDecode(rawOrders) as List) {
          if (item is Map) {
            orders.add(
              Order.fromJson(
                Map<String, dynamic>.from(item),
                products,
              ),
            );
          }
        }
      }

      final rawUnsent = StorageService.read(_kUnsent);
      if (rawUnsent != null && rawUnsent.isNotEmpty) {
        _unsentOrderIds
          ..clear()
          ..addAll(rawUnsent.split(',').where((id) => id.isNotEmpty));
        // A mark for an order that is no longer on the device has nothing
        // left to send.
        _unsentOrderIds
            .removeWhere((id) => !orders.any((order) => order.id == id));
      }

      final rawNotifications = StorageService.read(_kNotifications);
      if (rawNotifications != null) {
        for (final item in jsonDecode(rawNotifications) as List) {
          if (item is Map) {
            notifications.add(
              AppNotification.fromJson(Map<String, dynamic>.from(item)),
            );
          }
        }
      }

      // The three local vote keys are dead. Builds before 118 wrote votes,
      // vote counts and made-up "custom zones" here, and never got a server
      // row: the id they sent was `custom-<micros>`, vote_zone takes a uuid,
      // and the error was swallowed. Reading them back made the app believe a
      // vote that never happened and refuse to send a real one. They are
      // cleared here and nothing writes them again; the server is the record.
      for (final key in [_kVotes, _kZoneVotes, _kCustomZones]) {
        if (StorageService.read(key) != null) {
          unawaited(StorageService.remove(key));
        }
      }

      final zoneId = StorageService.read(_kZone);
      if (zoneId != null) {
        for (final item in zones) {
          if (item.id == zoneId) {
            zone = item;
            break;
          }
        }
      }

      final rawAddress = StorageService.read(_kAddress);
      if (rawAddress != null) {
        address = Address.fromJson(
          jsonDecode(rawAddress) as Map<String, dynamic>,
        );
      }
      final book = StorageService.read('osman.address_book');
      if (book != null) {
        try {
          savedAddresses
            ..clear()
            ..addAll((jsonDecode(book) as List)
                .whereType<Map>()
                .map((r) => Address.fromJson(Map<String, dynamic>.from(r))));
        } catch (_) {}
      }

      final rawPromo = StorageService.read(_kPromo);
      if (rawPromo != null && rawPromo.trim().isNotEmpty) {
        // The code is kept; its discount is the server's business. Only the
        // demo build prices a code on the device.
        final code = rawPromo.trim().toUpperCase();
        _promoCode = code;
        _promoRate = AppConfig.isDemo ? (demoPromoCodes[code] ?? 0) : 0;
      }

      // Notifications are always on for the customer app: the switch that
      // used to turn them off is gone, and any value an older build left
      // behind is cleared so it can never silence an order again.
      unawaited(StorageService.remove(_kNotificationsEnabled));

      final rawSequence = StorageService.read(_kSequence);
      _orderSequence = int.tryParse(rawSequence ?? '') ?? orders.length;
    } catch (error) {
      debugPrint('Restore failed: $error');
    }
  }

  void _persistProfile() {
    final current = profile;
    if (current == null) {
      unawaited(StorageService.remove(_kProfile));
    } else if (AppConfig.isDemo ||
        StorageService.readFlag('customer.remember')) {
      unawaited(StorageService.write(_kProfile, jsonEncode(current.toJson())));
    } else {
      unawaited(StorageService.remove(_kProfile));
    }
  }

  void _persistCart() {
    unawaited(
      StorageService.write(
        _kCart,
        jsonEncode(cart.map((line) => line.toJson()).toList()),
      ),
    );
  }

  /// Ties the local order list to the account that is signed in now.
  ///
  /// A phone can hold orders from a guest session or from an earlier account.
  /// Guest orders belong to whoever signs in next, so they are claimed and
  /// pushed with that account's id. Orders that belong to a different account
  /// are dropped, because showing them here would be showing someone else's
  /// orders.
  Future<void> _adoptLocalOrders() async {
    final uid = SupabaseService.instance.userId;
    if (AppConfig.isDemo || uid == null) return;
    final owner = StorageService.read(_kOrdersOwner) ?? '';
    if (owner == uid) return;
    if (owner.isNotEmpty) {
      // Another account's orders: keep only what has not reached the server,
      // which is this phone's own unsent work and gets claimed below.
      orders.removeWhere((order) => !_unsentOrderIds.contains(order.id));
    }
    if (orders.isNotEmpty) {
      // Guest orders (or the kept unsent ones) now belong to this account, so
      // the next sync writes them with this user id.
      unawaited(syncOrdersToServer());
    }
    await StorageService.write(_kOrdersOwner, uid);
    _persistOrders();
    notifyListeners();
  }

  /// Pulls this account's orders from the server and folds them into the list.
  ///
  /// The local store only knows what happened on this phone. The server knows
  /// what happened on any phone this account used, which is what the customer
  /// expects to see in his order history.
  Future<void> loadOrdersFromServer() async {
    final supabase = SupabaseService.instance;
    final uid = supabase.userId;
    if (AppConfig.isDemo || !supabase.isReady || uid == null) {
      // A cold start restores the session a moment after the first frame, so
      // the first pull can arrive before there is a user to pull for. One
      // retry later covers it; it is not a poll and it cannot loop, because a
      // second miss only happens when there is still no session.
      if (!AppConfig.isDemo && supabase.isReady && uid == null &&
          !_ordersRetryScheduled) {
        _ordersRetryScheduled = true;
        Future.delayed(const Duration(seconds: 3), () {
          _ordersRetryScheduled = false;
          if (SupabaseService.instance.userId != null) {
            unawaited(loadOrdersFromServer());
          }
        });
      }
      return;
    }
    if (_ordersPullInFlight) return;
    _ordersPullInFlight = true;
    final pullStartedAt = DateTime.now();
    try {
      final rows = await supabase.client!
          .from('orders')
          .select()
          .eq('user_id', uid)
          .order('created_at', ascending: false)
          .limit(60)
          .timeout(const Duration(seconds: 20));
      final list = (rows as List).cast<Map<String, dynamic>>();
      final ids = [for (final row in list) row['id'].toString()];
      final lineRows = ids.isEmpty
          ? const <dynamic>[]
          : await supabase.client!
              .from('order_lines')
              .select()
              .inFilter('order_id', ids)
              .timeout(const Duration(seconds: 20));
      final byOrder = <String, List<Map<String, dynamic>>>{};
      for (final raw in (lineRows as List)) {
        final line = (raw as Map).cast<String, dynamic>();
        byOrder.putIfAbsent(line['order_id'].toString(), () => []).add(line);
      }
      var changed = false;
      for (final raw in list) {
        final row = Map<String, dynamic>.from(raw);
        row['lines'] = byOrder[row['id'].toString()] ?? const [];
        row['zone'] = row['zone_name'];
        final order = Order.fromJson(row, products);
        final index = orders.indexWhere((local) => local.id == order.id);
        if (index < 0) {
          orders.add(order);
          changed = true;
        } else if (_unsentOrderIds.contains(order.id)) {
          // The device copy is newer than the server's: leave it for the sync.
          continue;
        } else {
          orders[index] = order;
          changed = true;
        }
      }
      unawaited(_loadProductsForOrders());
      // The read succeeded, so the server's list is the truth: a local order
      // it does not have, that this device does not owe it, is gone.
      DateTime? oldest;
      for (final row in list) {
        final t = DateTime.tryParse(row['created_at']?.toString() ?? '');
        if (t != null && (oldest == null || t.isBefore(oldest))) oldest = t;
      }
      final stale = staleLocalOrders(
        local: [for (final o in orders) LocalOrderRef(o.id, o.createdAt)],
        serverIds: ids.toSet(),
        unsent: _unsentOrderIds,
        pullStartedAt: pullStartedAt,
        oldestServerCreatedAt: oldest,
        serverCount: list.length,
      );
      if (stale.isNotEmpty) {
        orders.removeWhere((o) => stale.contains(o.id));
        changed = true;
      }
      if (!changed) return;
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _persistOrders();
      notifyListeners();
    } catch (error) {
      debugPrint('Order history pull failed: $error');
    } finally {
      _ordersPullInFlight = false;
    }
  }

  /// Saves the customer's picture to the account, not only to this phone.
  ///
  /// The bytes go to the product-images bucket under avatars/<uid>.jpg, the
  /// URL is written into the account's own metadata, and the local copy stays
  /// as an offline cache. If the upload is refused the picture still shows on
  /// this phone; the account keeps whatever URL it already had.
  /// Which of the six ready pictures is his. Saved on the account (auth
  /// metadata, the same place the old picture lived), so it follows him to
  /// another phone; the local copy answers first with no network.
  void setAvatarId(int id) {
    final current = profile;
    if (current == null) return;
    final picked = id.clamp(1, 6);
    profile = current.copyWith(avatarId: picked);
    _persistProfile();
    notifyListeners();
    unawaited(_saveAvatarId(picked));
  }

  Future<void> _saveAvatarId(int id) async {
    final supabase = SupabaseService.instance;
    if (AppConfig.isDemo || !supabase.isReady) return;
    try {
      await supabase.client!.auth.updateUser(
        UserAttributes(data: {'avatar_id': id}),
      );
    } catch (error) {
      debugPrint('Avatar sync failed: $error');
    }
  }

  // ─────────────────────────  Saved addresses  ─────────────────────────

  void _persistAddressBook() {
    unawaited(StorageService.write('osman.address_book',
        jsonEncode(savedAddresses.map((a) => a.toJson()).toList())));
  }

  /// Writes the address book onto the account, so it follows the customer to
  /// another phone and survives a reinstall. The phone keeps its own copy, so
  /// the list still works with no network.
  Future<void> _pushAddressBook() async {
    final supabase = SupabaseService.instance;
    if (AppConfig.isDemo || !supabase.isReady || supabase.userId == null)
      return;
    final snapshot = jsonEncode({
      'addresses': [for (final a in savedAddresses) a.toJson()],
      'default_address': address.toJson(),
    });
    // Nothing changed since the last successful push: do not spend a session
    // call on it.
    if (snapshot == _lastAddressPush) return;
    try {
      await supabase.client!.auth
          .updateUser(
            UserAttributes(data: {
              'addresses': [for (final a in savedAddresses) a.toJson()],
              'default_address': address.toJson(),
            }),
          )
          .timeout(const Duration(seconds: 15));
      _lastAddressPush = snapshot;
    } catch (error) {
      debugPrint('Address book push failed: $error');
    }
  }

  /// The last address book that reached the account, so an unchanged book is
  /// not pushed again.
  String? _lastAddressPush;

  /// Reads the address book back from the account.
  ///
  /// On an account that has never stored one, what is already on this phone
  /// becomes the account's book, which is the migration for everyone who saved
  /// addresses before this existed. Otherwise the account's copy wins by id and
  /// anything only on this phone is kept and pushed up.
  Future<void> loadAddressBookFromAccount() async {
    final supabase = SupabaseService.instance;
    if (AppConfig.isDemo || !supabase.isReady || supabase.userId == null)
      return;
    final meta = supabase.client!.auth.currentUser?.userMetadata;
    final remote = <Address>[];
    final raw = meta?['addresses'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          try {
            remote.add(Address.fromJson(Map<String, dynamic>.from(item)));
          } catch (_) {
            /* one bad row must not lose the rest */
          }
        }
      }
    }

    if (remote.isEmpty) {
      if (savedAddresses.isNotEmpty) await _pushAddressBook();
      return;
    }

    var changed = false;
    for (final stored in remote) {
      final index = savedAddresses.indexWhere((local) => local.id == stored.id);
      if (index < 0) {
        savedAddresses.add(stored);
        changed = true;
      } else if (jsonEncode(savedAddresses[index].toJson()) !=
          jsonEncode(stored.toJson())) {
        savedAddresses[index] = stored;
        changed = true;
      }
    }
    // The delivery address in use comes back too, but only when this phone has
    // no pinned address of its own; a pin the customer just dropped wins.
    final storedDefault = meta?['default_address'];
    if (!address.hasPin && storedDefault is Map) {
      try {
        final restored =
            Address.fromJson(Map<String, dynamic>.from(storedDefault));
        if (restored.hasPin) {
          address = restored;
          unawaited(
              StorageService.write(_kAddress, jsonEncode(address.toJson())));
          changed = true;
        }
      } catch (_) {
        /* keep the local one */
      }
    }
    if (changed) {
      _persistAddressBook();
      notifyListeners();
    }
    final localOnly = savedAddresses
        .where((local) => !remote.any((stored) => stored.id == local.id))
        .toList();
    if (localOnly.isNotEmpty) await _pushAddressBook();
  }

  void _persistOrders() {
    unawaited(
      StorageService.write(
        _kOrders,
        jsonEncode(orders.map((order) => order.toJson()).toList()),
      ),
    );
    unawaited(StorageService.write(_kSequence, '$_orderSequence'));
    unawaited(StorageService.write(
      _kOrdersOwner,
      SupabaseService.instance.userId ?? '',
    ));
  }

  void _persistNotifications() {
    unawaited(
      StorageService.write(
        _kNotifications,
        jsonEncode(notifications.map((n) => n.toJson()).toList()),
      ),
    );
  }

  void _persistZone() {
    unawaited(
      StorageService.write(_kZone, zone?.id ?? ''),
    );
  }

  // ─────────────────────────────  Auth  ─────────────────────────────

  Future<OtpChallenge> requestOtp({
    required String phone,
    required String name,
    String channel = 'sms',
  }) =>
      AuthService.instance.requestOtp(
        phone: phone,
        name: name,
        channel: channel,
      );

  Future<AuthResult> verifyOtp({
    required String phone,
    required String code,
    required String name,
  }) async {
    final result = await AuthService.instance.verifyOtp(
      phone: phone,
      code: code,
      name: name,
    );
    profile = UserProfile(
      name: result.name,
      phone: result.phone,
      zoneId: zone?.id,
      zoneName: zone?.name,
      points: AppConfig.isDemo ? 120 : 0,
      whatsappVerified: result.verified,
    );
    await StorageService.writeFlag('customer.remember', true);
    SecureSessionStorage.instance.allowPersistence = true;
    if (!AppConfig.isDemo) {
      final session = SupabaseService.instance.client?.auth.currentSession;
      if (session != null) {
        await SecureSessionStorage.instance
            .persistSession(jsonEncode(session.toJson()));
      }
    }
    _persistProfile();
    await _syncProfile();
    await refreshServerProfile();
    await _adoptLocalOrders();
    unawaited(loadOrdersFromServer());
    unawaited(loadAddressBookFromAccount());
    pushNotification(
      title: 'أهلًا بيك في عثمان ماركت',
      body: AppConfig.isDemo
          ? 'حسابك اتأكد برقم ${maskPhone(result.phone)} عن طريق واتساب. عندك 120 نقطة هدية.'
          : 'حسابك اتأكد برقم ${maskPhone(result.phone)} عن طريق واتساب.',
      kind: NotificationKind.account,
    );
    notifyListeners();
    return result;
  }

  Future<void> acceptPasswordLogin(AuthResult result,
      {required bool remember}) async {
    profile = UserProfile(
        name: result.name,
        phone: result.phone,
        points: AppConfig.isDemo ? 120 : 0,
        whatsappVerified: result.verified,
        biometricsEnabled:
            remember && StorageService.readFlag('customer.biometric'));
    if (!remember) await StorageService.writeFlag('customer.biometric', false);
    SecureSessionStorage.instance.allowPersistence = remember;
    if (!AppConfig.isDemo) {
      final session = SupabaseService.instance.client?.auth.currentSession;
      if (remember && session != null) {
        await SecureSessionStorage.instance
            .persistSession(jsonEncode(session.toJson()));
      } else {
        await SecureSessionStorage.instance.removePersistedSession();
      }
    }
    await StorageService.writeFlag('customer.remember', remember);
    if (remember) {
      _persistProfile();
    } else {
      await StorageService.remove(_kProfile);
    }
    await refreshServerProfile();
    await _adoptLocalOrders();
    unawaited(loadOrdersFromServer());
    unawaited(loadAddressBookFromAccount());
    finishAuth();
  }

  /// Sends a guest to the sign-in flow (e.g. before placing an order).
  void requireAuth() {
    locked = false;
    phase = AppPhase.auth;
    notifyListeners();
  }

  /// Opens the signed-in app after the biometric lock accepted the customer.
  void unlockApp() {
    if (!locked) return;
    locked = false;
    notifyListeners();
  }

  /// Called after the user finishes the security step (PIN/biometrics).
  void finishAuth() {
    locked = false;
    phase = AppPhase.ready;
    notifyListeners();
    unawaited(detectZone(silent: true));
    _subscribeServerNotifications();
  }

  /// Preview-only shortcut. Never shown when Supabase is configured.
  Future<void> quickDemoLogin() async {
    profile = UserProfile(
      name: 'عثمان محمد',
      phone: '01000000000',
      points: 120,
      whatsappVerified: true,
      pinHash: AuthService.instance.hashPin(AppConfig.demoPin),
    );
    phase = AppPhase.ready;
    notifyListeners();
    // A preview phone may have no working secure storage (a browser build, for
    // one). The demo account still has to open: saving is a convenience here,
    // never a condition.
    try {
      _persistProfile();
    } catch (_) {}
    try {
      pushNotification(
        title: tr('demo.welcomeTitle'),
        body: tr('demo.welcomeBody'),
        kind: NotificationKind.account,
      );
    } catch (_) {}
    unawaited(detectZone(silent: true));
  }

  /// Everything on this phone that belongs to the account, and nothing else.
  /// The cart, the zone and the device settings are deliberately left alone:
  /// they are device-level, and the cart survives a sign-out.
  Future<void> _clearAccountCache() async {
    profile = null;
    serverPointsVerified = false;
    orders.clear();
    notifications.clear();
    favorites.clear();
    votedZoneIds.clear();
    _zoneVotes.clear();
    _customZones.clear();
    savedAddresses.clear();
    address = demoAddress;
    _promoCode = null;
    _promoRate = 0;
    _orderSequence = 0;
    unawaited(StorageService.remove('osman.address_book'));
    await Future.wait([
      StorageService.remove(_kProfile),
      StorageService.remove(_kFavorites),
      StorageService.remove(_kOrders),
      StorageService.remove(_kNotifications),
      StorageService.remove(_kAddress),
      StorageService.remove(_kVotes),
      StorageService.remove(_kZoneVotes),
      StorageService.remove(_kCustomZones),
      StorageService.remove(_kPromo),
      StorageService.remove(_kSequence),
    ]);
  }

  /// The same clear the signed-out boot and the sign-out run, opened up so a
  /// test can prove what leaves the phone and what stays.
  Future<void> clearAccountCacheForTest() => _clearAccountCache();

  Future<void> logout() async {
    final channel = _serverNotificationsChannel;
    _serverNotificationsChannel = null;
    if (channel != null)
      await SupabaseService.instance.client?.removeChannel(channel);
    await AuthService.instance.signOut();
    SecureSessionStorage.instance.allowPersistence = false;
    if (!AppConfig.isDemo)
      await SecureSessionStorage.instance.removePersistedSession();
    await StorageService.writeFlag('customer.biometric', false);
    await StorageService.writeFlag('customer.remember', false);
    zone = null;
    currentPoint = null;
    zones
      ..clear()
      ..addAll(demoZones);
    // Sign-out wipes the account, not the device: the cart the customer was
    // building is still there when he signs back in.
    await _clearAccountCache();
    await StorageService.remove(_kZone);
    tab = 0;
    phase = AppPhase.auth;
    notifyListeners();
  }

  /// Deletes the account on the server and then wipes this phone.
  ///
  /// The orders stay on the server — they are the shop's records — so the
  /// function tombstones the login instead of removing the auth row (an auth
  /// delete would cascade into the order history). Returns null when the
  /// account is gone, or an Arabic line to show when it is not.
  Future<String?> deleteAccount() async {
    if (AppConfig.isDemo) {
      await logout();
      return null;
    }
    final result = await SupabaseService.instance
        .invokeKeepingErrors('customer-delete-account', const {});
    if (result == null || result['ok'] != true) {
      return 'مقدرناش نحذف الحساب دلوقتي. جرّب تاني بعد شوية.';
    }
    await logout();
    return null;
  }

  void updateProfile({String? name, String? phone, String? photoBase64}) {
    final current = profile;
    if (current == null) return;
    profile = current.copyWith(
        name: name,
        phone: AppConfig.isDemo ? phone : null,
        photoBase64: photoBase64);
    _persistProfile();
    _syncProfile();
    notifyListeners();
  }

  /// The number a social account added at checkout. The server already has it
  /// (customer_set_phone wrote it), so this only keeps the screen in step and
  /// stops the question being asked twice.
  void setPhoneFromServer(String phone) {
    final current = profile;
    if (current == null) return;
    profile = current.copyWith(phone: phone);
    _persistProfile();
    notifyListeners();
  }

  void setBiometricsEnabled(bool value) {
    final current = profile;
    if (current == null) return;
    profile = current.copyWith(biometricsEnabled: value);
    _persistProfile();
    notifyListeners();
  }

  void savePin(String pin) {
    final current = profile;
    if (current == null) return;
    profile = current.copyWith(pinHash: AuthService.instance.hashPin(pin));
    _persistProfile();
    notifyListeners();
  }

  Future<void> refreshServerProfile() async {
    final service = SupabaseService.instance;
    final id = service.userId;
    if (AppConfig.isDemo || id == null || profile == null) return;
    try {
      final row = await service.client!
          .from('profiles')
          .select('points,whatsapp_verified,wallet_balance_egp')
          .eq('id', id)
          .maybeSingle()
          .timeout(const Duration(seconds: 15));
      if (row == null || service.userId != id || profile == null) return;
      serverPointsVerified = true;
      // The picture lives on the account itself, so it survives a reinstall
      // and shows up on any phone this customer signs in on.
      final meta = service.client?.auth.currentUser?.userMetadata;
      final avatar = (meta?['avatar_url'] as String?)?.trim() ?? '';
      final avatarId = (meta?['avatar_id'] as num?)?.toInt();
      profile = profile!.copyWith(
          points: (row['points'] as num?)?.toInt() ?? 0,
          walletBalance: (row['wallet_balance_egp'] as num?)?.toDouble() ?? 0,
          whatsappVerified: row['whatsapp_verified'] == true,
          avatarUrl: avatar.isEmpty ? null : avatar,
          avatarId: avatarId?.clamp(1, 6));
      _persistProfile();
      // A name or number corrected in the account reaches the saved addresses
      // and the address in use.
      healAddressContacts();
      notifyListeners();
    } catch (_) {
      /* Retain last server-confirmed balance, never award locally. */
    }
  }

  /// Opens the shop for a session this phone has no saved profile for: the
  /// customer came back from Google or Facebook and the app was restarted in
  /// between. Reads the account from the server instead of guessing.
  Future<void> _adoptServerSession() async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    try {
      final user = client.auth.currentUser;
      if (user == null) return;
      final row = await client
          .from('profiles')
          .select('name,phone,role,whatsapp_verified')
          .eq('id', user.id)
          .maybeSingle()
          .timeout(const Duration(seconds: 15));
      if (row == null || row['role'] != 'customer') return;
      final phone = (row['phone'] ?? '').toString();
      profile = UserProfile(
        name: (row['name'] ?? '').toString(),
        phone: phone,
        points: 0,
        whatsappVerified: row['whatsapp_verified'] == true,
        biometricsEnabled: false,
      );
      _persistProfile();
      if (!isValidEgyptianPhone(phone)) needsMobileNumber = true;
    } catch (error) {
      debugPrint('Could not open the saved session: $error');
    }
  }

  Future<void> _syncProfile() async {
    final current = profile;
    final supabase = SupabaseService.instance;
    if (current == null || !supabase.isReady || supabase.userId == null) return;
    try {
      await supabase.client!
          .from('profiles')
          .update({'name': current.name}).eq('id', supabase.userId!);
    } catch (error) {
      debugPrint('Profile name sync failed: $error');
    }
  }

  // ─────────────────────────────  Cart  ─────────────────────────────

  /// Items in the cart badge: whole pieces plus one per weighed line.
  int get cartCount => cart.fold(
      0, (sum, line) => sum + (line.isWeighed ? 1 : line.quantity.round()));

  bool get cartIsEmpty => cart.isEmpty;

  double get subtotal => cart.fold(0, (sum, line) => sum + line.total);

  /// What the shop's discounts take off this cart, in pounds: the sum of what
  /// every discounted line saves. The same number the invoice shows once the
  /// order is placed.
  /// The customer's Osman Pay balance, as the server last reported it. The
  /// app never works this out for itself: it shows what the account row says.
  double get walletBalance => profile?.walletBalance ?? 0;

  double get cartSaved =>
      roundMoney(cart.fold<double>(0, (sum, line) => sum + line.savedAmount));

  /// The discount on the order. In the real app it is the server's own number:
  /// the preview the customer is looking at, or the row the order came back
  /// with. The app never works a discount out for itself.
  double get discount {
    // A server answer always wins; the demo table only fills in when there is
    // no server at all.
    final preview = promoPreview;
    if (preview != null) return preview.ok ? preview.discount : 0;
    if (AppConfig.isDemo && _promoRate > 0) {
      final raw = subtotal * _promoRate;
      return raw > 150 ? 150 : raw;
    }
    return 0;
  }

  /// The preview for the code in the box right now, if it still applies.
  PromoPreview? get promoPreview {
    final preview = _promoPreview;
    if (preview == null || preview.code.toUpperCase() != _promoCode) {
      return null;
    }
    return preview;
  }

  /// True while the server is being asked what the code is worth.
  bool get promoPreviewLoading => _promoPreviewLoading;

  /// Asks the server what the code is worth for this basket. It writes
  /// nothing, so it can be asked as often as the customer types; the answer is
  /// debounced and only asked for a code that looks finished.
  Future<void> previewPromo({bool immediate = false}) async {
    final code = _promoCode;
    _promoPreviewTimer?.cancel();
    if (code == null || AppConfig.isDemo) {
      _promoPreview = null;
      _promoPreviewLoading = false;
      notifyListeners();
      return;
    }
    if (!immediate) {
      _promoPreviewTimer = Timer(const Duration(milliseconds: 600), () {
        unawaited(previewPromo(immediate: true));
      });
      return;
    }
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    _promoPreviewLoading = true;
    notifyListeners();
    final answer = await supabase.rpc('price_promo', {
      'p_code': code,
      'p_subtotal': subtotal,
      'p_delivery_fee': deliveryFee,
    });
    // A newer code was typed while this one was in flight: drop the answer.
    if (code != _promoCode) return;
    _promoPreviewLoading = false;
    _promoPreview = answer == null
        ? PromoPreview(
            ok: false,
            code: code,
            message: supabase.lastServerMessage ??
                'مقدرناش نتأكد من الكود دلوقتي. جرّب تاني.',
          )
        : PromoPreview.fromJson(answer);
    notifyListeners();
  }

  bool get freeDelivery =>
      subtotal >= AppConfig.freeDeliveryAt ||
      (AppConfig.isDemo && _promoCode == 'FREEDEL');

  /// The market's split settings and the category weights behind the estimate.
  /// Both are read once; nothing here decides a capacity of its own.
  SplitSettings? _splitSettings;
  Map<String, int> _categoryWeights = const {};

  /// True when the split settings could not be read, so the app is behaving as
  /// it did before the split existed and the customer sees one driver.
  bool splitUnavailable = false;

  /// Grams in the cart, from the products' own weights and the category
  /// fallback for the ones that have none.
  int get cartGrams => SplitService.gramsFor(cart, _categoryWeights);

  /// How many drivers the cart needs at the market's capacity. One is the
  /// floor, and one is the answer whenever the split is off or unreadable.
  int get splitDrivers {
    final settings = _splitSettings;
    if (settings == null || !settings.enabled) return 1;
    return SplitService.driversNeeded(cartGrams, settings.capacityForDefault);
  }

  /// The one short line the customer reads at checkout when the order is big.
  String? get splitNote {
    final drivers = splitDrivers;
    if (drivers <= 1) return null;
    return 'الطلب كبير — بيتقسم على $drivers مندوبين عشان يوصل كامل، '
        'والتوصيل محسوب عليهم.';
  }

  /// Reads the market's split settings and the category weights once. A failed
  /// read leaves the app on one driver and says so, never a guessed capacity.
  Future<void> loadSplit() async {
    final settings = await SplitService.loadSettings();
    if (settings == null) {
      _splitSettings = null;
      splitUnavailable = true;
      notifyListeners();
      return;
    }
    _splitSettings = settings;
    splitUnavailable = false;
    if (settings.enabled && _categoryWeights.isEmpty) {
      _categoryWeights = await SplitService.categoryWeights();
    }
    notifyListeners();
  }

  /// Test seam: the market's settings and weights, without a server.
  void setSplitForTest(SplitSettings? settings, Map<String, int> weights) {
    _splitSettings = settings;
    _categoryWeights = weights;
    splitUnavailable = settings == null;
    notifyListeners();
  }

  double get deliveryFee {
    if (cart.isEmpty) return 0;
    if (freeDelivery) return 0;
    final base = zone?.deliveryFee ?? AppConfig.deliveryFee;
    return base * splitDrivers;
  }

  double get vatAmount => cart.fold<double>(
      0,
      (sum, line) =>
          sum +
          line.product.vatFor(line.total *
              (subtotal <= 0 ? 0 : (subtotal - discount) / subtotal)));
  double get vatAdded =>
      cart.where((line) => !line.product.vatIncluded).fold<double>(
          0,
          (sum, line) =>
              sum +
              line.product.vatFor(line.total *
                  (subtotal <= 0 ? 0 : (subtotal - discount) / subtotal)));

  double get total {
    final value =
        subtotal - discount + deliveryFee + vatAdded + paymentFee + tipEgp;
    return value < 0 ? 0 : value;
  }

  String? get promoCode => _promoCode;

  /// The newest active popup offer the customer hasn't dismissed yet.
  Map<String, dynamic>? get pendingPopupOffer {
    final dismissed =
        (StorageService.read(_kDismissedOffers) ?? '').split(',').toSet();
    for (final offer in _serverOffers) {
      final id = offer['id']?.toString() ?? '';
      if (id.isNotEmpty && !dismissed.contains(id)) return offer;
    }
    return null;
  }

  /// Every active popup offer, newest first. The offers sheet and the slim
  /// bar on the home screen both read this.
  List<Map<String, dynamic>> get activeOffers => _serverOffers;

  static const _kOffersSheetDay = 'osman.offers_sheet_day';

  /// The day the sheet opened itself in this run, so a second frame never
  /// reopens it while the write to storage is still in flight.
  String? _offersSheetDayShown;

  /// Today as yyyy-mm-dd, the key the sheet remembers itself by.
  String get _dayKey {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  /// True while the offers sheet has not opened itself yet today.
  bool get offersSheetDue {
    if (_serverOffers.isEmpty) return false;
    final shown =
        _offersSheetDayShown ?? StorageService.read(_kOffersSheetDay) ?? '';
    return shown != _dayKey;
  }

  @visibleForTesting
  void setServerOffersForTest(List<Map<String, dynamic>> offers) {
    _serverOffers = offers;
    notifyListeners();
  }

  /// Records that the sheet opened itself today, so it waits for tomorrow.
  void markOffersSheetShown() {
    _offersSheetDayShown = _dayKey;
    unawaited(StorageService.write(_kOffersSheetDay, _dayKey));
  }

  /// Marks a popup offer as seen so it never pops again.
  void dismissOffer(String offerId) {
    final dismissed = (StorageService.read(_kDismissedOffers) ?? '')
        .split(',')
        .where((id) => id.isNotEmpty)
        .toSet()
      ..add(offerId);
    unawaited(
      StorageService.write(_kDismissedOffers, dismissed.join(',')),
    );
    notifyListeners();
  }

  /// Applies a promo code coming from a popup offer CTA.
  void applyOfferPromo(Map<String, dynamic> offer) {
    final code = offer['promo_code']?.toString() ?? '';
    if (code.isEmpty) return;
    _promoCode = code;
    unawaited(StorageService.write(_kPromo, code));
    notifyListeners();
  }

  String? get promoLabel {
    if (_promoCode == null) return null;
    if (_promoPreviewLoading) return 'بنتأكد من الكود…';
    final preview = promoPreview;
    if (preview != null) {
      if (!preview.ok) return 'الكود مش مقبول';
      return switch (preview.kind) {
        'percent' => 'خصم ${_trimPercent(preview.value)}%',
        'amount' => 'خصم ${money(preview.value)}',
        'free_delivery' => 'توصيل مجاني',
        _ => 'خصم ${money(preview.discount)}',
      };
    }
    if (!AppConfig.isDemo) return 'مستنيين تأكيد الكود';
    if (_promoRate <= 0) {
      return 'الخصم بيتحسب على السيرفر وقت تأكيد الطلب';
    }
    if (_promoCode == 'FREEDEL') return 'توصيل مجاني';
    return 'خصم ${(_promoRate * 100).round()}%';
  }

  /// Puts a preview in place without a server, so the checkout can be rendered
  /// in a test with a real answer's shape.
  @visibleForTesting
  void setPromoPreviewForTest(PromoPreview? preview) {
    _promoPreview = preview;
    _promoPreviewLoading = false;
    notifyListeners();
  }

  /// 15 for 15, 12.5 for 12.5: a percentage with no trailing zero.
  String _trimPercent(double value) {
    final rounded = (value * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? rounded.round().toString()
        : rounded.toString();
  }

  double get freeDeliveryRemaining {
    final remaining = AppConfig.freeDeliveryAt - subtotal;
    return remaining < 0 ? 0 : remaining;
  }

  CartLine? lineFor(String productId, {String unit = ''}) {
    for (final line in cart) {
      if (line.product.id != productId) continue;
      if (unit.isNotEmpty && line.product.unit != unit) continue;
      return line;
    }
    return null;
  }

  /// How much of this product is in the cart: pieces, or kilos for a weighed
  /// line, so a badge can say ٢ and a weighed line can say 0.25.
  double quantityOf(String productId, {String unit = ''}) =>
      lineFor(productId, unit: unit)?.quantity ?? 0;

  /// Adds to the cart. Returns false when the product has no stock left or the
  /// customer already has every unit the market has, so the caller can say why
  /// instead of silently doing nothing.
  /// How much one tap of + or - moves a weighed line.
  static const double kWeightStep = 0.25;

  /// Adds to the cart. A product sold by weight takes kilos: 0.25, 0.5, or
  /// whatever the customer typed, and a negative amount takes weight off the
  /// line the same way. Everything else adds whole pieces, exactly as before.
  bool addToCart(Product product,
      {double quantity = 1, double? requested, double? amount}) {
    if (!product.inStock) return false;
    final weighed = product.soldByWeight;
    // «عايز بـ٣٠ جنيه»: the weight is worked out from the kilo price, and the
    // line's price is set so the line costs exactly the amount they typed.
    if (weighed && amount != null && amount > 0 && product.price > 0) {
      final kilos = weightForAmount(amount, product.price);
      if (kilos <= 0) return false;
      // Never price an amount the shelf cannot fill: the caller says
      // «متوفر ٢ بس» instead of quietly handing over less than they paid for.
      if (kilos > product.stock) return false;
      final start = kilos;
      final price = roundMoney(amount / start);
      final existing = lineFor(product.id, unit: product.unit);
      if (existing == null) {
        cart.add(CartLine(
          product: product,
          quantity: start,
          requestedQuantity: start,
          priceOverride: price,
        ));
      } else {
        existing.quantity = start;
        existing.requestedQuantity = start;
        existing.priceOverride = price;
      }
      _persistCart();
      notifyListeners();
      return true;
    }
    final delta = weighed ? roundWeight(quantity) : quantity;
    final line = lineFor(product.id, unit: product.unit);
    if (line == null) {
      if (delta <= 0) return false;
      // Asking for three of something with two on the shelf is refused here,
      // by name, rather than passed to an order the market cannot fill.
      if (delta > product.stock) return false;
      final start = delta;
      cart.add(CartLine(
        product: product,
        quantity: start,
        requestedQuantity: weighed ? roundWeight(requested ?? start) : null,
      ));
    } else {
      final next =
          weighed ? roundWeight(line.quantity + delta) : line.quantity + delta;
      if (weighed && next <= 0) {
        cart.remove(line);
        _persistCart();
        notifyListeners();
        return true;
      }
      if (next > product.stock) return false;
      line.quantity = next;
      // Until the market weighs it, what the customer asked for is what the
      // line holds; the scale weight replaces only the billed quantity.
      if (weighed) line.requestedQuantity = next;
    }
    _persistCart();
    notifyListeners();
    return true;
  }

  /// What the customer reads when the shelf holds less than they asked for.
  /// Pieces say «متوفر ٢ بس»; a weighed line says its kilos.
  String stockNote(Product product) {
    final shown = product.soldByWeight
        ? weightLabel(product.stock)
        : toArabicDigits(stockText(product.stock));
    return '«${product.name}» متوفر $shown بس';
  }

  /// The short line the customer gets when they push + at the last unit the
  /// shop has: «متاح قطعتين بس» for pieces, «متاح ١ كجم بس» by weight.
  String stockLimitNote(Product product) {
    final stock = product.stock;
    if (product.soldByWeight) return 'متاح ${weightLabel(stock)} بس';
    final n = stock.round();
    if (n == 1) return 'متاح قطعة واحدة بس';
    if (n == 2) return 'متاح قطعتين بس';
    if (n >= 3 && n <= 10) return 'متاح ${toArabicDigits('$n')} قطع بس';
    return 'متاح ${toArabicDigits('$n')} قطعة بس';
  }

  bool increment(Product product) {
    final line = lineFor(product.id, unit: product.unit);
    if (line == null) {
      return addToCart(product,
          quantity: product.soldByWeight ? kWeightStep : 1);
    }
    if (!product.inStock || line.quantity >= product.stock) return false;
    if (product.soldByWeight) {
      return addToCart(product, quantity: kWeightStep);
    }
    line.quantity++;
    _persistCart();
    notifyListeners();
    return true;
  }

  /// What to offer a customer looking at something the market has none of:
  /// products from the same category that are in stock, closest in price first.
  List<Product> alternativesFor(Product product, {int limit = 4}) {
    final pool = [
      for (final other in products)
        if (other.id != product.id &&
            other.categoryId == product.categoryId &&
            other.inStock)
          other,
    ];
    if (pool.isEmpty) return const [];
    pool.sort((a, b) => (a.price - product.price)
        .abs()
        .compareTo((b.price - product.price).abs()));
    return pool.take(limit).toList();
  }

  /// Lines in the cart whose product has run out, so the cart and the checkout
  /// can refuse them by name.
  List<CartLine> get outOfStockLines => [
        for (final line in cart)
          if (!line.product.inStock) line
      ];

  void decrement(Product product) {
    final line = lineFor(product.id, unit: product.unit);
    if (line == null) return;
    if (product.soldByWeight) {
      // A weighed line comes down by the same quarter kilo it goes up by, and
      // disappears at zero.
      final next = roundWeight(line.quantity - kWeightStep);
      if (next <= 0) {
        cart.remove(line);
      } else {
        line.quantity = next;
        line.requestedQuantity = next;
      }
      _persistCart();
      notifyListeners();
      return;
    }
    line.quantity--;
    if (line.quantity <= 0) cart.remove(line);
    _persistCart();
    notifyListeners();
  }

  void removeFromCart(Product product) {
    cart.removeWhere((line) => line.product.id == product.id);
    _persistCart();
    notifyListeners();
  }

  void clearCart() {
    if (cart.isEmpty) return;
    cart.clear();
    _promoCode = null;
    _promoRate = 0;
    unawaited(StorageService.remove(_kPromo));
    cartPriceChanges = const [];
    cartPriceUnchecked = const [];
    cartUnavailable = const [];
    _persistCart();
    notifyListeners();
  }

  // ────────────────────────  Live price checks  ────────────────────────

  /// Lines whose market price moved on the last check. The customer sees
  /// these and clears them; nothing is charged from here.
  List<PriceChange> cartPriceChanges = const [];

  /// Lines the last check could not verify because the market site did not
  /// answer. The order may still go through at the catalog price, but the
  /// customer is told, never charged in silence.
  List<String> cartPriceUnchecked = const [];

  /// Lines the market site reported as unavailable on the last check.
  List<String> cartUnavailable = const [];

  /// Lines the last check had to cut back because the shelf holds less than
  /// the cart asked for: the customer sees «متوفر ٢ بس».
  List<({String name, double available, bool weighed})> cartStockCuts =
      const [];

  @visibleForTesting
  void setCartStockCutsForTest(
      List<({String name, double available, bool weighed})> cuts) {
    cartStockCuts = cuts;
    notifyListeners();
  }

  bool cartPriceChecking = false;
  DateTime? cartPriceCheckedAt;

  Future<List<PriceChange>>? _cartPriceCheck;

  /// Asks the market site for the live price of every cart line, in parallel,
  /// and adopts what comes back. Cheap enough to run when the cart opens and
  /// again the moment the money moves.
  Future<List<PriceChange>> recheckCartPrices() {
    final running = _cartPriceCheck;
    if (running != null) return running;
    final future = _runCartPriceCheck().whenComplete(() {
      _cartPriceCheck = null;
    });
    _cartPriceCheck = future;
    return future;
  }

  void dismissCartPriceChanges() {
    if (cartPriceChanges.isEmpty &&
        cartPriceUnchecked.isEmpty &&
        cartUnavailable.isEmpty) {
      return;
    }
    cartPriceChanges = const [];
    cartPriceUnchecked = const [];
    cartUnavailable = const [];
    cartStockCuts = const [];
    notifyListeners();
  }

  Future<List<PriceChange>> _runCartPriceCheck() async {
    if (cart.isEmpty || AppConfig.isDemo) {
      cartPriceChanges = const [];
      cartPriceUnchecked = const [];
      cartUnavailable = const [];
      return const [];
    }
    cartPriceChecking = true;
    notifyListeners();
    try {
      final lines = List<CartLine>.from(cart);
      // The price we store for a product is the price, everywhere. This check
      // reads that row and nothing else.
      //
      // It used to also ask the market site for a live price through the
      // product-live function, and the site's catalogue is a different one: a
      // row whose barcode pointed at another product there was re-priced from
      // 16 to 65 in the cart while the card still showed 16. One stored number
      // cannot disagree with itself.
      final stored = await _storedPrices(
        lines.map((line) => line.product.id).toList(),
      );
      final changes = <PriceChange>[];
      final unchecked = <String>[];
      final unavailable = <String>[];
      final stockCuts = <({String name, double available, bool weighed})>[];
      var changed = false;
      for (final line in lines) {
        final row = stored?[line.product.id];
        if (row == null) {
          unchecked.add(line.product.name);
          continue;
        }
        if (row.stock <= 0) {
          unavailable.add(line.product.name);
          continue;
        }
        // The shop may have sold some since this line was added. A line that
        // now wants more than the shelf holds is cut back to what is there,
        // and the customer is told the number instead of finding out at the
        // door.
        if (line.quantity > row.stock) {
          line.quantity = row.stock;
          if (line.isWeighed) line.requestedQuantity = row.stock;
          stockCuts.add((
            name: line.product.name,
            available: row.stock,
            weighed: line.isWeighed
          ));
          changed = true;
        }
        // A carton line is priced by the till's unit-2 price, never by the
        // piece price of the base row: comparing the two would re-price the
        // carton to the piece and quietly turn it into loose eggs.
        final unit2Line = line.product.piecesPerUnit > 1 ||
            (row.unit2Label.trim().isNotEmpty &&
                line.product.unit.trim() == row.unit2Label.trim());
        final storedPrice = unit2Line && (row.unit2Price ?? 0) > 0
            ? row.unit2Price!
            : row.price;
        if ((storedPrice - line.product.price).abs() >= 0.005) {
          changes.add(PriceChange(
            productId: line.product.id,
            name: line.product.name,
            oldPrice: line.product.price,
            newPrice: storedPrice,
          ));
          line.product = line.product.withPrice(storedPrice);
        }
      }
      cartPriceChanges = changes;
      cartPriceUnchecked = unchecked;
      cartUnavailable = unavailable;
      cartStockCuts = stockCuts;
      cartPriceCheckedAt = DateTime.now();
      if (changes.isNotEmpty || changed) _persistCart();
      return changes;
    } finally {
      cartPriceChecking = false;
      notifyListeners();
    }
  }

  /// Current price and stock for the given products, straight from the
  /// products table. Null when the read failed, so the caller can say
  /// "unchecked" instead of inventing a change.
  Future<
      Map<
          String,
          ({
            double price,
            double stock,
            String unit2Label,
            double? unit2Price,
          })>?> _storedPrices(List<String> ids) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final wanted = <String>[];
    for (final id in ids) {
      final clean = id.trim();
      if (clean.isEmpty || wanted.contains(clean)) continue;
      wanted.add(clean);
    }
    if (wanted.isEmpty) return const {};
    final rows = await supabase.selectOrNull(
      'products',
      columns: 'id,price,stock,unit2_label,unit2_price',
      inColumn: 'id',
      inValues: wanted,
      timeoutSeconds: 15,
    );
    if (rows == null) return null;
    final out = <String,
        ({
      double price,
      double stock,
      String unit2Label,
      double? unit2Price,
    })>{};
    for (final row in rows) {
      final id = row['id']?.toString() ?? '';
      final price = (row['price'] as num?)?.toDouble();
      if (id.isEmpty || price == null) continue;
      out[id] = (
        price: price,
        stock: (row['stock'] as num?)?.toDouble() ?? 0,
        unit2Label: (row['unit2_label'] as String?)?.trim() ?? '',
        unit2Price: (row['unit2_price'] as num?)?.toDouble(),
      );
    }
    return out;
  }

  void toggleFavorite(String productId) {
    if (!favorites.add(productId)) favorites.remove(productId);
    unawaited(
      StorageService.write(_kFavorites, jsonEncode(favorites.toList())),
    );
    notifyListeners();
  }

  PromoResult applyPromo(String input) {
    final code = input.trim().toUpperCase();
    if (code.isEmpty) {
      return const PromoResult(ok: false, message: 'اكتب كود الخصم الأول');
    }
    final rate = demoPromoCodes[code];
    if (rate == null) {
      return const PromoResult(
        ok: false,
        message: 'الكود مش صحيح أو انتهت صلاحيته',
      );
    }
    _promoCode = code;
    _promoRate = rate;
    unawaited(StorageService.write(_kPromo, code));
    notifyListeners();
    if (code == 'FREEDEL') {
      return const PromoResult(
        ok: true,
        message: 'تم تفعيل التوصيل المجاني 🚚',
      );
    }
    return PromoResult(
      ok: true,
      message: 'تم تطبيق خصم ${(rate * 100).round()}% 🎉',
    );
  }

  void clearPromo() {
    _promoCode = null;
    _promoRate = 0;
    _promoPreview = null;
    _promoPreviewLoading = false;
    _promoPreviewTimer?.cancel();
    unawaited(StorageService.remove(_kPromo));
    notifyListeners();
  }

  /// The code the customer typed at checkout. Spaces go, letters go up, and an
  /// empty field clears it. The code is stored as typed: the server decides
  /// whether it exists and what it is worth.
  void setPromoCode(String raw) {
    final code = raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), '');
    if (code.isEmpty) {
      clearPromo();
      return;
    }
    if (code == _promoCode) return;
    _promoCode = code;
    _promoRate = AppConfig.isDemo ? (demoPromoCodes[code] ?? 0) : 0;
    _promoPreview = null;
    unawaited(StorageService.write(_kPromo, code));
    notifyListeners();
    // Only ask about a code that looks finished; the answer is debounced so a
    // half-typed code never costs a round trip.
    if (code.length >= 3) unawaited(previewPromo());
  }

  /// Fetches the products his own orders name that are not in the loaded
  /// page, so «اللي ناقصك» can show them with a name, a price and a picture
  /// instead of a line it cannot draw. Fails quietly: the section is the only
  /// thing that depends on it.
  Future<void> _loadProductsForOrders() async {
    final supabase = SupabaseService.instance;
    if (supabase.client == null) return;
    final known = <String>{
      for (final product in _serverProducts) product.id,
      ..._orderProducts.keys,
    };
    final wanted = <String>{};
    for (final order in orders) {
      for (final line in order.lines) {
        final id = line.product.id;
        if (id.isEmpty || id == 'unknown' || known.contains(id)) continue;
        if (_orderProductsTried.contains(id)) continue;
        wanted.add(id);
        if (wanted.length >= 60) break;
      }
      if (wanted.length >= 60) break;
    }
    if (wanted.isEmpty) return;
    _orderProductsTried.addAll(wanted);
    try {
      final rows = await supabase.client!
          .from('products')
          .select()
          .inFilter('id', wanted.toList())
          .timeout(const Duration(seconds: 20));
      if (rows is! List) return;
      final before = _orderProducts.length;
      for (final raw in rows) {
        final product =
            _productFromServerRow((raw as Map).cast<String, dynamic>());
        _orderProducts[product.id] = product;
      }
      if (_orderProducts.length != before) notifyListeners();
    } catch (_) {
      // Nothing to do: the section keeps showing what it already had.
    }
  }

  // ─────────────────────────────  Catalog  ─────────────────────────────

  /// The demo catalog is a preview of the app, never a stand-in for the market.
  /// A real build with no connection shows the offline page instead of shelves
  /// of products that cannot be bought.
  List<Product> get products =>
      AppConfig.isDemo ? _serverProducts.orDemo(demoProducts) : _serverProducts;

  Map<String, int> _categoryCounts = const <String, int>{};

  /// Active products behind each category id, read once with the catalogue.
  Map<String, int> get categoryProductCounts => _categoryCounts;

  /// The home row: only categories that hold at least one active product, one
  /// tile per stored name, the fullest category first.
  /// Every category that holds at least one active product, fullest first.
  /// Any screen that lists categories reads this, so an empty department never
  /// appears anywhere in the customer app.
  List<Category> get categoriesWithProducts =>
      homeRowCategories(categories, _categoryCounts, limit: 1 << 20);

  /// The word(s) under a category tile. One word, unless two tiles in the
  /// same list start with the same word - then those read with two words, so
  /// four departments called «عناية …» do not become four identical tiles. A
  /// leading «قسم» is dropped: «قسم الشيكولاتة» reads «شيكولاتة».
  static Map<String, String> categoryLabels(List<Category> items) {
    // English and French read the department's own name from the row. The
    // shortening below is Arabic's: it trims a long Arabic name to the word
    // that tells it apart, which has no equivalent here.
    if (LanguageController.instance.lang != AppLang.ar) {
      return {for (final item in items) item.id: item.displayName};
    }

    List<String> wordsOf(String name) {
      final arabic = name.split(RegExp(r'[A-Za-z]')).first.trim();
      final source = arabic.isEmpty ? name.trim() : arabic;
      return source.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    }

    final first = <String, int>{};
    for (final item in items) {
      final words = wordsOf(item.name);
      if (words.isEmpty) continue;
      final lead = words.first == 'قسم' && words.length > 1 ? 1 : 0;
      final word = words.sublist(lead).first;
      first[word] = (first[word] ?? 0) + 1;
    }
    final labels = <String, String>{};
    for (final item in items) {
      final words = wordsOf(item.name);
      if (words.isEmpty) {
        labels[item.id] = item.name;
        continue;
      }
      final lead = words.first == 'قسم' && words.length > 1 ? 1 : 0;
      final rest = words.sublist(lead);
      if (item.id == 'all') {
        labels[item.id] = item.name;
        continue;
      }
      labels[item.id] =
          (first[rest.first] ?? 0) <= 1 ? rest.first : rest.take(2).join(' ');
    }
    return labels;
  }

  /// Names the customer app never shows as a category.
  ///
  /// «غير مصنف» is the till's unclassified bucket. The «لاغى» family - لاغى,
  /// لاغي, ملغى, ملغي, whichever hamza or ya the till writes - is its
  /// cancelled bucket: 3,527 rows sit under that name at the till. None of it
  /// is in the catalogue today, and if a named product ever arrives under it
  /// the app must still never offer it as a department.
  static bool isHiddenCategoryName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) return true;
    if (name == 'غير' || name.contains('مصنف')) return true;
    final folded = name
        .replaceAll('ى', 'ي')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه');
    return folded.contains('لاغي') || folded.contains('ملغي');
  }

  static List<Category> homeRowCategories(
    List<Category> all,
    Map<String, int> counts, {
    int limit = 9,
  }) {
    final hasCounts = counts.isNotEmpty;
    // The merchant's order is the order. «ترتيب الأقسام» in the merchant app
    // writes `sort`, and this list follows it exactly; the product count only
    // decides between two categories the merchant gave the same number.
    final ordered = [...all]..sort((a, b) {
        final bySort = a.sort.compareTo(b.sort);
        if (bySort != 0) return bySort;
        final byCount = (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0);
        if (byCount != 0) return byCount;
        return a.name.compareTo(b.name);
      });
    final seen = <String>{};
    final out = <Category>[];
    for (final category in ordered) {
      if (isHiddenCategoryName(category.name)) continue;
      if (hasCounts && (counts[category.id] ?? 0) <= 0) continue;
      if (!seen.add(category.name.trim())) continue;
      out.add(category);
      if (out.length == limit) break;
    }
    return out;
  }

  List<Category> get categories => AppConfig.isDemo
      ? _serverCategories.orDemo(demoCategories)
      : _serverCategories;

  /// Shop-by-brand list. Stays empty until the catalog exposes readable
  /// brand rows, and the UI hides the section in that case.
  ///
  /// The market's own brand leads the row whatever sort value the server
  /// gives it; every other brand keeps the server order. Matched on the name
  /// so it also works when the catalog is re-synced.
  static const String _kOwnBrandName = 'عثمان ماركت';

  Map<String, int> _brandCounts = const <String, int>{};

  /// Active products behind each brand id, read once with the catalogue.
  Map<String, int> get brandProductCounts => _brandCounts;

  /// Every brand that holds at least one active product, fullest first, with
  /// the market's own brand still leading. A brand with nothing behind it has
  /// no tile on the home shelf and no card on the brands page.
  List<Brand> get brandsWithProducts {
    final rows = brands;
    if (_brandCounts.isEmpty) return rows;
    final live = [
      for (final brand in rows)
        if ((_brandCounts[brand.id] ?? 0) > 0) brand,
    ]..sort((a, b) {
        final own = (a.name.trim() == _kOwnBrandName ? 0 : 1)
            .compareTo(b.name.trim() == _kOwnBrandName ? 0 : 1);
        if (own != 0) return own;
        // «ترتيب الماركات» writes featured_sort 1, 2, 3…; a brand the merchant
        // has not placed yet keeps a 0 and waits after the placed ones.
        final aSort = a.featuredSort > 0 ? a.featuredSort : 1 << 20;
        final bSort = b.featuredSort > 0 ? b.featuredSort : 1 << 20;
        final bySort = aSort.compareTo(bSort);
        if (bySort != 0) return bySort;
        final byCount =
            (_brandCounts[b.id] ?? 0).compareTo(_brandCounts[a.id] ?? 0);
        if (byCount != 0) return byCount;
        return a.name.compareTo(b.name);
      });
    return live;
  }

  List<Brand> get brands {
    final rows = _serverBrands;
    final index =
        rows.indexWhere((brand) => brand.name.trim() == _kOwnBrandName);
    if (index <= 0) return rows;
    return [
      rows[index],
      for (var i = 0; i < rows.length; i++)
        if (i != index) rows[i],
    ];
  }

  /// The home brand shelf, in the order the owner asked for. Matched by name
  /// rather than id, so it survives a catalogue re-sync, and tolerant of the
  /// ة/ه, ى/ي and hamza spellings the till writes. A name with no live
  /// products is simply skipped. A brand flagged on its row (is_featured)
  /// overrides this list if that flag ever exists, so the shelf can move to
  /// the database without a build.
  static const List<String> kFeaturedBrandNames = <String>[
    'عثمان ماركت',
    'المراعي',
    'جهينة',
    'أبو عوف',
    'دومتي',
    'الضحى',
    'دوبيلا',
    'حلواني',
    'دريم',
    'نسكافيه',
    'كادبوري',
    'كنوز',
    'كنور',
    'لمار',
    'هاينز',
    'شويبس',
    'بامبرز',
    'فيتراك',
    'مزارع دينا',
    'كورونا',
    'كريستال',
    'جونسون',
    'أطياب',
    'كوكى',
    'بيبسي',
    'V7',
    'شيبسي',
    'وادي السعادة',
    'الكرمة',
    'بسمة',
    'ريجينا',
    'هارفست',
    'صن شاين',
    'رودس',
    'ايزيس',
    'حواء',
    'بيتى',
  ];

  /// One spelling for comparing brand names: hamza folded, ة as ه, ى as ي,
  /// no double spaces, lower case for the Latin names.
  static String brandKey(String name) {
    var text = name.trim().toLowerCase();
    text = text.replaceAll(RegExp(r'[أإآٱ]'), 'ا');
    text = text.replaceAll('ة', 'ه');
    text = text.replaceAll('ى', 'ي');
    text = text.replaceAll(RegExp(r'\s+'), ' ');
    return text;
  }

  /// The shelf: the owner's list, own brand pinned first, only brands that
  /// hold a live product.
  List<Brand> get featuredBrands {
    final live = brandsWithProducts;
    final byKey = <String, Brand>{};
    for (final brand in live) {
      byKey.putIfAbsent(brandKey(brand.name), () => brand);
    }
    final ordered = <Brand>[];
    final flagged = [
      for (final brand in live)
        if (brand.isFeatured) brand
    ];
    if (flagged.isNotEmpty) {
      flagged.sort((a, b) {
        final bySort = a.featuredSort.compareTo(b.featuredSort);
        if (bySort != 0) return bySort;
        return a.name.compareTo(b.name);
      });
      ordered.addAll(flagged);
    } else {
      for (final name in kFeaturedBrandNames) {
        final brand = byKey[brandKey(name)];
        if (brand != null && !ordered.contains(brand)) ordered.add(brand);
      }
    }
    final own = byKey[brandKey(_kOwnBrandName)];
    if (own != null) {
      ordered.remove(own);
      ordered.insert(0, own);
    }
    return ordered.isEmpty ? live : ordered;
  }

  /// A cart line's own snapshot, used when the catalogue page that holds the
  /// product has not been loaded yet. Without it a restart would silently drop
  /// the line now that the whole catalogue is no longer in memory.
  Product? _productFromCartRow(Map item) {
    final id = item['product_id'] as String?;
    if (id == null || id.isEmpty) return null;
    final name = (item['product_name'] ?? item['name'] ?? '').toString();
    if (name.isEmpty) return null;
    return productFromRow(<String, dynamic>{
      'id': id,
      'name': name,
      'price': item['price'],
      'unit': item['unit'] ?? '',
      'pieces_per_unit': item['pieces_per_unit'] ?? 1,
      'image_url': item['image_url'] ?? '',
      'barcode': item['barcode'] ?? '',
      'vat_percent': item['vat_percent'] ?? 0,
      'vat_included': item['vat_included'] ?? true,
      'stock': 1,
    });
  }

  /// One brand's products, read from the server by brand id rather than from
  /// the first page in memory. That first page holds 60 of 7,879 rows, so
  /// filtering it by brand showed almost every brand as empty.
  List<Product> productsForBrand(String brandId) =>
      productsForCategory(brandProductsKey(brandId));

  // ── the walking product ────────────────────────────────────────────────
  /// The product the shop put on the home screen to walk across it, when the
  /// switch is on and the product still exists. Null is off, in every case:
  /// no setting, the switch is off, or the product was deleted.
  Product? walkingProduct;

  /// A transparent PNG the shop uploaded, which walks instead of the product's
  /// photo. Null means no upload, and the product photo is used.
  String? walkingImageUrl;

  String walkingPill = 'عرض';
  bool _walkingHidden = false;

  /// Hidden by the × on the product itself, for this session only. A reopen of
  /// the app brings it back, which is what the × says it does.
  bool get walkingVisible =>
      (walkingProduct != null || walkingImageUrl != null) && !_walkingHidden;

  void hideWalkingProduct() {
    _walkingHidden = true;
    notifyListeners();
  }

  Future<void> loadWalkingProduct() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final rows = await supabase.select('walking_product', limit: 1);
    if (rows.isEmpty) {
      if (walkingProduct != null || walkingImageUrl != null) {
        walkingProduct = null;
        walkingImageUrl = null;
        notifyListeners();
      }
      return;
    }
    final row = rows.first;
    final enabled = row['enabled'] == true;
    // Read by id, not out of the catalogue in memory: this runs at startup
    // before the catalogue has arrived, and only the first page of a large
    // catalogue is ever in memory, so an in-memory lookup answered null and
    // the walk never appeared.
    final product =
        enabled ? await productById(row['product_id']?.toString() ?? '') : null;
    final image = row['image_url']?.toString().trim() ?? '';
    final pill = row['pill']?.toString().trim() ?? '';
    walkingProduct = product;
    walkingImageUrl = enabled && image.isNotEmpty ? image : null;
    walkingPill = pill.isEmpty ? 'عرض' : pill;
    notifyListeners();
  }

  /// The product a notification points at, or null when it is gone. Public so
  /// the notification router can open it without reaching into the catalogue.
  Product? productForId(String? id) => _productById(id);

  Product? _productById(String? id) {
    if (id == null) return null;
    for (final product in products) {
      if (product.id == id) return product;
    }
    if (_serverProducts.isNotEmpty) {
      // Orders placed against the demo catalog still resolve.
      for (final product in demoProducts) {
        if (product.id == id) return product;
      }
    }
    return null;
  }

  /// A category's products. The paged rows win when they exist; until the
  /// first page of that category lands, whatever is already in memory stands
  /// in, so the grid is never blank while it loads.
  List<Product> productsForCategory(String categoryId) {
    final paged = _pagedRows[categoryId];
    if (paged != null && paged.isNotEmpty)
      return List<Product>.unmodifiable(paged);
    if (categoryId.startsWith('brand:')) {
      // Until the brand's first page lands, whatever of it is already in
      // memory stands in, so the page is never blank while it loads.
      final brandId = categoryId.substring('brand:'.length);
      return [
        for (final product in products)
          if (product.brandId == brandId) product,
      ];
    }
    final source = products;
    if (categoryId == 'all') return source;
    return source.where((p) => p.categoryId == categoryId).toList();
  }

  // ── Back-in-stock watches ────────────────────────────────────────────
  //
  // «بلّغني» on the product page: the customer asks to hear when the shop has
  // the item again. The row is stored server side because the stock changes on
  // the shop's own sync, not on this phone; a trigger there writes the
  // notification and clears the request.

  final Set<String> _stockWatches = <String>{};

  bool isWatchingStock(String productId) => _stockWatches.contains(productId);

  /// Asks the server to tell this customer when the product is back. False
  /// when the request could not be stored, so the button can say so instead of
  /// pretending it worked.
  Future<bool> watchStock(String productId) async {
    final supabase = SupabaseService.instance;
    final userId = supabase.userId;
    if (!supabase.isReady || userId == null || productId.isEmpty) return false;
    final stored = await supabase.insert('stock_watch', {
      'user_id': userId,
      'product_id': productId,
    });
    // A second tap on the same product is already a request: the table holds
    // one row per customer per product, so the duplicate is success, not an
    // error the customer should see.
    if (stored || supabase.lastWasDuplicateKey) {
      _stockWatches.add(productId);
      notifyListeners();
      return true;
    }
    return false;
  }

  /// The watches this account already has, so the button shows the truth when
  /// the page opens again.
  Future<void> loadStockWatches(List<String> productIds) async {
    final supabase = SupabaseService.instance;
    final userId = supabase.userId;
    if (!supabase.isReady || userId == null || productIds.isEmpty) return;
    final rows = await supabase.selectOrNull(
      'stock_watch',
      columns: 'product_id',
      eqColumn: 'user_id',
      eqValue: userId,
      inColumn: 'product_id',
      inValues: productIds,
      timeoutSeconds: 10,
    );
    if (rows == null) return;
    // The server is the truth: a watch the trigger already consumed is gone
    // from the table, so it must not stay "registered" in this session.
    for (final productId in productIds) {
      _stockWatches.remove(productId);
    }
    for (final row in rows) {
      final id = row['product_id']?.toString() ?? '';
      if (id.isNotEmpty) _stockWatches.add(id);
    }
    notifyListeners();
  }

  /// One server search, for a caller that needs an answer now rather than a
  /// stream of keystrokes (the in-app assistant). Empty when the server has
  /// nothing to say or is not there.
  Future<List<Product>> searchServerOnce(String query) async {
    final supabase = SupabaseService.instance;
    final filter = _searchFilter(query);
    if (!supabase.isReady || filter.isEmpty) return const <Product>[];
    final rows = await supabase.selectOrNull(
      'products',
      notFalseColumn: 'is_active',
      orFilter: filter,
      orderBy: 'id',
      ascending: true,
      limit: 5,
      timeoutSeconds: 12,
    );
    if (rows == null) return const <Product>[];
    return [for (final row in rows) _productFromServerRow(row)];
  }

  /// How many points the shop gives for one pound. Read once with the rest of
  /// the store settings; 10 until the merchant changes it.
  int pointsPerPound = 10;

  /// The shop's minimum order, in pounds. Zero means there is none. Read from
  /// the server, never hard-coded, so the merchant can change it alone.
  double minOrderEgp = 0;

  /// False while the shop is closed by its hours or by the merchant's switch.
  bool storeOpen = true;

  /// When the shop opens next, for a closed shop that keeps hours.
  DateTime? storeOpensAt;

  /// The merchant's fee on each way of paying, as the server has it. Only the
  /// methods the merchant switched on are here, so an empty map means every
  /// payment is free and nothing is written on the screen.
  final Map<String, ({String kind, double value})> paymentFees = {};

  /// The way of paying the customer has chosen, so the total can carry that
  /// method's fee. Set by the checkout sheet.
  PaymentMethod? paymentMethodInView;

  /// What the customer chose to tip the captain, in pounds. Part of the
  /// order's total and collected by whatever way he pays.
  double tipEgp = 0;

  /// The fee this method adds, in pounds. Zero when the merchant set none.
  /// What the shop charges for keeping a card on file. Not a way of paying,
  /// so it has its own row in payment_fee_settings; null when the shop never
  /// turned one on.
  ({String kind, double value})? get cardSaveFee {
    final fee = paymentFees['cardSave'];
    if (fee == null || fee.value <= 0) return null;
    return fee;
  }

  double feeFor(PaymentMethod method) {
    final fee = paymentFees[method.name];
    if (fee == null) return 0;
    final base = subtotal - discount;
    if (base <= 0) return 0;
    final raw = fee.kind == 'percent' ? base * fee.value / 100.0 : fee.value;
    return (raw * 100).roundToDouble() / 100;
  }

  /// The fee on the method being looked at right now.
  double get paymentFee {
    final method = paymentMethodInView;
    return method == null ? 0 : feeFor(method);
  }

  /// Which way of paying the customer is looking at, so the total carries
  /// that method's fee while he is choosing.
  void setPaymentMethodInView(PaymentMethod? method) {
    if (paymentMethodInView == method) return;
    paymentMethodInView = method;
    notifyListeners();
  }

  void setTip(double value) {
    tipEgp = value.clamp(0, 100).toDouble();
    notifyListeners();
  }

  /// Points → wallet money. The server does the move in one transaction and
  /// answers with the amount credited and the balance after it; the app stores
  /// exactly what came back and computes nothing.
  Future<WalletMove?> convertPoints(int points) async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) return null;
    if (points <= 0) return null;
    // One id per tap, so a double tap credits once: the server keeps it as the
    // ledger's primary key.
    final requestId = 'conv-${DateTime.now().microsecondsSinceEpoch}';
    final rows = await supabase.rpcRows('convert_points_to_wallet', {
      'p_points': points,
      'p_request_id': requestId,
    });
    final row = (rows == null || rows.isEmpty) ? null : rows.first;
    if (row == null) return null;
    final amount = (row['amount_egp'] as num?)?.toDouble() ?? 0;
    final balance = (row['balance_egp'] as num?)?.toDouble() ?? 0;
    final left = (row['points_left'] as num?)?.toInt();
    final current = profile;
    if (current != null) {
      profile = current.copyWith(
        walletBalance: balance,
        points: left ?? current.points,
      );
    }
    notifyListeners();
    return WalletMove(amount: amount, balance: balance);
  }

  /// The ranked search: the server's own search_products, which folds the
  /// spellings together and tolerates a swapped letter. Empty when the
  /// function is not deployed yet or when nothing scores — the caller then
  /// says it found nothing, which is the honest answer.
  /// Null means the server could not answer at all, which is different from
  /// answering with nothing: the caller must not treat a failed call as "no
  /// such product" and hand the customer an empty screen.
  Future<List<Product>?> searchNear(String query) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    var ranked = await supabase.rpcRows('search_products', {
      'q': query,
      'lang': LanguageController.instance.lang.code,
      // The assistant shows three, but a tie on score is common, so ask for
      // enough rows that the shorter, plainer name is among them.
      'max_rows': 50,
    });
    if (ranked == null) {
      // One retry: a dropped request must not become "the shop has none".
      ranked = await supabase.rpcRows('search_products', {
        'q': query,
        'lang': LanguageController.instance.lang.code,
        'max_rows': 50,
      });
    }
    if (ranked == null) return null;
    if (ranked.isEmpty) return const [];
    final ids = [
      for (final row in ranked) row['id']?.toString() ?? '',
    ].where((id) => id.isNotEmpty).toList();
    if (ids.isEmpty) return const [];
    final rows = await supabase.selectOrNull(
      'products',
      inColumn: 'id',
      inValues: ids,
      limit: ids.length,
    );
    if (rows == null) return null;
    final byId = {
      for (final row in rows)
        (row['id'] ?? '').toString(): _productFromServerRow(row),
    };
    // Which unit answered, straight from the server's own answer.
    _searchUnitById.clear();
    for (final row in ranked) {
      final id = row['id']?.toString() ?? '';
      final unit = (row['unit_label'] ?? '').toString().trim();
      if (id.isNotEmpty && unit.isNotEmpty) _searchUnitById[id] = unit;
    }
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }

  /// Local search over everything the phone already holds: the first page and
  /// any page the customer has scrolled through.
  ///
  /// Same rule as the server's: every word the customer typed must appear
  /// somewhere in the product, in any order, with the Arabic spellings folded
  /// together. The brand and the department are searched by their own names,
  /// so «جهينة» finds a product whose name never says it.
  List<Product> search(String query) {
    final words = searchWords(query);
    if (words.isEmpty) return const [];
    final loaded = <String, Product>{
      for (final product in products) product.id: product,
      for (final rows in _pagedRows.values)
        for (final product in rows) product.id: product,
    };
    final brandNames = <String, String>{
      for (final brand in brands) brand.id: brand.name,
    };
    final categoryNames = <String, String>{
      for (final category in categories) category.id: category.name,
    };
    return loaded.values.where((product) {
      return matchesSearchWords([
        product.name,
        product.nameEn,
        product.nameFr,
        product.subtitle,
        product.shopName,
        product.barcode,
        brandNames[product.brandId] ?? '',
        categoryNames[product.categoryId] ?? '',
        product.categoryId,
      ], query);
    }).toList();
  }

  /// The ids whose own *name* holds [word], so the server can be asked for a
  /// brand or a department the product name never mentions.
  Set<String> _brandIdsForWord(String word) => {
        for (final brand in brands)
          if (normaliseArabic(brand.name).contains(word)) brand.id,
      };

  Set<String> _categoryIdsForWord(String word) => {
        for (final category in categories)
          if (normaliseArabic(category.name).contains(word)) category.id,
      };

  List<Shop> get shops => _serverShops.isNotEmpty ? _serverShops : demoShops;

  List<PromoBanner> bannersFor(BannerSlot slot) {
    final source = (!AppConfig.isDemo && SupabaseService.instance.isReady)
        ? _serverBanners
        : (_serverBanners.isNotEmpty ? _serverBanners : demoBanners);
    return source.where((banner) => banner.slot == slot).toList();
  }

  /// «المنتجات الأكثر طلب»: what customers actually order, counted on the
  /// server. The orders tables are readable only by their owner, so the app
  /// cannot count them; popular_products() sums the lines where every order is
  /// visible and returns ids and quantities, and the rows are then read here.
  List<Product> _popularFromServer = const <Product>[];

  /// The shelf when the server has answered; the local picks until then, so
  /// the home screen is never empty while the count is on its way.
  /// How many live products a server ranking needs before the shelf trusts it.
  static const int _kMinOrderedForShelf = 4;

  /// True when an order-frequency ranking has enough live products to be
  /// shown as one.
  static bool enoughOrderedRows(int liveRows) =>
      liveRows >= _kMinOrderedForShelf;

  List<Product> get mostOrdered =>
      _popularFromServer.isNotEmpty ? _popularFromServer : popularProducts;

  /// True once the server's own ordering is what the shelf is showing.
  bool get mostOrderedFromServer => _popularFromServer.isNotEmpty;

  Future<void> loadMostOrdered({int limit = 12}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final rows = await supabase.rpcRows('popular_products', {'p_limit': limit});
    if (rows == null) return; // the function is not there yet; keep the picks
    final ids = <String>[];
    for (final row in rows) {
      final id = row['product_id']?.toString() ?? '';
      if (id.isNotEmpty) ids.add(id);
    }
    if (ids.isEmpty) {
      _popularFromServer = const <Product>[];
      notifyListeners();
      return;
    }
    final quoted = ids.map((id) => '"${id.replaceAll('"', '')}"').join(',');
    final productRows = await supabase.selectOrNull(
      'products',
      notFalseColumn: 'is_active',
      inColumn: 'id',
      inValues: ids,
      timeoutSeconds: 20,
    );
    if (productRows == null) return;
    final byId = <String, Product>{
      for (final row in productRows)
        if ((row['id']?.toString() ?? '').isNotEmpty)
          row['id'].toString(): _productFromServerRow(row),
    };
    // The function's order is the ranking; keep it, drop rows it named but the
    // catalogue no longer has.
    final ordered = <Product>[
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
    // A ranking made of two orders is not a ranking. Below four live products
    // the shelf keeps the mixed picks it shows when the list is empty, so the
    // section never opens as two tiles with a dead one leading.
    if (!enoughOrderedRows(ordered.length)) {
      _popularFromServer = const <Product>[];
      _popularCache = null;
      debugPrint('most ordered: only ${ordered.length} live rows, keeping the '
          'picks');
      notifyListeners();
      return;
    }
    _popularFromServer = ordered;
    _popularCache = null;
    debugPrint('most ordered: ${ids.length} ids -> ${ordered.length} rows '
        '(${quoted.length} chars)');
    notifyListeners();
  }

  /// "مختارات عثمان": a capped pick mixed across departments.
  ///
  /// There is no order history and the catalog carries no popularity figure
  /// (products has no popularity column, and is_popular is set on a single
  /// row), so this ranks on the evidence that does exist: in stock, flagged
  /// popular, has a brand, has a photo. One pick per department, rotating,
  /// so the shelf never collapses into one aisle.
  List<Product> get popularProducts {
    final source = products;
    final cacheable = identical(source, _serverProducts);
    if (cacheable &&
        _popularCache != null &&
        _popularCacheKey == _serverProducts.length) {
      return _popularCache!;
    }
    final computed = _computePopularProducts(source);
    _popularCache = cacheable ? computed : null;
    _popularCacheKey = _serverProducts.length;
    return computed;
  }

  List<Product> _computePopularProducts(List<Product> source) {
    const cap = 12;
    final buckets = <String, List<Product>>{};
    for (final product in source) {
      if (product.stock <= 0) continue;
      buckets.putIfAbsent(product.categoryId, () => <Product>[]).add(product);
    }
    if (buckets.isEmpty) return const <Product>[];
    final keys = buckets.keys.toList()..sort();
    for (final key in keys) {
      buckets[key]!.sort((a, b) {
        if (a.isPopular != b.isPopular) return a.isPopular ? -1 : 1;
        final aBrand = a.brandId.isEmpty ? 1 : 0;
        final bBrand = b.brandId.isEmpty ? 1 : 0;
        if (aBrand != bBrand) return aBrand.compareTo(bBrand);
        final aImage = a.imageUrl.isEmpty ? 1 : 0;
        final bImage = b.imageUrl.isEmpty ? 1 : 0;
        if (aImage != bImage) return aImage.compareTo(bImage);
        return a.id.compareTo(b.id);
      });
    }
    final picked = <Product>[];
    var round = 0;
    while (picked.length < cap) {
      var added = false;
      for (final key in keys) {
        final list = buckets[key]!;
        if (round >= list.length) continue;
        picked.add(list[round]);
        added = true;
        if (picked.length >= cap) break;
      }
      if (!added) break;
      round++;
    }
    return picked;
  }

  // ─────────────────────────────  Zones  ─────────────────────────────

  String get zoneName => zone?.name ?? 'حدد منطقتك';

  bool get hasZone => zone != null;

  /// Talabat-style "use my current location": GPS fix → zone resolution →
  /// reverse-geocoded place line, saved as the current address. Returns null
  /// on success, or an Arabic error message to toast.
  Future<String?> useCurrentLocation() async {
    await detectZone();
    final point = currentPoint;
    if (point == null) {
      return locationError ?? 'مقدرناش نحدد موقعك. جرّب تاني.';
    }
    String? place;
    try {
      place = await LocationService.instance.placeName(point);
    } catch (_) {
      place = null;
    }
    updateAddress(Address(
      label: 'موقعي الحالي',
      details: place ?? (zone?.name ?? ''),
      zoneName: zone?.name ?? '',
      receiver: profile?.name ?? '',
      phone: profile?.phone ?? '',
      lat: point.lat,
      lng: point.lng,
      hasPin: true,
    ));
    return null;
  }

  /// One zone resolve at a time, and a recent one is not repeated.
  ///
  /// Three widgets ask for a fix when the app opens (the header, the zone
  /// strip and the location gate), and each ask used to start its own GPS fix
  /// and reverse geocode. The phone showed that as the location line falling
  /// back to «بتحدد موقعك...» again seconds after it had already resolved,
  /// which is the stall he filmed. A silent ask now joins the resolve that is
  /// already running, or returns the one that just finished.
  Future<bool> detectZone({bool silent = false, bool force = false}) {
    final running = _zoneResolve;
    if (running != null) return running;
    final resolvedAt = _zoneResolvedAt;
    if (silent &&
        !force &&
        currentPoint != null &&
        resolvedAt != null &&
        DateTime.now().difference(resolvedAt) < _kZoneFresh) {
      return Future<bool>.value(zone != null);
    }
    final run = _detectZone(silent: silent);
    final tracked = run.whenComplete(() {
      _zoneResolve = null;
      _zoneResolvedAt = DateTime.now();
    });
    _zoneResolve = tracked;
    return tracked;
  }

  static const Duration _kZoneFresh = Duration(minutes: 5);

  Future<bool>? _zoneResolve;
  DateTime? _zoneResolvedAt;

  Future<bool> _detectZone({bool silent = false}) async {
    if (locating) return false;
    locating = true;
    locationError = null;
    locationPermissionDenied = false;
    locationServiceDisabled = false;
    if (!silent) notifyListeners();

    final result = await LocationService.instance.getCurrentPosition();
    locating = false;

    if (!result.success) {
      locationError = result.error;
      locationPermissionDenied = result.permissionDenied;
      locationServiceDisabled = result.serviceDisabled;
      if (!silent) notifyListeners();
      return false;
    }

    currentPoint = result.point;
    nearestZone = null;
    unawaited(_loadPlaceLabel(result.point!));
    final resolved = LocationService.instance.resolveZone(
      zones,
      result.point!,
    );

    if (resolved != null) {
      _applyZone(resolved, announce: !silent);
      return true;
    }

    zone = null;
    final nearest = LocationService.instance.nearestZone(zones, result.point!);
    nearestZone = nearest;
    locationError =
        'أنت خارج نطاق التوصيل حاليًا${nearest == null ? '' : ' — أقرب زون: ${nearest.name}'}. '
        'صوّت لمنطقتك وهنوصلها قريب.';
    notifyListeners();
    return false;
  }

  Future<void> _loadPlaceLabel(GeoPoint point) async {
    final name = await LocationService.instance.placeName(point);
    if (name == null || name.isEmpty) return;
    placeLabel = name;
    notifyListeners();
  }

  void _applyZone(Zone value, {bool announce = true}) {
    zone = value;
    final current = profile;
    if (current != null) {
      profile = current.copyWith(zoneId: value.id, zoneName: value.name);
      _persistProfile();
      _syncProfile();
    }
    address = address.copyWith(zoneName: value.name);
    unawaited(
      StorageService.write(_kAddress, jsonEncode(address.toJson())),
    );
    _persistZone();
    if (announce) {
      pushNotification(
        title: 'زونك اتحدد: ${value.name}',
        body: 'التوصيل متاح في منطقتك خلال ${value.etaMinutes} دقيقة.',
        kind: NotificationKind.zone,
      );
    }
    notifyListeners();
  }

  void selectZone(Zone value) {
    _applyZone(value);
    final current = profile;
    if (AppConfig.isDemo && current != null && current.points < 120) {
      profile = current.copyWith(points: current.points + 10);
      _persistProfile();
    }
    notifyListeners();
  }

  /// The server is the only authority on whether this customer already voted,
  /// and on which areas he asked for. Read whenever the zones arrive, so the
  /// state is never older than the list it is shown on.
  ///
  /// This is the half of the ghost-vote bug that the local purge cannot cover:
  /// a phone that voted from a good build and then reinstalled, or voted on a
  /// second device, has to see the server's answer, not its own memory.
  Future<void> syncZoneVotes() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || !supabase.hasSession) return;
    final votes = await supabase.select('zone_votes', columns: 'zone_id');
    final requests =
        await supabase.select('zone_requests', columns: 'name,landmark');
    votedZoneIds
      ..clear()
      ..addAll({
        for (final row in votes) row['zone_id']?.toString() ?? '',
      }..remove(''));
    _requestedAreas
      ..clear()
      ..addAll({
        for (final row in requests) (row['name']?.toString() ?? '').trim(),
      }..remove(''));
    _applyRequestedAreas(requests);
    notifyListeners();
  }

  /// A requested area is not a zone: it has no uuid to vote on and the shop has
  /// not opened it. It is drawn from its request row, with a stable id built
  /// from its name so a sync never leaves a duplicate behind.
  void _applyRequestedAreas(List<Map<String, dynamic>> rows) {
    zones.removeWhere((z) => z.id.startsWith('request-'));
    _customZones.removeWhere((z) => z.id.startsWith('request-'));
    for (final row in rows) {
      final name = (row['name']?.toString() ?? '').trim();
      if (name.isEmpty) continue;
      final landmark = (row['landmark']?.toString() ?? '').trim();
      final custom = Zone(
        id: 'request-$name',
        name: name,
        city: landmark.isEmpty ? 'منطقتك' : landmark,
        emoji: '📍',
        lat: currentPoint?.lat ?? 30.0444,
        lng: currentPoint?.lng ?? 31.2357,
        radiusKm: 3,
        votes: 1,
        isActive: false,
        etaMinutes: 45,
      );
      _customZones.add(custom);
      zones.add(custom);
      votedZoneIds.add(custom.id);
    }
  }

  /// Votes for a zone. The answer comes from the server: a vote that the server
  /// did not accept is never shown as a success, and a vote the server says
  /// already exists is recorded instead of being retried for ever.
  Future<ZoneVoteResult> voteZone(Zone value,
      {String? areaName, String? landmark}) async {
    if (votedZoneIds.contains(value.id)) {
      return ZoneVoteResult(
        ok: false,
        message: 'أنت صوّتت للمنطقة دي قبل كده 🙌',
        zone: value,
      );
    }

    final supabase = SupabaseService.instance;
    final online = supabase.isReady && supabase.hasSession;
    if (online) {
      final answer = await supabase.rpc('vote_zone', {'p_zone_id': value.id});
      final error = answer?['error']?.toString() ?? '';
      if (answer?['ok'] != true) {
        if (error == 'already_voted') {
          // The server holds a vote this phone did not know about. Take its
          // word and stop offering the button, instead of sending it again.
          votedZoneIds.add(value.id);
          notifyListeners();
          return ZoneVoteResult(
            ok: false,
            message: 'أنت صوّتت للمنطقة دي قبل كده 🙌',
            zone: value,
          );
        }
        return ZoneVoteResult(
          ok: false,
          message: 'ماعرفناش نسجل صوتك. اتأكد من النت وجرب تاني.',
          zone: value,
        );
      }
    }

    final index = zones.indexWhere((z) => z.id == value.id);
    final updated = value.copyWith(votes: value.votes + 1);
    if (index >= 0) {
      zones[index] = updated;
      _zoneVotes[value.id] = updated.votes;
    }
    votedZoneIds.add(value.id);
    pushNotification(
      title: 'شكرًا لتصويتك ❤️',
      body:
          'صوتك لمنطقة ${areaName ?? updated.name} وصلنا. أول ما الطلبات تزيد هنفتح فرع هناك.',
      kind: NotificationKind.zone,
    );
    notifyListeners();
    return ZoneVoteResult(
      ok: true,
      message: 'تم تسجيل صوتك لمنطقة ${areaName ?? updated.name}',
      zone: updated,
    );
  }

  /// Asks the shop to cover an area it does not deliver to yet. This is a
  /// request, not a vote: there is no zone row to vote on, so the server writes
  /// a zone_requests row and the merchant's stats screen shows it.
  Future<ZoneVoteResult> requestZone({
    required String name,
    required String landmark,
  }) async {
    final trimmed = name.trim();
    if (trimmed.length < 3) {
      return const ZoneVoteResult(
        ok: false,
        message: 'اكتب اسم المنطقة (٣ حروف على الأقل)',
      );
    }
    final existing = zones.where(
      (z) => z.name.trim() == trimmed,
    );
    if (existing.isNotEmpty) {
      final match = existing.first;
      // An area this customer already asked for is not a vote: saying «أنت
      // صوتّت للمنطقة دي قبل كده» about a request is what made the ghost look
      // alive on the home strip. His request is recorded; say that instead.
      if (match.id.startsWith('request-') || _requestedAreas.contains(trimmed)) {
        return ZoneVoteResult(
          ok: false,
          message: 'طلبك لمنطقة $trimmed مسجل عندنا، وهنبلغك أول ما التوصيل يفتح '
              'هناك.',
          zone: match,
        );
      }
      return voteZone(match);
    }

    final supabase = SupabaseService.instance;
    final online = supabase.isReady && supabase.hasSession;
    if (online) {
      final answer = await supabase.rpc('request_zone', {
        'p_name': trimmed,
        'p_landmark': landmark.trim(),
      });
      if (answer?['ok'] != true) {
        return ZoneVoteResult(
          ok: false,
          message: 'ماعرفناش نسجل طلبك. اتأكد من النت وجرب تاني.',
        );
      }
    }

    _requestedAreas.add(trimmed);
    final point = currentPoint ?? const GeoPoint(30.0444, 31.2357);
    final custom = Zone(
      id: 'request-$trimmed',
      name: trimmed,
      city: landmark.trim().isEmpty ? 'منطقتك' : landmark.trim(),
      emoji: '📍',
      lat: point.lat,
      lng: point.lng,
      radiusKm: 3,
      votes: 1,
      isActive: false,
      etaMinutes: 45,
    );
    if (!zones.any((z) => z.id == custom.id)) {
      _customZones.add(custom);
      zones.add(custom);
    }
    votedZoneIds.add(custom.id);

    pushNotification(
      title: 'طلب إضافة منطقة جديد 📍',
      body: 'سجلنا طلبك لمنطقة $trimmed. هنبلغك أول ما التوصيل يفتح هناك.',
      kind: NotificationKind.zone,
    );
    notifyListeners();
    return ZoneVoteResult(
      ok: true,
      message: 'تم تسجيل طلبك لمنطقة $trimmed',
      zone: custom,
    );
  }

  // ─────────────────────────────  Address  ─────────────────────────────

  /// An address saved before the placeholder was removed still carries the
  /// shop owner's name and a fake number. The app corrects it from the
  /// customer's own profile, so nobody has to retype an address he already has.
  void healAddressContacts() {
    final me = profile;
    if (me == null) return;
    bool bad(String receiver, String phone) =>
        receiver.trim().isEmpty ||
        receiver.trim() == 'عثمان محمد' ||
        !isUsablePhone(phone);
    String fixedName(String receiver) =>
        receiver.trim().isEmpty || receiver.trim() == 'عثمان محمد'
            ? me.name
            : receiver;
    var changed = false;
    for (var i = 0; i < savedAddresses.length; i++) {
      final entry = savedAddresses[i];
      if (!bad(entry.receiver, entry.phone)) continue;
      savedAddresses[i] = entry.copyWith(
        receiver: fixedName(entry.receiver),
        phone: isUsablePhone(entry.phone) ? entry.phone : me.phone,
      );
      changed = true;
    }
    if (bad(address.receiver, address.phone)) {
      address = address.copyWith(
        receiver: fixedName(address.receiver),
        phone: isUsablePhone(address.phone) ? address.phone : me.phone,
      );
      changed = true;
    }
    if (!changed) return;
    _persistAddressBook();
    unawaited(_pushAddressBook());
    notifyListeners();
  }

  void updateAddress(Address value) {
    final resolved = LocationService.instance
        .resolveZone(zones, GeoPoint(value.lat, value.lng));
    final saved = value.copyWith(
        id: value.id.isEmpty ? newId() : value.id,
        zoneName: resolved?.name ?? value.zoneName);
    address = saved;
    final i = savedAddresses.indexWhere((a) => a.id == saved.id);
    if (i < 0) {
      savedAddresses.add(saved);
    } else {
      savedAddresses[i] = saved;
    }
    if (resolved != null) _applyZone(resolved, announce: false);
    unawaited(StorageService.write(_kAddress, jsonEncode(address.toJson())));
    _persistAddressBook();
    unawaited(_pushAddressBook());
    notifyListeners();
  }

  bool chooseSavedAddress(Address value) {
    if (!value.hasPin) return false;
    final resolved = LocationService.instance
        .resolveZone(zones, GeoPoint(value.lat, value.lng));
    if (resolved == null) return false;
    address = value.copyWith(zoneName: resolved.name);
    _applyZone(resolved, announce: false);
    unawaited(StorageService.write(_kAddress, jsonEncode(address.toJson())));
    // The address in use is part of what the account remembers.
    unawaited(_pushAddressBook());
    notifyListeners();
    return true;
  }

  void deleteSavedAddress(String id) {
    savedAddresses.removeWhere((a) => a.id == id);
    if (address.id == id) {
      address = demoAddress.copyWith(id: '', hasPin: false);
      unawaited(StorageService.write(_kAddress, jsonEncode(address.toJson())));
    }
    _persistAddressBook();
    unawaited(_pushAddressBook());
    notifyListeners();
  }

  // ─────────────────────────────  Orders & payment  ─────────────────────────────

  /// Pays an order from the customer's Osman Pay balance.
  ///
  /// The money is already with us, so there is no gateway to ask: one server
  /// function locks the balance, takes the total and marks the order paid, all
  /// in one transaction. A refusal (a balance that moved under the customer,
  /// an order that is already paid) comes back as the payment's error, and the
  /// caller cancels the row exactly as it does for a card that was declined.
  Future<PaymentAuthorization> _payFromOsmanWallet(Order order) async {
    final supabase = SupabaseService.instance;
    if (AppConfig.isDemo) {
      return const PaymentAuthorization(
        ok: true,
        state: PaymentState.captured,
        simulated: true,
      );
    }
    if (!supabase.isReady || supabase.userId == null) {
      return const PaymentAuthorization(
        ok: false,
        state: PaymentState.failed,
        error: 'المحفظة محتاجة نت عشان تتخصم. جرّب تاني بعد ما النت يرجع.',
      );
    }
    final reply = await supabase.rpc('pay_order_with_wallet', {
      'p_order': order.id,
      // The same id on a retry means the function answers with what the first
      // call did instead of taking the money twice.
      'p_request_id': 'pay:${order.id}',
    });
    final ok = reply != null && reply['ok'] == true;
    if (!ok) {
      final said = reply?['error']?.toString();
      final balance = (reply?['balance_egp'] as num?)?.toDouble();
      final total = (reply?['total'] as num?)?.toDouble();
      final String message;
      if (said == 'الرصيد مش كافي' && balance != null && total != null) {
        message = 'رصيد المحفظة ${balance.toStringAsFixed(0)} جنيه ومش كافي '
            'لطلب ${total.toStringAsFixed(0)} جنيه.';
      } else {
        message = (said != null && said.trim().isNotEmpty)
            ? said
            : 'مش قادرين نخصم من المحفظة دلوقتي. جرّب تاني.';
      }
      return PaymentAuthorization(
        ok: false,
        state: PaymentState.failed,
        error: message,
      );
    }
    // The function answers with the balance it left, so the app never works
    // the new number out for itself.
    final left = (reply['balance_egp'] as num?)?.toDouble();
    final me = profile;
    if (left != null && me != null) {
      profile = me.copyWith(walletBalance: left);
      notifyListeners();
    }
    return PaymentAuthorization(
      ok: true,
      state: PaymentState.captured,
      reference: 'osmanpay:${order.id}',
    );
  }

  Future<Order?> placeOrder({
    required PaymentMethod method,
    required String note,
    required int etaMinutes,
  }) async {
    if (!AppConfig.isDemo &&
        (!address.hasPin ||
            LocationService.instance
                    .resolveZone(zones, GeoPoint(address.lat, address.lng)) ==
                null)) {
      paymentError = 'اختار عنوان محفوظ وحدد نقطة داخل نطاق التوصيل';
      notifyListeners();
      return null;
    }
    if (cart.isEmpty) {
      paymentError = 'السلة فاضية';
      notifyListeners();
      return null;
    }
    // A mobile wallet cannot take money yet, so an order on it would sit
    // there unpaid and still reach the market. Stop it before the row is
    // written, and say plainly what to do instead.
    if (method == PaymentMethod.wallet && !AppConfig.mobileWalletLive) {
      paymentError =
          'الدفع بالمحفظة مش متاح حالياً. اختار طريقة تانية — الدفع عند '
          'الاستلام أو بطاقة بنكية.';
      notifyListeners();
      return null;
    }
    // The shop's minimum order, read from the server: the customer is told how
    // much is missing instead of being left to guess.
    if (minOrderEgp > 0 && subtotal < minOrderEgp) {
      final short = (minOrderEgp - subtotal).toStringAsFixed(0);
      paymentError =
          'الحد الأدنى للطلب ${minOrderEgp.toStringAsFixed(0)} ج.م — ناقصك $short ج.م';
      notifyListeners();
      return null;
    }
    // Cash on delivery is not offered while the shop is closed: the server
    // refuses it too, so a direct API call cannot slip through.
    if (!storeOpen && method == PaymentMethod.cash) {
      paymentError =
          'المحل مقفول دلوقتي — الدفع عند الاستلام مش متاح. اختار بطاقة أو محفظة.';
      notifyListeners();
      return null;
    }
    paymentError = null;
    // Never charge a price the site no longer has: re-read every line at the
    // moment the order is placed, whatever the caller checked before.
    final moved = await recheckCartPrices();
    if (moved.isNotEmpty) {
      paymentError =
          'الأسعار اتغيرت على موقع الماركت. راجع السلة ووافق على السعر الجديد.';
      notifyListeners();
      return null;
    }
    // The shelf holds less than this cart asks for: stop, and say the number.
    // The lines were already cut back to what is there, so a second tap goes
    // through at the honest quantity.
    if (cartStockCuts.isNotEmpty) {
      final cut = cartStockCuts.first;
      final available = cut.weighed
          ? weightLabel(cut.available)
          : '${cut.available.toStringAsFixed(0)}';
      paymentError = '«${cut.name}» متوفر $available بس. راجع الكمية في السلة.';
      notifyListeners();
      return null;
    }
    final orderId = newUuid();
    final code = newOrderCode(++_orderSequence);
    final orderSubtotal = subtotal;
    final orderDiscount = discount;
    final orderDelivery = deliveryFee;
    final orderVat = vatAmount;
    final orderVatAdded = vatAdded;
    paymentMethodInView = method;
    final orderTotal = total;
    final lines = cart
        .map((line) => CartLine(product: line.product, quantity: line.quantity))
        .toList();

    // A promo code can only be priced by the server: the trigger on orders
    // checks it and writes the discount itself. So an order carrying a code is
    // created first, the row tells us the money, and only then is the payment
    // authorized for that amount. A code the server refuses stops the order
    // here, with the customer's cart still in front of them.
    final promo = AppConfig.isDemo ? null : _promoCode;
    final supabase = SupabaseService.instance;
    if (promo != null && (!supabase.isReady || supabase.userId == null)) {
      paymentError =
          'كود الخصم محتاج نت عشان يتأكد. شيل الكود أو جرّب تاني بعد '
          'ما النت يرجع.';
      notifyListeners();
      return null;
    }

    // The order carries the customer's own name and number. An address saved
    // before this was fixed, or a fresh form left blank, gets them from the
    // signed-in profile here rather than sending a blank or a placeholder to
    // the market and the driver.
    var orderAddress = address;
    final me = profile;
    if (me != null) {
      final receiver = orderAddress.receiver.trim();
      final phoneOk = isUsablePhone(orderAddress.phone);
      if (receiver.isEmpty || !phoneOk) {
        orderAddress = orderAddress.copyWith(
          receiver: receiver.isEmpty ? me.name : orderAddress.receiver,
          phone: phoneOk ? orderAddress.phone : me.phone,
        );
        address = orderAddress;
        _persistAddressBook();
        unawaited(_pushAddressBook());
      }
    }

    var order = Order(
      id: orderId,
      code: code,
      lines: lines,
      subtotal: orderSubtotal,
      vatAmount: orderVat,
      vatAdded: orderVatAdded,
      deliveryFee: orderDelivery,
      discount: orderDiscount,
      total: orderTotal,
      tipEgp: tipEgp,
      paymentFeeEgp: feeFor(method),
      paymentMethod: method,
      paymentState: PaymentState.none,
      // A card order is not a live order yet: the market must not see it until
      // the gateway confirms the money, so it sits in its own state until then.
      status: method == PaymentMethod.cash
          ? OrderStatus.awaitingMerchant
          : OrderStatus.awaitingPayment,
      createdAt: DateTime.now(),
      address: orderAddress,
      zoneName: zone?.name ?? address.zoneName,
      etaMinutes: etaMinutes,
      promoCode: _promoCode,
      note: note,
    );

    var rowLanded = false;
    if (promo != null) {
      await _syncOrder(order, allowInsert: true);
      // A refusal from the code trigger and a failure to write the lines both
      // come back as false, so ask the server which one happened: a row that
      // exists means the code was accepted and only the lines are behind.
      final row = await supabase.select(
        'orders',
        eqColumn: 'id',
        eqValue: order.id,
        limit: 1,
      );
      if (row.isEmpty) {
        _unsentOrderIds.remove(order.id);
        final refusal = supabase.lastServerMessage;
        paymentError = (refusal != null && refusal.trim().isNotEmpty)
            ? refusal
            : 'مقدرناش نتأكد من كود الخصم. شيل الكود أو جرّب تاني.';
        notifyListeners();
        return null;
      }
      rowLanded = true;
      // What the server decided: the discount and the total it wrote, not
      // anything we calculated.
      final served = row.first;
      order = order.copyWith(
        subtotal: (served['subtotal'] as num?)?.toDouble(),
        vatAmount: (served['vat_amount'] as num?)?.toDouble(),
        vatAdded: (served['vat_added'] as num?)?.toDouble(),
        deliveryFee: (served['delivery_fee'] as num?)?.toDouble(),
        discount: (served['discount'] as num?)?.toDouble(),
        total: (served['total'] as num?)?.toDouble(),
        promoCode: served['promo_code']?.toString(),
      );
    }

    // An online order has to exist on the server before a gateway is asked for
    // a payment page: the server prices it, and PayMob's webhook finds it again
    // by its own id. A card order the customer never pays is cancelled below.
    if (!AppConfig.isDemo && method != PaymentMethod.cash && !rowLanded) {
      rowLanded = await _syncOrder(order, rejectable: true, allowInsert: true);
      if (!rowLanded) {
        final detail = SupabaseService.instance.lastServerMessage ??
            SupabaseService.instance.lastError;
        paymentError = (detail != null && detail.trim().isNotEmpty)
            ? 'الطلب ماسجلش على السيرفر: $detail — السلة زي ما هي، جرّب تاني.'
            : 'الطلب ماسجلش على السيرفر. السلة زي ما هي، جرّب تاني.';
        notifyListeners();
        return null;
      }
    }

    // An online payment asks the server what to do. The server holds the
    // switch (public.payment_settings): with PayMob's keys installed it returns
    // PayMob's hosted checkout page, and without them it says the payment is
    // simulated, exactly the behaviour the store had before the gateway
    // existed. The app never decides that on its own, and the order records
    // which one happened in is_test_payment.
    // Cash on delivery is untouched: a captain still collects it at the door.
    // Demo builds keep their own simulated gateway.
    final PaymentAuthorization authorization =
        method == PaymentMethod.osmanPay
            ? await _payFromOsmanWallet(order)
            : await PaymentService.instance.authorize(
                orderId: orderId,
                amount: order.total,
                method: method,
                customerPhone: profile?.phone,
              );
    if (!authorization.ok) {
      if (rowLanded) {
        // The row exists and the customer is not paying for it: cancel it so
        // the market never sees a live order nobody is going to receive.
        final cancelled = order.copyWith(
          status: OrderStatus.cancelled,
          paymentState: PaymentState.none,
        );
        unawaited(_syncOrder(cancelled));
      }
      paymentError = authorization.error;
      notifyListeners();
      return null;
    }
    order = order.copyWith(
      paymentState: authorization.state,
      isTestPayment: authorization.simulated,
      paymentReference: authorization.reference,
      fawryCode: authorization.fawryCode,
      paymentPageUrl: authorization.paymentPageUrl,
    );
    // A hosted page means the customer still has to pay, so the order keeps
    // waiting for the webhook; a simulated payment is already paid and goes to
    // the market now. refreshOrderFromServer follows the webhook either way.
    order = order.copyWith(
      status: cardOrderStatusAfterAuthorize(
        current: order.status,
        paymentState: order.paymentState,
        paymentPageUrl: authorization.paymentPageUrl,
        simulated: authorization.simulated,
      ),
    );
    if (rowLanded && order.paymentState != PaymentState.none) {
      // The row was created before the payment step, so the hold has to be
      // recorded on it too.
      unawaited(supabase.update(
        'orders',
        {
          'payment_state': order.paymentState.name,
          'payment_reference': order.paymentReference,
          'is_test_payment': order.isTestPayment,
        },
        eqColumn: 'id',
        eqValue: order.id,
      ));
    }

    // The order counts only once the server has it. Until then the cart stays
    // exactly as it was, so a failed write costs him a retry and nothing else.
    // The demo build has no server, so there the order is accepted locally.
    final accepted = AppConfig.isDemo
        ? true
        : rowLanded
            ? true
            : await _syncOrder(order, rejectable: true, allowInsert: true);
    if (!AppConfig.isDemo) unawaited(_verifySplitPlan(order));
    if (!accepted) {
      final detail = SupabaseService.instance.lastServerMessage ??
          SupabaseService.instance.lastError;
      paymentError = (detail != null && detail.trim().isNotEmpty)
          ? 'الطلب ماسجلش على السيرفر: $detail — السلة زي ما هي، جرّب تاني.'
          : 'الطلب ماسجلش على السيرفر. السلة زي ما هي، جرّب تاني.';
      notifyListeners();
      return null;
    }

    orders.insert(0, order);
    cart.clear();
    _promoCode = null;
    _promoRate = 0;
    unawaited(StorageService.remove(_kPromo));
    _persistCart();
    _persistOrders();
    notifyListeners();

    pushNotification(
      title: method == PaymentMethod.cash
          ? 'تم استلام طلبك ${order.code}'
          : PaymentCopy.orderedTitle(money(order.total)),
      body: method == PaymentMethod.cash
          ? 'طلبك مستني تأكيد المتجر. جهّز ${money(order.total)} كاش للمندوب.'
          : PaymentCopy.orderedBody(money(order.total), method.label),
      kind: method == PaymentMethod.cash
          ? NotificationKind.order
          : NotificationKind.payment,
      orderId: order.id,
      showSystem: true,
    );
    if (order.fawryCode != null) {
      pushNotification(
        title: 'كود فوري: ${order.fawryCode}',
        body: 'افتح كود فوري وادفع ${money(order.total)} خلال 20 دقيقة.',
        kind: NotificationKind.payment,
        orderId: order.id,
      );
    }
    return order;
  }

  Future<Order?> confirmMerchant(String orderId) async {
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index < 0) return null;
    final order = orders[index];
    if (order.status != OrderStatus.awaitingMerchant) return order;

    var paymentState = order.paymentState;
    DateTime? capturedAt;
    if (order.paymentState == PaymentState.authorized) {
      // A test order has no gateway behind it, so there is nothing to capture:
      // the hold simply becomes the payment at the same moment a real one
      // would have been taken.
      if (!order.isTestPayment) {
        final capture = await PaymentService.instance.capture(
          orderId: order.id,
          reference: order.paymentReference,
          amount: order.total,
        );
        if (!capture.ok) {
          paymentError = capture.error;
          notifyListeners();
          return null;
        }
      }
      paymentState = PaymentState.captured;
      capturedAt = DateTime.now();
    }

    final updated = order.copyWith(
      status: OrderStatus.confirmed,
      paymentState: paymentState,
      merchantConfirmed: true,
      capturedAt: capturedAt,
      etaMinutes: math.max(8, order.etaMinutes - 5),
    );
    orders[index] = updated;
    _persistOrders();
    notifyListeners();

    pushNotification(
      title: 'المتجر أكد طلبك ✅',
      body: paymentState == PaymentState.captured
          ? 'تم خصم ${money(updated.total)} بعد تأكيد المتجر. طلبك جاري التجهيز.'
          : paymentState == PaymentState.cashOnDelivery
              ? 'طلبك ${updated.code} جاري التجهيز. جهّز ${money(updated.total)} كاش.'
              : 'طلبك ${updated.code} جاري التجهيز.',
      kind: NotificationKind.order,
      orderId: updated.id,
    );
    if (paymentState == PaymentState.captured) {
      pushNotification(
        title: 'تم تأكيد الدفع 💳',
        body: 'خصمنا ${money(updated.total)} بعد موافقة المتجر. شكرًا لثقتك.',
        kind: NotificationKind.payment,
        orderId: updated.id,
      );
    }
    unawaited(_syncOrder(updated));
    return updated;
  }

  Future<Order?> advanceOrder(String orderId) async {
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index < 0) return null;
    final order = orders[index];
    final next = switch (order.status) {
      OrderStatus.awaitingPayment => OrderStatus.awaitingPayment,
      OrderStatus.awaitingMerchant => OrderStatus.awaitingMerchant,
      OrderStatus.confirmed => OrderStatus.preparing,
      OrderStatus.preparing => OrderStatus.onTheWay,
      OrderStatus.onTheWay => OrderStatus.delivered,
      OrderStatus.delivered => OrderStatus.delivered,
      OrderStatus.cancelled => OrderStatus.cancelled,
    };
    if (next == order.status) return order;

    var updated = order.copyWith(status: next);
    if (next == OrderStatus.delivered) {
      final current = profile;
      if (current != null) {
        profile = current.copyWith(
          points: current.points + (order.total / 10).round(),
        );
        _persistProfile();
      }
      updated = updated.copyWith(paymentState: PaymentState.captured);
    }
    orders[index] = updated;
    _persistOrders();
    notifyListeners();

    pushNotification(
      title: next.label,
      body: next.hint,
      kind: NotificationKind.order,
      orderId: updated.id,
    );
    unawaited(_syncOrder(updated));
    return updated;
  }

  Future<Order?> cancelOrder(String orderId) async {
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index < 0) return null;
    final order = orders[index];
    if (order.status == OrderStatus.delivered ||
        order.status == OrderStatus.cancelled) {
      return order;
    }
    var paymentState = order.paymentState;
    var refunded = 0.0;
    if (order.paymentMethod.isOnline &&
        order.paymentState == PaymentState.captured) {
      // The card was charged when the order was placed, so cancelling means
      // the money goes back — and only the server may move it. If the refund
      // fails the order stays exactly as it is: a paid order is never
      // cancelled quietly with the customer's money still with us.
      final result = await PaymentService.instance.cancelPaidOrder(order.id);
      if (!result.ok) {
        paymentError =
            result.error ?? 'مقدرناش نرجّع المبلغ، فمش هنلغي الطلب دلوقتي.';
        notifyListeners();
        return null;
      }
      refunded = result.refunded;
      paymentState = result.voided || refunded >= order.chargedAmount - 0.01
          ? PaymentState.refunded
          : order.paymentState;
    } else if (order.paymentState == PaymentState.authorized) {
      await PaymentService.instance.voidHold(
        reference: order.paymentReference,
      );
      paymentState = PaymentState.refunded;
    }
    final updated = order.copyWith(
      status: OrderStatus.cancelled,
      paymentState: paymentState,
      refundedAmount: order.refundedAmount + refunded,
    );
    orders[index] = updated;
    _persistOrders();
    notifyListeners();
    pushNotification(
      title: 'تم إلغاء الطلب',
      body: refunded > 0
          ? 'اتلغى الطلب ورجعلك ${money(refunded)} على الكارت. '
              'البنك بياخد عادةً من ٥ لـ ٧ أيام عمل.'
          : order.paymentMethod.isOnline &&
                  order.paymentState == PaymentState.authorized
              ? 'تم تحرير المبلغ المحجوز ${money(order.total)} ولن يتم خصمه.'
              : 'تم إلغاء الطلب ${order.code}.',
      kind: NotificationKind.order,
      orderId: order.id,
    );
    unawaited(_syncOrder(updated));
    return updated;
  }

  /// Realtime: server notification rows become local notifications, and
  /// order-linked ones trigger a fresh pull of that order (substitution
  /// offers, capture confirmations...).
  void _subscribeServerNotifications() {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || supabase.userId == null) return;
    unawaited(_loadPointsAwards());
    _serverNotificationsChannel ??= supabase.listenToNotifications((row) {
      final kindName = row['kind'] as String? ?? 'order';
      final kind = NotificationKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => NotificationKind.order,
      );
      final orderId = row['order_id'] as String?;
      final awarded = (row['points_awarded'] as num?)?.toInt();
      pushNotification(
        title: row['title'] as String? ?? 'عثمان ماركت',
        body: row['body'] as String? ?? '',
        kind: kind,
        orderId: orderId,
        pointsAwarded: awarded,
        pointsTotal: (row['points_total'] as num?)?.toInt(),
        // A notification the shop wrote itself says where it opens. The row
        // carries it, so the tap can go there instead of the home screen.
        destinationKind: row['destination_kind'] as String?,
        destinationId: row['destination_id'] as String?,
        // Points land as a card inside the app while it is open; the system
        // notification is the server's push, for a phone that is closed.
        showSystem: awarded == null,
        persistServer: false,
      );
      if (orderId != null) unawaited(refreshOrderFromServer(orderId));
    });
  }

  /// Points given while the phone was closed. The realtime channel only hears
  /// what arrives after it opens, so the card waiting on the next open is read
  /// from the rows the counter wrote, and one the customer already dismissed
  /// stays dismissed.
  Future<void> _loadPointsAwards() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || supabase.userId == null) return;
    final rows = await supabase.selectOrNull(
      'notifications',
      eqColumn: 'user_id',
      eqValue: supabase.userId,
      notNullColumn: 'points_awarded',
      orderBy: 'created_at',
      ascending: false,
      limit: 10,
    );
    if (rows == null || rows.isEmpty) return;
    var changed = false;
    for (final row in rows.reversed) {
      final id = row['id']?.toString() ?? '';
      if (id.isEmpty || row['read'] == true) continue;
      if (notifications.any((n) => n.id == id)) continue;
      notifications.insert(
        0,
        AppNotification(
          id: id,
          title: row['title']?.toString() ?? '',
          body: row['body']?.toString() ?? '',
          createdAt:
              DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
                  DateTime.now(),
          kind: NotificationKind.account,
          destinationKind: row['destination_kind']?.toString(),
          pointsAwarded: (row['points_awarded'] as num?)?.toInt(),
          pointsTotal: (row['points_total'] as num?)?.toInt(),
        ),
      );
      changed = true;
    }
    if (!changed) return;
    _persistNotifications();
    notifyListeners();
  }

  /// Pulls one order (with its lines, including substitution state) from the
  /// server and replaces the local copy. Safe to call anytime; no-ops when
  /// offline or the order isn't on the server yet.
  /// Waits for PayMob's webhook to settle a card order, refreshing the order
  /// from the server every few seconds. Returns the state the server reports
  /// when it stops waiting; a timeout is not an error — the webhook may still
  /// land, and the order screen reads the truth from the server anyway.
  Future<PaymentState> awaitPayment(
    String orderId, {
    Duration timeout = const Duration(seconds: 90),
  }) async {
    final deadline = DateTime.now().add(timeout);
    var state = PaymentState.none;
    while (DateTime.now().isBefore(deadline)) {
      await refreshOrderFromServer(orderId);
      final index = orders.indexWhere((order) => order.id == orderId);
      if (index >= 0) {
        state = orders[index].paymentState;
        if (state == PaymentState.captured ||
            state == PaymentState.refunded ||
            state == PaymentState.failed) {
          return state;
        }
      }
      await Future<void>.delayed(const Duration(seconds: 3));
    }
    return state;
  }

  Future<void> refreshOrderFromServer(String orderId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final rows = await supabase.select(
      'orders',
      eqColumn: 'id',
      eqValue: orderId,
      limit: 1,
    );
    if (rows.isEmpty) return;
    // The server has this order, so it is not unsent, whatever the local
    // queue said before.
    _markSynced(orderId);
    if (syncError != null) syncError = null;
    final row = Map<String, dynamic>.from(rows.first);
    final lineRows = await supabase.select(
      'order_lines',
      eqColumn: 'order_id',
      eqValue: orderId,
      limit: 100,
    );
    row['lines'] = lineRows;
    row['zone'] = row['zone_name'];
    final refreshed = Order.fromJson(row, products);
    if (refreshed.status == OrderStatus.delivered)
      unawaited(refreshServerProfile());
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index < 0) return;
    orders[index] = refreshed;
    _persistOrders();
    notifyListeners();
  }

  /// Customer answer to a substitution offer. The server swaps or removes the
  /// line, recomputes totals, and cancels + refunds when nothing remains.
  Future<bool> respondSubstitution(
    Order order,
    CartLine line,
    bool accept, {
    int optionIndex = 0,
  }) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || line.lineId.isEmpty) return false;
    final response = await supabase.invoke('respond-substitution', {
      'order_id': order.id,
      'line_id': line.lineId,
      'accept': accept,
      if (accept) 'option_index': optionIndex,
    });
    if (response == null) {
      paymentError = supabase.lastError ?? 'تعذر إرسال ردك — جرّب تاني';
      notifyListeners();
      return false;
    }

    final index = orders.indexWhere((o) => o.id == order.id);
    if (index >= 0) {
      final current = orders[index];
      final lines = List<CartLine>.of(current.lines);
      final lineIndex = lines.indexWhere((l) => l.lineId == line.lineId);
      if (lineIndex >= 0) {
        lines[lineIndex].lineStatus = accept ? 'substituted' : 'removed';
      }
      final cancelled = response['order_cancelled'] == true;
      orders[index] = current.copyWith(
        lines: lines,
        subtotal: (response['subtotal'] as num?)?.toDouble(),
        total: (response['total'] as num?)?.toDouble(),
        status: cancelled ? OrderStatus.cancelled : current.status,
        paymentState:
            cancelled && current.paymentState == PaymentState.authorized
                ? PaymentState.refunded
                : current.paymentState,
      );
      _persistOrders();
      notifyListeners();
    }
    // Authoritative state (swapped product, prices) comes from the server.
    unawaited(refreshOrderFromServer(order.id));
    return true;
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _promoPreviewTimer?.cancel();
    _offlineRetryTimer?.cancel();
    final channel = _serverNotificationsChannel;
    _serverNotificationsChannel = null;
    final client = SupabaseService.instance.client;
    if (channel != null && client != null) {
      unawaited(client.removeChannel(channel));
    }
    super.dispose();
  }

  void reorder(Order order) {
    for (final line in order.lines) {
      addToCart(line.product,
          quantity: line.quantity, requested: line.requestedQuantity);
    }
  }

  /// The most recent delivered order that contained this product, used to tie
  /// a product review to the order it came from.
  String? lastDeliveredOrderIdFor(String productId) {
    for (final order in orders) {
      if (order.status != OrderStatus.delivered) continue;
      if (order.lines.any((line) => line.product.id == productId)) {
        return order.id;
      }
    }
    return null;
  }

  Order? orderById(String? id) {
    if (id == null) return null;
    for (final order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  List<Order> get activeOrders => orders
      .where(
        (order) =>
            !_unsentOrderIds.contains(order.id) &&
            order.status != OrderStatus.delivered &&
            order.status != OrderStatus.cancelled,
      )
      .toList();

  List<Order> get pastOrders => orders
      .where(
        (order) =>
            !_unsentOrderIds.contains(order.id) &&
            (order.status == OrderStatus.delivered ||
                order.status == OrderStatus.cancelled),
      )
      .toList();

  /// The market's own plan for an order that now exists. The customer already
  /// paid the estimated total, so a disagreement is never applied silently: it
  /// is recorded and reported, because the number he agreed to is the number.
  String? splitPlanMismatch;

  Future<void> _verifySplitPlan(Order order) async {
    final settings = _splitSettings;
    if (settings == null || !settings.enabled) return;
    final plan = await SplitService.plan(order.id, settings.defaultVehicle);
    if (plan == null) {
      splitPlanMismatch =
          'plan_order_split failed: ${SplitService.lastProblem}';
      notifyListeners();
      return;
    }
    final estimated = SplitService.driversNeeded(
        SplitService.gramsFor(order.lines, _categoryWeights),
        settings.capacityForDefault);
    if (plan.driversNeeded != estimated) {
      splitPlanMismatch = 'order ${order.code}: the market plans '
          '${plan.driversNeeded} drivers, the app charged $estimated '
          '(${plan.totalGrams}g at ${plan.capacityGrams}g)';
      // The merchant reads the order chat, so the difference is written there
      // rather than left in this app's own log for the shop to absorb.
      final supabase = SupabaseService.instance;
      if (supabase.isReady && supabase.userId != null) {
        unawaited(supabase.insert('order_messages', {
          'order_id': order.id,
          'sender_id': supabase.userId,
          'sender_role': 'customer',
          // A note for the shop, not for the customer: the customer's chat
          // hides this kind, so a difference he cannot act on never becomes
          // his problem.
          'kind': 'split_check',
          'body': SplitService.describeMismatch(
            estimatedDrivers: estimated,
            plan: plan,
          ),
        }));
      }
      notifyListeners();
      return;
    }
    splitPlanMismatch = null;
  }

  double get totalSaved => orders.fold(0, (sum, order) => sum + order.discount);

  /// Pushes every locally active order to the server (boot + retry path).
  Future<void> syncOrdersToServer() async {
    if (!SupabaseService.instance.isReady) return;
    for (final order in List.of(orders)) {
      // Only what this phone still owes the server. _unsentOrderIds is filled
      // when a write fails and cleared when one lands, so everything else here
      // has already been written and belongs to the server. Pushing it again
      // is what put deleted orders back into the database.
      if (!_unsentOrderIds.contains(order.id)) continue;
      if (order.status == OrderStatus.delivered ||
          order.status == OrderStatus.cancelled) {
        // Nothing to push, but a mark left over from before the order
        // finished must not survive it.
        if (_unsentOrderIds.contains(order.id) &&
            await _serverHasOrder(order.id)) {
          _markSynced(order.id);
        }
        continue;
      }
      // Only an order this device marked unsent is ever written from here. One
      // that was written before is the server's now; re-writing it on launch
      // would bring back an order that was deleted or cancelled there.
      if (!_unsentOrderIds.contains(order.id)) continue;
      await _syncOrder(order);
    }
  }

  /// Syncs one order. Returns false — loudly — when the server rejects it:
  /// [syncError] is set for the UI and a system notification is shown.
  Future<bool> _syncOrder(Order order,
      {bool rejectable = false, bool allowInsert = false}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || supabase.userId == null) return false;
    if (!isUuid(order.id)) {
      // Pre-UUID local ids can't be stored in orders.id (uuid PK). Only
      // affects orders created before this fix.
      debugPrint('Skipping server sync for legacy order id ${order.id}');
      return false;
    }

    // Once the order exists on the server, the server owns its status,
    // totals and lines (substitutions, capture). Pushing local copies of
    // those would wipe substitution offers and recomputed totals, so an
    // existing order only receives customer-owned field updates — plus a
    // customer-initiated cancellation.
    final existing = await supabase.select(
      'orders',
      eqColumn: 'id',
      eqValue: order.id,
      limit: 1,
    );
    final serverManaged = existing.isNotEmpty;
    final markedUnsent = _unsentOrderIds.contains(order.id);
    if (!serverManaged &&
        !mayCreateOnServer(creating: allowInsert, markedUnsent: markedUnsent)) {
      // The server does not have it and nothing says this device owes it a
      // first write: it was deleted there. Do not bring it back.
      debugPrint('Order ${order.code} is not on the server and is not queued; '
          'not re-creating it.');
      return false;
    }

    // A row this account cannot see, for an order this phone already sent, is
    // an order the shop deleted. It is not inserted again: the tombstone would
    // refuse it and the customer would be left retrying an order that can
    // never come back. He is told once, and the local copy goes.
    if (!serverManaged && !allowInsert) {
      orders.removeWhere((local) => local.id == order.id);
      _markSynced(order.id);
      _persistOrders();
      if (syncError != null) syncError = null;
      unawaited(
        NotificationService.instance.show(
          id: order.id.hashCode & 0x7fffffff,
          title: 'الطلب اتشال من المتجر',
          body: 'طلبك ${order.code} مبقاش موجود في المتجر.',
        ),
      );
      notifyListeners();
      debugPrint(
          'Order ${order.code} is gone from the server; dropped locally.');
      return false;
    }

    // No created_at here: the column defaults to now() on the server. A device
    // clock sent to the server is read as UTC, which put every order two hours
    // into the future in Cairo.
    final payload = customerOrderPayload(order, includePromo: !serverManaged);

    var ok = false;
    if (!serverManaged) {
      // First write: the whole row at once, money columns included, so every
      // NOT NULL column is satisfied.
      payload.addAll(
        customerOrderInsertFields(order, supabase.userId ?? ''),
      );
      ok = await supabase.upsert('orders', payload);
    } else {
      if (order.status == OrderStatus.cancelled &&
          existing.first['status'] != 'cancelled') {
        payload['status'] = order.status.name;
        payload['payment_state'] = order.paymentState.name;
      }
      // A PATCH, not an upsert: orders.subtotal and orders.total are NOT NULL
      // with no default, and a partial upsert still builds a full INSERT row,
      // so it failed with 23502 on every re-sync of an order that exists.
      ok = await supabase.update(
        'orders',
        payload,
        eqColumn: 'id',
        eqValue: order.id,
      );
    }

    // Lines are written once, at first sync; after that the server owns them
    // (substitution status, swaps, removals). An order whose row landed but
    // whose lines never did is healed here instead of staying empty forever.
    if (ok) {
      var needsLines = !serverManaged;
      if (serverManaged &&
          order.lines.isNotEmpty &&
          mayRewriteLines(creating: allowInsert, markedUnsent: markedUnsent)) {
        final lineRows = await supabase.select(
          'order_lines',
          columns: 'id',
          eqColumn: 'order_id',
          eqValue: order.id,
          limit: 1,
        );
        needsLines = lineRows.isEmpty;
      }
      if (needsLines) {
        ok = await supabase.deleteRows(
          'order_lines',
          eqColumn: 'order_id',
          eqValue: order.id,
        );
        if (ok) {
          // The table keeps one line per product per order
          // (order_lines_order_product_idx), so the same product twice is
          // refused and would take the whole order with it. Merge first, then
          // write, so the quantity the customer sees is the quantity stored.
          final merged = <String, CartLine>{};
          for (final line in order.lines) {
            final id = line.product.id;
            final existing = merged[id];
            merged[id] = existing == null
                ? line
                : CartLine(
                    product: existing.product,
                    quantity: existing.quantity + line.quantity,
                  );
          }
          for (final line in merged.values) {
            ok = await supabase.insert('order_lines', {
              'order_id': order.id,
              'product_id': line.product.id,
              'product_name': line.product.name,
              'image_url': line.product.imageUrl,
              'barcode': line.product.barcode,
              'vat_percent': line.product.vatPercent,
              'vat_included': line.product.vatIncluded,
              'emoji': line.product.emoji,
              'unit': line.product.unit,
              'unit_qty': line.quantity,
              'price': line.price,
              // What it cost before the shop's discount, so the invoice keeps
              // showing the saving even after the catalogue price moves.
              'list_price': line.product.compareAtPrice,
              'quantity': line.product.piecesPerUnit > 1
                  ? line.quantity * line.product.piecesPerUnit
                  : line.quantity,
              'requested_quantity': line.wantedQuantity,
              'actual_quantity': line.actualQuantity,
            });
            if (!ok) {
              // Say which line the market refused, not just that something
              // failed, and take the half-written order out of the market's
              // way so a retry does not leave a ghost.
              final detail = supabase.lastServerMessage?.trim();
              syncError = 'تعذر تسجيل سطر «${line.product.name}» في الطلب'
                  '${detail == null || detail.isEmpty ? '' : ': $detail'}';
              if (!serverManaged) {
                await supabase.update(
                  'orders',
                  {
                    'status': OrderStatus.cancelled.name,
                    'payment_state': PaymentState.failed.name,
                  },
                  eqColumn: 'id',
                  eqValue: order.id,
                );
              }
              break;
            }
          }
        }
      }
    }

    if (ok) {
      _markSynced(order.id);
      if (syncError != null) {
        syncError = null;
        notifyListeners();
      }
      return true;
    }

    // Never tell the customer an order is stuck when the server has it. Three
    // things mean the order is there: we could read the row before writing,
    // the write was refused as a duplicate key, or a fresh read finds it. The
    // duplicate-key case is the one that used to lie: a row that belongs to
    // another account is invisible to our select, so the full insert runs, the
    // primary key refuses it, and the order was called unsent while the market
    // had it all along.
    final service = SupabaseService.instance;
    final onServer = serverManaged ||
        service.lastWasDuplicateKey ||
        await _serverHasOrder(order.id);
    if (onServer) {
      _markSynced(order.id);
      if (syncError != null) {
        syncError = null;
        notifyListeners();
      }
      debugPrint('Order ${order.code} is on the server; local queue cleared.');
      return true;
    }

    if (rejectable) {
      // The caller is about to tell the customer the order was not placed, so
      // there is nothing to keep or to warn about.
      syncError = SupabaseService.instance.lastError;
      notifyListeners();
      return false;
    }

    // The order really is only on this device. Keep it so a retry can send it,
    // but say so once, not on every attempt.
    final alreadyWarned = _unsentOrderIds.contains(order.id);
    _markUnsent(order.id);

    final detail = SupabaseService.instance.lastError;
    syncError = detail == null
        ? 'تعذر مزامنة الطلب ${order.code} مع السيرفر.'
        : 'تعذر مزامنة الطلب ${order.code}: $detail';
    debugPrint('Order sync failed: $detail');
    notifyListeners();
    if (!alreadyWarned) {
      unawaited(
        NotificationService.instance.show(
          id: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
          title: 'مشكلة في مزامنة الطلب',
          body:
              'طلبك ${order.code} متسجل على جهازك وهيتبعت للسيرفر أول ما الاتصال يستقر.',
        ),
      );
    }
    return false;
  }

  /// Does the server hold this order? A row this account cannot read answers
  /// no, which is why the duplicate-key check sits beside it.
  Future<bool> _serverHasOrder(String orderId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return false;
    final rows = await supabase.select(
      'orders',
      columns: 'id',
      eqColumn: 'id',
      eqValue: orderId,
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  // ─────────────────────────────  Notifications  ─────────────────────────────

  int get unreadNotifications =>
      notifications.where((notification) => !notification.read).length;

  /// Watches order chat for the orders on this device: any message the
  /// customer did not write raises an in-app notification and lights up that
  /// order's chat button. Safe to call more than once.
  void startOrderChatWatch() {
    final badges = OrderChatBadges.instance;
    badges.onIncoming = _onOrderChatMessage;
    badges.watch(orders.map((order) => order.id));
  }

  void _onOrderChatMessage(String orderId, Map<String, dynamic> row) {
    final code = orders
        .where((order) => order.id == orderId)
        .map((order) => order.code)
        .firstOrNull;
    final role = row['sender_role']?.toString() ?? '';
    final from = switch (role) {
      'merchant' => 'المتجر',
      'driver' => 'الكابتن',
      _ => 'رسالة جديدة',
    };
    final body = (row['body']?.toString() ?? '').trim();
    pushNotification(
      title: code == null ? 'رسالة على طلبك' : 'رسالة على الأوردر $code',
      body: body.isEmpty ? '$from بعتلك رسالة' : '$from: $body',
      kind: NotificationKind.order,
      orderId: orderId,
    );
  }

  void pushNotification({
    required String title,
    required String body,
    NotificationKind kind = NotificationKind.order,
    String? orderId,
    String? destinationKind,
    String? destinationId,
    String? linkUrl,
    int? pointsAwarded,
    int? pointsTotal,
    bool showSystem = true,
    bool persistServer = true,
  }) {
    final notification = AppNotification(
      id: newId(),
      title: title,
      body: body,
      createdAt: DateTime.now(),
      kind: kind,
      orderId: orderId,
      destinationKind: destinationKind,
      destinationId: destinationId,
      linkUrl: linkUrl,
      pointsAwarded: pointsAwarded,
      pointsTotal: pointsTotal,
    );
    notifications.insert(0, notification);
    if (notifications.length > 60) {
      notifications.removeRange(60, notifications.length);
    }
    _persistNotifications();
    notifyListeners();
    if (showSystem) {
      // Only a new order rings. Everything else - payment news, a
      // substitution, a stock note - lands silently in the notifications and
      // waits to be read.
      unawaited(
        kind == NotificationKind.order
            ? NotificationService.instance.showAlert(
                id: notification.id.hashCode & 0x7fffffff,
                title: title,
                body: body,
                payload: orderId,
                soft: true,
              )
            : NotificationService.instance.showSilent(
                id: notification.id.hashCode & 0x7fffffff,
                title: title,
                body: body,
                payload: orderId,
              ),
      );
    }
    final supabase = SupabaseService.instance;
    if (persistServer && supabase.isReady && supabase.userId != null) {
      unawaited(
        supabase.insert('notifications', {
          'user_id': supabase.userId,
          'title': title,
          'body': body,
          'kind': kind.name,
          'order_id': orderId,
          'read': false,
        }),
      );
    }
  }

  /// The points card the customer still has to dismiss: the newest unread
  /// notification that carries an award. «تمام» marks it read, and a read one
  /// never comes back.
  AppNotification? get pointsAwardToShow {
    for (final notification in notifications) {
      if (notification.read) continue;
      if (notification.pointsAwarded != null) return notification;
    }
    return null;
  }

  /// «تمام» on the points card. The row is marked read here and, when it came
  /// from the server, there too, so opening the app tomorrow does not bring
  /// back a card the customer already dismissed.
  Future<void> dismissPointsAward(AppNotification notification) async {
    markNotificationRead(notification.id);
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || supabase.userId == null) return;
    await supabase.update(
      'notifications',
      {'read': true},
      eqColumn: 'id',
      eqValue: notification.id,
    );
  }

  void markNotificationRead(String id) {
    final index = notifications.indexWhere(
      (notification) => notification.id == id,
    );
    if (index < 0) return;
    notifications[index] = notifications[index].copyWith(read: true);
    _persistNotifications();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < notifications.length; i++) {
      notifications[i] = notifications[i].copyWith(read: true);
    }
    _persistNotifications();
    notifyListeners();
  }

  // ─────────────────────────────  Navigation  ─────────────────────────────

  @visibleForTesting
  void setPhotoRailForTest(List<Product> items) {
    _photoRail = items;
    notifyListeners();
  }

  @visibleForTesting
  void setPhotoGalleryForTest(List<Product> items,
      {int? total, bool ended = true}) {
    _photoGallery = items;
    _photoGalleryTotal = total;
    _photoGalleryEnded = ended;
    notifyListeners();
  }

  @visibleForTesting
  void setMostOrderedForTest(List<Product> items) {
    _popularFromServer = items;
    notifyListeners();
  }

  @visibleForTesting
  void setBrandCountsForTest(Map<String, int> counts) {
    _brandCounts = counts;
    notifyListeners();
  }

  void setCategoryCountsForTest(Map<String, int> counts) {
    _categoryCounts = counts;
    notifyListeners();
  }

  void setServerCategoriesForTest(List<Category> items) {
    _serverCategories = items;
    notifyListeners();
  }

  @visibleForTesting
  void setServerBrandsForTest(List<Brand> items) {
    _serverBrands = items;
    notifyListeners();
  }

  /// Runs the same restore the boot does, without a boot.
  @visibleForTesting
  void restoreForTest() => _restore();

  /// Puts a category's rows in place the way a finished first page would,
  /// so a render can be taken without a server.
  @visibleForTesting
  void setPagedCategoryForTest(
    String categoryId,
    List<Product> rows, {
    int? total,
    bool ended = false,
  }) {
    _pagedRows[categoryId] = rows;
    _pagedNextPage[categoryId] = 1;
    _pagedEnded[categoryId] = ended;
    _pagedTotal[categoryId] = total;
    notifyListeners();
  }

  @visibleForTesting
  void setOrdersForTest(List<Order> items) {
    orders
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  void setServerProductsForTest(List<Product> items) {
    _serverProducts = items;
    _popularCache = null;
    notifyListeners();
  }

  void selectTab(int index) {
    if (tab == index) return;
    tab = index;
    notifyListeners();
  }

  void openCategory(String categoryId) {
    selectedCategory = categoryId;
    tab = 1;
    notifyListeners();
  }

  /// Used by the preview/test to reset without touching disk.
  @visibleForTesting
  void debugResetToAuth() {
    profile = null;
    phase = AppPhase.auth;
    cart.clear();
    orders.clear();
    notifications.clear();
    notifyListeners();
  }
}

extension _OrDemo<T> on List<T> {
  /// The bundled preview list, only when the server gave nothing.
  List<T> orDemo(List<T> fallback) => isEmpty ? fallback : this;
}

/// What a points conversion did, as the server reported it.
class WalletMove {
  const WalletMove({required this.amount, required this.balance});

  final double amount;
  final double balance;
}
