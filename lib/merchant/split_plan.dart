/// The two vehicles the owner allows. There is no car.
const List<String> kSplitVehicles = ['motorcycle', 'bicycle'];

const Map<String, String> kSplitVehicleLabels = {
  'motorcycle': 'موتوسيكل',
  'bicycle': 'عجلة',
};

String splitVehicleLabel(String vehicle) =>
    kSplitVehicleLabels[vehicle] ?? vehicle;

int? _asInt(Object? raw) {
  if (raw == null) return null;
  if (raw is int) return raw;
  if (raw is num) return raw.round();
  final text = raw.toString().trim();
  if (text.isEmpty) return null;
  return int.tryParse(text) ?? double.tryParse(text)?.round();
}

/// The owner's split settings, stored as one jsonb row in delivery_settings
/// under the key «split». The merchant app writes that row directly, so a
/// change reaches every phone without a deploy.
class SplitSettings {
  const SplitSettings({
    required this.enabled,
    required this.capacityGrams,
    required this.defaultVehicle,
    required this.minShareGrams,
    required this.fallbackItemGrams,
  });

  final bool enabled;

  /// Vehicle type to the weight one load of that vehicle can carry, in grams.
  final Map<String, int> capacityGrams;
  final String defaultVehicle;
  final int minShareGrams;

  /// Weight used for an item whose product has no weight and whose category
  /// has no weight either.
  final int fallbackItemGrams;

  static const SplitSettings defaults = SplitSettings(
    enabled: true,
    capacityGrams: {'motorcycle': 30000, 'bicycle': 10000},
    defaultVehicle: 'motorcycle',
    minShareGrams: 1000,
    fallbackItemGrams: 800,
  );

  static SplitSettings fromJson(Map<String, dynamic>? raw) {
    if (raw == null) return defaults;
    final capacity = <String, int>{};
    final rawCapacity = raw['capacity_grams'];
    if (rawCapacity is Map) {
      for (final entry in rawCapacity.entries) {
        final grams = _asInt(entry.value);
        if (grams != null && grams > 0) {
          capacity[entry.key.toString()] = grams;
        }
      }
    }
    final defaultVehicle = raw['default_vehicle']?.toString() ?? '';
    return SplitSettings(
      enabled: raw['enabled'] is bool ? raw['enabled'] as bool : true,
      capacityGrams: capacity.isEmpty
          ? Map<String, int>.from(defaults.capacityGrams)
          : capacity,
      defaultVehicle: defaultVehicle.isEmpty
          ? defaults.defaultVehicle
          : defaultVehicle,
      minShareGrams: _asInt(raw['min_share_grams']) ?? defaults.minShareGrams,
      fallbackItemGrams:
          _asInt(raw['fallback_item_grams']) ?? defaults.fallbackItemGrams,
    );
  }

  /// Only the keys the server already uses are written back, so an edit from
  /// the app never drops a field the delivery side added.
  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'capacity_grams': {
          for (final entry in capacityGrams.entries)
            if (entry.value > 0) entry.key: entry.value,
        },
        'default_vehicle': defaultVehicle,
        'min_share_grams': minShareGrams,
        'fallback_item_grams': fallbackItemGrams,
      };

  SplitSettings copyWith({
    bool? enabled,
    Map<String, int>? capacityGrams,
    String? defaultVehicle,
    int? minShareGrams,
    int? fallbackItemGrams,
  }) =>
      SplitSettings(
        enabled: enabled ?? this.enabled,
        capacityGrams: capacityGrams ?? this.capacityGrams,
        defaultVehicle: defaultVehicle ?? this.defaultVehicle,
        minShareGrams: minShareGrams ?? this.minShareGrams,
        fallbackItemGrams: fallbackItemGrams ?? this.fallbackItemGrams,
      );

  int capacityFor(String vehicle) => capacityGrams[vehicle] ?? 0;

  /// True when no vehicle has a usable capacity, which would make every plan
  /// fail on the server.
  bool get hasCapacity => capacityGrams.values.any((grams) => grams > 0);
}

