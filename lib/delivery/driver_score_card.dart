import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/ar_count.dart';

/// One component of the score, as the server computed it: the weight it carries
/// and the value out of 100. A null value means the server had nothing to
/// measure, and the row says so rather than showing a zero that would read as
/// "he scored nothing".
class DriverScorePart {
  const DriverScorePart({
    required this.key,
    required this.value,
    required this.weight,
    this.available,
  });

  final String key;
  final double? value;
  final double weight;

  /// Whether this part counts towards the score, as the server sent it. Null
  /// when the payload did not carry the flag, and then the row falls back to
  /// the rule the engine uses: a part counts only when it has weight and a
  /// value to measure.
  final bool? available;

  /// Whether this part has something to show: weight behind it and a value to
  /// measure. A zero-weight part is the branch's setting, not his score.
  bool get counts => weight > 0 && available != false && value != null;

  String get label => switch (key) {
        'on_time' => 'سرعة التوصيل',
        'acceptance' => 'قبول الطلبات',
        'rating' => 'تقييم العملاء',
        'completion' => 'إكمال التوصيلات',
        'attendance' => 'الالتزام بالورديات',
        'productivity' => 'الإنتاجية',
        'complaints' => 'الشكاوى',
        _ => key,
      };
}

/// The captain's own score, straight from `driver_score_me()`.
///
/// The server returns a null score until he has enough finished orders, and
/// that is shown as «محتاج ...» rather than as a zero: a captain with two
/// deliveries has not scored badly, he has not scored yet.
class DriverScore {
  const DriverScore({
    required this.score,
    required this.tierLabel,
    required this.resolvedCount,
    required this.minOrders,
    required this.windowDays,
    required this.parts,
    this.needsMore,
    this.tierIncentiveEgp,
    this.bonusEarnedEgp,
    this.bonusPendingEgp,
  });

  final double? score;
  final String? tierLabel;
  final int resolvedCount;
  final int minOrders;
  final int windowDays;
  final List<DriverScorePart> parts;

  /// How many more finished orders the engine says he needs, straight from
  /// needs_more_orders. Null when the payload did not carry it, and then
  /// [remaining] works it out from the two counts.
  final int? needsMore;

  /// What his batch pays, from tier_incentive_egp. Null means no rule is
  /// configured for that batch, which is printed as «مش متاح» and never as a
  /// zero: nobody has set the number, so he does not earn nothing.
  final double? tierIncentiveEgp;

  /// His bonus for this period, from bonus_earned_egp.
  final double? bonusEarnedEgp;

  /// The part of it still to come, from bonus_pending_egp.
  final double? bonusPendingEgp;

  /// True when the payload carries anything about his batch or his bonus, so
  /// the block can stay off the page entirely when it does not.
  bool get hasBatchOrBonus =>
      (tierLabel ?? '').trim().isNotEmpty ||
      tierIncentiveEgp != null ||
      bonusEarnedEgp != null ||
      bonusPendingEgp != null;

  /// A number from the server is a score, including a zero: once the rating is
  /// computed the driver wants to see it, and with min_orders at one a zero is
  /// a real rating rather than a captain who has not qualified yet.
  bool get hasScore => score != null;
  int get remaining => needsMore ?? (minOrders - resolvedCount).clamp(0, 99);

  /// Reads the jsonb `driver_score_me()` returns. Missing keys are tolerated:
  /// the card then shows the "not enough orders" state instead of a wrong one.
  factory DriverScore.fromJson(Map<String, dynamic> row) {
    final parts = <DriverScorePart>[];
    final raw = row['components'];
    if (raw is Map) {
      for (final entry in raw.entries) {
        final v = entry.value;
        if (v is! Map) continue;
        final weight = (v['weight'] as num?)?.toDouble() ?? 0;
        final value = (v['value'] as num?)?.toDouble();
        // Every part the payload sends is drawn, including the ones the live
        // settings weight at zero: those are rules nobody has configured yet,
        // and hiding them made the card look like a fixed list of five.
        parts.add(DriverScorePart(
          key: entry.key.toString(),
          value: value,
          weight: weight,
          available: v['available'] as bool?,
        ));
      }
      // Heaviest first: the thing that moves his score most is the thing he
      // should read first.
      parts.sort((a, b) => b.weight.compareTo(a.weight));
    }
    return DriverScore(
      score: (row['score'] as num?)?.toDouble(),
      tierLabel: (row['batch_label'] as String?)?.trim(),
      // The engine counts finished deliveries as delivered_count and says how
      // many are still missing in needs_more_orders. This used to read
      // resolved_count, a key the engine never sends, so the card subtracted
      // whatever else it could find and said «محتاج 4» while the server said
      // one.
      resolvedCount: (row['delivered_count'] as num?)?.toInt() ??
          (row['resolved_count'] as num?)?.toInt() ??
          0,
      minOrders: (row['min_orders_for_score'] as num?)?.toInt() ??
          (row['min_orders'] as num?)?.toInt() ??
          0,
      needsMore: (row['needs_more_orders'] as num?)?.toInt(),
      // Three keys the server sends as null when a rule is not configured, so
      // null is kept as null all the way to the screen.
      tierIncentiveEgp: (row['tier_incentive_egp'] as num?)?.toDouble(),
      bonusEarnedEgp: (row['bonus_earned_egp'] as num?)?.toDouble(),
      bonusPendingEgp: (row['bonus_pending_egp'] as num?)?.toDouble(),
      windowDays: (row['window_days'] as num?)?.toInt() ?? 28,
      parts: parts,
    );
  }
}

class DriverScoreCard extends StatelessWidget {
  const DriverScoreCard(
      {super.key, required this.score, this.unavailableReason});

