import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/format.dart';
import 'notification_service.dart';

/// Push notifications via Firebase Cloud Messaging.
///
/// Wiring:
///  - android/app/google-services.json holds the Firebase project config
///    (customer app id com.osmanmarket.osman_market; the merchant and
///    delivery variants are registered in the same Firebase project).
///  - Each device's FCM token is upserted into public.device_tokens so the
///    send-push edge function can target phones.
///
/// Everything here is best-effort: push must never take the app down when
/// Firebase is not reachable, and it is a no-op on web builds.
class PushService {
  PushService._();

  static bool _started = false;
  static String? _phone;
  static String _appVariant = 'customer';

  /// Last failure seen while registering, for diagnostics. Registration used
  /// to fail silently (e.g. the device_tokens RLS block) which made push look
  /// "just broken" with no signal anywhere.
  static String? lastError;

  /// Call once after Supabase is ready. Never throws.
  static Future<void> init({required String appVariant}) async {
    if (kIsWeb || _started) return;
    _started = true;
    _appVariant = appVariant;
    // A cold start with a saved session must re-register the token: _upload
    // refuses to run without a phone, so without this a rotated token was
    // dropped and the device stopped receiving push until the next sign-in.
    _phone = _sessionPhone();
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      await messaging.setAutoInitEnabled(true);
      final token = await messaging.getToken();
      if (token != null) await _upload(token);
      FirebaseMessaging.instance.onTokenRefresh.listen(
        _upload,
        onError: (Object e) => debugPrint('PushService token refresh: $e'),
      );
      // Foreground: FCM does not show a tray notification while the app is
      // open, so mirror it into a local system notification ourselves.
      FirebaseMessaging.onMessage.listen((message) {
        final n = message.notification;
        if (n == null) return;
        NotificationService.instance.show(
          id: message.sentTime?.millisecondsSinceEpoch.remainder(1 << 31) ??
              DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
          title: n.title ?? 'عثمان ماركت',
          body: n.body ?? '',
          payload: message.data['order_id']?.toString(),
        );
      });
    } catch (e) {
      debugPrint('PushService init skipped: $e');
    }
  }

  /// The signed-in phone in the format device_tokens stores (01xxxxxxxxx), or
  /// null when nobody is signed in.
  static String? _sessionPhone() {
    try {
      final phone = Supabase.instance.client.auth.currentUser?.phone;
      if (phone == null || phone.isEmpty) return null;
      final normalized = normalizePhone(phone);
      return normalized.isEmpty ? null : normalized;
    } catch (_) {
      return null;
    }
  }

  /// Register this device for whoever is signed in, reading the phone from the
  /// saved session. Safe to call from a login path that has no phone handy.
  static Future<void> syncFromSession() async {
    final phone = _sessionPhone();
    if (phone == null) return;
    await sync(phone);
  }

  /// Call after a successful login so the token is tied to the account phone.
  static Future<void> sync(String phone) async {
    _phone = phone;
    if (kIsWeb) return;
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _upload(token);
    } catch (e) {
      debugPrint('PushService sync skipped: $e');
    }
  }

  /// Request the OS notification permission, fetch the FCM token and upload
  /// it tied to [phone]. Returns true when the token landed server-side.
  static Future<bool> ensurePermissionAndSync(String phone) async {
    _phone = phone;
    if (kIsWeb) return false;
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token == null) {
        lastError = 'FCM returned no token';
        return false;
      }
      lastError = null;
      await _upload(token);
      return lastError == null;
    } catch (e) {
      lastError = '$e';
      debugPrint('PushService ensurePermissionAndSync failed: $e');
      return false;
    }
  }

  static Future<void> _upload(String token) async {
    final phone = _phone;
    if (phone == null) return; // synced after login
    try {
      await Supabase.instance.client.from('device_tokens').upsert({
        'phone': phone,
        'token': token,
        'app': _appVariant,
        'platform':
            defaultTargetPlatform == TargetPlatform.android ? 'android' : 'other',
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'token');
    } catch (e) {
      lastError = '$e';
      debugPrint('PushService token upload failed: $e');
    }
  }
}
