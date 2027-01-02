import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/config.dart';
import '../core/payment_copy.dart';
import 'address_map_page.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../services/biometric_service.dart';
import '../services/supabase_service.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/motion.dart';
import '../widgets/lottie_art.dart';
import '../widgets/ui.dart';
import 'payment_checkout_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

/// A time the way the shop says it: ٩:٠٠ ص.
String _shopClock(DateTime at) {
  final local = at.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  return '${trNum('$hour:$minute')} ${local.hour < 12 ? 'ص' : 'م'}';
}

/// The captain's tip, drawn the way the approved mock has it: the captain's
/// face, the amounts, a stepper for anything in between, and the line that
/// says what it adds to the total. Optional, five pounds to a hundred, and
/// nothing at all is a real answer.
Widget _tipCard(BuildContext context, AppState state) {
  const presets = [5.0, 10.0, 20.0, 50.0];
  final chosen = state.tipEgp;
  final custom = chosen > 0 && !presets.any((v) => (v - chosen).abs() < 0.01);
  Widget pill(String label, bool on, VoidCallback onTap,
          {bool dashed = false, bool strong = false}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? kMint.withValues(alpha: 0.12) : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: on ? kMint : (dashed ? kBlue : kLine),
              width: on ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: on
                  ? kMint
                  : (dashed ? kBlue : (strong ? kInk : kInk)),
            ),
          ),
        ),
      );
  Widget step(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 30,
          child: Icon(icon, size: 17, color: kBlue),
        ),
      );
  final stepBy = chosen <= 0 ? 5.0 : (chosen >= 100 ? 100.0 : chosen + 5);
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: kLine),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipOval(
              child: Container(
                width: 30,
                height: 30,
                color: const Color(0xFFE8F0FE),
                child: Image.asset('assets/othman_mascot.png',
                    fit: BoxFit.cover, alignment: Alignment.topCenter),
              ),
            ),
            const SizedBox(width: 7),
            // The title gives up its width first: the amount on the right
            // must stay whole, and the row used to run 205px off the card.
            Flexible(
              child: Text(tr('tip.title'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w900, color: kInk)),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(tr('tip.optional'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w700, color: kMuted)),
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chosen > 0 ? money(chosen) : tr('tip.noTip'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: chosen > 0 ? kMint : kMuted,
                  ),
                ),
                Text('${tr('tip.totalIs')} ${money(state.total)}',
                    style: const TextStyle(fontSize: 10.5, color: kMuted)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: pill(tr('tip.noTip'), chosen <= 0, () => state.setTip(0),
                    strong: true),
              ),
              for (final value in presets)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: pill(trNum(value.round()),
                      (chosen - value).abs() < 0.01, () => state.setTip(value)),
                ),
              pill('+ ${tr('tip.custom')}', custom,
                  () => _askTip(context, state),
                  dashed: true),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F4F9),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  step(Icons.remove_rounded, () {
                    if (chosen <= 0) return;
                    final next = chosen - 5;
                    state.setTip(next < 5 ? 0 : next);
                  }),
                  Text(trNum(chosen.round()),
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: kInk)),
                  step(Icons.add_rounded, () => state.setTip(stepBy)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(tr('tip.unit'),
                style: const TextStyle(fontSize: 10.5, color: kMuted)),
          ],
        ),
        if (chosen > 0) ...[
          const SizedBox(height: 8),
          Text('+${money(chosen)} ${tr('tip.onTotal')}',
              style: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w900, color: kMint)),
        ],
      ],
    ),
  );
}

/// «مبلغ تاني»: a small sheet with a number, kept between five and a
/// hundred pounds.
Future<void> _askTip(BuildContext context, AppState state) async {
  final field = TextEditingController(
      text: state.tipEgp >= 5 ? state.tipEgp.round().toString() : '');
  final answer = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(tr('tip.customTitle'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: field,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              suffixText: 'ج.م',
              helperText: tr('tip.range'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('common.cancel'))),
        TextButton(
          onPressed: () => Navigator.pop(ctx, double.tryParse(field.text.trim())),
          child: Text(tr('common.ok')),
        ),
      ],
    ),
  );
  if (answer == null) return;
  // Nothing between one and four pounds: it is either no tip or the floor.
  final pounds = answer.roundToDouble();
  state.setTip(pounds < 5 ? 5 : pounds);
}

class _CheckoutPageState extends State<CheckoutPage> {
  PaymentMethod _method = PaymentMethod.cash;
  int _eta = 25;
  final TextEditingController _note = TextEditingController();
  final TextEditingController _promo = TextEditingController();

  /// The methods the customer can choose. Cash works today; the card and the
  /// wallet are listed as real choices and only fail when the payment is
  /// actually attempted, because no gateway is wired yet.
  static const List<PaymentMethod> _visibleMethods = [
    PaymentMethod.cash,
    PaymentMethod.card,
    PaymentMethod.wallet,
    PaymentMethod.osmanPay,
  ];
  final Set<PaymentMethod> _enabledMethods = {...PaymentMethod.values};

