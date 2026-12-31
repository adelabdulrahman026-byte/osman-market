import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/remote_image.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/offers_sheet.dart';
import '../widgets/offline_view.dart';
import '../widgets/ui.dart';
import '../core/legal_text.dart';
import 'account_page.dart';
import 'ask_osman_page.dart';
import 'legal_page.dart';
import 'osman_pay_page.dart';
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

/// The signed-in storefront: the tabs, a floating navigation bar and the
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
                title: Text(tr('shell.rateCheckTitle'),
                    style: TextStyle(
                        color: kInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w900)),
                content: Text(tr('shell.rateCheckFailed'),
                    style: TextStyle(color: kInkSoft, fontSize: 13.5)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(tr('shell.later'))),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(tr('shell.retry'))),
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
                  child: Text(tr('shell.rateLast', vars: {'code': code}),
                      style: const TextStyle(fontWeight: FontWeight.bold))),
              DriverRatingCard(
                  orderId: orderId!,
                  driverName: driverName,
                  onSaved: () => Navigator.pop(ctx)),
              Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(tr('shell.mustRate'),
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
    final index = state.tab.clamp(0, 6);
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
        // The bar floats over the page rather than standing on a slab of its
        // own, so the feed keeps painting behind it and there is no dead band
        // between the last row and the bar.
        extendBody: true,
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
                          ? _SignInGate(
                              icon: Icons.receipt_long_rounded,
                              title: tr('shell.myOrders'),
                              body: tr('shell.gateOrders'),
                            )
                          : const OrdersPage(),
                      // عثمان باي took this slot from «المزيد». The account
                      // page it used to hold is opened from inside it, so a
                      // guest is still asked to sign in before either.
                      state.profile == null
                          ? _SignInGate(
                              icon: Icons.credit_card_rounded,
                              title: tr('nav.pay'),
                              body: tr('shell.gatePay'),
                            )
                          : const OsmanPayPage(),
                      const OffersPage(),
                      // «المزيد» is back as a tab of its own, carrying the
                      // account page exactly as it did before عثمان باي
                      // arrived, so nothing it holds lives inside another tab.
                      state.profile == null
                          ? _SignInGate(
                              icon: Icons.person_rounded,
                              title: tr('shell.myAccount'),
                              body: tr('shell.gateAccount'),
                              showGuestLinks: true,
                            )
                          : const AccountPage(),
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
    this.showGuestLinks = false,
  });

  final IconData icon;
  final String title;
  final String body;

  /// The things a guest can still use, under the sign-in card. They belong on
  /// the account screen, which is where a customer looks for them; the orders
  /// and pay gates stay as they are.
  final bool showGuestLinks;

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
                subtitle: tr('shell.needsSignIn'),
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
                      SizedBox(height: 14),
                      Text(
                        tr('shell.signInFirst'),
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
                      SizedBox(height: 18),
                      SoftButton(
                        label: tr('shell.signIn'),
                        icon: Icons.login_rounded,
                        expand: true,
                        height: 50,
                        onTap: state.requireAuth,
                      ),
                    ],
                  ),
                ),
              ),
              if (showGuestLinks)
              // What a guest can still reach. None of it needs an account, so
              // none of it should need one to be visible: the language first,
              // because a phone that opened in the wrong one must not have to
              // sign in to fix it, then what the app is, the terms, and a way
              // to reach the shop.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Column(
                    children: [
                      SheetActionTile(
                        icon: Icons.translate_rounded,
                        color: kBlue,
                        title: tr('lang.title'),
                        subtitle: LanguageController.instance.lang.label,
                        onTap: () => pickLanguage(context),
                      ),
                      const SoftDivider(),
                      SheetActionTile(
                        icon: Icons.info_outline_rounded,
                        color: kMuted,
                        title: tr('account.about'),
                        subtitle: tr('shop.name'),
                        onTap: () => showAboutSheet(context),
                      ),
                      const SoftDivider(),
                      SheetActionTile(
                        icon: Icons.description_outlined,
                        color: kBlue,
                        title: tr('account.terms'),
                        subtitle: tr('account.termsSub'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LegalPage(
                              doc: termsFor(legalLang()),
                              showShopLink: true,
                            ),
                          ),
                        ),
                      ),
                      const SoftDivider(),
                      // The same door the signed-in screen uses for help.
                      SheetActionTile(
                        icon: Icons.support_agent_rounded,
                        color: kBlue,
                        title: tr('account.supportTitle'),
                        subtitle: tr('account.supportSub'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AskOsmanPage(),
                          ),
                        ),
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
    final title = offer['title']?.toString() ?? tr('shell.newOffer');
    final body = offer['body']?.toString() ?? '';
    final emoji = offer['emoji']?.toString() ?? '🎁';
    final cta = offer['cta']?.toString() ?? tr('shell.orderNow');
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
    // The owner's call on Dec 24: the offers bar belongs to the shop front,
    // home and categories. On the account, payment, cart and orders screens it
    // only sits over the content and gets in the way.
    final onShopFront = state.tab == 0 || state.tab == 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onShopFront) _OfferBar(state: state),
        _NavBar(state: state),
      ],
    );
  }
}

