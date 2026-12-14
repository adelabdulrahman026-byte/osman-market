// The customer side of the multi-driver split: the market's settings and
// arithmetic decide the number, and nothing here invents a capacity.
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/split_service.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

SplitSettings _settings({bool enabled = true, int capacity = 30000}) =>
    SplitSettings(
      enabled: enabled,
      capacityGrams: {'motorcycle': capacity, 'bicycle': 10000},
      defaultVehicle: 'motorcycle',
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  test('drivers needed rounds up and never drops below one', () {
    expect(SplitService.driversNeeded(0, 30000), 1);
    expect(SplitService.driversNeeded(500, 30000), 1);
    expect(SplitService.driversNeeded(30000, 30000), 1);
    expect(SplitService.driversNeeded(30001, 30000), 2);
    expect(SplitService.driversNeeded(60000, 30000), 2);
    expect(SplitService.driversNeeded(90000, 30000), 3);
    // A capacity the market has not set means one driver, never a divide by 0.
    expect(SplitService.driversNeeded(90000, 0), 1);
  });

  test('grams come from the product weight, then from the category', () {
    final weighed = Product(
      id: 'a', name: 'a', subtitle: '', price: 10, unit: '',
      categoryId: 'osm-dep-beverages', emoji: '', tint: demoProducts.first.tint,
      weightGrams: 1500,
    );
    final unweighed = Product(
      id: 'b', name: 'b', subtitle: '', price: 10, unit: '',
      categoryId: 'osm-dep-beverages', emoji: '', tint: demoProducts.first.tint,
    );
    final grams = SplitService.gramsFor(
      [CartLine(product: weighed, quantity: 2), CartLine(product: unweighed, quantity: 1)],
      {'osm-dep-beverages': 1000},
    );
    expect(grams, 2 * 1500 + 1000);
  });

  test('with no readable settings the app behaves exactly as before', () async {
    await StorageService.init();
    final state = AppState();
    state.zone = const Zone(
        id: 'z', name: 'z', city: '', emoji: '', lat: 31.2, lng: 29.9,
        radiusKm: 2, votes: 0, deliveryFee: 20);
    state.increment(demoProducts.first);
    final single = state.deliveryFee;

    state.setSplitForTest(null, const {});

    expect(state.splitUnavailable, isTrue);
    expect(state.splitDrivers, 1);
    expect(state.splitNote, isNull);
    expect(state.deliveryFee, single);
    state.dispose();
  });

  test('a split that is switched off keeps one driver', () async {
    await StorageService.init();
    final state = AppState();
    state.increment(demoProducts.first);
    state.setSplitForTest(_settings(enabled: false), const {});
    expect(state.splitDrivers, 1);
    expect(state.splitNote, isNull);
    state.dispose();
  });

  test('the live answer from split_settings_public parses as it is', () {
    // The exact body the function returned on a real call, 14 Dec 2026.
    final settings = SplitSettings.fromRow(const {
      'enabled': true,
      'capacity_grams': {'bicycle': 10000, 'motorcycle': 30000},
      'default_vehicle': 'motorcycle',
    });
    expect(settings.enabled, isTrue);
    expect(settings.defaultVehicle, 'motorcycle');
    expect(settings.capacityForDefault, 30000);
    expect(settings.capacityGrams['bicycle'], 10000);
  });

  test('a switched-off or empty answer means one driver, not a guess', () {
    final off = SplitSettings.fromRow(const {'enabled': false});
    expect(off.enabled, isFalse);
    expect(off.capacityForDefault, 0);
    expect(SplitService.driversNeeded(90000, off.capacityForDefault), 1);
  });

  _mismatchTests();

  test('a big cart needs more drivers, pays their fee, and says why', () async {
    await StorageService.init();
    final state = AppState();
    state.zone = const Zone(
        id: 'z', name: 'z', city: '', emoji: '', lat: 31.2, lng: 29.9,
        radiusKm: 2, votes: 0, deliveryFee: 20);
    final heavy = Product(
      id: 'heavy', name: 'heavy', subtitle: '', price: 10, unit: '',
      categoryId: 'osm-dep-misc', emoji: '', tint: demoProducts.first.tint,
      weightGrams: 12000,
    );
    state.increment(heavy);
    state.increment(heavy);
    state.increment(heavy);
    state.setSplitForTest(_settings(capacity: 30000), {'osm-dep-misc': 800});

    expect(state.cartGrams, 36000);
    expect(state.splitDrivers, 2);
    expect(state.deliveryFee, 40); // 20 × 2 drivers
    expect(state.splitNote, contains('2 مندوبين'));
    // The number in the sentence and the number behind the fee are the same
    // number, by construction, at every size.
    expect(state.deliveryFee, 20 * state.splitDrivers);
    state.dispose();
  });
}

void _mismatchTests() {
  test('the merchant reads a plain sentence about a disagreement', () {
    final message = SplitService.describeMismatch(
      estimatedDrivers: 2,
      plan: const SplitPlan(
        totalGrams: 61000,
        capacityGrams: 30000,
        driversNeeded: 3,
      ),
    );
    expect(message, contains('اتحسب على 2 مندوبين'));
    expect(message, contains('نظام المتجر بيقول 3'));
    expect(message, contains('61000'));
  });
}