  /// True while the live prices of the cart are being re-read.
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    final state = AppScope.of(context, listen: false);
    _eta = state.zone?.etaMinutes ?? 25;
    _promo.text = state.promoCode ?? '';
    // The split settings decide the fee for a big order, so they are read
    // before the customer sees a total.
    unawaited(state.loadSplit());
    // The total has to carry the chosen method's fee from the first frame,
    // not only after the customer taps a tile.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) state.setPaymentMethodInView(_method);
    });
    if (state.promoCode != null) {
      // After the frame: the preview notifies listeners, and a state change
      // during the first build would trip the framework.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          AppScope.of(context, listen: false).previewPromo(immediate: true),
        );
      });
    }
    unawaited(_loadPaymentConfig());
  }

  Future<void> _loadPaymentConfig() async {
    final result = await SupabaseService.instance.invoke('payment-config', {});
    if (!mounted || result == null) return;
    setState(() {
      final methods = result['methods'];
      if (methods is Map) {
        final parsed = <PaymentMethod>{
          for (final m in PaymentMethod.values)
            if (methods[m.name] != false) m,
        };
        if (parsed.isNotEmpty) {
          _enabledMethods
            ..clear()
            ..addAll(parsed);
        }
      }
      if (!_enabledMethods.contains(_method)) {
        _method = PaymentMethod.cash;
      }
    });
  }

  @override
  void dispose() {
    _note.dispose();
    _promo.dispose();
    super.dispose();
  }

  /// The code is only stored here. What it is worth is the server's answer
  /// when the order is created, so nothing on this page prices it.
  void _applyPromo(AppState state) {
    final code = _promo.text.trim();
    if (code.isEmpty) {
      state.clearPromo();
      return;
    }
    state.setPromoCode(code);
    _promo.text = state.promoCode ?? '';
    unawaited(state.previewPromo(immediate: true));
    FocusScope.of(context).unfocus();
  }

  Future<void> _pay() async {
    // Last gate before money: nothing in the cart may be out of stock.
    final gone = AppScope.of(context, listen: false).outOfStockLines;
    if (gone.isNotEmpty) {
      final names = gone.map((line) => line.product.displayName).join(listSep());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(tr('checkout.goneFirst', vars: {'names': names})),
        ));
      return;
    }
    final state = AppScope.of(context, listen: false);
    if (state.cartIsEmpty || _checking) return;
    // A code the server has already refused stops here, in its own words,
    // instead of failing when the order is written.
    final preview = state.promoPreview;
    if (preview != null && !preview.ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(
            preview.message.isEmpty
                ? tr('checkout.promoRejected')
                : preview.message,
          ),
        ));
      return;
    }
    // Re-read the live price of every line before the amount is shown, so the
    // number on the payment sheet is a price the site still has.
    setState(() => _checking = true);
    final changes = await state.recheckCartPrices();
    if (!mounted) return;
    setState(() => _checking = false);

    if (changes.isNotEmpty) {
      final accepted = await showAppSheet<bool>(
        context,
        (ctx) => _PriceChangeSheet(changes: changes),
        dismissible: true,
      );
      if (!mounted || accepted != true) return;
    } else if (state.cartPriceUnchecked.isNotEmpty) {
      final proceed = await showAppSheet<bool>(
        context,
        (ctx) => _UnverifiedPriceSheet(names: state.cartPriceUnchecked),
        dismissible: true,
      );
      if (!mounted || proceed != true) return;
    }
    if (!mounted) return;

    final order = await showAppSheet<Order>(
      context,
      (ctx) => _PaymentSheet(
        method: _method,
        amount: state.total,
        etaMinutes: _eta,
        note: _note.text,
        promoCode: state.promoCode,
      ),
      dismissible: true,
    );
    if (!mounted || order == null) return;
    await showAppSheet<void>(
      context,
      (ctx) => OrderSuccessSheet(order: order),
      dismissible: false,
    );
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    state.selectTab(3);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppPageHeader(
              title: tr('checkout.title'),
              subtitle: tr('checkout.subtitle'),
              actions: [
                TagChip(
                  label: tr('cart.productsCount',
                      vars: {'count': trNum(state.cartCount)}),
                  bg: const Color(0xFFEAF1FF),
                  fg: kBlue,
                  fontSize: 9.5,
                ),
              ],
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                children: [
                  _addressCard(state),
                  // A social account arrives without a number, and delivery is
                  // the first thing that needs one. It sits here, on its own,
                  // and asks for nothing else: the rest of the screen works
                  // whether it is filled or not.
                  if (state.profile != null &&
                      state.profile!.phone.trim().isEmpty) ...[
                    const SizedBox(height: 12),
                    _phoneCard(state),
                  ],
                  SizedBox(height: 20),
                  Text(
                    tr('checkout.paymentMethod'),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // The shop is closed: the order still goes through, but it
                  // runs at opening, and cash cannot be collected then.
                  if (!state.storeOpen) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4E5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFFD9A8)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded,
                              size: 18, color: Color(0xFFB26A00)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.storeOpensAt == null
                                  ? 'المحل مقفول دلوقتي — طلبك هيتنفذ مع فتح المحل.'
                                  : 'المحل مقفول دلوقتي — طلبك هيتنفذ مع فتح المحل، '
                                      'وهيوصل بعد ما نفتح الساعة '
                                      '${_shopClock(state.storeOpensAt!)}.',
                              style: const TextStyle(
                                fontSize: 11,
                                height: 1.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF8A5300),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (state.minOrderEgp > state.subtotal) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDECEC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFF3C4C4)),
                      ),
                      child: Text(
                        'الحد الأدنى للطلب ${money(state.minOrderEgp)} — '
                        'ناقصك ${money(state.minOrderEgp - state.subtotal)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: kDiscountRed,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  ..._visibleMethods.map((method) {
                    // The shop's wallet is real money the customer already
                    // has, so it is offered only when it covers the order: a
                    // choice that cannot go through is not a choice.
                    final isWallet = method == PaymentMethod.osmanPay;
                    final short = isWallet &&
                        state.walletBalance < state.total;
                    final cashWhenClosed =
                        method == PaymentMethod.cash && !state.storeOpen;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _PaymentTile(
                        method: method,
                        selected: _method == method,
                        enabled: !short && !cashWhenClosed,
                        fee: state.feeFor(method),
                        note: cashWhenClosed
                            ? 'المحل مقفول — الكاش مش متاح دلوقتي'
                            : isWallet
                            ? (short
                                ? tr('method.walletShort', vars: {
                                    'balance': money(state.walletBalance),
                                    'total': money(state.total),
                                  })
                                : tr('method.walletBalance', vars: {
                                    'balance': money(state.walletBalance),
                                  }))
                            : null,
                        onTap: () {
                          setState(() => _method = method);
                          state.setPaymentMethodInView(method);
                        },
                      ),
                    );
                  }),
                  SizedBox(height: 10),
                  // The total on this card has to move with the one in the
                  // bar below, including the payment fee, so it listens to
                  // the state itself instead of riding the page's rebuild.
                  AnimatedBuilder(
                    animation: state,
                    builder: (_, __) => _tipCard(context, state),
                  ),
                  SizedBox(height: 6),
                  _protectionCard(state),
                  SizedBox(height: 18),
                  Text(
                    tr('checkout.notes'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _note,
                    maxLines: 2,
                    maxLength: 140,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: tr('checkout.notesHint'),
                      counterText: '',
                      prefixIcon: Icon(
                        Icons.edit_note_rounded,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _promoCard(state),
                  const SizedBox(height: 18),
                  _summary(state),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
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
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('checkout.total'),
                      style: TextStyle(fontSize: 9.5, color: kMuted),
                    ),
                    Text(
                      money(state.total),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 14),
                Expanded(
                  child: PrimaryButton(
                    label: _checking
                        ? tr('checkout.checkingPrices')
                        : _method == PaymentMethod.cash
                            ? tr('checkout.confirmOrder')
                            : tr('checkout.confirmAndPay'),
                    icon: Icons.lock_rounded,
                    loading: _checking,
                    onTap: _checking ? null : _pay,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// True only when the customer really has a delivery address, not the demo
  /// seed the app boots with.
  bool _hasRealAddress(AppState state) {
    final a = state.address;
    return a.hasPin || a.id.isNotEmpty || state.savedAddresses.isNotEmpty;
  }

  /// A phone number can end up in the receiver field. It must never be printed
  /// where the street belongs.
  static bool _looksLikePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9\u0660-\u0669]'), '');
    return digits.length >= 7;
  }

  /// The one thing a Google or Facebook account is missing for delivery: a
  /// number the rider can call. Saving it writes it to the account, so it is
  /// asked once and never again.
  Widget _phoneCard(AppState state) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _askPhone(state),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: kBlue.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.phone_rounded, color: kBlue, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('checkout.addPhoneTitle'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr('checkout.addPhoneBody'),
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: kMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: kMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// One field, one button. It writes the number to the account through the
  /// same function the sign-in screen uses, so nothing can drift.
  Future<void> _askPhone(AppState state) async {
    final controller = TextEditingController();
    String? error;
    final saved = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 18, 20, 22 + MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr('checkout.addPhoneTitle'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tr('checkout.addPhoneBody'),
                style: const TextStyle(fontSize: 12, color: kMuted, height: 1.7),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                keyboardType: TextInputType.phone,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: tr('checkout.addPhoneField'),
                  errorText: error,
                  prefixIcon: const Icon(Icons.phone_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: tr('common.save'),
                onTap: () {
                  final phone = normalizePhone(controller.text);
                  if (!isValidEgyptianPhone(phone)) {
                    setSheet(() => error = tr('auth.completePhoneError'));
                    return;
                  }
                  Navigator.pop(sheetContext, phone);
                },
              ),
            ],
          ),
        ),
      ),
    );
    controller.dispose();
    if (saved == null || !mounted) return;
    final client = SupabaseService.instance.client;
    if (client == null) return;
    try {
      await client.rpc('customer_set_phone', params: {'p_phone': saved});
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(tr('auth.socialPhoneFailed')),
        ));
      debugPrint('Saving the delivery number failed: $error');
      return;
    }
    if (!mounted) return;
    state.setPhoneFromServer(saved);
  }

  Widget _addressCard(AppState state) {
    final a = state.address;
    final has = _hasRealAddress(state);
    final label = _looksLikePhone(a.label) ? '' : a.label.trim();
    final street = a.fullDetails.trim();
    final headline = !has
        ? tr('checkout.addAddress')
        : label.isNotEmpty
            ? label
            : a.zoneName.isNotEmpty
                ? a.zoneName
                : street;
    final sub = !has
        ? tr('checkout.tapToSetPlace')
        : street.isNotEmpty && street != headline
            ? street
            : tr('checkout.setLocation');
    // The zone line belongs to the address itself, not to whatever zone the
    // last lookup left on the state.
    final zone = state.zones.where((z) => z.name == a.zoneName).firstOrNull;
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _pickAddress(state),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: kBlueGradient,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('checkout.deliveryAddress'),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: kInk,
                          ),
                        ),
                        Text(
                          has
                              ? tr('checkout.weDeliverTo')
                              : tr('checkout.needAddress'),
                          style: const TextStyle(fontSize: 9, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                  SoftButton(
                    label: has ? tr('checkout.change') : tr('checkout.add'),
                    icon: has ? Icons.edit_rounded : Icons.add_rounded,
                    height: 34,
                    onTap: () => _pickAddress(state),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                headline,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: has ? kInk : kBlue,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style:
                    const TextStyle(fontSize: 10.5, color: kMuted, height: 1.5),
              ),
              if (has && (zone != null || a.zoneName.isNotEmpty)) ...[
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.pin_drop_rounded, size: 14, color: kMint),
                    SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        zone == null
                            ? a.zoneName
                            // The fee is in the totals below, once. Repeating
                            // it here was the same number twice on one screen.
                            : tr('checkout.zoneLineNoFee', vars: {
                                'zone': zone.name,
                                'minutes': trNum(zone.etaMinutes),
                              }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _protectionCard(AppState state) {
    final online = _method.isOnline;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFF8FBFF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_rounded, color: kMint, size: 20),
              SizedBox(width: 6),
              Text(
                online
                    ? tr('checkout.protectedPayment')
                    : tr('checkout.cashOnDelivery'),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            online
                ? PaymentCopy.sheetNote(money(state.total))
                : tr('checkout.cashBody', vars: {'total': money(state.total)}),
            style: const TextStyle(
              fontSize: 9.5,
              color: kMuted,
              height: 1.7,
            ),
          ),
          SizedBox(height: 10),
          Row(
            children: [
              // The three steps stay on one line; each one gives up its own
              // width first, so a long label shortens instead of pushing the
              // last step off the card.
              Flexible(
                child: _MiniStep(
                  icon: Icons.lock_outline_rounded,
                  label: tr('checkout.confirm'),
                  color: kBlue,
                ),
              ),
              _StepArrow(),
              Flexible(
                child: _MiniStep(
                  icon: Icons.storefront_rounded,
                  label: online ? tr('checkout.hold') : tr('checkout.collect'),
                  color: kAmber,
                ),
              ),
              _StepArrow(),
              Flexible(
                child: _MiniStep(
                  icon: Icons.check_circle_outline_rounded,
                  label: online ? tr('checkout.discount') : tr('checkout.pay'),
                  color: kMint,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _promoCard(AppState state) {
    final applied = state.promoCode;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: kMint.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.local_offer_rounded,
                  color: kMint,
                  size: 19,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('checkout.promoTitle'),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    Text(
                      tr('checkout.promoSub'),
                      style: TextStyle(fontSize: 10, color: kMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promo,
                  textDirection: TextDirection.ltr,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .6,
                  ),
                  decoration: InputDecoration(
                    hintText: tr('checkout.promoFieldHint'),
                    prefixIcon: Icon(
                      Icons.confirmation_number_rounded,
                      size: 19,
                    ),
                  ),
                  onChanged: (value) {
                    // Only a finished-looking code is worth a round trip; the
                    // state debounces the rest.
                    if (value.trim().length >= 3) state.setPromoCode(value);
                  },
                  onSubmitted: (_) => _applyPromo(state),
                ),
              ),
              SizedBox(width: 8),
              SoftButton(
                label: tr('cart.apply'),
                height: 46,
                onTap: () => _applyPromo(state),
              ),
            ],
          ),
          if (applied != null) ...[
            const SizedBox(height: 10),
            _promoStatus(state),
          ],
        ],
      ),
    );
  }

  /// What the server said about the code: the discount it is worth, or the
  /// sentence it refused with.
  Widget _promoStatus(AppState state) {
    final preview = state.promoPreview;
    final loading = state.promoPreviewLoading;
    final refused = preview != null && !preview.ok;
    final color = refused ? kRose : kMint;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Row(
        children: [
          if (loading)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: color,
              ),
            )
          else
            Icon(
              refused ? Icons.error_rounded : Icons.check_circle_rounded,
              color: color,
              size: 18,
            ),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('cart.code', vars: {'code': state.promoCode ?? ''}),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  loading
                      ? tr('checkout.checkingCode')
                      : refused
                          ? (preview.message.isEmpty
                              ? tr('checkout.codeRejected')
                              : preview.message)
                          : state.promoLabel ?? '',
                  style: TextStyle(
                    fontSize: 10,
                    color: refused ? kRose : kMint,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              state.clearPromo();
              _promo.clear();
            },
            icon: const Icon(Icons.close_rounded, color: kMuted, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _summary(AppState state) {
    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                tr('checkout.summary'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const Spacer(),
              Text(
                tr('cart.productsCount',
                    vars: {'count': trNum(state.cartCount)}),
                style: const TextStyle(fontSize: 9.5, color: kMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...state.cart.take(4).map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    children: [
                      Text(line.product.emoji,
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          '${line.product.displayName} × ${trNum(line.quantity)}'
                          '${line.product.unit.trim().isEmpty ? '' : ' ${displayUnitWord(line.product.unit)}' }',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: kInkSoft,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        money(line.total),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (state.cartSaved > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.savings_rounded,
                      size: 14, color: kSavingsGreen),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      tr('order.savedTotal'),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: kSavingsGreen,
                      ),
                    ),
                  ),
                  Text(
                    money(state.cartSaved),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: kSavingsGreen,
                    ),
                  ),
                ],
              ),
            ),
          if (state.cart.length > 4)
            Text(
              tr('checkout.moreItems',
                  vars: {'count': trNum(state.cart.length - 4)}),
              style: const TextStyle(fontSize: 9, color: kMuted),
            ),
          InfoRow(
            label: tr('checkout.vat'),
            value: money(state.vatAmount),
            zeroLine: isZeroAmount(state.vatAmount),
          ),
          if (state.vatAmount > 0)
            Text(
                state.vatAdded == 0
                    ? tr('checkout.vatIncluded')
                    : tr('checkout.vatAdded',
                        vars: {'amount': money(state.vatAdded)}),
                style: const TextStyle(fontSize: 10, color: kMuted)),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: SoftDivider(),
          ),
          InfoRow(
            label: tr('cart.subtotal'),
            value: money(state.subtotal),
            zeroLine: isZeroAmount(state.subtotal),
          ),
          if (state.discount > 0)
            InfoRow(
              label: tr('cart.discount', vars: {'code': state.promoCode ?? ''}),
              value: signedMoney(-state.discount),
              valueColor: kMint,
              zeroLine: isZeroAmount(state.discount),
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
            // A free delivery reads «مجاني», a word rather than an amount, so
            // it is left clean: no stroke on a word.
          ),
          if (state.splitNote != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  const Icon(Icons.local_shipping_outlined,
                      size: 15, color: kBlue),
                  const SizedBox(width: 6),
                  Expanded(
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
                ],
              ),
            ),
          // The two lines the total already carries but the list did not
          // name: what the way of paying costs, and what the customer chose to
          // give the captain. Same wording as the invoice.
          if (state.paymentFee > 0)
            InfoRow(
              label:
                  'رسوم الدفع (${state.paymentMethodInView?.label ?? ''})'.trim(),
              value: money(state.paymentFee),
              zeroLine: false,
            ),
          if (state.tipEgp > 0)
            InfoRow(
              label: tr('tip.title'),
              value: money(state.tipEgp),
              zeroLine: false,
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
            zeroLine: isZeroAmount(state.total),
          ),
          if (state.promoCode != null &&
              state.discount <= 0 &&
              state.promoPreview?.ok != false)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                tr('checkout.promoServerNote',
                    vars: {'code': state.promoCode ?? ''}),
                style:
                    const TextStyle(fontSize: 9.5, color: kMuted, height: 1.6),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickAddress(AppState state) async {
    if (state.savedAddresses.isEmpty) {
      await _openAddressForm(state, null);
      return;
    }
    final choice = await showAppSheet<String>(
        context, (ctx) => _AddressPickerSheet(state: state));
    if (choice == null || !mounted) return;
    if (choice == 'new') {
      await _openAddressForm(state, null);
      return;
    }
    if (choice.startsWith('edit:')) {
      final id = choice.substring(5);
      final existing =
          state.savedAddresses.where((a) => a.id == id).firstOrNull;
      await _openAddressForm(state, existing);
      return;
    }
    final existing =
        state.savedAddresses.where((a) => a.id == choice).firstOrNull;
    if (existing == null) return;
    if (!state.chooseSavedAddress(existing)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('checkout.addressOutOfZone'))),
      );
    }
  }

  Future<void> _openAddressForm(AppState state, Address? existing) async {
    final result = await showAppSheet<Address>(
        context,
        (ctx) => _AddressSheet(
            address: existing ??
                Address(
                    label: '',
                    details: '',
                    zoneName: '',
                    receiver: state.address.receiver,
                    phone: state.address.phone),
            zones: state.zones,
            defaultReceiver: state.profile?.name ?? '',
            defaultPhone: state.profile?.phone ?? ''));
    if (result != null && mounted) state.updateAddress(result);
  }
}

