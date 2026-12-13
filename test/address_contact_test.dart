// Every order carried «عثمان محمد / 01000000000» because the Address class
// defaulted to the shop owner's own name and a fake number. These tests hold
// the fix: no default person, the profile fills it, and a bad contact cannot
// be saved.
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/format.dart';
import 'package:osman_market/data/demo_data.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Address _bare() => Address(
      label: 'البيت',
      details: 'شارع النصر',
      zoneName: 'سموحة',
      hasPin: true,
      lat: 31.2,
      lng: 29.9,
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  test('an address with no receiver is empty, never someone\'s name', () {
    final address = _bare();
    expect(address.receiver, isEmpty);
    expect(address.phone, isEmpty);
    expect(demoAddress.receiver, isEmpty);
    expect(demoAddress.phone, isEmpty);
  });

  test('the form refuses an empty receiver or a phone that fails the app check',
      () {
    expect(validateReceiverPhone(receiver: '', phone: '01115556677'),
        'اكتب اسم المستلم');
    expect(validateReceiverPhone(receiver: 'من', phone: '01115556677'),
        'اسم المستلم قصير جدًا');
    expect(validateReceiverPhone(receiver: 'منى الحسيني', phone: ''),
        'اكتب رقم الموبايل');
    expect(validateReceiverPhone(receiver: 'منى الحسيني', phone: '01000000000'),
        'رقم الموبايل مش صحيح');
    expect(validateReceiverPhone(receiver: 'منى الحسيني', phone: '0111555667'),
        'رقم الموبايل مش صحيح');
    expect(validateReceiverPhone(receiver: 'منى الحسيني', phone: '01115556677'),
        isNull);
  });

  test('an order takes the receiver and phone from the signed-in profile',
      () async {
    await StorageService.init();
    final state = AppState();
    state.profile = UserProfile(name: 'منى الحسيني', phone: '01115556677');
    state.updateAddress(_bare());
    state.increment(demoProducts.first);

    final order = await state.placeOrder(
      method: PaymentMethod.cash,
      note: '',
      etaMinutes: 25,
    );

    expect(order, isNotNull);
    expect(order!.address.receiver, 'منى الحسيني');
    expect(order.address.phone, '01115556677');
    // The address in use is corrected too, so the next order needs no fix.
    expect(state.address.receiver, 'منى الحسيني');
    state.dispose();
  });

  test('a saved address carrying the old placeholder is corrected, not kept',
      () async {
    await StorageService.init();
    final state = AppState();
    state.profile = UserProfile(name: 'منى الحسيني', phone: '01115556677');
    state.updateAddress(Address(
      label: 'البيت',
      details: 'شارع النصر',
      zoneName: 'سموحة',
      receiver: 'عثمان محمد',
      phone: '01000000000',
      hasPin: true,
      lat: 31.2,
      lng: 29.9,
    ));
    expect(state.savedAddresses.single.receiver, 'عثمان محمد');

    state.healAddressContacts();

    expect(state.savedAddresses.single.receiver, 'منى الحسيني');
    expect(state.savedAddresses.single.phone, '01115556677');
    expect(state.address.receiver, 'منى الحسيني');
    state.dispose();
  });

  test('a real receiver the customer typed is never overwritten', () async {
    await StorageService.init();
    final state = AppState();
    state.profile = UserProfile(name: 'منى الحسيني', phone: '01115556677');
    state.updateAddress(Address(
      label: 'الشغل',
      details: 'شارع الجمهورية',
      zoneName: 'سموحة',
      receiver: 'كريم فؤاد',
      phone: '01229998877',
      hasPin: true,
      lat: 31.2,
      lng: 29.9,
    ));
    state.healAddressContacts();
    expect(state.savedAddresses.single.receiver, 'كريم فؤاد');
    expect(state.savedAddresses.single.phone, '01229998877');
    state.dispose();
  });
}
