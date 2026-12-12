import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:osman_market/services/secure_session_storage.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/services/auth_service.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  test('native session persists in secure storage and can be removed',
      () async {
    final store = SecureSessionStorage();
    await store.initialize();
    expect(await store.hasAccessToken(), false);
    await store.persistSession('test-session-not-a-real-token');
    expect(await store.accessToken(), 'test-session-not-a-real-token');
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    await store.removePersistedSession();
    expect(await store.hasAccessToken(), false);
  });

  test('remember off removes saved session and prevents future writes',
      () async {
    final store = SecureSessionStorage();
    await store.persistSession('test-session');
    store.allowPersistence = false;
    await store.initialize();
    await store.persistSession('must-not-persist');
    expect(await store.accessToken(), null);
    store.allowPersistence = true;
    expect(await store.accessToken(), null);
  });

  test('password login retains biometric gate in saved profile', () async {
    await StorageService.init();
    await StorageService.writeFlag('customer.biometric', true);
    final state = AppState();
    await state.acceptPasswordLogin(
      const AuthResult(name: 'Test User', phone: '01012345678'),
      remember: true,
    );
    expect(state.profile!.biometricsEnabled, true);
    expect(StorageService.readFlag('customer.biometric'), true);
    state.dispose();
  });

  test('login without remember clears biometric preference', () async {
    await StorageService.init();
    await StorageService.writeFlag('customer.biometric', true);
    final state = AppState();
    await state.acceptPasswordLogin(
      const AuthResult(name: 'Test User', phone: '01012345678'),
      remember: false,
    );
    expect(state.profile!.biometricsEnabled, false);
    expect(StorageService.readFlag('customer.biometric'), false);
    expect(StorageService.read('osman.profile'), null);
    state.dispose();
  });
}
