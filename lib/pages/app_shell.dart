import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/remote_image.dart';

import '../core/theme.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/offers_sheet.dart';
import '../widgets/offline_view.dart';
import '../widgets/ui.dart';
import 'account_page.dart';
import '../models.dart';
import '../services/location_gate.dart';
import '../services/storage_service.dart';
import '../services/supabase_service.dart';
import '../core/config.dart';
import '../widgets/driver_rating_card.dart';
import '../widgets/motion_extra.dart';
import 'cart_page.dart';
import 'categories_page.dart';
import 'home_page.dart';
import 'orders_page.dart';
import 'offers_page.dart';

/// Opens the cart tab and re-reads the market prices behind it, so the cart
/// never shows a price the site has already dropped.
void _openCart(AppState state) {
  state.selectTab(2);
  unawaited(state.recheckCartPrices());
}

/// The signed-in storefront: four tabs, a floating navigation bar and the
/// sticky "view cart" bar that appears while shopping.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  bool _ratingChecked = false, _ratingOpen = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ensureLocationOn(context, AppScope.of(context, listen: false));
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState value) {
    if (value == AppLifecycleState.resumed && !_ratingOpen) {
      AppScope.of(context, listen: false).refreshServerProfile();
      setState(() => _ratingChecked = false);
    }
  }

  Future<void> _ratingLookupRetry(AppState state) async {
    if (!mounted) return;
    final retry = await showDialog<bool>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => AlertDialog(
                backgroundColor: Colors.white,
                title: const Text('محتاجين نتأكد من تقييم آخر توصيل',
                    style: TextStyle(
                        color: kInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w900)),
                content: const Text(
                    'التحقق فشل. راجع الإنترنت وحاول تاني علشان تكمّل.',
                    style: TextStyle(color: kInkSoft, fontSize: 13.5)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('لاحقاً')),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('إعادة المحاولة')),
                ]));
    if (!mounted) return;
    if (retry == true) {
      _ratingChecked = false;
      await _checkLastRating(state);
    } else {
      setState(() => _ratingOpen = false);
    }
  }

  Future<void> _checkLastRating(AppState state) async {
    if (_ratingChecked) return;
    _ratingChecked = true;
    // Guests have no server session: there is nothing to look up, and the
    // query below would null-assert on userId. Skip silently for them.
    if (!AppConfig.isDemo && SupabaseService.instance.userId == null) return;
    _ratingOpen = true;
    final delivered = state.orders
        .where((o) => o.status == OrderStatus.delivered)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    String? orderId = delivered.isEmpty ? null : delivered.first.id;
    String code = delivered.isEmpty ? '' : delivered.first.code;
    String driverName = delivered.isEmpty ? '' : delivered.first.driverName;
    if (!AppConfig.isDemo) {
      try {
        final rows = await SupabaseService.instance.client!
            .from('orders')
            .select('id,code,driver_name,driver_id')
            .eq('user_id', SupabaseService.instance.userId!)
            .eq('status', 'delivered')
            .not('driver_id', 'is', null)
            .order('delivered_at', ascending: false)
            .limit(1)
            .timeout(const Duration(seconds: 15));
        if (rows.isEmpty) {
          if (mounted) setState(() => _ratingOpen = false);
          return;
        }
        orderId = rows.first['id'].toString();
        code = rows.first['code']?.toString() ?? '';
        driverName = rows.first['driver_name']?.toString() ?? '';
      } catch (_) {
        await _ratingLookupRetry(state);
        return;
      }
    }
    if (orderId == null) {
      if (mounted) setState(() => _ratingOpen = false);
      return;
    }
    if (AppConfig.isDemo) {
      if (StorageService.read('rating.${orderId}') != null) {
        if (mounted) setState(() => _ratingOpen = false);
        return;
      }
    } else {
      try {
        final row = await SupabaseService.instance.client!
            .from('driver_ratings')
            .select('order_id')
            .eq('order_id', orderId)
            .maybeSingle()
            .timeout(const Duration(seconds: 15));
        if (row != null) {
          if (mounted) setState(() => _ratingOpen = false);
          return;
        }
      } catch (_) {
        await _ratingLookupRetry(state);
        return;
      }
    }
    if (!mounted) return;
    _ratingOpen = true;
    await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
            canPop: false,
            child: Dialog(
                child: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text('طلبك الأخير ${code} وصل. قيّم الكابتن',
                      style: const TextStyle(fontWeight: FontWeight.bold))),
              DriverRatingCard(
                  orderId: orderId!,
                  driverName: driverName,
                  onSaved: () => Navigator.pop(ctx)),
              const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('لازم تسجّل تقييمك علشان تكمّل',
                      style: TextStyle(fontSize: 12, color: kMuted))),
            ])))));
    if (mounted) setState(() => _ratingOpen = false);
  }

  String? _shownOfferId;
  int? _previousTab;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (!_ratingChecked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkLastRating(state);
      });
    }
    // Offer popup only over the home tab: never over cart, orders, account
    // or any form the customer is typing into.
    if (_ratingChecked && !_ratingOpen && state.tab == 0) {
      _maybeShowOffersSheet(context, state);
    }
    final index = state.tab.clamp(0, 5);
    if (_previousTab != null && _previousTab != index) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ScaffoldMessenger.of(context).hideCurrentSnackBar();
      });
    }
    _previousTab = index;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: kBg,
        resizeToAvoidBottomInset: false,
        // No connection is a page of its own, not a shop with empty shelves:
        // every tab gives way to it, and it comes back by itself.
        body: AbsorbPointer(
            absorbing: !_ratingChecked || _ratingOpen,
            child: state.offline
                ? OfflineView(
                    onRetry: state.retryConnection,
                    retrying: state.catalogBusy,
                  )
                : IndexedStack(
                    index: index,
                    children: [
                      const HomePage(),
                      const CategoriesPage(),
                      const CartPage(),
                      // A personal tab never draws the last account's data. With
                      // no session the tab shows the sign-in card instead, so a
                      // signed-out phone cannot show orders, the address book or
                      // the membership code.
                      state.profile == null
                          ? const _SignInGate(
                              icon: Icons.receipt_long_rounded,
                              title: 'طلباتي',
                              body:
                                  'سجّل دخولك عشان تشوف طلباتك وتتابع التوصيل ومحادثات الطلبات.',
                            )
                          : const OrdersPage(),
                      state.profile == null
                          ? const _SignInGate(
                              icon: Icons.person_rounded,
                              title: 'حسابي',
                              body:
                                  'سجّل دخولك عشان تشوف حسابك وعنوانك وكارت العضوية ونقاطك.',
                            )
                          : const AccountPage(),
                      const OffersPage(),
                    ],
                  )),
        bottomNavigationBar: AbsorbPointer(
            absorbing: !_ratingChecked || _ratingOpen,
            child: _BottomArea(state: state)),
      ),
    );
  }

  /// The market's offers slide up over the home screen by themselves once a
  /// calendar day, and only when there is an active offer to show.
  void _maybeShowOffersSheet(BuildContext context, AppState state) {
    if (!state.offersSheetDue) return;
    final offers = state.activeOffers;
    if (offers.isEmpty) return;
    state.markOffersSheetShown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showOffersSheet(
        context,
        offers: offers,
        onOrder: () => state.selectTab(5),
      );
    });
  }
}