/// One order line as the split screen needs it: who carries it and how heavy
/// it is. [grams] is the whole line (unit weight times quantity).
class SplitLine {
  const SplitLine({
    required this.id,
    required this.name,
    required this.quantity,
    required this.grams,
    this.driverId,
    this.slot,
    this.status = '',
    this.productId = '',
    this.categoryId = '',
    this.unitGrams = 0,
    this.weightSource = '',
    this.serverSaysUncertain,
    this.price = 0,
  });

  final String id;
  final String name;
  final int quantity;

  /// The whole line: unit weight times quantity.
  final int grams;
  final String? driverId;
  final int? slot;
  final String status;

  /// The product behind the line, so the merchant can set its real weight from
  /// the line he is looking at.
  final String productId;
  final String categoryId;

  /// The weight one piece was counted at.
  final int unitGrams;

  /// Where [unitGrams] came from: [splitWeightFromProduct],
  /// [splitWeightFromCategory] or [splitWeightFromFallback]. Empty when the
  /// line was built without weights (tests, or a plan that carried no lines).
  final String weightSource;

  /// The unit price of the line, so a load's value can be worked out and the
  /// driver's pay for that load read from the rate card.
  final double price;

  /// What the server said about this line's weight, when it said anything.
  /// plan_order_split reports the lines whose weight came from no real source,
  /// and the server wins over the local calculation whenever it speaks.
  final bool? serverSaysUncertain;

  /// True when the weight is a guess: the server says so, or (when the server
  /// said nothing) the number came from a category or the general fallback.
  bool get weightIsEstimate =>
      serverSaysUncertain ??
      (weightSource == splitWeightFromCategory ||
          weightSource == splitWeightFromFallback);

  SplitLine copyWith({
    String? driverId,
    int? slot,
    bool? serverSaysUncertain,
  }) =>
      SplitLine(
        id: id,
        name: name,
        quantity: quantity,
        grams: grams,
        driverId: driverId ?? this.driverId,
        slot: slot ?? this.slot,
        status: status,
        productId: productId,
        categoryId: categoryId,
        unitGrams: unitGrams,
        weightSource: weightSource,
        serverSaysUncertain: serverSaysUncertain ?? this.serverSaysUncertain,
        price: price,
      );

  /// The same line, with the server's verdict on whether its weight is a
  /// guess.
  SplitLine withUncertainty(bool uncertain) =>
      copyWith(serverSaysUncertain: uncertain);
}

/// One load: the items one driver carries.
class SplitLoad {
  const SplitLoad({required this.slot, this.driverId, this.lines = const []});

  final int slot;
  final String? driverId;
  final List<SplitLine> lines;

  int get grams => lines.fold(0, (sum, line) => sum + line.grams);

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  /// What the goods in this load are worth, so the driver's pay for it can be
  /// read from the rate card.
  double get valueEgp =>
      lines.fold(0.0, (sum, line) => sum + line.price * line.quantity);

  SplitLoad copyWith({int? slot, String? driverId, List<SplitLine>? lines}) =>
      SplitLoad(
        slot: slot ?? this.slot,
        driverId: driverId ?? this.driverId,
        lines: lines ?? this.lines,
      );

  /// `driverId` is cleared deliberately in several edits, so it needs its own
  /// setter that can write null.
  SplitLoad withDriver(String? driverId) =>
      SplitLoad(slot: slot, driverId: driverId, lines: lines);
}

/// The server's answer to plan_order_split, with the line weights filled in
/// from the order lines the app already has.
class OrderSplit {
  const OrderSplit({
    required this.loads,
    required this.totalGrams,
    required this.capacityGrams,
    required this.driversNeeded,
    required this.enabled,
    required this.vehicle,
    this.error = '',
    this.uncertainLineIds = const {},
    this.uncertainGrams = 0,
    this.hasUncertaintyField = false,
  });

  final List<SplitLoad> loads;
  final int totalGrams;
  final int capacityGrams;
  final int driversNeeded;
  final bool enabled;
  final String vehicle;

  /// Set when the server refused the vehicle ("no capacity for vehicle").
  final String error;

  /// Lines whose weight came from no real source, as the server reports them.
  final Set<String> uncertainLineIds;

