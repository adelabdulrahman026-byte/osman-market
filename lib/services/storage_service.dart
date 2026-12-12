import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/foundation.dart';

/// Tiny persistence facade. Every failure is swallowed so the demo keeps
/// working on platforms/tests where storage is unavailable.
class StorageService {
  StorageService._();

  static SharedPreferences? _prefs;
  static bool _ready = false;

  static Future<void> init() async {
    if (_ready) return;
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
    _ready = true;
  }

  /// Drops the cached instance so widget tests can boot from a clean slate.
  @visibleForTesting
  static void resetForTests() {
    _prefs = null;
    _ready = false;
  }

  static String? read(String key) {
    try {
      return _prefs?.getString(key);
    } catch (_) {
      return null;
    }
  }

  static Future<void> write(String key, String value) async {
    try {
      await _prefs?.setString(key, value);
    } catch (_) {
      // Ignore: demo mode.
    }
  }

  static Future<void> remove(String key) async {
    try {
      await _prefs?.remove(key);
    } catch (_) {
      // Ignore.
    }
  }

  static bool readFlag(String key, {bool fallback = false}) {
    try {
      return _prefs?.getBool(key) ?? fallback;
    } catch (_) {
      return fallback;
    }
  }

  static Future<void> writeFlag(String key, bool value) async {
    try {
      await _prefs?.setBool(key, value);
    } catch (_) {
      // Ignore.
    }
  }
}