/// A slim bar above the tab bar while there is an active offer. Tapping it
/// brings the offers sheet back, as often as the customer likes.
class _OfferBar extends StatelessWidget {
  const _OfferBar({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final offers = state.activeOffers;
    if (offers.isEmpty) return const SizedBox.shrink();
    final offer = offers.first;
    final title = offer['title']?.toString() ?? '';
    final details = offer['body']?.toString() ?? '';
    final url = offer['image_url']?.toString();
    final image = (url != null && url.isNotEmpty) ? remoteImage(url) : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => showOffersSheet(
          context,
          offers: offers,
          onOrder: () => state.selectTab(5),
        ),
        child: _OfferBarMarker(title: title, details: details, image: image),
      ),
    );
  }
}

Widget _barImage(ImageProvider? image, {BoxFit fit = BoxFit.cover}) {
  if (image == null) {
    return Container(color: const Color(0xFF7A2E2E));
  }
  return Image(
      image: image, fit: fit, width: double.infinity, height: double.infinity);
}

/// The bar the owner picked: the offer's photo in a disc at one end, its name
/// in white bold on a red marker stroke, and its details as a plain line
/// under the name. The stroke and the words stay clear of the disc and the
/// chevron.
class _OfferBarMarker extends StatelessWidget {
  const _OfferBarMarker({
    required this.title,
    required this.details,
    required this.image,
  });

  final String title;
  final String details;
  final ImageProvider? image;

  static const _colors = [kBlueDeep, kBlue, kBlue2];
  static const _marker = Color(0xFFE5312B);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: _colors,
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(29),
      ),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox(
              width: 44,
              height: 44,
              child: _barImage(image),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _MarkerTitle(title: title),
                ),
                if (details.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 1),
                    child: Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: .92),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Icon(forwardChevron(context), size: 20, color: Colors.white),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}

/// The name in white bold, with a marker stroke painted behind the words
/// only: it starts a few pixels before the first letter and ends a few
/// pixels after the last, with rounded ends.
class _MarkerTitle extends StatelessWidget {
  const _MarkerTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: const CustomPaint(
              painter: _MarkerPainter(_OfferBarMarker._marker)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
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
      ],
    );
  }
}

