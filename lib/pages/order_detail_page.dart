import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../chat/chat_page.dart';
import '../core/cancel_rules.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/payment_copy.dart';
import '../core/weight.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../widgets/motion_extra.dart';
import '../state/app_state.dart';
import '../widgets/lottie_art.dart';
import '../widgets/ui.dart';
import '../widgets/order_tracking_map.dart';
import '../widgets/driver_rating_summary.dart';
import 'payment_checkout_page.dart';
import 'ask_osman_page.dart';

class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  String get orderId => widget.orderId;

  @override
  void initState() {
    super.initState();
    // Pull the freshest state (substitution offers, capture...) on open.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        AppScope.of(context, listen: false).refreshOrderFromServer(orderId),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final order = state.orderById(orderId);

    if (order == null) {
      return Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: CircleIconButton(
              icon: backArrow(context),
              size: 40,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        body: EmptyState(
          emoji: '🧾',
          title: tr('order.notFound'),
          body: tr('order.notFoundBody'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: kBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _hero(context, order)),
          if (order.status == OrderStatus.onTheWay)
            SliverToBoxAdapter(
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: OrderTrackingMap(
                        orderId: order.id,
                        address: order.address,
                        driverPhone: order.driverPhone,
                        claimed: order.claimedNotDispatched,
                        followDriver: order.dispatchedAt != null))),
          if (order.driverName.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: _driverCard(order),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: _paymentCard(order),
            ),
          ),
          if (order.fawryCode != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: _fawryCard(context, order),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: _trackerCard(order),
            ),
          ),
          if (order.pickupPhotoUrl.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: _pickupPhotoCard(order),
              ),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: _sectionTitle(
                  tr('order.details'),
                  tr('order.itemsCount',
                      vars: {'count': trNum(order.itemCount)})),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    ...order.lines.map(
                      (line) => _lineEntry(context, state, order, line),
                    ),
                    const SoftDivider(),
                    SizedBox(height: 8),
                    InfoRow(
                        label: tr('cart.subtotal'),
                        value: money(order.subtotal),
                        zeroLine: isZeroAmount(order.subtotal)),
                    InfoRow(
                        label: tr('checkout.vat'),
                        value: money(order.vatAmount),
                        zeroLine: isZeroAmount(order.vatAmount)),
                    if (order.vatAmount > 0)
                      Text(
                          order.vatAdded == 0
                              ? tr('order.vatIncluded')
                              : tr('order.vatAdded',
                                  vars: {'amount': money(order.vatAdded)}),
                          style: const TextStyle(fontSize: 10, color: kMuted)),
                    if (order.discount > 0)
                      InfoRow(
                        label: tr('cart.discount',
                            vars: {'code': order.promoCode ?? ''}),
                        value: signedMoney(-order.discount),
                        valueColor: kMint,
                        zeroLine: isZeroAmount(order.discount),
                      ),
                    // What the way of paying cost, and what the customer gave
                    // the captain. Each on its own line, named.
                    if (order.paymentFeeEgp > 0)
                      InfoRow(
                        label: 'رسوم الدفع (${order.paymentMethod.label})',
                        value: money(order.paymentFeeEgp),
                        zeroLine: false,
                      ),
                    if (order.tipEgp > 0)
                      InfoRow(
                        label: tr('tip.title'),
                        value: money(order.tipEgp),
                        zeroLine: false,
                      ),
                    InfoRow(
                      label: tr('cart.delivery'),
                      value: order.deliveryFee == 0
                          ? tr('cart.free')
                          : money(order.deliveryFee),
                      valueColor: order.deliveryFee == 0 ? kMint : kInk,
                      // Free delivery reads «مجاني», a word, so it keeps no
                      // stroke.
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: SoftDivider(),
                    ),
                    InfoRow(
                      label: tr('cart.total'),
                      value: money(order.total),
                      valueColor: kBlue,
                      bold: true,
                      zeroLine: isZeroAmount(order.total),
                    ),
                    // The whole invoice's saving, in one line, so the customer
                    // sees what the shop's discounts were worth to him.
                    if (order.savedTotal > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7FBF3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.savings_rounded,
                                  size: 16, color: kSavingsGreen),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  tr('order.savedTotal'),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: kSavingsGreen,
                                  ),
                                ),
                              ),
                              Text(
                                money(order.savedTotal),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  color: kSavingsGreen,
                                ),
                              ),
                            ],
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
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child:
                  _sectionTitle(tr('checkout.deliveryAddress'), order.zoneName),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: kBlue.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: kBlue,
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${order.address.receiver} • ${order.address.label}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: kInk,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            order.address.fullDetails,
                            style: const TextStyle(
                              fontSize: 10,
                              color: kMuted,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone_rounded,
                                size: 13,
                                color: kMint,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                order.address.phone,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: kInkSoft,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Icon(
                                Icons.timer_rounded,
                                size: 13,
                                color: kAmber,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  etaLine(order.etaMinutes, withPrefix: false),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: kInkSoft,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (order.note.trim().isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFAEC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kAmber.withValues(alpha: .24)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.edit_note_rounded,
                        color: kAmber,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.note,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF8A5A00),
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 180)),
        ],
      ),
      bottomNavigationBar: _bottomBar(context, state, order),
    );
  }

  /// The animation that belongs to this order's state. One big piece of art,
  /// not a small badge: the state is the thing the customer opened the screen
  /// for, so it gets the room.
  static String orderStateLottie(OrderStatus status) => switch (status) {
        OrderStatus.awaitingPayment ||
        OrderStatus.awaitingMerchant =>
          'assets/lottie/shopping_basket.json',
        OrderStatus.confirmed => 'assets/lottie/order_confirmed.json',
        OrderStatus.preparing => 'assets/lottie/order_preparing.json',
        OrderStatus.onTheWay => 'assets/lottie/order_riding.json',
        OrderStatus.delivered => 'assets/lottie/order_delivered.json',
        OrderStatus.cancelled => 'assets/lottie/cart_empty.json',
      };

  /// The source illustrations sit inside a square canvas with a lot of empty
  /// margin, so each is zoomed to fill the hero card instead of floating small.
  static const Map<String, double> _lottieZoom = {
    'assets/lottie/order_received.json': 1.25,
    'assets/lottie/order_confirmed.json': 1.5,
    'assets/lottie/order_preparing.json': 1.25,
    'assets/lottie/order_riding.json': 1.4,
    'assets/lottie/order_delivered.json': 1.2,
  };

  Widget _lottieHero(BuildContext context, Order order) {
    // A tall phone has room to spare under the status line; the illustration
    // grows into it instead of leaving a gap above the fixed action bar.
    final room = MediaQuery.of(context).size.height;
    final side = (room * 0.26).clamp(200.0, 300.0);
    return LottieArt(
      orderStateLottie(order.status),
      width: side,
      height: side,
      fit: BoxFit.contain,
      fallback: Icon(order.status.icon, color: kBlue, size: 56),
    );
  }

  Widget _hero(BuildContext context, Order order) {
    final top = MediaQuery.of(context).padding.top;
    // A delivered order has no arrival estimate left to count down: the header
    // shows when it actually arrived instead of a number that stopped meaning
    // anything the moment the captain handed it over.
    final deliveredAt = order.deliveredAt;
    final arrivalAt = DateTime.now().add(Duration(minutes: order.etaMinutes));
    final hour12 = arrivalAt.hour % 12 == 0 ? 12 : arrivalAt.hour % 12;
    final arrival = toArabicDigits(
        '$hour12:${arrivalAt.minute.toString().padLeft(2, '0')}') +
        ' ${arrivalAt.hour < 12 ? 'ص' : 'م'}';
    return Container(
      padding: EdgeInsets.fromLTRB(16, top + 8, 16, 12),
      decoration: const BoxDecoration(color: Color(0xFFF3F6FD)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleIconButton(
                icon: backArrow(context),
                background: Colors.white,
                foreground: kInk,
                shadow: true,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'تتبع الطلب',
                    style: const TextStyle(
                      color: kInk,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFE1EAFF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  order.code,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: kBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (deliveredAt != null)
            Text(
              clockTime(deliveredAt),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: kInk,
                fontSize: 40,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  toArabicDigits('${order.etaMinutes}'),
                  style: const TextStyle(
                    color: kInk,
                    fontSize: 58,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 10),
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Text(
                    'دقيقة',
                    style: TextStyle(
                      color: kInkSoft,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            deliveredAt != null
                ? 'طلبك وصل · ${clockTime(deliveredAt)}'
                : 'باقية على وصول طلبك · $arrival',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: kBlue,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          if (order.status != OrderStatus.onTheWay)
            Center(child: _lottieHero(context, order)),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            child: Text(
              order.statusHeadline,
              key: ValueKey('${order.status}-${order.dispatchedAt != null}'),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(
                color: kInk,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                height: 1.25,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.statusSubline,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(color: kInkSoft, fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE3E9F5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.schedule_rounded, color: kBlue, size: 17),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    deliveredAt != null
                        ? 'اتسلّم ${clockTime(deliveredAt)}'
                        : etaLine(order.etaMinutes),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: kInk,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  money(order.total),
                  style: const TextStyle(
                    color: kInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Order lines with substitution state ─────────────────────────────────

  Widget _lineEntry(
    BuildContext context,
    AppState state,
    Order order,
    CartLine line,
  ) {
    final removed = line.lineStatus == 'removed';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Opacity(
            opacity: removed ? 0.45 : 1,
            child: Row(
              children: [
                ProductArt(product: line.product, size: 52, radius: 14),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        line.product.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                          decoration:
                              removed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${displayUnitWord(line.product.unit)} • ${money(line.product.price)}',
                        style: const TextStyle(fontSize: 9.5, color: kMuted),
                      ),
                      // What the shop's discount took off this line, kept on the
                      // order itself so the invoice still shows it later.
                      if (line.listPrice case final was?) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Text(
                              money(was * line.quantity),
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: kMuted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: kSavingsGreen,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                tr('ui.savedAmount', vars: {
                                  'amount':
                                      trNum(line.savedAmount.roundToDouble()),
                                }),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  height: 1.15,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (line.lineStatus == 'substituted')
                        Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: _LineChip(
                            label: tr('order.swapped'),
                            color: kMint,
                          ),
                        )
                      else if (removed)
                        Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: _LineChip(
                            label: tr('order.removed'),
                            color: kRose,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      line.isWeighed
                          ? weightLabel(line.quantity)
                          : '× ${trNum(line.quantity.toInt())}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: kMuted,
                      ),
                    ),
                    if (line.wasWeighed && line.weightDifference != 0)
                      Text(
                        '${line.weightDifference > 0 ? '+' : ''}${weightLabel(line.weightDifference.abs())}'
                        '${line.weightDifference > 0 ? tr('order.weightMore') : tr('order.weightLess')}',
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          color: kMuted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 10),
                Text(
                  removed ? money(0) : money(line.total),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          if (line.lineStatus == 'substitute_offered')
            _substitutionCard(context, state, order, line),
        ],
      ),
    );
  }

  Widget _substitutionCard(
    BuildContext context,
    AppState state,
    Order order,
    CartLine line,
  ) {
    final options = line.substituteOptions;
    final choices = options.length > 1;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kAmber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kAmber.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.swap_horiz_rounded, size: 16, color: kAmber),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  choices
                      ? tr('order.shopSuggestsCount',
                          vars: {'count': trNum(options.length)})
                      : tr('order.shopSuggestsOne'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          if (!choices)
            Text(
              tr('order.substituteOne', vars: {
                'name': line.product.displayName,
                'substitute': line.substituteName ?? '',
                'price': money(line.substitutePrice ?? line.product.price),
              }),
              style: const TextStyle(fontSize: 11, color: kMuted, height: 1.5),
            )
          else ...[
            Text(
              tr('order.substituteChoose', vars: {'name': line.product.displayName}),
              style: const TextStyle(fontSize: 11, color: kMuted, height: 1.5),
            ),
            const SizedBox(height: 10),
            for (var index = 0; index < options.length; index++)
              Padding(
                padding: EdgeInsets.only(
                    bottom: index == options.length - 1 ? 0 : 8),
                child: _substituteOptionRow(
                  context,
                  state,
                  order,
                  line,
                  options[index],
                  index,
                ),
              ),
          ],
          SizedBox(height: 10),
          if (!choices)
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: tr('order.acceptSubstitute'),
                    height: 38,
                    onTap: () => _respondSubstitution(
                      context,
                      state,
                      order,
                      line,
                      accept: true,
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: SoftButton(
                    label: tr('order.reject'),
                    color: kRose,
                    expand: true,
                    height: 38,
                    onTap: () => _confirmReject(
                      context,
                      state,
                      order,
                      line,
                    ),
                  ),
                ),
              ],
            )
          else
            SoftButton(
              label: tr('order.rejectAll'),
              color: kRose,
              expand: true,
              height: 38,
              onTap: () => _confirmReject(
                context,
                state,
                order,
                line,
              ),
            ),
        ],
      ),
    );
  }

  /// One substitute out of the list: what it is, what it costs, and the button
  /// that takes it instead of the sold-out line.
  Widget _substituteOptionRow(
    BuildContext context,
    AppState state,
    Order order,
    CartLine line,
    SubstituteOption option,
    int index,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kAmber.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  option.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  money(option.price),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: kBlue,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          SoftButton(
            label: tr('order.acceptThis'),
            color: kBlue,
            height: 34,
            onTap: () => _respondSubstitution(
              context,
              state,
              order,
              line,
              accept: true,
              optionIndex: index,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _respondSubstitution(
    BuildContext context,
    AppState state,
    Order order,
    CartLine line, {
    required bool accept,
    int optionIndex = 0,
  }) async {
    final ok = await state.respondSubstitution(
      order,
      line,
      accept,
      optionIndex: optionIndex,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? accept
                  ? line.hasSubstituteChoices
                      ? tr('order.acceptedChosen')
                      : tr('order.acceptedOne')
                  : tr('order.rejectedLine')
              : state.paymentError ?? tr('order.somethingWrong'),
        ),
      ),
    );
  }

  Future<void> _confirmReject(
    BuildContext context,
    AppState state,
    Order order,
    CartLine line,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          line.hasSubstituteChoices
              ? tr('order.rejectAllQuestion')
              : tr('order.rejectQuestion'),
        ),
        content: Text(
          line.hasSubstituteChoices
              ? tr('order.rejectAllBody', vars: {'name': line.product.displayName})
              : tr('order.rejectBody', vars: {'name': line.product.displayName}),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(tr('common.back')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(tr('order.rejectSubstitute')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _respondSubstitution(context, state, order, line, accept: false);
    }
  }

  /// The assigned driver: chat + call once a driver claims the order.
  Widget _driverCard(Order order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kMint.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kMint.withValues(alpha: .25)),
      ),
      child: Row(
        children: [
          order.driverPhotoUrl.isNotEmpty
              ? CircleAvatar(
                  radius: 24,
                  backgroundColor: kMint.withValues(alpha: .13),
                  backgroundImage: NetworkImage(order.driverPhotoUrl),
                  child: null,
                )
              : Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: kMint.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.delivery_dining_rounded,
                    color: kMint,
                    size: 20,
                  ),
                ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  captainLabel(order.driverName),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                SizedBox(height: 4),
                DriverRatingSummary(orderId: order.id),
                if (order.driverPlateNumber.isNotEmpty)
                  Text(
                      tr('order.plateLine', vars: {
                        'plate': order.driverPlateNumber,
                        'model': order.driverVehicleModel,
                      }),
                      style: const TextStyle(fontSize: 11, color: kInkSoft)),
                if (order.driverPhone.isNotEmpty)
                  Text(order.driverPhone,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 11, color: kInk)),
                SizedBox(height: 2),
                Text(
                  // No emoji here: on a device without a colour emoji font it
                  // renders as a bare box after the sentence.
                  order.deliveredAt != null
                      ? tr('order.driverDelivered')
                      : order.dispatchedAt != null
                          ? tr('order.driverPickedUp')
                          : tr('order.driverPicking'),
                  style: const TextStyle(fontSize: 9.5, color: kMuted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.chat_bubble_rounded, color: kBlue),
            tooltip: tr('order.chatWithDriver'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderChatPage(
                    orderId: order.id,
                    title: tr('order.chatTitle', vars: {'code': order.code}),
                    myRole: 'customer',
                  ),
                ),
              );
            },
          ),
          if (order.driverPhone.isNotEmpty)
            IconButton(
              icon: Icon(Icons.call_rounded, color: kMint),
              tooltip: tr('order.callDriver'),
              onPressed: () async {
                final uri = Uri.tryParse('tel:${order.driverPhone}');
                if (uri != null) await launchUrl(uri);
              },
            ),
        ],
      ),
    );
  }

  Widget _pickupPhotoCard(Order order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('order.pickupPhoto'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: CachedNetworkImage(
              imageUrl: order.pickupPhotoUrl,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard(Order order) {
    final online = order.paymentMethod.isOnline;
    // Charged mode has no hold to show: the card was taken at checkout, so a
    // payment still marked authorized reads as paid instead of as a hold.
    final paidState =
        order.paymentState == PaymentState.authorized && cardChargedAtCheckout
            ? PaymentState.captured
            : order.paymentState;
    // The money landed after the order died. Neither "paid" nor "cancelled" is
    // the truth on its own, so this line overrides both until it is settled.
    final (Color color, IconData icon, String title, String body) =
        order.needsReview
            ? (
                kRose,
                Icons.report_gmailerrorred_rounded,
                tr('order.paidAfterCancel'),
                tr('order.paidAfterCancelBody'),
              )
            : switch (paidState) {
                PaymentState.authorized => (
                    kAmber,
                    Icons.lock_clock_rounded,
                    PaymentCopy.authorizedTitle,
                    PaymentCopy.authorizedBody(
                      money(order.total),
                      order.paymentMethod.label,
                    ),
                  ),
                PaymentState.captured => (
                    kMint,
                    Icons.verified_rounded,
                    PaymentCopy.paidTitle,
                    PaymentCopy.paidBody(
                      money(order.total),
                      order.capturedAt == null
                          ? null
                          : clockText(order.capturedAt!),
                    ),
                  ),
                PaymentState.cashOnDelivery => (
                    kBlue,
                    Icons.payments_rounded,
                    tr('checkout.cashOnDelivery'),
                    order.deliveredAt != null
                        ? tr('order.cashPaid', vars: {'total': money(order.total)})
                        : tr('order.cashBody',
                            vars: {'total': money(order.total)}),
                  ),
                PaymentState.refunded => (
                    kMuted,
                    Icons.undo_rounded,
                    PaymentCopy.refundedTitle,
                    PaymentCopy.refundedBody,
                  ),
                PaymentState.failed => (
                    kRose,
                    Icons.error_outline_rounded,
                    tr('order.paymentFailed'),
                    tr('order.paymentFailedBody'),
                  ),
                PaymentState.none => order.status == OrderStatus.awaitingPayment
                    ? (
                        kAmber,
                        Icons.credit_card_rounded,
                        tr('order.awaitingPayment'),
                        tr('order.awaitingPaymentBody'),
                      )
                    : (
                        const Color(0xFF3D4C68),
                        Icons.info_outline_rounded,
                        tr('order.notPaid'),
                        online
                            ? tr('order.notPaidOnline')
                            : tr('checkout.cashOnDelivery'),
                      ),
              };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: order.paymentState == PaymentState.none
                        ? const Color(0xFF44536F)
                        : kInkSoft,
                    height: 1.6,
                  ),
                ),
                if ((order.paymentReference ?? '').isNotEmpty) ...[
                  SizedBox(height: 6),
                  Text(
                    tr('order.reference',
                        vars: {'ref': order.paymentReference ?? ''}),
                    style: const TextStyle(fontSize: 9, color: kMuted),
                  ),
                ],
                if (order.paymentState == PaymentState.authorized &&
                    order.paymentPageUrl != null) ...[
                  SizedBox(height: 10),
                  SoftButton(
                    label: tr('checkout.payOnline'),
                    icon: Icons.lock_rounded,
                    color: kMint,
                    expand: true,
                    height: 38,
                    onTap: () async {
                      final state = AppScope.of(context, listen: false);
                      await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => PaymentCheckoutPage(
                            checkoutUrl: order.paymentPageUrl!,
                          ),
                        ),
                      );
                      await state.awaitPayment(order.id);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fawryCard(BuildContext context, Order order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0A1B4F), Color(0xFF173B9E)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(Icons.storefront_rounded, color: kSky, size: 26),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('order.fawryForPayment'),
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 9.5,
                  ),
                ),
                Text(
                  order.fawryCode!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    letterSpacing: 5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          SoftButton(
            label: tr('order.copy'),
            icon: Icons.copy_rounded,
            color: kSky,
            height: 38,
            onTap: () => _toast(context, tr('order.fawryCopied')),
          ),
        ],
      ),
    );
  }

  Widget _trackerCard(Order order) {
    final current = order.timelineStep;
    // Delivered means the whole track is behind the customer, so the last
    // circle is a tick like the rest, not an open ring still waiting.
    final done = order.deliveredAt != null ? 5 : current;
    final labels = <String>[
      tr('order.stepReceived'),
      tr('order.stepConfirmed'),
      tr('order.stepPreparing'),
      tr('order.stepOnTheWay'),
      tr('order.stepDelivered'),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i < done
                        ? kBlue
                        : (i == done ? Colors.white : const Color(0xFFEDF1F9)),
                    shape: BoxShape.circle,
                    border: i == done
                        ? Border.all(color: kBlue, width: 2.5)
                        : null,
                  ),
                  child: i < done
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 22)
                      : Text(
                          toArabicDigits('${i + 1}'),
                          style: TextStyle(
                            color: i == done ? kBlue : kMuted,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                ),
                const SizedBox(height: 7),
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: i == done ? kBlue : kMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _sectionTitle(String title, String trailing) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
        ),
        Text(
          trailing,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 9.5, color: kMuted),
        ),
      ],
    );
  }

  Widget _bottomBar(BuildContext context, AppState state, Order order) {
    final delivered = order.status == OrderStatus.delivered;
    final cancelled = order.status == OrderStatus.cancelled;

    Widget? primary;
    String? primaryLabel;
    IconData? primaryIcon;
    VoidCallback? primaryAction;

    if (!delivered && !cancelled && order.driverName.isNotEmpty) {
      primaryLabel = 'شات مع الكابتن';
      primaryIcon = Icons.chat_bubble_rounded;
      primaryAction = () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderChatPage(
              orderId: order.id,
              title: tr('order.chatTitle', vars: {'code': order.code}),
              myRole: 'customer',
            ),
          ),
        );
      };
    } else if (delivered) {
      primaryLabel = tr('order.orderAgain');
      primaryIcon = Icons.replay_rounded;
      primaryAction = () {
        state.reorder(order);
        state.selectTab(2);
        Navigator.of(context).popUntil((route) => route.isFirst);
      };
    }

    if (primaryAction != null) {
      primary = PrimaryButton(
        label: primaryLabel!,
        icon: primaryIcon,
        onTap: primaryAction,
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A0A1433),
            blurRadius: 26,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
          child: Row(
            children: [
              if (delivered) ...[
                SoftButton(
                  label: tr('order.haveProblem'),
                  icon: Icons.report_problem_outlined,
                  color: kRose,
                  height: 50,
                  // One screen for questions, complaints and support: the
                  // conversation with the shop, not a separate form.
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AskOsmanPage(),
                    ),
                  ),
                ),
                SizedBox(width: 9),
              ],
              if (!delivered && !cancelled) ...[
                SoftButton(
                  label: tr('order.cancel'),
                  icon: Icons.close_rounded,
                  color: kRose,
                  height: 50,
                  onTap: () => _cancel(context, state, order),
                ),
                SizedBox(width: 9),
              ],
              if (primary != null)
                Expanded(child: primary)
              else
                Expanded(
                  child: PrimaryButton(
                    label: tr('order.keepShopping'),
                    icon: Icons.shopping_bag_rounded,
                    onTap: () {
                      state.selectTab(0);
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cancel(
    BuildContext context,
    AppState state,
    Order order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(tr('order.cancelQuestion')),
        // The dialog says what cancelling does to the money, from the same
        // place that decides whether a refund is asked for.
        content: Text(cancelMoneyFor(order).body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('common.back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: kRose),
            child: Text(tr('order.cancelOrder')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final money = cancelMoneyFor(order);
    final done = await state.cancelOrder(order.id);
    if (!context.mounted) return;
    if (done == null) {
      // The money could not go back, so the order was left alone.
      _toast(context, state.paymentError ?? tr('order.cancelFailed'));
      return;
    }
    _toast(
      context,
      money.refunds
          ? tr('order.cancelledRefundCard')
          : money.releases
              ? tr('order.cancelledReleased')
              : tr('order.cancelled'),
    );
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _LineChip extends StatelessWidget {
  const _LineChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
