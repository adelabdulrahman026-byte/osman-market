import 'package:flutter/material.dart';

import '../core/theme.dart';

/// One component of the score, as the server computed it: the weight it carries
/// and the value out of 100. A null value means the server had nothing to
/// measure, and the row says so rather than showing a zero that would read as
/// "he scored nothing".
class DriverScorePart {
  const DriverScorePart({
    required this.key,
    required this.value,
    required this.weight,
  });

  final String key;
  final double? value;
  final double weight;

  String get label => switch (key) {
        'on_time' => 'سرعة التوصيل',
        'acceptance' => 'قبول الطلبات',
        'rating' => 'تقييم العملاء',
        'completion' => 'إكمال التوصيلات',
        'attendance' => 'الالتزام بالورديات',
        'productivity' => 'الإنتاجية',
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
        if (weight <= 0) continue;
        parts.add(DriverScorePart(
          key: entry.key.toString(),
          value: value,
          weight: weight,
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
      windowDays: (row['window_days'] as num?)?.toInt() ?? 28,
      parts: parts,
    );
  }
}

class DriverScoreCard extends StatelessWidget {
  const DriverScoreCard({super.key, required this.score});

  final DriverScore? score;

  @override
  Widget build(BuildContext context) {
    final s = score;
    if (s == null) return const SizedBox.shrink();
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
          else
            Text(
                s.remaining > 0
                    ? 'محتاج ${s.remaining} توصيلة كمان عشان يطلع تقييمك'
                    : 'تقييمك هيظهر أول ما يخلص عندك طلبات كفاية',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 13.5,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: kInkSoft)),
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
                  Text('وزن ${part.weight.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: kMuted)),
                  const SizedBox(width: 10),
                  Text(
                      part.value == null
                          ? 'مفيش بيانات'
                          : '${part.value!.toStringAsFixed(0)}%',
                      style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: part.value == null ? kMuted : kInk)),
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