class _MarkerPainter extends CustomPainter {
  const _MarkerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // A hand-made pen swipe rather than a printed bar: the edges are uneven,
    // the ends are blobby, and it covers the whole height of the words with a
    // margin above and below so no letter is ever cut by its edge.
    final w = size.width;
    final h = size.height;
    final tilt = h * .025;
    final topL = h * .06 + tilt;
    final topR = h * .06 - tilt;
    final botL = h * .94 + tilt;
    final botR = h * .94 - tilt;
    double topAt(double t) => topL + (topR - topL) * t;
    double botAt(double t) => botL + (botR - botL) * t;
    final wob = h * .022;
    const bl = 4.0;
    final br = w - 4.0;
    final path = Path()
      ..moveTo(bl, (topL + botL) / 2)
      // top edge, uneven, running out to the right
      ..quadraticBezierTo(
          bl - 3, topAt(0) + h * .05, w * .14, topAt(.14) + wob * .4)
      ..quadraticBezierTo(
          w * .36, topAt(.36) - wob, w * .56, topAt(.56) + wob * .3)
      ..quadraticBezierTo(
          w * .78, topAt(.78) + wob, br - 1, topAt(1) - wob * .4)
      // blobby right end
      ..quadraticBezierTo(
          br + 3, (topR + botR) / 2, br - 1, botAt(1) + wob * .4)
      // bottom edge back
      ..quadraticBezierTo(
          w * .78, botAt(.78) - wob, w * .56, botAt(.56) + wob * .3)
      ..quadraticBezierTo(
          w * .34, botAt(.34) + wob, w * .14, botAt(.14) - wob * .4)
      // blobby left end
      ..quadraticBezierTo(bl - 3, botAt(0) - h * .05, bl, (topL + botL) / 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkerPainter old) => old.color != color;
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.state});

  final AppState state;

  // The owner's order, reading from the right: الرئيسية، الفئات، الطلبات،
  // عثمان باي، السلة، المزيد. Home is still where the app lands; only the
  // order of the bar changed.
  static const _items = <(IconData, IconData, String)>[
    (Icons.shopping_bag_rounded, Icons.shopping_bag_outlined, 'nav.cart'),
    (Icons.home_rounded, Icons.home_outlined, 'nav.home'),
    (Icons.grid_view_rounded, Icons.grid_view_outlined, 'nav.categories'),
    (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'nav.orders'),
    (Icons.credit_card_rounded, Icons.credit_card_outlined, 'nav.pay'),
    (Icons.more_horiz_rounded, Icons.more_horiz_rounded, 'nav.more'),
  ];
  // Nav slot -> page index inside the IndexedStack. السلة keeps the raised
  // disc rather than a label, and the offers page has no tab of its own: its
  // content lives on the home screen.
  static const _tabOf = [2, 0, 1, 3, 4, 6];

  @override
  Widget build(BuildContext context) {
    // One bar, flush with the bottom edge, not a pill floating over a strip of
    // empty colour. The screen ends where the bar begins, so there is no band
    // between the last row of the page and the bar.
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: const Border(top: BorderSide(color: kLine)),
        boxShadow: [
          BoxShadow(
            color: kInk.withValues(alpha: .08),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 4),
        child: SizedBox(
          height: 62,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(
              children: [
                Expanded(child: _slot(1)),
                Expanded(child: _slot(2)),
                Expanded(child: _slot(3)),
                Expanded(child: _slot(4)),
                // السلة as the raised disc, between عثمان باي and المزيد where
                // the owner put it on Dec 23: he wants the cart to come after
                // his pay tab and before «المزيد».
                Expanded(
                  child: KeyedSubtree(
                    key: const Key('nav-cart'),
                    child: _cartDisc(),
                  ),
                ),
                Expanded(child: _slot(5)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// السلة as a round disc at the right end of the bar. It opens the cart the
  /// same way the sticky bar does, and re-reads the prices behind it.
  Widget _cartDisc() {
    return PressableScale(
      onTap: () => _openCart(state),
      scale: .94,
      child: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40,
                height: 40,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // The same blue as the app's primary button, not the deep
                    // navy hero gradient: on the bar it read as almost black.
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF4A82FF), kBlue],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: kBlue.withValues(alpha: .28),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shopping_bag_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                if (state.cartCount > 0)
                  Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      constraints:
                          const BoxConstraints(minWidth: 17, minHeight: 17),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: kRose,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Center(
                        child: Text(
                          state.cartCount > 9
                              ? tr('common.ninePlus')
                              : trNum(state.cartCount),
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
              ],
            ),
              ),
              const SizedBox(height: 1),
              Text(
                tr('nav.cart'),
                style: const TextStyle(
                  fontSize: 9,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: kBlue,
                ),
              ),
            ],
          ),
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
      0 => state.cartCount,
      3 => state.activeOrders.length,
      _ => 0,
    };
    return PressableScale(
      // السلة goes through the same door the raised disc used: it opens the
      // cart and re-reads the prices behind it.
      onTap: index == 0
          ? () => _openCart(state)
          : () => state.selectTab(_tabOf[index]),
      scale: .94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: Colors.transparent,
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
            SizedBox(height: 3),
            Text(
              tr(item.$3),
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
}
