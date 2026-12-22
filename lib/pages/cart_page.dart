import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/format.dart';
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
      final names = gone.map((line) => line.product.name).join('، ');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('شيل من السلة الأول: $names — خلص من المتجر'),
        ));
      return;
    }
    if (state.profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('سجّل دخولك الأول عشان تكمل الطلب')));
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
                    title: 'السلة فاضية',
                    body:
                        'لسه مضفتش حاجة. لف على الأقسام واختار اللي نفسك فيه، وهنجهزه لك في دقايق.',
                    actionLabel: 'ابدأ التسوق',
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
              if (state.cartPriceChanges.isNotEmpty ||
                  state.cartPriceUnchecked.isNotEmpty ||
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
                            state.cart.isEmpty
                                ? ''
                                : 'فلوسك بأمان: في الدفع أونلاين بنحجز المبلغ فقط، '
                                      'ومش بيتخصم غير بعد ما المتجر يأكد طلبك.',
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
                    label: 'متابعة الطلب • ${egpAr(state.total)}',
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
                    const Text(
                      'السلة',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (!state.cartIsEmpty)
                      TagChip(
                        label: '${state.cartCount} منتج',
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
                      ? 'ضيف أول منتج وابدأ'
                      : 'راجع طلبك قبل الدفع',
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
        title: const Text('تفضي السلة؟'),
        content: const Text('كل المنتجات هتتشال من السلة.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: kRose),
            child: const Text('امسح'),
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
                  zone.isEmpty ? 'التوصيل' : 'التوصيل إلى $zone',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'رسوم التوصيل ${egpAr(state.deliveryFee)}',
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
                    'كود ${state.promoCode}',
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
          const Row(
            children: [
              Icon(Icons.local_offer_outlined, color: kBlue, size: 18),
              SizedBox(width: 6),
              Text(
                'عندك كود خصم؟',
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
                  decoration: const InputDecoration(
                    hintText: 'مثال: OSMAN20',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PrimaryButton(
                label: 'تطبيق',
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
          const SizedBox(height: 6),
          const Text(
            'جرّب OSMAN20 لخصم ٢٠٪ أو FREEDEL للتوصيل المجاني',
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
              const Icon(Icons.inventory_2_outlined, size: 17, color: kAmber),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'الكمية اتعدلت حسب المتاح',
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
                '«${cut.name}» متوفر '
                '${cut.weighed ? weightLabel(cut.available) : toArabicDigits(stockText(cut.available))} بس، '
                'فقللناه للكمية المتاحة',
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
    final changes = state.cartPriceChanges;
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
              const Icon(Icons.sync_rounded, size: 17, color: kAmber),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  changes.isNotEmpty
                      ? 'الأسعار اتحدثت من موقع الماركت'
                      : 'مش قادرين نتأكد من الأسعار دلوقتي',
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
          for (final change in changes)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${change.name}: ${egpAr(change.oldPrice)} → ${egpAr(change.newPrice)}',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
            ),
          if (unavailable.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'غير متوفر حاليًا على الماركت: ${unavailable.join('، ')}',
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
                'مش قادرين نتأكد من سعر: ${unchecked.join('، ')}. هيتأكد عند الدفع.',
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
          InfoRow(label: 'المجموع الفرعي', value: egpAr(state.subtotal)),
          if (state.discount > 0)
            InfoRow(
              label: 'خصم ${state.promoCode ?? ''}',
              value: '- ${egpAr(state.discount)}',
              valueColor: kMint,
            ),
          InfoRow(
            label: state.splitDrivers > 1
                ? 'التوصيل (${state.splitDrivers} مندوبين)'
                : 'التوصيل',
            value: state.deliveryFee == 0 ? 'مجاني' : egpAr(state.deliveryFee),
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
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: SoftDivider(),
          ),
          InfoRow(
            label: 'الإجمالي',
            value: egpAr(state.total),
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
                        product.name,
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
                    [product.unit, product.subtitle]
                        .where((part) => part.isNotEmpty)
                        .join(' • '),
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
                          egpAr(line.total),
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
                      label:
                          line.isWeighed ? weightLabel(line.quantity) : null,
                      // The + stops at the last unit on the shelf. Pressing it
                      // there says how many are left instead of adding one.
                      atLimit: product.stock > 0 &&
                          line.quantity >= product.stock,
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
      child: Container(
        width: 188,
        height: 188,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          boxShadow: [
            BoxShadow(
              color: kBlue.withValues(alpha: .10),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: Image.asset(
            'assets/dept3d/all_mascot.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
