import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/payment_copy.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/weight.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final TextEditingController _promo = TextEditingController();

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  void _openCheckout() {
    final state = AppScope.of(context, listen: false);
    if (state.cartIsEmpty) return;
    // A line the market has run out of stops the order here, by name, so the
    // customer can swap it before paying rather than after.
    final gone = state.outOfStockLines;
    if (gone.isNotEmpty) {
      final names = gone.map((line) => line.product.displayName).join(listSep());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(tr('cart.goneFirst', vars: {'names': names})),
        ));
      return;
    }
    if (state.profile == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr('cart.signInFirst'))));
      state.requireAuth();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CheckoutPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header(state)),
            if (state.cartIsEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: EmptyState(
                    emoji: '🛒',
                    art: const _CartMascot(),
                    title: tr('cart.empty'),
                    body: tr('cart.emptyBody'),
                    actionLabel: tr('auth.startShopping'),
                    onAction: () => state.selectTab(0),
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                sliver: SliverList.separated(
                  itemCount: state.cart.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final line = state.cart[index];
                    return _CartTile(line: line, state: state);
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: _deliveryCard(state),
                ),
              ),
              if (state.cartStockCuts.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: _stockCutNotice(state),
                  ),
                ),
              if (state.cartPriceUnchecked.isNotEmpty ||
                  state.cartUnavailable.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: _priceNotice(state),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: _promoCard(state),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: _summaryCard(state),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kMint.withValues(alpha: .07),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: kMint.withValues(alpha: .18)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: kMint,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.cart.isEmpty ? '' : PaymentCopy.cartNote,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF087A5A),
                              height: 1.6,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: PrimaryButton(
                    label: tr('cart.continueOrder',
                        vars: {'total': money(state.total)}),
                    icon: Icons.arrow_back_rounded,
                    onTap: _openCheckout,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _header(AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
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
              Icons.shopping_bag_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      tr('cart.title'),
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (!state.cartIsEmpty)
                      TagChip(
                        label: tr('cart.productsCount',
                            vars: {'count': trNum(state.cartCount)}),
                        bg: const Color(0xFFEAF1FF),
                        fg: kBlue,
                        fontSize: 9,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                      ),
                  ],
                ),
                Text(
                  state.cartIsEmpty
                      ? tr('cart.addFirst')
                      : tr('cart.reviewOrder'),
                  style: const TextStyle(fontSize: 10.5, color: kMuted),
                ),
              ],
            ),
          ),
          if (!state.cartIsEmpty)
            CircleIconButton(
              icon: Icons.delete_outline_rounded,
              foreground: kRose,
              onTap: () => _confirmClear(state),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmClear(AppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(tr('cart.clearTitle')),
        content: Text(tr('cart.clearBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('common.back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: kRose),
            child: Text(tr('common.delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) state.clearCart();
  }

  Widget _deliveryCard(AppState state) {
    final zone = state.zoneName;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F3FB8), Color(0xFF2E6BFF)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: kShadowBlue,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.delivery_dining_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  zone.isEmpty
                      ? tr('cart.delivery')
                      : tr('cart.deliveryTo', vars: {'zone': zone}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  tr('cart.deliveryFee',
                      vars: {'fee': money(state.deliveryFee)}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .8),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _promoCard(AppState state) {
    if (state.promoCode != null) {
      return AppCard(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: kMint.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.local_offer_rounded,
                color: kMint,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('cart.code', vars: {'code': state.promoCode ?? ''}),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  Text(
                    state.promoLabel ?? '',
                    style: const TextStyle(fontSize: 9.5, color: kMint),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: state.clearPromo,
              icon: const Icon(Icons.close_rounded, color: kMuted, size: 18),
            ),
          ],
        ),
      );
    }
    return AppCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_offer_outlined, color: kBlue, size: 18),
              SizedBox(width: 6),
              Text(
                tr('cart.promoQuestion'),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promo,
                  textCapitalization: TextCapitalization.characters,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                  decoration: InputDecoration(
                    hintText: tr('cart.promoHint'),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PrimaryButton(
                label: tr('cart.apply'),
                expand: false,
                height: 46,
                onTap: () {
                  final result = state.applyPromo(_promo.text);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(result.message)),
                  );
                  if (result.ok) _promo.clear();
                },
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            tr('cart.promoLine'),
            style: TextStyle(fontSize: 8.5, color: kMuted),
          ),
        ],
      ),
    );
  }

  /// The quantity note: the shelf holds less than this cart asked for, so the
  /// line was cut back to what is there. It sits in its own box, away from the
  /// price news, because the two are different things.
  Widget _stockCutNotice(AppState state) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
      decoration: BoxDecoration(
        color: kAmber.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kAmber.withValues(alpha: .32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 17, color: kAmber),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('cart.qtyAdjusted'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
            ],
          ),
          for (final cut in state.cartStockCuts)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                tr('cart.cutLine', vars: {
                  'name': cut.name,
                  'qty': cut.weighed
                      ? weightLabel(cut.available)
                      : toArabicDigits(stockText(cut.available)),
                }),
                style: const TextStyle(
                  fontSize: 10.5,
                  height: 1.5,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// What the last live check found. Informational only: the customer is
  /// asked to agree to a new price at checkout, where the money moves.
  Widget _priceNotice(AppState state) {
    final unchecked = state.cartPriceUnchecked;
    final unavailable = state.cartUnavailable;
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 10, 12),
      decoration: BoxDecoration(
        color: kAmber.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kAmber.withValues(alpha: .32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.sync_rounded, size: 17, color: kAmber),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr('cart.pricesUnconfirmed'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
              PressableScale(
                onTap: state.dismissCartPriceChanges,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded, size: 16, color: kMuted),
                ),
              ),
            ],
          ),
          if (unavailable.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                tr('cart.unavailable',
                    vars: {'names': unavailable.join(listSep())}),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: kRose,
                ),
              ),
            ),
          if (unchecked.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                tr('cart.unchecked',
                    vars: {'names': unchecked.join(listSep())}),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: kMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryCard(AppState state) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          InfoRow(label: tr('cart.subtotal'), value: money(state.subtotal)),
          if (state.discount > 0)
            InfoRow(
              label: tr('cart.discount', vars: {'code': state.promoCode ?? ''}),
              value: signedMoney(-state.discount),
              valueColor: kMint,
            ),
          InfoRow(
            label: state.splitDrivers > 1
                ? tr('cart.deliveryDrivers',
                    vars: {'count': trNum(state.splitDrivers)})
                : tr('cart.delivery'),
            value: state.deliveryFee == 0
                ? tr('cart.free')
                : money(state.deliveryFee),
            valueColor: state.deliveryFee == 0 ? kMint : kInk,
          ),
          if (state.splitNote != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                state.splitNote!,
                style: const TextStyle(
                  fontSize: 10,
                  color: kInkSoft,
                  height: 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: SoftDivider(),
          ),
          InfoRow(
            label: tr('cart.total'),
            value: money(state.total),
            valueColor: kBlue,
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.line, required this.state});

  final CartLine line;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final product = line.product;
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: kShadowSoft,
      ),
      child: Row(
        children: [
          ProductArt(product: product, size: 66, radius: 16),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => state.removeFromCart(product),
                      child: const Padding(
                        padding: EdgeInsets.only(right: 4, bottom: 4),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: kMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                if (line.isWeighed)
                  Text(
                    weightLabel(line.wantedQuantity),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: kBlueDeep,
                    ),
                  )
                else if ([product.unit, product.subtitle]
                    .any((part) => part.isNotEmpty))
                  Text(
                    [
                      if (product.unit.trim().isNotEmpty)
                        product.piecesPerUnit > 1
                            ? '${displayUnitWord(product.unit)} • ${packSizeText(product.piecesPerUnit, product.unit)}'
                            : displayUnitWord(product.unit),
                      if (product.subtitle.trim().isNotEmpty) product.subtitle,
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, color: kMuted),
                  ),
                if (line.isWeighed)
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Text(
                      kWeightCartNote,
                      style: TextStyle(fontSize: 8.5, color: kMuted),
                    ),
                  ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          money(line.total),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: kBlue,
                          ),
                        ),
                      ),
                    ),
                    QtyStepper(
                      quantity: line.quantity,
                      size: 32,
                      // A weighed line shows its weight, not a piece count.
                      label: line.isWeighed ? weightLabel(line.quantity) : null,
                      // The + stops at the last unit on the shelf. Pressing it
                      // there says how many are left instead of adding one.
                      atLimit:
                          product.stock > 0 && line.quantity >= product.stock,
                      onLimitTap: () {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                            content: Text(state.stockLimitNote(product)),
                            duration: const Duration(milliseconds: 1600),
                          ));
                      },
                      onAdd: () {
                        if (state.increment(product)) return;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                            content: Text(state.stockLimitNote(product)),
                            duration: const Duration(milliseconds: 1600),
                          ));
                      },
                      onRemove: () => state.decrement(product),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The empty cart's mascot: the same artwork the «الكل» tile wears in the
/// customer app, the man holding his shopping cart, bobbing gently on the
/// spot. One small rise and fall over 3.2s with a hair of tilt - alive enough
/// to catch the eye once, never enough to pull it away from «ابدأ التسوق».
class _CartMascot extends StatefulWidget {
  const _CartMascot();

  @override
  State<_CartMascot> createState() => _CartMascotState();
}

class _CartMascotState extends State<_CartMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bob,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_bob.value);
        return Transform.translate(
          offset: Offset(0, -5 * t),
          child: Transform.rotate(
            angle: (t - .5) * .028,
            child: child,
          ),
        );
      },
      child: Image.asset(
        'assets/dept3d/all_mascot_cutout.png',
        height: 214,
        fit: BoxFit.contain,
      ),
    );
  }
}
