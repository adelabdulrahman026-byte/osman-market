/// What a driver earns for one order, separate from what the customer pays
/// for delivery.
///
/// The owner's rule: the delivery fee is what the customer pays, the driver's
/// pay is his own number, and it is set in tiers by order value. A split order
/// pays per load, using the value of the items in that load, so each driver is
/// paid for the part he actually carries.
///
/// The rule lives in one settings row (delivery_settings key `driver_pay`) so
/// it can change without a build, and the ledger that records what was paid
/// stays `driver_earnings`; this is the rule, not the ledger.
library;

class DriverPayTier {
  const DriverPayTier({required this.minOrderValue, required this.amountEgp});

  /// The lowest value of what the driver carries that earns [amountEgp].
  final int minOrderValue;
  final double amountEgp;

  DriverPayTier copyWith({int? minOrderValue, double? amountEgp}) =>
      DriverPayTier(
        minOrderValue: minOrderValue ?? this.minOrderValue,
        amountEgp: amountEgp ?? this.amountEgp,
      );

  static DriverPayTier? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final min = raw['min_order_value'];
    final amount = raw['amount_egp'];
    final minValue = min is num ? min.round() : int.tryParse('$min');
    final amountValue =
        amount is num ? amount.toDouble() : double.tryParse('$amount');
    if (minValue == null || amountValue == null) return null;
    if (minValue < 0 || amountValue < 0) return null;
    return DriverPayTier(minOrderValue: minValue, amountEgp: amountValue);
  }

  Map<String, dynamic> toJson() => {
        'min_order_value': minOrderValue,
        'amount_egp': amountEgp,
      };
}

/// The whole rate card. [tiers] is kept sorted by [DriverPayTier.minOrderValue]
/// so the highest matching tier is easy to find and the screen always shows the
/// ladder in order.
class DriverPayRule {
  const DriverPayRule({
    required this.enabled,
    required this.tiers,
  });

  final bool enabled;
  final List<DriverPayTier> tiers;

  /// What the app starts from before the merchant sets anything: one tier, so
  /// no order is silently paid zero.
  static const DriverPayRule defaults = DriverPayRule(
    enabled: true,
    tiers: [DriverPayTier(minOrderValue: 0, amountEgp: 10)],
  );

  static DriverPayRule fromJson(Object? raw) {
    if (raw is! Map) return defaults;
    final rawTiers = raw['tiers'];
    final tiers = <DriverPayTier>[];
    if (rawTiers is List) {
      for (final item in rawTiers) {
        final tier = DriverPayTier.fromJson(item);
        if (tier != null) tiers.add(tier);
      }
    }
    tiers.sort((a, b) => a.minOrderValue.compareTo(b.minOrderValue));
    return DriverPayRule(
      enabled: raw['enabled'] is bool ? raw['enabled'] as bool : true,
      tiers: tiers.isEmpty ? defaults.tiers : tiers,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'tiers': [for (final tier in sortedTiers) tier.toJson()],
      };

  /// Sorted by start, and where two tiers start at the same value the larger
  /// amount sorts last so it is the one that wins. The screen flags duplicate
  /// starts, but the rule must still answer the same way every time.
  List<DriverPayTier> get sortedTiers => [...tiers]..sort((a, b) {
        final byStart = a.minOrderValue.compareTo(b.minOrderValue);
        return byStart != 0 ? byStart : a.amountEgp.compareTo(b.amountEgp);
      });

  DriverPayRule copyWith({bool? enabled, List<DriverPayTier>? tiers}) =>
      DriverPayRule(
        enabled: enabled ?? this.enabled,
        tiers: tiers ?? this.tiers,
      );

  /// The amount a driver earns for carrying goods worth [valueEgp].
  ///
  /// The highest tier whose [DriverPayTier.minOrderValue] the value reaches
  /// wins, and a value below the lowest tier still earns the lowest tier's
  /// amount, so a cheap order never pays nothing by accident.
  double amountFor(num valueEgp) {
    if (!enabled) return 0;
    final sorted = sortedTiers;
    if (sorted.isEmpty) return 0;
    var amount = sorted.first.amountEgp;
    for (final tier in sorted) {
      if (valueEgp >= tier.minOrderValue) {
        amount = tier.amountEgp;
      } else {
        break;
      }
    }
    return amount;
  }

  /// The tier that decided the amount for [valueEgp], for showing the reason.
  DriverPayTier? tierFor(num valueEgp) {
    final sorted = sortedTiers;
    if (sorted.isEmpty) return null;
    DriverPayTier? found = sorted.first;
    for (final tier in sorted) {
      if (valueEgp >= tier.minOrderValue) {
        found = tier;
      } else {
        break;
      }
    }
    return found;
  }

  /// True when the ladder has a gap the merchant should see: two tiers with
  /// the same start, or a start that is not higher than the one before it.
  List<String> get problems {
    final issues = <String>[];
    final sorted = sortedTiers;
    for (var i = 1; i < sorted.length; i++) {
      if (sorted[i].minOrderValue == sorted[i - 1].minOrderValue) {
        issues.add('فيه شريحتين بيبدأوا من نفس القيمة');
        break;
      }
    }
    if (sorted.isNotEmpty && sorted.first.minOrderValue > 0) {
      issues.add('أقل شريحة بتبدأ من ${sorted.first.minOrderValue} ج.م، '
          'فأي أوردر أقل منها هياخد ${sorted.first.amountEgp.toStringAsFixed(0)} ج.م');
    }
    return issues;
  }
}
