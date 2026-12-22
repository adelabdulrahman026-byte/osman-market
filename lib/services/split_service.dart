import '../models.dart';
import 'supabase_service.dart';

/// How a big order is shared between drivers, as the market sets it.
class SplitSettings {
  const SplitSettings({
    required this.enabled,
    required this.capacityGrams,
    required this.defaultVehicle,
  });

  final bool enabled;
  final Map<String, int> capacityGrams;
  final String defaultVehicle;

  int get capacityForDefault => capacityGrams[defaultVehicle] ?? 0;

  /// What split_settings_public() answers, parsed once, in one place.
  static SplitSettings fromRow(Map<String, dynamic> row) {
    final capacity = <String, int>{};
    final raw = row['capacity_grams'];
    if (raw is Map) {
      raw.forEach((key, grams) {
        if (grams is num) capacity['$key'] = grams.toInt();
      });
    }
    return SplitSettings(
      enabled: row['enabled'] == true,
      capacityGrams: capacity,
      defaultVehicle: (row['default_vehicle'] ?? 'motorcycle').toString(),
    );
  }
}

/// What the market's own arithmetic says about one order.
class SplitPlan {
  const SplitPlan({
    required this.totalGrams,
    required this.capacityGrams,
    required this.driversNeeded,
  });

  final int totalGrams;
  final int capacityGrams;
  final int driversNeeded;
}

/// The customer side of the multi-driver split.
///
/// Nothing here decides anything: the market owns the settings and the plan,
/// and this only reads them. When the settings cannot be read, or the plan
/// fails, the app behaves exactly as it did before the split existed - one
/// driver, one fee - and says so through [lastProblem] instead of guessing a
/// capacity the merchant never chose.
class SplitService {
  SplitService._();

  static String? lastProblem;

  /// The split settings, read from the market's public function. Null when it
  /// cannot be read, which leaves the app on one driver rather than guessing.
  static Future<SplitSettings?> loadSettings() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final row = await supabase.rpc('split_settings_public', const {});
    if (row == null) {
      lastProblem = supabase.lastServerMessage ?? 'split settings unreadable';
      return null;
    }
    lastProblem = null;
    return SplitSettings.fromRow(row);
  }

  /// The market's plan for an order that already exists, or null when the
  /// function refuses. The parameter names are the function's own.
  static Future<SplitPlan?> plan(String orderId, String vehicle) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || orderId.isEmpty) return null;
    final row = await supabase.rpc('plan_order_split', {
      'p_order_id': orderId,
      'p_vehicle': vehicle,
    });
    if (row == null) {
      lastProblem = supabase.lastServerMessage ?? 'plan_order_split failed';
      return null;
    }
    final drivers = (row['drivers_needed'] as num?)?.toInt() ?? 0;
    if (drivers < 1) {
      lastProblem = 'plan_order_split returned no drivers';
      return null;
    }
    lastProblem = null;
    return SplitPlan(
      totalGrams: (row['total_grams'] as num?)?.toInt() ?? 0,
      capacityGrams: (row['capacity_grams'] as num?)?.toInt() ?? 0,
      driversNeeded: drivers,
    );
  }

  /// The category fallback weights, for products with no weight of their own.
  static Future<Map<String, int>> categoryWeights() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return const {};
    final rows = await supabase.select(
      'category_weight_grams',
      columns: 'category_id,grams',
      limit: 2000,
    );
    return {
      for (final row in rows)
        if (row['category_id'] != null && row['grams'] is num)
          row['category_id'].toString(): (row['grams'] as num).toInt(),
    };
  }

  /// Grams for the cart: the product's own weight when the market has it, the
  /// category fallback when it does not.
  static int gramsFor(
    Iterable<CartLine> lines,
    Map<String, int> categoryWeights,
  ) {
    var total = 0;
    for (final line in lines) {
      final own = line.product.weightGrams;
      final perItem = own ?? categoryWeights[line.product.categoryId] ?? 0;
      total += (perItem * line.quantity).round();
    }
    return total;
  }

  /// How many drivers a weight needs at a capacity. One driver is the floor.
  static int driversNeeded(int grams, int capacityGrams) {
    if (grams <= 0 || capacityGrams <= 0) return 1;
    final needed = (grams + capacityGrams - 1) ~/ capacityGrams;
    return needed < 1 ? 1 : needed;
  }

  /// The note the merchant reads in the order when the app's estimate and the
  /// market's own plan disagree. It goes into the order chat, which both sides
  /// already read, so the merchant is not asked to absorb a difference silently.
  static String describeMismatch({
    required int estimatedDrivers,
    required SplitPlan plan,
  }) =>
      'تطبيق العميل: التوصيل اتحسب على $estimatedDrivers مندوبين، '
      'ونظام المتجر بيقول ${plan.driversNeeded} '
      '(${plan.totalGrams} جم على ${plan.capacityGrams} جم للمندوب). '
      'راجع التقسيم قبل التوزيع.';
}
