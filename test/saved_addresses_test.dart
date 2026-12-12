import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('address book updates an entry and rejects out-of-zone selection',
      () async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    final state = AppState();
    state.zones.clear();
    state.zones.add(const Zone(
        id: 'zone',
        name: 'test zone',
        city: '',
        emoji: '',
        lat: 31.2,
        lng: 29.9,
        radiusKm: 2,
        votes: 0,
        deliveryFee: 18));
    final home = Address(
        id: 'home',
        label: 'البيت',
        details: 'street',
        zoneName: '',
        hasPin: true,
        lat: 31.2,
        lng: 29.9);
    state.updateAddress(home);
    state.updateAddress(home.copyWith(floor: '3'));
    expect(state.savedAddresses.length, 1);
    expect(state.savedAddresses.single.floor, '3');
    expect(state.chooseSavedAddress(state.savedAddresses.single), isTrue);
    expect(state.zone?.id, 'zone');
    expect(state.chooseSavedAddress(home.copyWith(lat: 0, lng: 0)), isFalse);
    expect(state.address.lat, 31.2);
    state.deleteSavedAddress('home');
    expect(state.savedAddresses, isEmpty);
    expect(state.address.hasPin, isFalse);
    expect(state.address.id, isEmpty);
    state.dispose();
  });

  test('structured delivery details survive order address snapshot', () {
    final a = Address(
        id: 'home',
        label: 'البيت',
        details: 'شارع النصر',
        zoneName: 'سموحة',
        building: '14',
        floor: '3',
        apartment: '8',
        notes: 'جنب الصيدلية',
        hasPin: true,
        lat: 31.2,
        lng: 29.9);
    final restored = Address.fromJson(a.toJson());
    expect(restored.id, 'home');
    expect(restored.floor, '3');
    expect(restored.apartment, '8');
    expect(restored.building, '14');
    expect(restored.notes, 'جنب الصيدلية');
    expect(restored.hasPin, isTrue);
    expect(restored.fullDetails, contains('شقة 8'));
    final work = a.copyWith(id: 'work', label: 'الشغل', floor: '1');
    expect(a.floor, '3');
    expect(work.floor, '1');
  });
}
