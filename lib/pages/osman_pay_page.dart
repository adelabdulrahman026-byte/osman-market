import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/pay_ledger.dart';
import '../core/saved_cards.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/lottie_art.dart';
import '../state/app_scope.dart';
import '../widgets/basket_refresh.dart';
import '../widgets/ui.dart';

/// عثمان باي — the customer's wallet page, in the tab the bar used to give to
/// «المزيد».
///
/// It shows the cards the customer saved at checkout, the one he picks big at
/// the top and the rest as a strip he can tap, and under them the movements on
/// those cards: what he paid, what came back, and the difference after the
/// market weighed the order. The account page — which used to live behind
/// «المزيد» — is opened from here, unchanged.
class OsmanPayPage extends StatefulWidget {
  const OsmanPayPage({super.key, this.cardsOverride, this.ledgerOverride});

  /// Preview and test seam: draw the page with these instead of reading the
  /// server. The app never sets them.
  final List<SavedCard>? cardsOverride;
  final List<PayEntry>? ledgerOverride;

  @override
  State<OsmanPayPage> createState() => _OsmanPayPageState();
}

class _OsmanPayPageState extends State<OsmanPayPage> {
  List<SavedCard> _cards = const [];
  List<PayEntry> _ledger = const [];
  String? _selectedId;
  int _filter = 0;
  bool _showAll = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.cardsOverride != null || widget.ledgerOverride != null) {
      _cards = widget.cardsOverride ?? const [];
      _ledger = widget.ledgerOverride ?? const [];
      _selectedId = _firstCardId(_cards);
      _loading = false;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  static String? _firstCardId(List<SavedCard> cards) {
    if (cards.isEmpty) return null;
    for (final card in cards) {
      if (card.isPrimary) return card.id;
    }
    return cards.first.id;
  }

  Future<void> _load() async {
    if (!mounted) return;
    final state = AppScope.of(context);
    final cards = await loadSavedCards();
    final payments = await _loadPayments();
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _ledger = buildPayLedger(orders: state.orders, payments: payments);
      final keep = _selectedId != null && cards.any((c) => c.id == _selectedId);
      _selectedId = keep ? _selectedId : _firstCardId(cards);
      _loading = false;
    });
  }

  /// The payment rows behind the movements below. Missing table, missing
  /// session or no connection all mean the same thing here: no rows, and the
  /// section says so.
  Future<List<PayPayment>> _loadPayments() async {
    final client = SupabaseService.instance.client;
    if (client == null) return const [];
    try {
      final rows = await client
          .from('payments')
          .select(
            'order_id, amount, state, created_at, authorized_at, captured_at, '
            'gateway_payload',
          )
          .order('authorized_at', ascending: false)
          .limit(200);
      return [
        for (final row in (rows as List))
          _paymentFromRow(Map<String, dynamic>.from(row as Map)),
      ];
    } catch (error) {
      debugPrint('payments could not be read: $error');
      return const [];
    }
  }

  static PayPayment _paymentFromRow(Map<String, dynamic> row) {
    final payload = row['gateway_payload'] is Map
        ? Map<String, dynamic>.from(row['gateway_payload'] as Map)
        : <String, dynamic>{};

    // Two lists say the same thing: the webhook writes `refunds` when the
    // gateway's callback lands, the functions write `refund_requests` the
    // moment they ask for one. Both are real movements; a movement that
    // appears in both is counted once, by its transaction id.
    final refunds = <PayRefund>[];
    final seen = <String>{};
    for (final key in const ['refunds', 'refund_requests']) {
      final list = payload[key];
      if (list is! List) continue;
      for (final item in list) {
        if (item is! Map) continue;
        final id = '${item['transaction_id'] ?? ''}';
        if (id.isNotEmpty && !seen.add(id)) continue;
        refunds.add(PayRefund(
          amount: (item['amount'] as num?)?.toDouble() ?? 0,
          reason: '${item['reason'] ?? ''}',
          at: DateTime.tryParse('${item['at'] ?? ''}'),
        ));
      }
    }

    final at = DateTime.tryParse('${row['captured_at'] ?? ''}') ??
        DateTime.tryParse('${row['authorized_at'] ?? ''}') ??
        DateTime.tryParse('${row['created_at'] ?? ''}') ??
        DateTime.now();

    return PayPayment(
      orderId: '${row['order_id'] ?? ''}',
      amount: (row['amount'] as num?)?.toDouble() ?? 0,
      state: '${row['state'] ?? ''}',
      at: at,
      kind: '${payload['kind'] ?? ''}',
      refunds: refunds,
    );
  }

  SavedCard? get _selected {
    if (_cards.isEmpty) return null;
    for (final card in _cards) {
      if (card.id == _selectedId) return card;
    }
    return _cards.first;
  }

  Future<void> _makePrimary(SavedCard card) async {
    final done = await setPrimarySavedCard(card.id);
    if (!mounted) return;
    if (!done) {
      _say(tr('pay.errPrimary'));
      return;
    }
    await _load();
  }

  Future<void> _delete(SavedCard card) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(tr('pay.confirmDeleteTitle')),
        content: Text(tr('pay.confirmDeleteBody', vars: {'last4': card.last4})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('common.back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: kRose),
            child: Text(tr('pay.delete')),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final done = await deleteSavedCard(card.id);
    if (!mounted) return;
    if (!done) {
      _say(tr('pay.errDelete'));
      return;
    }
    await _load();
  }

  /// Adding a card happens on the payment page, not here: the card details
  /// never touch this screen. Until the gateway's card saving is switched on
  /// there is nothing to add, and the sheet says so in plain words.
  Future<void> _addCard() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: tr('pay.addCard'),
              subtitle: tr('pay.addCardSub'),
            ),
            const SizedBox(height: 10),
            Text(
              tr('pay.addCardBody'),
              style: TextStyle(
                fontSize: 12.5,
                height: 1.7,
                fontWeight: FontWeight.w600,
                color: kMuted,
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: tr('common.ok'),
              onTap: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    );
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content:
            Text(message, style: const TextStyle(fontWeight: FontWeight.w700)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: kBlueDeep,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ));
  }

  List<PayEntry> get _filteredEntries {
    return switch (_filter) {
      1 => [
          for (final e in _ledger)
            if (e.kind == PayKind.paid) e
        ],
      2 => [
          for (final e in _ledger)
            if (e.kind == PayKind.refunded) e
        ],
      3 => [
          for (final e in _ledger)
            if (e.kind == PayKind.priceUp || e.kind == PayKind.priceDown) e,
        ],
      _ => _ledger,
    };
  }

  bool get _hasMore => !_showAll && _filteredEntries.length > 6;

  List<PayEntry> get _shownEntries =>
      _showAll ? _filteredEntries : _filteredEntries.take(6).toList();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final holder = (state.profile?.name ?? '').trim().isEmpty
        ? tr('pay.customerDefault')
        : state.profile!.name.trim();

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: BasketRefresh(
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: _header()),
              SliverToBoxAdapter(child: _fraudWarning()),
              SliverToBoxAdapter(child: _walletSection()),
              SliverToBoxAdapter(child: _cardsSection(holder)),
              SliverToBoxAdapter(child: _transactionsHeader()),
              if (_ledger.isEmpty)
                SliverToBoxAdapter(child: _emptyTransactions())
              else
                SliverToBoxAdapter(child: _transactions()),
              const SliverToBoxAdapter(child: SizedBox(height: 110)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Image.asset(
              'assets/demo/logo.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('shop.name'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: kMuted,
                  ),
                ),
                Text(
                  tr('pay.brand'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: kBlue,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: kLine),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_rounded, size: 15, color: kMint),
                SizedBox(width: 5),
                Text(
                  tr('pay.secureWallet'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The one thing a customer must never get wrong about their card. It sits
  /// above the cards, in the shop's red, and it is meant to stop the eye.
  Widget _fraudWarning() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 15),
        decoration: BoxDecoration(
          color: kRose.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kRose.withValues(alpha: .45), width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: kRose.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.gpp_bad_rounded, size: 19, color: kRose),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                tr('pay.fraudWarning'),
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.7,
                  fontWeight: FontWeight.w900,
                  color: kRose,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// «محفظة عثمان»: the balance the customer can spend, the points that can
  /// become money, and the one action that moves points into the balance.
  ///
  /// The numbers here are only ever what the server returned: the app never
  /// computes a new balance, because a balance the app invented is a balance
  /// the shop cannot trust.
  Widget _walletSection() {
    final state = AppScope.of(context);
    final balance = state.profile?.walletBalance ?? 0;
    final points = state.profile?.points ?? 0;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F5EFF), Color(0xFF123FB0)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_rounded,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                tr('wallet.title'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // The owner drew the block he wants the till to fill: the whole left
          // column of the card, from the top edge down to just above the
          // button. So the balance, the points line and the button keep their
          // own column and the till gets a column of its own, centred in the
          // full height of that column instead of hugging the corner.
          IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(bottom: 3),
                      // No red zero line here: on the wallet card it drew as a
                      // rule across the card instead of hugging the amount, so
                      // the owner asked for it gone. Every other zero row keeps
                      // its stroke.
                      child: Text(
                        money(balance),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr('wallet.pointsLine', vars: {'points': trNum(points)}),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .85),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 40,
                      child: FilledButton(
                        onPressed: points > 0 ? () => _convertSheet() : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          disabledBackgroundColor: Colors.white24,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        // White while the button is not usable, so the label
                        // stays legible on the blue card; blue on the solid
                        // white button once there are points to convert.
                        // One line that shrinks to its button: «حوّل نقاط
                        // لفلوس» used to wrap and lose its last word.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            tr('wallet.convert'),
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              color: points > 0 ? kBlue : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // The artwork paints about half its own box in every frame (the
              // file is 1600x1600 with wide empty margins), so the box is 157 px
              // at scale 1.9: the drawing fills it at 96% of its width and 90%
              // of its height, whole at every frame of the loop. The block grows
              // to hold it rather than the drawing being scaled into a box that
              // crops it, and it is centred in the column, so it sits in the
              // block he drew rather than in the corner.
              SizedBox(
                width: 157,
                child: Center(
                  child: SizedBox(
                    width: 157,
                    height: 157,
                    child: ClipRect(
                      child: Transform.scale(
                        scale: 1.9,
                        child: const LottieArt(
                          'assets/lottie/pos_machine.json',
                          size: 157,
                          fallback: SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            ),
          ),
        ],
      ),
    );
  }

  /// Points → money. The field takes a whole number of points, and the answer
  /// shown afterwards is the server's own: amount credited, new balance, and
  /// points left.
  Future<void> _convertSheet() async {
    final state = AppScope.of(context);
    final controller = TextEditingController();
    final points = state.profile?.points ?? 0;
    final rate = state.pointsPerPound;
    String? error;
    var busy = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 16, 20, 20 + MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('wallet.convertTitle'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tr('wallet.rateLine', vars: {'rate': trNum(rate)}),
                style: const TextStyle(fontSize: 11.5, color: kMuted),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: tr('wallet.pointsField'),
                  helperText: tr('wallet.available',
                      vars: {'points': trNum(points)}),
                  errorText: error,
                  isDense: true,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                width: double.infinity,
                child: FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          final value = int.tryParse(controller.text.trim());
                          if (value == null || value <= 0) {
                            setSheet(() => error = tr('wallet.enterPoints'));
                            return;
                          }
                          if (value > points) {
                            setSheet(() => error = tr('wallet.notEnough'));
                            return;
                          }
                          setSheet(() {
                            busy = true;
                            error = null;
                          });
                          final result = await state.convertPoints(value);
                          if (!sheetContext.mounted) return;
                          if (result == null) {
                            setSheet(() {
                              busy = false;
                              error = tr('wallet.convertFailed');
                            });
                            return;
                          }
                          Navigator.of(sheetContext).pop();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                              content: Text(tr('wallet.converted',
                                  vars: {
                                    'amount': money(result.amount),
                                    'balance': money(result.balance),
                                  })),
                            ));
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: kBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          tr('wallet.convertAction'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    controller.dispose();
  }

  Widget _cardsSection(String holder) {
    final card = _selected;
    final atMax = _cards.length >= kMaxSavedCards;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('pay.cards'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: kBlueDeep,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _cardsLine(_cards.length),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kMuted,
            ),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const SizedBox(
              height: 196,
              child: Center(child: CircularProgressIndicator(color: kBlue)),
            )
          else if (card == null)
            _emptyCards()
          else ...[
            _CardFace(card: card, holder: holder),
            // The big card is the selected one, so the strip holds the others.
            // Listing the selected card again made the same card look like two.
            if (_others(card).isNotEmpty) ...[
              const SizedBox(height: 10),
              _CardStrip(
                cards: _others(card),
                selectedId: card.id,
                onPick: (id) => setState(() => _selectedId = id),
              ),
            ],
            const SizedBox(height: 10),
            _actions(card: card, atMax: atMax),
            if (atMax) ...[
              const SizedBox(height: 10),
              _limitNote(),
            ],
          ],
        ],
      ),
    );
  }

  /// Every saved card except the one already drawn big above the strip.
  List<SavedCard> _others(SavedCard selected) => [
        for (final card in _cards)
          if (card.id != selected.id) card,
      ];

  static String _cardsLine(int count) {
    if (count == 0) return tr('pay.noCards');
    if (count == 1) return tr('pay.oneCard');
    if (count == 2) return tr('pay.twoCards');
    return tr('pay.cardsCount', vars: {'count': trNum(count)});
  }

  Widget _emptyCards() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kLine),
      ),
      child: Column(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: kBlue.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(18),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Transform.scale(
                scale: 1.25,
                child: const LottieArt(
                  'assets/lottie/bank_capital.json',
                  size: 54,
                  fallback: Icon(Icons.credit_card_rounded,
                      color: kBlue, size: 26),
                ),
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            tr('pay.emptyTitle'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: kBlueDeep,
            ),
          ),
          SizedBox(height: 6),
          Text(
            tr('pay.emptyBody'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.7,
              fontWeight: FontWeight.w600,
              color: kMuted,
            ),
          ),
          SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: _ActionButton(
              label: tr('pay.addCard'),
              icon: Icons.add_rounded,
              color: kBlue,
              filled: true,
              onTap: _addCard,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions({required SavedCard card, required bool atMax}) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: tr('pay.delete'),
            icon: Icons.delete_outline_rounded,
            color: kRose,
            onTap: () => _delete(card),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: _ActionButton(
            label: tr('pay.makePrimary'),
            icon: Icons.star_rounded,
            color: kBlue,
            onTap: card.isPrimary ? null : () => _makePrimary(card),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: _ActionButton(
            label: tr('pay.addCard'),
            icon: atMax ? Icons.lock_rounded : Icons.add_rounded,
            color: kBlue,
            filled: true,
            onTap: atMax ? null : _addCard,
          ),
        ),
      ],
    );
  }

  Widget _limitNote() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: kAmber.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kAmber.withValues(alpha: .28)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 16, color: kAmber),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              tr('pay.limit'),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: kInk,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _transactionsHeader() {
    final hasMore = _hasMore;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('pay.transactions'),
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: kBlueDeep,
                  ),
                ),
              ),
              if (hasMore)
                PressableScale(
                  onTap: () => setState(() => _showAll = true),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tr('pay.allMovements'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: kBlue,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(forwardChevron(context), size: 17, color: kBlue),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip(0, tr('pay.filterAll')),
                SizedBox(width: 7),
                _filterChip(1, tr('pay.filterPaid')),
                SizedBox(width: 7),
                _filterChip(2, tr('pay.filterRefunded')),
                SizedBox(width: 7),
                _filterChip(3, tr('pay.filterAdjust')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(int index, String label) {
    final active = _filter == index;
    return PressableScale(
      onTap: () => setState(() {
        _filter = index;
        _showAll = false;
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: BoxDecoration(
          color: active ? kBlueDeep : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: active ? kBlueDeep : kLine),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: active ? Colors.white : kMuted,
          ),
        ),
      ),
    );
  }

  Widget _transactions() {
    final entries = _shownEntries;
    final children = <Widget>[];
    String? month;
    for (final entry in entries) {
      final label = payMonthLabel(entry.at);
      if (label != month) {
        month = label;
        children.add(Padding(
          padding: EdgeInsets.only(
            top: children.isEmpty ? 2 : 14,
            bottom: 8,
          ),
          child: Row(
            children: [
              Expanded(child: Container(height: 1, color: kLine)),
              const SizedBox(width: 8),
              Text(
                // The month heading carries a year, so it follows the same
                // numeral system as the rows under it.
                trNum(label),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: kMuted,
                ),
              ),
            ],
          ),
        ));
      }
      children.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _PayRow(entry: entry),
      ));
    }
    if (entries.isEmpty) {
      children.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(
            tr('pay.noEntries'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kMuted,
            ),
          ),
        ),
      ));
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _emptyTransactions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine),
        ),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, color: kMuted, size: 26),
            SizedBox(height: 8),
            Text(
              tr('pay.noMovements'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: kBlueDeep,
              ),
            ),
            SizedBox(height: 4),
            Text(
              tr('pay.noMovementsBody'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.6,
                fontWeight: FontWeight.w600,
                color: kMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card the customer picked, big: the number he can recognise, his name,
/// the expiry, and the network mark.
class _CardFace extends StatelessWidget {
  const _CardFace({required this.card, required this.holder});

  final SavedCard card;
  final String holder;

  @override
  Widget build(BuildContext context) {
    final last4 = card.last4.isEmpty ? '••••' : card.last4;
    final expiry = card.expiryLabel;
    return Container(
      height: 196,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF12308F), kBlueDeep, Color(0xFF0A2268)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: kBlueDeep.withValues(alpha: .26),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: -50,
            top: -70,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .05),
              ),
            ),
          ),
          Positioned(
            right: -40,
            bottom: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .04),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const _Chip(),
                    const SizedBox(width: 9),
                    Icon(
                      Icons.contactless_rounded,
                      size: 19,
                      color: Colors.white.withValues(alpha: .75),
                    ),
                    const Spacer(),
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Image.asset(
                        'assets/demo/logo.png',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // The masked groups are drawn, not typed: the bullet character
                // is missing from the app's Arabic font and came out as boxes.
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const _Dots(),
                      const SizedBox(width: 8),
                      const _Dots(),
                      const SizedBox(width: 8),
                      const _Dots(),
                      const SizedBox(width: 10),
                      Text(
                        last4,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _NetworkMark(network: card.network, onDark: true),
                    const Spacer(),
                    if (expiry.isNotEmpty) ...[
                      _CardMeta(label: tr('pay.expires'), value: expiry),
                      SizedBox(width: 18),
                    ],
                    _CardMeta(label: tr('pay.holder'), value: holder),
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

class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 33,
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF6D98A), Color(0xFFC79A3B)],
        ),
      ),
      child: Center(
        child: Container(
          width: 17,
          height: 1.4,
          color: Colors.black.withValues(alpha: .18),
        ),
      ),
    );
  }
}