/// What a signed-out phone sees in place of a personal tab. It is a door, not
/// a page: no cached order, address or membership code is drawn behind it.
class _SignInGate extends StatelessWidget {
  const _SignInGate({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context, listen: false);
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppPageHeader(
                title: title,
                subtitle: 'محتاج تسجيل دخول',
                showBack: false,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: AppCard(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: kMint.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Icon(icon, color: kMint, size: 32),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'سجّل دخولك الأول',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: kInk,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: kMuted,
                          fontSize: 13,
                          height: 1.6,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SoftButton(
                        label: 'تسجيل الدخول',
                        icon: Icons.login_rounded,
                        expand: true,
                        height: 50,
                        onTap: state.requireAuth,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}

/// The popup offer dialog — content fully controlled from the market app.
class _OfferPopup extends StatelessWidget {
  const _OfferPopup({required this.offer});

  final Map<String, dynamic> offer;

  Color _color(String? hex, Color fallback) {
    if (hex == null) return fallback;
    final value = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
    return value == null ? fallback : Color(0xFF000000 | value);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context, listen: false);
    final title = offer['title']?.toString() ?? 'عرض جديد';
    final body = offer['body']?.toString() ?? '';
    final emoji = offer['emoji']?.toString() ?? '🎁';
    final cta = offer['cta']?.toString() ?? 'اطلب دلوقتي';
    final promoCode = offer['promo_code']?.toString() ?? '';
    final from = _color(offer['gradient_from']?.toString(), kViolet);
    final to = _color(offer['gradient_to']?.toString(), kRose);
    // Decoded once, and never for giant embedded payloads: base64 data URIs
    // decode synchronously on the UI thread and can freeze the app.
    final imageUrl = offer['image_url']?.toString();
    final _offerImage = (imageUrl != null &&
            imageUrl.isNotEmpty &&
            !(imageUrl.startsWith('data:') && imageUrl.length > 400 * 1024))
        ? remoteImage(imageUrl)
        : null;

    void close() {
      final id = offer['id']?.toString() ?? '';
      if (id.isNotEmpty) state.dismissOffer(id);
      Navigator.of(context).maybePop();
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [from, to],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: kShadowFloat,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: AlignmentDirectional.topStart,
              child: GestureDetector(
                onTap: close,
                child: const Icon(
                  Icons.close_rounded,
                  color: Colors.white70,
                  size: 22,
                ),
              ),
            ),
            if (_offerImage != null)
              ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image(
                      image: ResizeImage(_offerImage, height: 450),
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Text(emoji, style: const TextStyle(fontSize: 46))))
            else
              Text(emoji, style: const TextStyle(fontSize: 46)),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            if (body.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  height: 1.6,
                ),
              ),
            ],
            if (promoCode.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white54),
                ),
                child: Text(
                  promoCode,
                  style: const TextStyle(
                    fontSize: 14,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            PrimaryButton(
              label: cta,
              height: 44,
              onTap: () {
                if (promoCode.isNotEmpty) state.applyOfferPromo(offer);
                close();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomArea extends StatelessWidget {
  const _BottomArea({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    // The owner's call on Dec 22: no floating cart bar over the screen. The
    // cart lives in the raised disc of the bar, with its count on the
    // shoulder, and the order total belongs inside the cart page itself.
    return Container(
      color: kBg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _OfferBar(state: state),
          _NavBar(state: state),
        ],
      ),
    );
  }
}

/// MOCKUP ONLY: which of the three looks the owner picks. 1 gradient banner,
/// 2 the offer's own colours, 3 ticket shape.
const int kOfferBarLook = 3;

/// A slim bar above the tab bar while there is an active offer. Tapping it
/// brings the offers sheet back, as often as the customer likes.
class _OfferBar extends StatelessWidget {
  const _OfferBar({required this.state});

  final AppState state;

  static Color _color(Object? hex, Color fallback) {
    if (hex == null) return fallback;
    final value = int.tryParse(hex.toString().replaceFirst('#', ''), radix: 16);
    return value == null ? fallback : Color(0xFF000000 | value);
  }

  @override
  Widget build(BuildContext context) {
    final offers = state.activeOffers;
    if (offers.isEmpty) return const SizedBox.shrink();
    final offer = offers.first;
    final title = offer['title']?.toString() ?? '';
    void open() => showOffersSheet(
          context,
          offers: offers,
          onOrder: () => state.selectTab(5),
        );
    final from = _color(offer['gradient_from'], kViolet);
    final to = _color(offer['gradient_to'], kRose);
    final emoji = offer['emoji']?.toString() ?? '🎁';
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: open,
        child: switch (kOfferBarLook) {
          1 => _OfferBarGradient(title: title, emoji: emoji),
          2 => _OfferBarOwnColours(title: title, emoji: emoji, from: from, to: to),
          _ => _OfferBarTicket(title: title, from: from, to: to),
        },
      ),
    );
  }
}

/// 1 — a warm gradient banner with the mascot cut into it.
class _OfferBarGradient extends StatelessWidget {
  const _OfferBarGradient({required this.title, required this.emoji});

  final String title;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9A3D), Color(0xFFE23B2E)],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            end: -6,
            bottom: -10,
            child: Image.asset('assets/dept3d/all_mascot_cutout.png',
                height: 66, fit: BoxFit.contain),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 60, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 2 — the offer's own two colours, emoji in a white disc.
class _OfferBarOwnColours extends StatelessWidget {
  const _OfferBarOwnColours({
    required this.title,
    required this.emoji,
    required this.from,
    required this.to,
  });

