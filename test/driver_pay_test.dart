import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/merchant/driver_pay.dart';
import 'package:osman_market/merchant/split_plan.dart';

void main() {
  const ladder = DriverPayRule(
    enabled: true,
    tiers: [
      DriverPayTier(minOrderValue: 0, amountEgp: 10),
      DriverPayTier(minOrderValue: 100, amountEgp: 15),
      DriverPayTier(minOrderValue: 200, amountEgp: 20),
    ],
  );

  group('the rate card', () {
    test('pays the highest tier the value reaches', () {
      expect(ladder.amountFor(0), 10);
      expect(ladder.amountFor(99), 10);
      expect(ladder.amountFor(100), 15);
      expect(ladder.amountFor(199.99), 15);
      expect(ladder.amountFor(200), 20);
      expect(ladder.amountFor(1000), 20);
    });

    test('a value below the lowest tier still earns the lowest amount', () {
      const card = DriverPayRule(
        enabled: true,
        tiers: [DriverPayTier(minOrderValue: 150, amountEgp: 18)],
      );
      expect(card.amountFor(0), 18);
      expect(card.amountFor(150), 18);
    });

    test('a stopped rate card pays nothing', () {
      final stopped = ladder.copyWith(enabled: false);
      expect(stopped.amountFor(500), 0);
    });

    test('the tier that decided the amount is the one reported', () {
      expect(ladder.tierFor(120)!.minOrderValue, 100);
      expect(ladder.tierFor(5)!.minOrderValue, 0);
      expect(ladder.tierFor(500)!.minOrderValue, 200);
    });

    test('tiers are read in order however they arrive', () {
      const card = DriverPayRule(
        enabled: true,
        tiers: [
          DriverPayTier(minOrderValue: 200, amountEgp: 20),
          DriverPayTier(minOrderValue: 0, amountEgp: 10),
          DriverPayTier(minOrderValue: 100, amountEgp: 15),
        ],
      );
      expect(card.sortedTiers.map((tier) => tier.minOrderValue), [0, 100, 200]);
      expect(card.amountFor(120), 15);
    });
  });

  group('the settings row', () {
    test('round-trips through json', () {
      final json = ladder.toJson();
      expect(json['enabled'], true);
      final back = DriverPayRule.fromJson(json);
      expect(back.tiers.length, 3);
      expect(back.amountFor(120), 15);
    });

    test('a missing or broken row falls back to one working tier', () {
      for (final raw in <Object?>[
        null,
        'nonsense',
        <String, dynamic>{},
        {'tiers': []},
        {
          'tiers': [
            {'min_order_value': 'x', 'amount_egp': 5},
            {'min_order_value': -1, 'amount_egp': 5},
          ],
        },
      ]) {
        final card = DriverPayRule.fromJson(raw);
        expect(card.tiers, isNotEmpty, reason: 'for $raw');
        expect(card.amountFor(0), greaterThan(0), reason: 'for $raw');
      }
    });

    test('numbers that arrive as strings are still read', () {
      final card = DriverPayRule.fromJson({
        'enabled': true,
        'tiers': [
          {'min_order_value': '0', 'amount_egp': '12.5'},
          {'min_order_value': '250', 'amount_egp': '30'},
        ],
      });
      expect(card.amountFor(0), 12.5);
      expect(card.amountFor(250), 30);
    });

    test('a ladder that starts above zero says so', () {
      const card = DriverPayRule(
        enabled: true,
        tiers: [DriverPayTier(minOrderValue: 50, amountEgp: 10)],
      );
      expect(card.problems, hasLength(1));
      expect(card.problems.first, contains('50'));
      expect(ladder.problems, isEmpty);
    });

    test('two tiers starting at the same value are flagged', () {
      const card = DriverPayRule(
        enabled: true,
        tiers: [
          DriverPayTier(minOrderValue: 0, amountEgp: 10),
          DriverPayTier(minOrderValue: 100, amountEgp: 15),
          DriverPayTier(minOrderValue: 100, amountEgp: 25),
        ],
      );
      expect(card.problems.any((issue) => issue.contains('نفس القيمة')), isTrue);
    });
  });

  group('what a split order pays', () {
    SplitLoad loadOf(List<(double price, int qty)> items, int slot) => SplitLoad(
          slot: slot,
          lines: [
            for (var i = 0; i < items.length; i++)
              SplitLine(
                id: 'line-$slot-$i',
                name: 'صنف $i',
                quantity: items[i].$2,
                grams: 500,
                price: items[i].$1,
              ),
          ],
        );

    test('a load is worth the goods in it', () {
      final load = loadOf([(50, 2), (25.5, 1)], 1);
      expect(load.valueEgp, 125.5);
    });

    test('each driver is paid from his own load, not a share of the order', () {
      final first = loadOf([(100, 2)], 1); // 200
      final second = loadOf([(44, 2)], 2); // 88
      expect(ladder.amountFor(first.valueEgp), 20);
      expect(ladder.amountFor(second.valueEgp), 10);
      // The two payouts are each read from the ladder, so they need not add up
      // to what the whole order would have paid.
      expect(ladder.amountFor(first.valueEgp) + ladder.amountFor(second.valueEgp),
          30);
      expect(ladder.amountFor(first.valueEgp + second.valueEgp), 20);
    });

    test('the worked example on the screen adds up', () {
      // The same arithmetic the example card shows for the ladder above.
      const total = 250;
      final first = (total * 0.65).round(); // 163
      final second = total - first; // 87
      expect(first, 163);
      expect(second, 87);
      expect(ladder.amountFor(first), 15);
      expect(ladder.amountFor(second), 10);
      expect(ladder.amountFor(first) + ladder.amountFor(second), 25);
    });
  });
}