class _CardMeta extends StatelessWidget {
  const _CardMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: .62),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

/// The network mark: the two circles for Mastercard, the wordmark for Visa, a
/// plain card icon for anything else. No logo is invented for a network we do
/// not know.
class _NetworkMark extends StatelessWidget {
  const _NetworkMark({required this.network, this.onDark = false});

  final String network;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    switch (network) {
      case 'mastercard':
        return SizedBox(
          width: 34,
          height: 21,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                child: Container(
                  width: 21,
                  height: 21,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFEB001B),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                child: Container(
                  width: 21,
                  height: 21,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF79E1B).withValues(alpha: .92),
                  ),
                ),
              ),
            ],
          ),
        );
      case 'visa':
        return Text(
          'VISA',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: .6,
            color: onDark ? Colors.white : const Color(0xFF1A1F71),
          ),
        );
      default:
        return Icon(
          Icons.credit_card_rounded,
          size: 20,
          color: onDark ? Colors.white70 : kMuted,
        );
    }
  }
}

/// The other saved cards, as squares. Tapping one brings it up to the big slot.
class _CardStrip extends StatelessWidget {
  const _CardStrip({
    required this.cards,
    required this.selectedId,
    required this.onPick,
  });

  final List<SavedCard> cards;
  final String selectedId;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    // Fixed width, not Expanded: with one card left in the strip, stretching it
    // across the row made it look like a second big card.
    return Row(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          SizedBox(
            width: 150,
            child: _SmallCard(
              card: cards[i],
              selected: cards[i].id == selectedId,
              onTap: () => onPick(cards[i].id),
            ),
          ),
        ],
      ],
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.card,
    required this.selected,
    required this.onTap,
  });

  final SavedCard card;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final last4 = card.last4.isEmpty ? '••••' : card.last4;
    final expiry = card.expiryLabel;
    return PressableScale(
      onTap: onTap,
      scale: .96,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 78,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF12308F), kBlueDeep],
                )
              : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? kBlueDeep : kLine),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: kBlueDeep.withValues(alpha: .22),
                    blurRadius: 14,
                    offset: const Offset(0, 7),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _NetworkMark(network: card.network, onDark: selected),
                const Spacer(),
                if (selected)
                  Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: kMint,
                    ),
                    child: const Icon(Icons.check_rounded,
                        size: 11, color: Colors.white),
                  ),
              ],
            ),
            const Spacer(),
            // A narrow phone gives a square about 66 wide; the number shrinks
            // rather than overflowing it.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _Dots(
                      size: 3.2,
                      gap: 2,
                      color: selected ? Colors.white70 : kMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      last4,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: selected ? Colors.white : kInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (expiry.isNotEmpty)
              Text(
                expiry,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white70 : kMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = !enabled
        ? const Color(0xFFF0F3FA)
        : filled
            ? color
            : color.withValues(alpha: .08);
    final fg = !enabled
        ? kMuted.withValues(alpha: .7)
        : filled
            ? Colors.white
            : color;
    return PressableScale(
      onTap: onTap,
      scale: .96,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: !enabled
                ? kLine
                : filled
                    ? color
                    : color.withValues(alpha: .18),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PayRow extends StatelessWidget {
  const _PayRow({required this.entry});

  final PayEntry entry;

  @override
  Widget build(BuildContext context) {
    final (Color tint, IconData icon) = switch (entry.kind) {
      PayKind.paid => (kBlue, Icons.shopping_bag_outlined),
      PayKind.refunded => (kMint, Icons.undo_rounded),
      PayKind.priceUp => (kAmber, Icons.arrow_upward_rounded),
      PayKind.priceDown => (kMint, Icons.arrow_downward_rounded),
    };
    // The sign belongs to the number, isolated with it, or Arabic reads it at
    // the far end: «٣١٢٫٥٠-» instead of «−٣١٢٫٥٠».
    final amountText =
        signedMoney(entry.incoming ? entry.amount.abs() : -entry.amount.abs());
    final month = payMonthLabel(entry.at).split(' ').first;
    final subtitle = [
      if (entry.items > 0) _itemsLabel(entry.items),
      if (entry.note.isNotEmpty) entry.note,
      tr('pay.dateLine', vars: {
        'd': trNum(entry.at.day),
        'm': month,
        't': clockText(entry.at)
      }),
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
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
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: kMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  amountText,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: entry.incoming ? kMint : kInk,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TagChip(
                label: entry.badge,
                bg: tint.withValues(alpha: .12),
                fg: tint,
                fontSize: 9.5,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 19, color: tint),
          ),
        ],
      ),
    );
  }
}

/// «3 منتجات» — how many items the order had, as Arabic counts it.
String _itemsLabel(int count) {
  if (count == 1) return tr('pay.itemsOne');
  if (count == 2) return tr('pay.itemsTwo');
  return tr('pay.itemsMany', vars: {'n': trNum(count)});
}

/// Four small drawn dots, the mask on a saved card.
class _Dots extends StatelessWidget {
  const _Dots({
    this.size = 4.5,
    this.gap = 3,
    this.color = Colors.white,
  });

  final double size;
  final double gap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            width: size,
            height: size,
            margin: EdgeInsetsDirectional.only(start: i == 0 ? 0 : gap),
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
      ],
    );
  }
}
