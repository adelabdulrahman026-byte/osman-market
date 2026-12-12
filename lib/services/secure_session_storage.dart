import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Native sessions go to Keychain/Keystore, never shared preferences.
/// Web previews use memory only. Existing plaintext sessions are not imported.
class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(
                  accessibility: KeychainAccessibility.unlocked_this_device),
            );

  static final instance = SecureSessionStorage();
  static const sessionKey = 'othman.auth.session.v1';
  final FlutterSecureStorage _storage;
  bool allowPersistence = true;
  String? _webSession;

  @override
  Future<void> initialize() async {
    if (!allowPersistence) await removePersistedSession();
  }

  @override
  Future<bool> hasAccessToken() async => (await accessToken()) != null;

  @override
  Future<String?> accessToken() async {
    if (!allowPersistence) return null;
    if (kIsWeb) return _webSession;
    return await _storage.read(key: sessionKey);
  }

  @override
  Future<void> persistSession(String value) async {
    if (!allowPersistence) {
      await removePersistedSession();
      return;
    }
    if (kIsWeb) {
      _webSession = value;
    } else {
      await _storage.write(key: sessionKey, value: value);
    }
  }

  @override
  Future<void> removePersistedSession() async {
    _webSession = null;
    if (!kIsWeb) await _storage.delete(key: sessionKey);
  }
}