  /// The grams those lines contributed.
  final int uncertainGrams;

  /// Whether the server sent the uncertainty keys at all. Older deployments do
  /// not, and then the app keeps its own calculation.
  final bool hasUncertaintyField;

  bool get ok => error.isEmpty;
}

const String splitWeightFromProduct = 'product';
const String splitWeightFromCategory = 'category';
const String splitWeightFromFallback = 'fallback';

/// One line's weight and where the number came from. The rule is the same one
/// the server uses: the product's own weight first, then its category's, then
/// the general fallback.
class SplitWeight {
  const SplitWeight({
    required this.unitGrams,
    required this.grams,
    required this.source,
  });

  final int unitGrams;
  final int grams;
  final String source;
}

SplitWeight splitLineWeight({
  int? productWeightGrams,
  int? categoryWeightGrams,
  required int fallbackItemGrams,
  required int quantity,
}) {
  final int unit;
  final String source;
  if (productWeightGrams != null && productWeightGrams > 0) {
    unit = productWeightGrams;
    source = splitWeightFromProduct;
  } else if (categoryWeightGrams != null && categoryWeightGrams > 0) {
    unit = categoryWeightGrams;
    source = splitWeightFromCategory;
  } else {
    unit = fallbackItemGrams > 0 ? fallbackItemGrams : 0;
    source = splitWeightFromFallback;
  }
  final safeQuantity = quantity > 0 ? quantity : 1;
  return SplitWeight(
    unitGrams: unit,
    grams: unit * safeQuantity,
    source: source,
  );
}

/// Unit weight for one line, kept for the places that only need the number.
int splitLineGrams({
  int? productWeightGrams,
  int? categoryWeightGrams,
  required int fallbackItemGrams,
  required int quantity,
}) =>
    splitLineWeight(
      productWeightGrams: productWeightGrams,
      categoryWeightGrams: categoryWeightGrams,
      fallbackItemGrams: fallbackItemGrams,
      quantity: quantity,
    ).grams;

/// The Arabic part of a stored category name.
///
/// The catalog mixes the two languages in one field (Arabic then English), so
/// the merchant reads the Arabic run and the stored name is only used when
/// there is no Arabic in it at all.
String splitArabicCategoryName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return trimmed;
  final arabic = RegExp(r'[\u0600-\u06FF][\u0600-\u06FF\s\u0640]*')
      .firstMatch(trimmed)
      ?.group(0)
      ?.trim();
  if (arabic == null || arabic.isEmpty) return trimmed;
  return arabic;
}

/// Reads the plan_order_split payload. Returns null when the reply is not a
/// plan at all (null, or an error body).
OrderSplit? splitFromPlan(
  Object? payload,
  Map<String, SplitLine> linesById,
) {
  if (payload is! Map) return null;
  final map = Map<String, dynamic>.from(payload);
  final rawSlots = map['slots'];
  if (rawSlots is! List) {
    final error = map['error']?.toString() ?? '';
    if (error.isEmpty) return null;
    return OrderSplit(
      loads: const [],
      totalGrams: 0,
      capacityGrams: _asInt(map['capacity_grams']) ?? 0,
      driversNeeded: 0,
      enabled: map['enabled'] == true,
      vehicle: map['vehicle']?.toString() ?? '',
      error: error,
    );
  }
  final loads = <SplitLoad>[];
  for (final raw in rawSlots) {
    if (raw is! Map) continue;
    final slot = _asInt(raw['slot']) ?? (loads.length + 1);
    final ids = (raw['line_ids'] is List)
        ? (raw['line_ids'] as List).map((id) => id.toString()).toList()
        : const <String>[];
    final lines = <SplitLine>[
      for (final id in ids)
        if (linesById[id] != null) linesById[id]!.copyWith(slot: slot),
    ];
    if (lines.isEmpty) continue;
    final driverId = lines.first.driverId;
    loads.add(SplitLoad(slot: slot, driverId: driverId, lines: lines));
  }
  final rawUncertain = map['uncertain_line_ids'];
  return OrderSplit(
    loads: normaliseLoads(loads),
    totalGrams: _asInt(map['total_grams']) ?? 0,
    capacityGrams: _asInt(map['capacity_grams']) ?? 0,
    driversNeeded: _asInt(map['drivers_needed']) ?? loads.length,
    enabled: map['enabled'] != false,
    vehicle: map['vehicle']?.toString() ?? '',
    uncertainLineIds: rawUncertain is List
        ? {
            for (final id in rawUncertain)
              if (id != null) id.toString(),
          }
        : const {},
    uncertainGrams: _asInt(map['uncertain_grams']) ?? 0,
    hasUncertaintyField: map.containsKey('uncertain_line_ids'),
  );
}

