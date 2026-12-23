import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/pay_ledger.dart';
import '../core/saved_cards.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../state/app_scope.dart';
import '../widgets/ui.dart';
import 'account_page.dart';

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
      _say('مقدرناش نخليه أساسي. جرّب تاني.');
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
      _say('مقدرناش نمسح الكارت. جرّب تاني.');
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
            const SheetHeader(
              title: 'إضافة كارت',
              subtitle: 'الكارت بيتحفظ أول ما تدفع بيه في طلب.',
            ),
            const SizedBox(height: 10),
            Text(
              'حفظ الكروت لسه مش مفعّل في النسخة دي. أول ما يتفعّل، '
              'هيتحفظ كارتك لوحده أول ما تدفع، وتلاقيه هنا.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.7,
                fontWeight: FontWeight.w600,
                color: kMuted,
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'تمام',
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
        ? 'عميل عثمان'
        : state.profile!.name.trim();

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: kBlue,
          onRefresh: _load,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _header()),
              SliverToBoxAdapter(child: _fraudWarning()),
              SliverToBoxAdapter(child: _cardsSection(holder)),
              SliverToBoxAdapter(child: _transactionsHeader()),
              if (_ledger.isEmpty)
                SliverToBoxAdapter(child: _emptyTransactions())
              else
                SliverToBoxAdapter(child: _transactions()),
              SliverToBoxAdapter(child: _accountEntry()),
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
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'عثمان ماركت',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: kMuted,
                  ),
                ),
                Text(
                  'عثمان باي',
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
                const Icon(Icons.verified_user_rounded, size: 15, color: kMint),
                const SizedBox(width: 5),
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
              child: const Icon(Icons.gpp_bad_rounded, size: 19, color: kRose),
            ),
            const SizedBox(width: 10),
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
            if (_cards.length > 1) ...[
              const SizedBox(height: 10),
              _CardStrip(
                cards: _cards,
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
            child:
                const Icon(Icons.credit_card_rounded, color: kBlue, size: 26),
          ),
          const SizedBox(height: 12),
          Text(
            tr('pay.emptyTitle'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: kBlueDeep,
            ),
          ),
          const SizedBox(height: 6),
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
          const SizedBox(height: 16),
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
        const SizedBox(width: 8),
        Expanded(
          child: _ActionButton(
            label: tr('pay.makePrimary'),
            icon: Icons.star_rounded,
            color: kBlue,
            onTap: card.isPrimary ? null : () => _makePrimary(card),
          ),
        ),
        const SizedBox(width: 8),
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
          const Icon(Icons.error_outline_rounded, size: 16, color: kAmber),
          const SizedBox(width: 8),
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
                      Icon(Icons.chevron_left_rounded, size: 17, color: kBlue),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip(0, tr('pay.filterAll')),
                const SizedBox(width: 7),
                _filterChip(1, tr('pay.filterPaid')),
                const SizedBox(width: 7),
                _filterChip(2, tr('pay.filterRefunded')),
                const SizedBox(width: 7),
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
                label,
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
      children.add(const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(
            'مفيش حركات في الفلتر ده',
            style: TextStyle(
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
            const Icon(Icons.receipt_long_outlined, color: kMuted, size: 26),
            const SizedBox(height: 8),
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

  /// «المزيد» used to open the account page from the bar. The bar gives its
  /// slot to this page now, so the account page is opened from here, exactly as
  /// it was.
  Widget _accountEntry() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: PressableScale(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AccountPage()),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: kLine),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: kBlue.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person_rounded, color: kBlue, size: 20),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('pay.accountEntry'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: kBlueDeep,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      tr('pay.accountEntryBody'),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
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
                      const SizedBox(width: 18),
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
    return Row(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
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
    // egp() already carries «ج.م», and the sign goes outside the number.
    final amountText =
        '${entry.incoming ? '+' : '-'}${egp(entry.amount.abs())}';
    final month = payMonthLabel(entry.at).split(' ').first;
    final subtitle = [
      if (entry.items > 0) _itemsLabel(entry.items),
      if (entry.note.isNotEmpty) entry.note,
      '${entry.at.day} $month، ${clockTime(entry.at)}',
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
  if (count == 1) return 'منتج واحد';
  if (count == 2) return 'منتجين';
  return '$count منتجات';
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