  final String title;
  final String emoji;
  final Color from;
  final Color to;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [from, to],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: Text(emoji, style: const TextStyle(fontSize: 15)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const Icon(Icons.keyboard_arrow_up_rounded,
              size: 20, color: Colors.white),
        ],
      ),
    );
  }
}

/// 3 — a ticket: notched sides, a dashed divider, title one side and a chip
/// the other.
class _OfferBarTicket extends StatelessWidget {
  const _OfferBarTicket({
    required this.title,
    required this.from,
    required this.to,
  });

  final String title;
  final Color from;
  final Color to;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [from, to],
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          Positioned(
            left: 96,
            top: 0,
            bottom: 0,
            child: CustomPaint(
                size: const Size(1, 48),
                painter: _DashedLinePainter(color: Colors.white54)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'شوف العرض',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: kBlueDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: -7,
            top: 17,
            child: _Notch(),
          ),
          PositionedDirectional(
            end: -7,
            top: 17,
            child: _Notch(),
          ),
        ],
      ),
    );
  }
}

class _Notch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: const BoxDecoration(color: kBg, shape: BoxShape.circle),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    for (var y = 0.0; y < size.height; y += 7) {
      canvas.drawLine(Offset(0, y), Offset(0, y + 4), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter old) => old.color != color;
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.state});

  final AppState state;

  static const _items = <(IconData, IconData, String)>[
    (Icons.home_rounded, Icons.home_outlined, 'الرئيسية'),
    (Icons.grid_view_rounded, Icons.grid_view_outlined, 'الفئات'),
    (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'الطلبات'),
    (Icons.more_horiz_rounded, Icons.more_horiz_rounded, 'المزيد'),
  ];
  // Nav slot -> page index inside the IndexedStack (cart stays at 2 and is
  // reached from the floating cart bar; the offers page stays at 5 but has
  // no tab of its own, its content lives on the home screen).
  static const _tabOf = [0, 1, 3, 4];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 6),
      child: SizedBox(
        height: 88,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Positioned(
              left: 12,
              right: 12,
              bottom: 0,
              child: Container(
                height: 62,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: kLine),
                  boxShadow: [
                    BoxShadow(
                      color: kInk.withValues(alpha: .08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(child: _slot(0)),
                    Expanded(child: _slot(1)),
                    // the middle of the bar belongs to the raised cart disc
                    const Expanded(child: SizedBox()),
                    Expanded(child: _slot(2)),
                    Expanded(child: _slot(3)),
                  ],
                ),
              ),
            ),
            Positioned(bottom: 21, child: _cartDisc()),
          ],
        ),
      ),
    );
  }

  /// One text tab of the bar, exactly as it was before the cart became a
  /// raised disc: the icon, the label, the tint behind the active one and the
  /// الطلبات count on its shoulder.
  Widget _slot(int index) {
    final item = _items[index];
    final active = state.tab == _tabOf[index];
    final badge = switch (index) {
      2 => state.activeOrders.length,
      _ => 0,
    };
    return PressableScale(
      onTap: () => state.selectTab(_tabOf[index]),
      scale: .94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: active ? kBlue.withValues(alpha: .08) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  active ? item.$1 : item.$2,
                  size: 21,
                  color: active ? kBlue : kMuted,
                ),
                if (badge > 0)
                  Positioned(
                    top: -5,
                    right: -8,
                    child: PopBadge(
                      count: badge,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: kRose,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: Colors.white, width: 1.4),
                        ),
                        child: Center(
                          child: Text(
                            badge > 9 ? '9+' : '$badge',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              height: 1.1,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              item.$3,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                height: 1.1,
                fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                color: active ? kBlue : kMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// السلة as the raised blue disc in the middle: it opens the same cart page
  /// the sticky bar opens and leaves the tab the customer was on alone. The
  /// count sits on its shoulder and disappears at zero.
  Widget _cartDisc() {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // the soft halo the disc sits in
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: kBlue.withValues(alpha: .10),
          ),
        ),
        PressableScale(
          key: const Key('nav-cart-disc'),
          onTap: () => _openCart(state),
          scale: .94,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: kHeroGradient,
              boxShadow: [
                BoxShadow(
                  color: kBlue.withValues(alpha: .38),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.shopping_bag_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
        if (state.cartCount > 0)
          PositionedDirectional(
            top: 4,
            start: 4,
            child: PopBadge(
              count: state.cartCount,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: kRose,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: Colors.white, width: 1.6),
                ),
                child: Center(
                  child: Text(
                    state.cartCount > 9 ? '9+' : '${state.cartCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