/// Stamps the server's verdict onto the order's lines. When the plan carries
/// no uncertainty field (an older deployment) the lines are returned untouched
/// and the local calculation stays in charge.
List<SplitLine> applyServerUncertainty(List<SplitLine> lines, OrderSplit? plan) {
  if (plan == null || !plan.hasUncertaintyField) return lines;
  return [
    for (final line in lines)
      line.withUncertainty(plan.uncertainLineIds.contains(line.id)),
  ];
}

/// The split as it stands on the order rows: one load per split_slot.
List<SplitLoad> loadsFromRows(List<SplitLine> lines) {
  final bySlot = <int, List<SplitLine>>{};
  for (final line in lines) {
    final slot = line.slot;
    if (slot == null || slot <= 0) continue;
    bySlot.putIfAbsent(slot, () => []).add(line);
  }
  final loads = <SplitLoad>[
    for (final entry in bySlot.entries)
      SplitLoad(
        slot: entry.key,
        driverId: entry.value
            .map((line) => line.driverId)
            .firstWhere((id) => id != null && id.isNotEmpty, orElse: () => null),
        lines: entry.value,
      ),
  ];
  return normaliseLoads(loads);
}

/// Lines that no load carries yet.
List<SplitLine> unassignedLines(List<SplitLine> lines) => [
      for (final line in lines)
        if (line.slot == null || line.slot! <= 0) line,
    ];

/// Drops empty loads, sorts by slot and numbers the loads 1..n. A slot number
/// is only a label the merchant sees; the rows are written from this order.
List<SplitLoad> normaliseLoads(List<SplitLoad> loads) {
  final kept = [
    for (final load in loads)
      if (load.lines.isNotEmpty) load,
  ]..sort((a, b) => a.slot.compareTo(b.slot));
  return [
    for (var i = 0; i < kept.length; i++)
      kept[i].copyWith(slot: i + 1),
  ];
}

/// Moves one line into another load. Returns the loads unchanged when the
/// line or the target is not found.
List<SplitLoad> moveLineToLoad(
  List<SplitLoad> loads,
  String lineId,
  int toSlot,
) {
  final targetIndex = loads.indexWhere((load) => load.slot == toSlot);
  if (targetIndex < 0) return loads;
  SplitLine? found;
  final stripped = <SplitLoad>[];
  for (final load in loads) {
    final kept = <SplitLine>[];
    for (final line in load.lines) {
      if (line.id == lineId && found == null) {
        found = line;
      } else {
        kept.add(line);
      }
    }
    stripped.add(load.copyWith(lines: kept));
  }
  final moving = found;
  if (moving == null) return loads;
  final host = stripped[targetIndex];
  stripped[targetIndex] = SplitLoad(
    slot: host.slot,
    driverId: host.driverId,
    lines: [...host.lines, moving.copyWith(slot: host.slot)],
  );
  return normaliseLoads(stripped);
}

/// Merges the load at [fromSlot] into [toSlot]. The driver of the removed
/// load is released, so the merchant can see it is free again.
List<SplitLoad> mergeLoads(List<SplitLoad> loads, int fromSlot, int toSlot) {
  if (fromSlot == toSlot) return loads;
  final from = loads.where((load) => load.slot == fromSlot).toList();
  final to = loads.where((load) => load.slot == toSlot).toList();
  if (from.isEmpty || to.isEmpty) return loads;
  final target = to.first;
  final next = <SplitLoad>[];
  for (final load in loads) {
    if (load.slot == fromSlot) continue;
    if (load.slot == toSlot) {
      next.add(load.copyWith(
        driverId: target.driverId,
        lines: [
          ...load.lines,
          for (final line in from.first.lines) line.copyWith(slot: toSlot),
        ],
      ));
    } else {
      next.add(load);
    }
  }
  return normaliseLoads(next);
}