// ─────────────────────────────  Address picker  ─────────────────────────────

/// The sheet that lists the customer's saved addresses. Tapping a row sets it
/// and closes; the pencil opens that address for editing; the last row adds a
/// new one.
class _AddressPickerSheet extends StatelessWidget {
  const _AddressPickerSheet({required this.state});

  final AppState state;

  static String _meta(Address a, Address current, List<Zone> zones) {
    final bits = <String>[];
    final zone = zones.where((z) => z.name == a.zoneName).firstOrNull;
    if (a.hasPin && current.hasPin && a.id != current.id) {
      final km = distanceKm(a.lat, a.lng, current.lat, current.lng);
      if (km > .05)
        bits.add(tr('checkout.awayKm',
            vars: {'km': toArabicDigits(km.toStringAsFixed(1))}));
    }
    if (zone != null) {
      bits.add(
          tr('checkout.minutes', vars: {'minutes': trNum(zone.etaMinutes)}));
      bits.add(money(zone.deliveryFee));
    } else if (a.zoneName.isNotEmpty) {
      bits.add(a.zoneName);
    }
    return bits.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final current = state.address;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: tr('checkout.deliveryAddress'),
              subtitle: tr('checkout.pickAddress'),
              onClose: () => Navigator.pop(context),
            ),
            const SizedBox(height: 14),
            for (final a in state.savedAddresses) ...[
              _AddressOption(
                address: a,
                selected: a.id == current.id,
                meta: _meta(a, current, state.zones),
                onTap: () => Navigator.pop(context, a.id),
                onEdit: () => Navigator.pop(context, 'edit:${a.id}'),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 2),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.pop(context, 'new'),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: kBlue.withValues(alpha: .06),
                  border: Border.all(
                      color: kBlue.withValues(alpha: .35), width: 1.2),
                ),
                child: Row(
                  children: [
                    Icon(Icons.add_rounded, size: 19, color: kBlue),
                    SizedBox(width: 8),
                    Text(
                      tr('checkout.addNewAddress'),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: kBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressOption extends StatelessWidget {
  const _AddressOption({
    required this.address,
    required this.selected,
    required this.meta,
    required this.onTap,
    required this.onEdit,
  });

  final Address address;
  final bool selected;
  final String meta;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final label = address.label.trim().isEmpty
        ? tr('checkout.addressWord')
        : address.label.trim();
    final street = address.fullDetails.trim().isEmpty
        ? tr('checkout.setLocation')
        : address.fullDetails.trim();
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected ? kBlue.withValues(alpha: .05) : Colors.white,
          border: Border.all(
            color: selected ? kBlue : kInk.withValues(alpha: .10),
            width: selected ? 1.6 : 1.1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 19,
                color: selected ? kBlue : kMuted,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    street,
                    style: const TextStyle(
                        fontSize: 10.5, color: kInkSoft, height: 1.45),
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      meta,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: kMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.edit_rounded, size: 17, color: kMuted),
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────  Address form  ─────────────────────────

class _AddressSheet extends StatefulWidget {
  const _AddressSheet({
    required this.address,
    required this.zones,
    this.defaultReceiver = '',
    this.defaultPhone = '',
  });
  final List<Zone> zones;

  final Address address;

  /// The signed-in customer's own name and phone, for an address that has
  /// neither: the order must carry the person who ordered, not a placeholder.
  final String defaultReceiver;
  final String defaultPhone;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  GeoPoint? _pin;
  late final TextEditingController _receiver;
  late final TextEditingController _phone;
  late final TextEditingController _details;
  late final TextEditingController _label;
  late final TextEditingController _building, _apartment, _floor, _notes;

  @override
  void initState() {
    super.initState();
    if (widget.address.hasPin)
      _pin = GeoPoint(widget.address.lat, widget.address.lng);
    _receiver = TextEditingController(
        text: widget.address.receiver.trim().isEmpty
            ? widget.defaultReceiver
            : widget.address.receiver);
    _phone = TextEditingController(
        text: isUsablePhone(widget.address.phone)
            ? widget.address.phone
            : widget.defaultPhone);
    _details = TextEditingController(text: widget.address.details);
    _label = TextEditingController(text: widget.address.label);
    _building = TextEditingController(text: widget.address.building);
    _apartment = TextEditingController(text: widget.address.apartment);
    _floor = TextEditingController(text: widget.address.floor);
    _notes = TextEditingController(text: widget.address.notes);
  }

  @override
  void dispose() {
    _receiver.dispose();
    _phone.dispose();
    _details.dispose();
    _label.dispose();
    _building.dispose();
    _apartment.dispose();
    _floor.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: tr('checkout.deliveryAddress'),
              subtitle: tr('checkout.confirmDetails'),
              onClose: () => Navigator.pop(context),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _receiver,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: tr('checkout.recipientName'),
                prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: tr('auth.phoneNumber'),
                prefixIcon: Icon(Icons.phone_outlined, size: 19),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: tr('checkout.addressLabel'),
                prefixIcon: Icon(Icons.bookmark_border_rounded, size: 19),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _details,
              maxLines: 2,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: tr('checkout.street'),
                prefixIcon: Icon(Icons.location_on_outlined, size: 19),
              ),
            ),
            SizedBox(height: 12),
            TextField(
                controller: _building,
                decoration:
                    InputDecoration(labelText: tr('checkout.building'))),
            SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: TextField(
                      controller: _floor,
                      decoration:
                          InputDecoration(labelText: tr('checkout.floor')))),
              SizedBox(width: 12),
              Expanded(
                  child: TextField(
                      controller: _apartment,
                      decoration:
                          InputDecoration(labelText: tr('checkout.apartment'))))
            ]),
            SizedBox(height: 12),
            TextField(
                controller: _notes,
                maxLines: 2,
                decoration:
                    InputDecoration(labelText: tr('checkout.arrivalNotes'))),
            SizedBox(height: 12),
            OutlinedButton.icon(
                icon: Icon(Icons.map_outlined),
                label: Text(_pin == null
                    ? tr('checkout.pickOnMap')
                    : tr('checkout.changeOnMap')),
                onPressed: () async {
                  final point = await Navigator.push<GeoPoint>(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AddressMapPage(
                              address: widget.address.copyWith(
                                  hasPin: _pin != null,
                                  lat: _pin?.lat,
                                  lng: _pin?.lng),
                              zones: widget.zones)));
                  if (point != null && mounted) setState(() => _pin = point);
                }),
            SizedBox(height: 18),
            PrimaryButton(
              label: tr('checkout.saveAddress'),
              icon: Icons.check_rounded,
              onTap: () {
                // The phone goes through the same check the rest of the app
                // uses, so an eleven-digit string that is not a mobile number
                // cannot reach an order.
                final problem = _pin == null
                    ? tr('checkout.needPin')
                    : _details.text.trim().isEmpty
                        ? tr('checkout.needDetails')
                        : validateReceiverPhone(
                            receiver: _receiver.text,
                            phone: _phone.text,
                          );
                if (problem != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(problem)));
                  return;
                }
                Navigator.pop(
                  context,
                  Address(
                    id: widget.address.id,
                    building: _building.text.trim(),
                    apartment: _apartment.text.trim(),
                    floor: _floor.text.trim(),
                    notes: _notes.text.trim(),
                    label: _label.text.trim().isEmpty
                        ? tr('checkout.home')
                        : _label.text.trim(),
                    details: _details.text.trim(),
                    zoneName: widget.address.zoneName,
                    receiver: _receiver.text.trim(),
                    phone: _phone.text.trim(),
                    hasPin: _pin != null,
                    lat: _pin?.lat ?? widget.address.lat,
                    lng: _pin?.lng ?? widget.address.lng,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────  Payment tile  ─────────────────────────────

/// Shown at the moment money moves, when the market site moved a price.
class _PriceChangeSheet extends StatelessWidget {
  const _PriceChangeSheet({required this.changes});

  final List<PriceChange> changes;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: tr('checkout.pricesChanged'),
              subtitle: tr('checkout.pricesChangedSub'),
              icon: Icons.sync_rounded,
              onClose: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kAmber.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kAmber.withValues(alpha: .32)),
              ),
              child: Column(
                children: [
                  for (final change in changes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              change.name,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: kInk,
                              ),
                            ),
                          ),
                          Text(
                            money(change.oldPrice),
                            style: const TextStyle(
                              fontSize: 11,
                              color: kMuted,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            money(change.newPrice),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: change.wentUp ? kRose : kMint,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Text(
                  tr('checkout.newTotal'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
                const Spacer(),
                Text(
                  money(state.total),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: kBlue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 14),
            PrimaryButton(
              label: tr('checkout.acceptPrice'),
              icon: Icons.check_rounded,
              onTap: () => Navigator.pop(context, true),
            ),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  tr('checkout.editCart'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: kMuted,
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

/// Shown when the market site did not answer, so a price could not be
/// verified. The order may continue at the catalog price, never silently.
class _UnverifiedPriceSheet extends StatelessWidget {
  const _UnverifiedPriceSheet({required this.names});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: tr('checkout.pricesUnknown'),
              subtitle: tr('checkout.pricesUnknownSub'),
              icon: Icons.wifi_off_rounded,
              onClose: () => Navigator.pop(context, false),
            ),
            SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kRose.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kRose.withValues(alpha: .3)),
              ),
              child: Text(
                tr('checkout.pricesUnknownBody',
                    vars: {'names': names.join(listSep())}),
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.6,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
            ),
            SizedBox(height: 14),
            PrimaryButton(
              label: tr('checkout.continueCatalogue'),
              icon: Icons.arrow_forward_rounded,
              onTap: () => Navigator.pop(context, true),
            ),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  tr('common.back'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: kMuted,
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

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.method,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    this.note,
    this.fee = 0,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  /// False when this way of paying cannot go through right now: the tile says
  /// why and stops taking taps instead of letting the customer pick it and
  /// fail at the end.
  final bool enabled;

  /// One line under the subtitle, used for the wallet's balance.
  final String? note;

  /// The merchant's fee for this way of paying, in pounds. Zero draws nothing.
  final double fee;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : .55,
      child: PressableScale(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? kBlue : kLine,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected ? kShadowSoft : null,
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: selected
                    ? kBlue.withValues(alpha: .1)
                    : const Color(0xFFF4F7FE),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Center(
                child: Icon(
                  method.icon,
                  size: 20,
                  color: selected ? kBlue : kInkSoft,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          method.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: kInk,
                          ),
                        ),
                      ),
                      if (method.badge.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        TagChip(
                          label: method.badge,
                          bg: method == PaymentMethod.cash
                              ? const Color(0xFFE7FBF3)
                              : const Color(0xFFEAF1FF),
                          fg: method == PaymentMethod.cash ? kMint : kBlue,
                          fontSize: 8,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  // The merchant's fee rides the subtitle line: a tile is
                  // narrow, and a chip beside the name overflowed it.
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: method.subtitle),
                      if (fee > 0)
                        TextSpan(
                          text: '  + ${money(fee)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF9A5B00),
                          ),
                        ),
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 9.5, color: kMuted),
                  ),
                  if (note != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      note!,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: enabled ? kMint : kDiscountRed,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? kBlue : Colors.white,
                border: Border.all(
                  color: selected ? kBlue : const Color(0xFFC9D5EA),
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _MiniStep extends StatelessWidget {
  const _MiniStep({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 15),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: kMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepArrow extends StatelessWidget {
  const _StepArrow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Icon(
        continueArrow(context),
        size: 12,
        color: const Color(0xFFC9D5EA),
      ),
    );
  }
}

// ─────────────────────────────  Payment sheet  ─────────────────────────────

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({
    required this.method,
    required this.amount,
    required this.etaMinutes,
    required this.note,
    this.promoCode,
  });

  final PaymentMethod method;
  final double amount;
  final int etaMinutes;
  final String note;
  final String? promoCode;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  final TextEditingController _pin = TextEditingController();
  bool _loading = false;
  bool _showPin = false;
  bool _checking = true;
  bool _biometricsAvailable = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    BiometricService.instance.isAvailable().then((value) {
      if (!mounted) return;
      setState(() {
        _biometricsAvailable = value;
        _checking = false;
        _showPin = !value;
      });
    });
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _biometric() async {
    setState(() => _error = null);
    final result = await BiometricService.instance.authenticate(
      reason:
          tr('checkout.biometricReason', vars: {'amount': money(widget.amount)}),
    );
    if (!mounted) return;
    switch (result) {
      case BiometricOutcome.success:
        await _place();
      case BiometricOutcome.unavailable:
        setState(() => _showPin = true);
      case BiometricOutcome.canceled:
        setState(() => _error = tr('checkout.confirmCancelled'));
      case BiometricOutcome.lockedOut:
        setState(() {
          _showPin = true;
          _error = tr('checkout.fingerprintLocked');
        });
      case BiometricOutcome.failed:
        setState(() => _error = tr('checkout.fingerprintFailed'));
    }
  }

  Future<void> _pinConfirm() async {
    final state = AppScope.of(context, listen: false);
    if (!AuthService.instance.verifyPin(
      _pin.text,
      state.profile?.pinHash,
    )) {
      setState(() => _error = tr('checkout.pinWrong'));
      return;
    }
    await _place();
  }

  /// A time the way the shop says it: ٩:٠٠ ص.
  String _clock(DateTime at) {
    final local = at.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '${trNum('$hour:$minute')} ${local.hour < 12 ? 'ص' : 'م'}';
  }

  Future<void> _place() async {
    // The card and the wallet used to stop here because no gateway was wired.
    // They no longer do: an online payment is authorised locally and becomes
    // the payment when the merchant confirms, so the sheet goes straight from
    // the total to the fingerprint and then to the order.
    setState(() {
      _loading = true;
      _error = null;
    });
    final state = AppScope.of(context, listen: false);
    // A ceiling on the whole order: whatever is slow underneath, the sheet
    // must come back with a message instead of spinning for ever.
    Order? order;
    try {
      order = await state
          .placeOrder(
            method: widget.method,
            note: widget.note,
            etaMinutes: widget.etaMinutes,
          )
          .timeout(const Duration(seconds: 60));
    } catch (_) {
      order = null;
      state.paymentError = tr('checkout.orderTimedOut');
    }
    if (!mounted) return;
    if (order == null) {
      setState(() {
        _loading = false;
        _error = state.paymentError ?? tr('checkout.cannotFinish');
      });
      return;
    }
    // A real card order is not paid yet: the customer pays on PayMob's page,
    // inside the app, and PayMob's webhook marks the order paid. The sheet
    // waits here so the customer lands back on the order with its true state.
    final placed = order;
    if (placed.paymentPageUrl != null) {
      setState(() => _loading = false);
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) =>
              PaymentCheckoutPage(checkoutUrl: placed.paymentPageUrl!),
        ),
      );
      if (!mounted) return;
      await state.awaitPayment(placed.id);
      if (!mounted) return;
      final index = state.orders.indexWhere((o) => o.id == placed.id);
      Navigator.of(context).pop(index >= 0 ? state.orders[index] : placed);
      return;
    }
    Navigator.of(context).pop(placed);
  }

  @override
  Widget build(BuildContext context) {
    final online = widget.method.isOnline;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: tr('checkout.confirmPayment'),
              subtitle: widget.method.label,
              icon: Icons.lock_rounded,
              onClose: _loading ? null : () => Navigator.pop(context),
            ),
            const SizedBox(height: 18),
            Center(
              child: Column(
                children: [
                  Text(
                    money(widget.amount),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                      letterSpacing: -.8,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    online
                        ? PaymentCopy.sheetAmountNote
                        : tr('checkout.payCash'),
                    style: TextStyle(
                      fontSize: 11,
                      color: online ? kAmber : kBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: online
                    ? kAmber.withValues(alpha: .07)
                    : kBlue.withValues(alpha: .05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    online ? Icons.lock_clock_rounded : Icons.payments_rounded,
                    color: online ? kAmber : kBlue,
                    size: 19,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      online
                          ? tr('checkout.moneyHeld')
                          : tr('checkout.cashAtDoor'),
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.6,
                        color: kInkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            if (_checking)
              Center(child: CircularProgressIndicator())
            else if (_showPin) ...[
              Text(
                tr('checkout.enterPin'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _pin,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                textAlign: TextAlign.center,
                autofocus: false,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 14,
                  color: kInk,
                ),
                decoration: const InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  hintStyle: TextStyle(
                    letterSpacing: 12,
                    color: Color(0xFFC7D2E8),
                  ),
                ),
                onSubmitted: (_) => _pinConfirm(),
              ),
              if (AppConfig.isDemo)
                Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    tr('checkout.demoPin', vars: {'pin': AppConfig.demoPin}),
                    style: TextStyle(
                      fontSize: 9,
                      color: kMuted,
                    ),
                  ),
                ),
              SizedBox(height: 12),
              PrimaryButton(
                label: tr('checkout.confirmPayment'),
                icon: Icons.check_rounded,
                loading: _loading,
                onTap: _pinConfirm,
              ),
              if (_biometricsAvailable)
                Center(
                  child: TextButton(
                    onPressed: _loading
                        ? null
                        : () => setState(() => _showPin = false),
                    child: Text(
                      tr('checkout.useFingerprint'),
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ),
            ] else ...[
              Center(
                child: PressableScale(
                  onTap: _loading ? null : _biometric,
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: kBlueGradient,
                      boxShadow: kShadowBlue,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Icon(
                            Icons.fingerprint_rounded,
                            color: Colors.white,
                            size: 46,
                          ),
                  ),
                ),
              ),
              SizedBox(height: 12),
              Center(
                child: Text(
                  tr('checkout.touchFingerprint'),
                  style: TextStyle(
                    fontSize: 10.5,
                    color: kMuted,
                  ),
                ),
              ),
              SizedBox(height: 14),
              PrimaryButton(
                label: _loading
                    ? tr('checkout.checkingPayment')
                    : tr('checkout.confirmBiometric'),
                icon: Icons.fingerprint_rounded,
                loading: _loading,
                onTap: _biometric,
              ),
              Center(
                child: TextButton(
                  onPressed:
                      _loading ? null : () => setState(() => _showPin = true),
                  child: Text(
                    tr('checkout.usePin'),
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: kRose.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10,
                    color: kRose,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 12, color: kMuted),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    tr('checkout.confirmHint'),
                    style: const TextStyle(fontSize: 8.5, color: kMuted),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────  Success sheet  ─────────────────────────────

class OrderSuccessSheet extends StatelessWidget {
  const OrderSuccessSheet({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final online = order.paymentMethod.isOnline;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 110,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  const ConfettiBurst(size: 300),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.elasticOut,
                    builder: (_, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: const LottieArt(
                      'assets/lottie/order_success.json',
                      size: 148,
                      repeat: false,
                      fallback: Icon(Icons.check_circle_rounded,
                          color: kMint, size: 84),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Text(
              tr('checkout.orderReceived'),
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: kInk,
              ),
            ),
            SizedBox(height: 4),
            Text(
              tr('checkout.orderNumber', vars: {'code': order.code}),
              style: const TextStyle(fontSize: 11, color: kMuted),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFAEC),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: kAmber.withValues(alpha: .3),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.hourglass_top_rounded,
                    color: kAmber,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('checkout.awaitingShop'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF8A5A00),
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          online
                              ? PaymentCopy.successNote(money(order.total))
                              : tr('checkout.cashOrderBody',
                                  vars: {'total': money(order.total)}),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B4300),
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (order.fawryCode != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kBlue.withValues(alpha: .06),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      tr('checkout.instapay'),
                      style: TextStyle(fontSize: 10, color: kMuted),
                    ),
                    Text(
                      order.fawryCode!,
                      style: const TextStyle(
                        fontSize: 20,
                        letterSpacing: 4,
                        fontWeight: FontWeight.w900,
                        color: kBlue,
                      ),
                    ),
                    Text(
                      tr('checkout.instapayHint'),
                      style: TextStyle(fontSize: 9, color: kMuted),
                    ),
                  ],
                ),
              ),
            ],
            if (order.paymentPageUrl != null) ...[
              SizedBox(height: 10),
              PrimaryButton(
                label: tr('checkout.payOnline'),
                icon: Icons.lock_rounded,
                gradient: kMintGradient,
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
            SizedBox(height: 18),
            PrimaryButton(
              label: tr('checkout.trackOrder'),
              icon: Icons.local_shipping_rounded,
              onTap: () => Navigator.pop(context),
            ),
            SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                tr('checkout.keepShopping'),
                style: TextStyle(fontSize: 11, color: kMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