  final DriverScore? score;

  /// Set when the last read of the score failed. The card then says it could
  /// not load the rating, because a card that vanishes reads as a missing
  /// feature and a card that lies reads worse.
  final String? unavailableReason;

  /// The card itself, so the empty state and the full card cannot drift apart.
  Widget _shell({required List<Widget> children}) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = score;
    if (s == null) {
      // No payload at all: the card stays and says why it is empty, because a
      // captain who sees the card missing asks where it went.
      return _shell(
        children: [
          const Text('تقييمك',
              style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: kInk)),
          const SizedBox(height: 8),
          Text(
              unavailableReason == null
                  ? 'مفيش تقييم لسه، التقييم بيظهر بعد أول توصيلة'
                  : 'مش عارفين نقرأ تقييمك دلوقتي، جرّب تفتح الصفحة تاني',
              style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13.5,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: kInkSoft)),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const Text('تقييمك',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: kInk)),
            const Spacer(),
            if ((s.tierLabel ?? '').isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF1FF),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(s.tierLabel!,
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: kBlue)),
              ),
          ]),
          const SizedBox(height: 10),
          if (s.hasScore)
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(s.score!.toStringAsFixed(0),
                  style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 34,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      color: kInk)),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Text('من 100',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: kMuted)),
              ),
            ])
          else ...[
            const Text('مش متاح',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 26,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: kMuted)),
            const SizedBox(height: 4),
            Text(
                s.remaining > 0
                    ? 'محتاج ${deliveriesCount(s.remaining)} كمان عشان يطلع تقييمك'
                    : 'تقييمك هيظهر أول ما يخلص عندك طلبات كفاية',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 13.5,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: kInkSoft)),
          ],
          if (s.parts.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(height: 1, color: kLine),
            const SizedBox(height: 10),
            for (final part in s.parts) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Text(part.label,
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: kInkSoft)),
                  const Spacer(),
                  // Two different stories, and only one of them is his to fix:
                  // a zero weight is a part the branch has not switched on, and
                  // a part with weight but no value yet is one he has not
                  // earned data for.
                  if (part.weight <= 0)
                    const Text('مش داخل في الدرجة',
                        style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: kMuted))
                  else if (!part.counts)
                    const Text('لسه مفيش بيانات',
                        style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: kMuted))
                  else if (part.weight < 0) ...[
                    // A deduction, not a percentage: he loses points for
                    // complaints up to the cap, and zero complaints reads as
                    // nothing against him rather than as a missing row.
                    Text(
                        (part.value ?? 0) <= 0
                            ? 'مفيش شكاوى'
                            : '-${part.value!.toStringAsFixed(0)}',
                        style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: (part.value ?? 0) <= 0 ? kMint : kRose)),
                  ] else ...[
                    // No weight on the captain's card: «وزن» reads as the order
                    // weight the merchant splits a load by, and the weight is a
                    // setting the branch owns, not something he acts on.
                    Text(
                        part.value == null
                            ? 'مفيش بيانات'
                            : '${part.value!.toStringAsFixed(0)}%',
                        style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: part.value == null ? kMuted : kInk)),
                  ],
                ]),
              ),
            ],
          ],
          Text('بيتحسب على آخر ${s.windowDays} يوم',
              style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: kMuted)),
        ],
      ),
    );
  }
}

/// His batch, what that batch pays, and his bonus for the period.
///
/// Every number comes from the score payload and every one of them can be null,
/// which means no rule is configured, not zero: a null prints as «مش متاح» or
/// «مفيش بونص متاح دلوقتي» and never as 0 ج.م.
///
/// The block is always drawn, because a captain who is told why it is empty
/// learns the card exists and where the numbers come from, while a captain
/// shown nothing learns nothing and asks why the batches are missing too.
/// When no rule is configured at all it says so in one sentence, in the
/// branch's terms, and draws no rows of «مش متاح».
class BatchBonusCard extends StatelessWidget {
  const BatchBonusCard({super.key, required this.score});

  /// Null when the app has no score payload at all. The card still draws: a
  /// captain with no rules yet must see that the card exists and why it is
  /// empty, not an account page that silently has one card fewer.
  final DriverScore? score;

  static const _unavailable = 'مش متاح';

  @override
  Widget build(BuildContext context) {
    final s = score;
    final tier = (s?.tierLabel ?? '').trim();
    final rows = <(String, String)>[
      // The batch is always here. When he has not scored yet the honest line is
      // how many deliveries stand between him and a batch, with what he has
      // already finished beside it, not a gap where the card should be.
      // The card always draws, with zeros where nothing is configured. That is
      // what the owner asked for: he wants to see the shape of the card and the
      // numbers he still has to set, not a sentence explaining its absence.
      ('الباتش', tier.isNotEmpty ? tier : _unavailable),
      ('الباتش بيدفع', _amount(s?.tierIncentiveEgp)),
      ('بونص الفترة', _amount(s?.bonusEarnedEgp)),
      ('بونص متوقع', _amount(s?.bonusPendingEgp)),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const Text('الباتش والبونص',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: kInk)),
          ]),
          for (final row in rows) ...[
            const SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Flexible(
                child: Text(row.$2,
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: kInk)),
              ),
              const SizedBox(width: 12),
              Text(row.$1,
                  style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: kInkSoft)),
            ]),
          ],
        ],
      ),
    );
  }

  /// A number nobody has set is drawn as zero, so the card keeps its shape and
  /// the owner can see what he still has to configure.
  static String _amount(double? value) => '${_egp(value ?? 0)} ج.م';

  static String _egp(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}