/// Removes a load. Its items move into [moveToSlot] when that load exists,
/// otherwise they become unassigned so nothing is lost or silently dropped.
List<SplitLoad> removeLoad(List<SplitLoad> loads, int slot, {int? moveToSlot}) {
  final target = loads.where((load) => load.slot == slot).toList();
  if (target.isEmpty) return loads;
  final next = [
    for (final load in loads)
      if (load.slot != slot) load,
  ];
  if (moveToSlot != null && moveToSlot != slot) {
    final index = next.indexWhere((load) => load.slot == moveToSlot);
    if (index >= 0) {
      final host = next[index];
      next[index] = host.copyWith(
        driverId: host.driverId,
        lines: [
          ...host.lines,
          for (final line in target.first.lines)
            line.copyWith(slot: host.slot),
        ],
      );
    }
  }
  return normaliseLoads(next);
}

/// Pulls one line out of its load and gives it a load of its own, so the
/// merchant can hand that item to a second driver.
List<SplitLoad> splitLineToNewLoad(List<SplitLoad> loads, String lineId) {
  SplitLine? found;
  var maxSlot = 0;
  for (final load in loads) {
    if (load.slot > maxSlot) maxSlot = load.slot;
    for (final line in load.lines) {
      if (line.id == lineId) found = line;
    }
  }
  final moving = found;
  if (moving == null) return loads;
  final stripped = <SplitLoad>[];
  for (final load in loads) {
    final kept = [
      for (final line in load.lines)
        if (line.id != lineId) line,
    ];
    if (kept.isNotEmpty) stripped.add(load.copyWith(lines: kept));
  }
  return normaliseLoads([
    ...stripped,
    SplitLoad(
      slot: maxSlot + 1,
      lines: [moving.copyWith(slot: maxSlot + 1)],
    ),
  ]);
}

/// Puts a driver on a load. A driver can only be on one load: the other load
/// that had them is left without a driver rather than duplicated.
List<SplitLoad> assignDriver(
  List<SplitLoad> loads,
  int slot,
  String? driverId,
) {
  final next = <SplitLoad>[];
  for (final load in loads) {
    if (load.slot == slot) {
      next.add(load.withDriver(driverId));
    } else if (driverId != null && load.driverId == driverId) {
      next.add(load.withDriver(null));
    } else {
      next.add(load);
    }
  }
  return normaliseLoads(next);
}

/// What to write on order_lines for each line of the split.
Map<String, ({String? driverId, int slot})> splitAssignments(
  List<SplitLoad> loads,
) {
  final result = <String, ({String? driverId, int slot})>{};
  for (final load in loads) {
    for (final line in load.lines) {
      result[line.id] = (driverId: load.driverId, slot: load.slot);
    }
  }
  return result;
}

/// Money to give back when an edit reduces the number of loads.
///
/// The customer paid the zone fee multiplied by the loads he was quoted, so
/// one load's share is what he actually paid divided by those loads, and the
/// refund is that share times the loads removed. It can never exceed what he
/// paid and it needs no separate fee number for anyone to keep in sync.
double splitRefundForReduction({
  required double orderFee,
  required int loadsBefore,
  required int loadsAfter,
}) {
  if (loadsBefore <= 0 || loadsAfter >= loadsBefore) return 0;
  final removed = loadsBefore - loadsAfter;
  final refund = orderFee * removed / loadsBefore;
  return refund <= 0 ? 0 : refund;
}

/// Loads that carry more than the vehicle allows. The server plans within
/// capacity, but a merchant can move items and overflow a load.
List<SplitLoad> loadsOverCapacity(
  List<SplitLoad> loads,
  SplitSettings settings,
  String vehicle,
) {
  final capacity = settings.capacityFor(vehicle);
  if (capacity <= 0) return const [];
  return [
    for (final load in loads)
      if (load.grams > capacity) load,
  ];
}
