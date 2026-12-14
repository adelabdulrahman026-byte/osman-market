import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/merchant/split_plan.dart';

/// The numbers below come from the live project: plan_order_split returned
/// 4400 grams for order OSM-1007's four lines, and order_line_grams returned
/// 1000 (beverages category), 1000, 800 (a category with no weight row, so the
/// fallback) and 1600 (fallback × quantity 2).
void main() {
  SplitLine line(
    String id,
    int grams, {
    String? driverId,
    int? slot,
    int unitGrams = 0,
    String source = '',
  }) =>
      SplitLine(
        id: id,
        name: 'صنف $id',
        quantity: 1,
        grams: grams,
        driverId: driverId,
        slot: slot,
        unitGrams: unitGrams,
        weightSource: source,
      );

  group('line weight', () {
    test('product weight wins over the category', () {
      expect(
        splitLineGrams(
          productWeightGrams: 250,
          categoryWeightGrams: 1000,
          fallbackItemGrams: 800,
          quantity: 2,
        ),
        500,
      );
    });

    test('category weight when the product has none', () {
      expect(
        splitLineGrams(
          categoryWeightGrams: 1000,
          fallbackItemGrams: 800,
          quantity: 1,
        ),
        1000,
      );
    });

    test('fallback when neither is known, times quantity', () {
      expect(
        splitLineGrams(fallbackItemGrams: 800, quantity: 2),
        1600,
      );
    });

    test('the live order totals 4400 grams', () {
      final total = [
        splitLineGrams(categoryWeightGrams: 1000, fallbackItemGrams: 800, quantity: 1),
        splitLineGrams(categoryWeightGrams: 1000, fallbackItemGrams: 800, quantity: 1),
        splitLineGrams(fallbackItemGrams: 800, quantity: 1),
        splitLineGrams(fallbackItemGrams: 800, quantity: 2),
      ].fold<int>(0, (sum, grams) => sum + grams);
      expect(total, 4400);
    });
  });

  group('plan parsing', () {
    test('reads the slots the server returns', () {
      final lines = {
        'a': line('a', 3000),
        'b': line('b', 2000),
        'c': line('c', 1000),
      };
      final plan = splitFromPlan({
        'enabled': true,
        'vehicle': 'motorcycle',
        'total_grams': 6000,
        'capacity_grams': 30000,
        'drivers_needed': 1,
        'slots': [
          {
            'slot': 1,
            'grams': 6000,
            'line_ids': ['a', 'b', 'c'],
          }
        ],
      }, lines);
      expect(plan, isNotNull);
      expect(plan!.ok, isTrue);
      expect(plan.loads, hasLength(1));
      expect(plan.loads.first.lines, hasLength(3));
      expect(plan.totalGrams, 6000);
      expect(plan.driversNeeded, 1);
    });

    test('keeps the server error instead of inventing a plan', () {
      final plan = splitFromPlan({
        'enabled': true,
        'vehicle': 'foot',
        'error': 'no capacity for vehicle',
      }, const {});
      expect(plan, isNotNull);
      expect(plan!.ok, isFalse);
      expect(plan.error, 'no capacity for vehicle');
      expect(plan.loads, isEmpty);
    });

    test('null payload is not a plan', () {
      expect(splitFromPlan(null, const {}), isNull);
    });
  });

  group('persisted rows', () {
    test('groups by split_slot and numbers the loads', () {
      final loads = loadsFromRows([
        line('a', 1000, driverId: 'd1', slot: 2),
        line('b', 1000, driverId: 'd1', slot: 2),
        line('c', 500, driverId: 'd2', slot: 5),
      ]);
      expect(loads, hasLength(2));
      expect(loads.first.slot, 1);
      expect(loads.first.driverId, 'd1');
      expect(loads.first.lines, hasLength(2));
      expect(loads.last.slot, 2);
      expect(loads.last.driverId, 'd2');
    });

    test('lines with no slot are unassigned, not dropped', () {
      final lines = [
        line('a', 1000, driverId: 'd1', slot: 1),
        line('b', 1000),
      ];
      expect(loadsFromRows(lines), hasLength(1));
      expect(unassignedLines(lines).map((l) => l.id), ['b']);
    });
  });

  group('editing', () {
    test('moving the only line out of a load removes that load', () {
      final loads = loadsFromRows([
        line('a', 1000, driverId: 'd1', slot: 1),
        line('b', 1000, driverId: 'd2', slot: 2),
      ]);
      final moved = moveLineToLoad(loads, 'a', 2);
      expect(moved, hasLength(1));
      expect(moved.first.slot, 1);
      expect(moved.first.driverId, 'd2');
      expect(moved.first.lines.map((l) => l.id).toSet(), {'a', 'b'});
    });

    test('splitting a line into a new load keeps every line', () {
      final loads = loadsFromRows([
        line('a', 1000, driverId: 'd1', slot: 1),
        line('b', 2000, driverId: 'd1', slot: 1),
      ]);
      final split = splitLineToNewLoad(loads, 'b');
      expect(split, hasLength(2));
      expect(split.first.lines.map((l) => l.id), ['a']);
      expect(split.last.lines.map((l) => l.id), ['b']);
      expect(split.last.driverId, isNull);
    });

    test('merging two loads releases the driver of the removed one', () {
      final loads = loadsFromRows([
        line('a', 1000, driverId: 'd1', slot: 1),
        line('b', 1000, driverId: 'd2', slot: 2),
      ]);
      final merged = mergeLoads(loads, 2, 1);
      expect(merged, hasLength(1));
      expect(merged.first.driverId, 'd1');
      expect(merged.first.lines, hasLength(2));
    });

    test('removing a load hands its items to the load the merchant picks', () {
      final loads = loadsFromRows([
        line('a', 1000, driverId: 'd1', slot: 1),
        line('b', 1000, driverId: 'd2', slot: 2),
      ]);
      final removed = removeLoad(loads, 2, moveToSlot: 1);
      expect(removed, hasLength(1));
      expect(removed.first.lines.map((l) => l.id).toSet(), {'a', 'b'});
    });

    test('a driver is only on one load', () {
      final loads = loadsFromRows([
        line('a', 1000, driverId: 'd1', slot: 1),
        line('b', 1000, driverId: 'd2', slot: 2),
      ]);
      final assigned = assignDriver(loads, 2, 'd1');
      expect(assigned.first.driverId, isNull);
      expect(assigned.last.driverId, 'd1');
    });

    test('assignments carry the driver and slot for every line', () {
      final loads = loadsFromRows([
        line('a', 1000, driverId: 'd1', slot: 1),
        line('b', 1000, driverId: 'd2', slot: 2),
      ]);
      final assignments = splitAssignments(loads);
      expect(assignments['a']?.driverId, 'd1');
      expect(assignments['a']?.slot, 1);
      expect(assignments['b']?.driverId, 'd2');
      expect(assignments['b']?.slot, 2);
    });
  });

  group('fee and refund', () {
    const settings = SplitSettings(
      enabled: true,
      capacityGrams: {'motorcycle': 30000, 'bicycle': 10000},
      defaultVehicle: 'motorcycle',
      minShareGrams: 1000,
      fallbackItemGrams: 800,
    );

    test('one of two loads removed refunds half of what he paid', () {
      expect(
        splitRefundForReduction(orderFee: 30, loadsBefore: 2, loadsAfter: 1),
        15,
      );
    });

    test('one of three loads removed refunds a third, to the piastre', () {
      final refund =
          splitRefundForReduction(orderFee: 40, loadsBefore: 3, loadsAfter: 2);
      expect(refund.toStringAsFixed(2), '13.33');
    });

    test('the refund can never exceed what the customer paid', () {
      final refund =
          splitRefundForReduction(orderFee: 40, loadsBefore: 4, loadsAfter: 1);
      expect(refund, 30);
      expect(refund <= 40, isTrue);
    });

    test('no reduction, no refund', () {
      expect(
        splitRefundForReduction(orderFee: 30, loadsBefore: 1, loadsAfter: 2),
        0,
      );
      expect(
        splitRefundForReduction(orderFee: 30, loadsBefore: 2, loadsAfter: 2),
        0,
      );
      expect(
        splitRefundForReduction(orderFee: 30, loadsBefore: 0, loadsAfter: 0),
        0,
      );
    });

    test('no fee on the order means no refund amount is invented', () {
      expect(
        splitRefundForReduction(orderFee: 0, loadsBefore: 2, loadsAfter: 1),
        0,
      );
    });

    test('an edited load heavier than the vehicle is flagged', () {
      final loads = loadsFromRows([
        line('a', 12000, driverId: 'd1', slot: 1),
        line('b', 12000, driverId: 'd2', slot: 2),
      ]);
      final merged = mergeLoads(loads, 2, 1);
      expect(loadsOverCapacity(merged, settings, 'bicycle'), hasLength(1));
      expect(loadsOverCapacity(merged, settings, 'motorcycle'), isEmpty);
    });
  });


  group('where the weight came from', () {
    test('the product own weight is the truth, not an estimate', () {
      final w = splitLineWeight(
        productWeightGrams: 200,
        categoryWeightGrams: 1000,
        fallbackItemGrams: 800,
        quantity: 4,
      );
      expect(w.unitGrams, 200);
      expect(w.grams, 800);
      expect(w.source, splitWeightFromProduct);
    });

    test('a category weight is marked as an estimate', () {
      final w = splitLineWeight(
        categoryWeightGrams: 1000,
        fallbackItemGrams: 800,
        quantity: 4,
      );
      expect(w.unitGrams, 1000);
      expect(w.grams, 4000);
      expect(w.source, splitWeightFromCategory);
      final line = SplitLine(
        id: 'a',
        name: 'ابو عوف بن سادة غامق 200جم',
        quantity: 4,
        grams: w.grams,
        unitGrams: w.unitGrams,
        weightSource: w.source,
      );
      expect(line.weightIsEstimate, isTrue);
    });

    test('the general fallback is marked too', () {
      final w = splitLineWeight(
        fallbackItemGrams: 800,
        quantity: 6,
      );
      expect(w.unitGrams, 800);
      expect(w.grams, 4800);
      expect(w.source, splitWeightFromFallback);
    });

    test('a line built without weights is not called an estimate', () {
      const line = SplitLine(id: 'a', name: 'x', quantity: 1, grams: 500);
      expect(line.weightIsEstimate, isFalse);
    });
  });

  group('arabic category names', () {
    test('keeps only the Arabic run of a mixed name', () {
      expect(splitArabicCategoryName('معلبات Canned food'), 'معلبات');
      expect(splitArabicCategoryName('المجمدات Frozen products'), 'المجمدات');
      expect(splitArabicCategoryName('عصائر Juices'), 'عصائر');
      expect(splitArabicCategoryName('مشروبات Beverages'), 'مشروبات');
    });

    test('keeps a name that is already Arabic', () {
      expect(splitArabicCategoryName('خضروات وفاكهة'), 'خضروات وفاكهة');
      expect(splitArabicCategoryName('البان'), 'البان');
    });

    test('falls back to the stored name when there is no Arabic', () {
      expect(splitArabicCategoryName('Snacks'), 'Snacks');
      expect(splitArabicCategoryName(''), '');
    });
  });


  group('the server says which weights are guesses', () {
    Map<String, dynamic> planPayload({List<String>? uncertain}) => {
          'enabled': true,
          'vehicle': 'motorcycle',
          'total_grams': 6000,
          'capacity_grams': 30000,
          'drivers_needed': 1,
          'slots': [
            {
              'slot': 1,
              'grams': 6000,
              'line_ids': ['a', 'b'],
            }
          ],
          if (uncertain != null) 'uncertain_line_ids': uncertain,
          if (uncertain != null) 'uncertain_grams': 2000,
        };

    test('reads the two keys when the server sends them', () {
      final plan = splitFromPlan(
        planPayload(uncertain: ['b']),
        {
          'a': line('a', 4000),
          'b': line('b', 2000),
        },
      );
      expect(plan!.hasUncertaintyField, isTrue);
      expect(plan.uncertainLineIds, {'b'});
      expect(plan.uncertainGrams, 2000);
    });

    test('an older deployment sends no keys and says so', () {
      final plan = splitFromPlan(
        planPayload(),
        {'a': line('a', 4000), 'b': line('b', 2000)},
      );
      expect(plan!.hasUncertaintyField, isFalse);
      expect(plan.uncertainLineIds, isEmpty);
      expect(plan.uncertainGrams, 0);
    });

    test('the server verdict overrides the local calculation', () {
      final lines = [
        // The local rule would call this one certain (product weight).
        line('a', 4000, unitGrams: 1000, source: splitWeightFromProduct),
        // The local rule would call this one an estimate.
        line('b', 2000, unitGrams: 1000, source: splitWeightFromCategory),
      ];
      final plan = splitFromPlan(
        planPayload(uncertain: ['a']),
        {for (final l in lines) l.id: l},
      );
      final judged = applyServerUncertainty(lines, plan);
      expect(judged.firstWhere((l) => l.id == 'a').weightIsEstimate, isTrue);
      expect(judged.firstWhere((l) => l.id == 'b').weightIsEstimate, isFalse);
    });

    test('without the keys the local calculation stays in charge', () {
      final lines = [
        line('a', 4000, unitGrams: 1000, source: splitWeightFromProduct),
        line('b', 2000, unitGrams: 1000, source: splitWeightFromCategory),
      ];
      final plan = splitFromPlan(planPayload(), {for (final l in lines) l.id: l});
      final judged = applyServerUncertainty(lines, plan);
      expect(judged.firstWhere((l) => l.id == 'a').weightIsEstimate, isFalse);
      expect(judged.firstWhere((l) => l.id == 'b').weightIsEstimate, isTrue);
    });
  });

  group('settings json', () {
    test('reads the live split row', () {
      final settings = SplitSettings.fromJson({
        'enabled': true,
        'capacity_grams': {'bicycle': 10000, 'motorcycle': 30000},
        'default_vehicle': 'motorcycle',
        'min_share_grams': 1000,
        'fallback_item_grams': 800,
      });
      expect(settings.enabled, isTrue);
      expect(settings.capacityFor('motorcycle'), 30000);
      expect(settings.capacityFor('bicycle'), 10000);
      expect(settings.defaultVehicle, 'motorcycle');
    });

    test('writes back the same keys', () {
      final json = SplitSettings.defaults.toJson();
      expect(json['enabled'], isTrue);
      expect(json['capacity_grams'], {'motorcycle': 30000, 'bicycle': 10000});
      expect(json['default_vehicle'], 'motorcycle');
      expect(json['fallback_item_grams'], 800);
      expect(json.containsKey('fee_per_load'), isFalse);
    });

    test('an empty settings row falls back to the defaults', () {
      final settings = SplitSettings.fromJson(null);
      expect(settings.capacityFor('motorcycle'), 30000);
      expect(settings.fallbackItemGrams, 800);
    });
  });
}
