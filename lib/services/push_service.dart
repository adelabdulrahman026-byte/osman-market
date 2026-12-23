import 'dart:async';
import 'dart:convert';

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
  static bool _registering = false;
  static StreamSubscription<AuthState>? _authSub;

  /// Registered by the app once it has a BuildContext, with the data block of
  /// the push that was tapped. The contract is the market's: `type` says what
  /// happened, `order_id` says which order, `line_id` when a line applies, and
  /// an unrecognised type is ignored by the handler.
  static void Function(Map<String, dynamic> data)? onOpen;

  /// A tap that arrived before anything registered, kept so it can be taken
  /// exactly once when the app is ready.
  static Map<String, dynamic>? _pendingOpen;

  /// Hands a tapped push to the registered handler, or keeps it for the first
  /// one. Anything without an order is not openable and is dropped.
  static void deliver(Map<String, dynamic> data) {
    if ((data['order_id']?.toString().trim() ?? '').isEmpty) return;
    final handler = onOpen;
    if (handler != null) {
      handler(data);
      return;
    }
    _pendingOpen = Map<String, dynamic>.from(data);
  }

  /// The tap that came in before the app could take it. Clears as it returns,
  /// so the same tap can never open two pages.
  static Map<String, dynamic>? takePendingOpen() {
    final data = _pendingOpen;
    _pendingOpen = null;
    return data;
  }

  /// Test seam: forget any stored tap.
  static void clearPendingOpenForTest() => _pendingOpen = null;
  static String? _phone;

  /// The last token FCM gave us. Kept so a refresh that arrives before boot
  /// has told us who is signed in is uploaded a moment later instead of being
  /// dropped - a dropped token is a customer who never hears about an order.
  static String? _lastToken;
  static String _appVariant = 'customer';

  /// Last failure seen while registering, for diagnostics. Registration used
  /// to fail silently (e.g. the device_tokens RLS block) which made push look
  /// "just broken" with no signal anywhere.
  static String? lastError;

  /// Which step the last token write ended on: upsert, insert_fallback,
  /// already_stored, insert_failed, upload_failed. Diagnostic only.
  static String? lastStage;

  /// One row per registration attempt, written from the phone so the failing
  /// stage is readable from the server instead of only from the device. Best
  /// effort by construction: it never throws, and it carries no phone number
  /// and no token.
  static Future<void> _diagnose(String stage, [Object? error]) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final text = error?.toString();
      await Supabase.instance.client.from('push_diagnostics').insert({
        'user_id': user.id,
        'app': _appVariant,
        'stage': stage,
        'detail': text == null
            ? null
            : (text.length > 300 ? text.substring(0, 300) : text),
        'platform': defaultTargetPlatform.name,
      });
    } catch (_) {
      // A diagnostic must never become the failure it is diagnosing.
    }
  }

  /// A place for the app that owns this variant to react to a push's data.
  ///
  /// The delivery app uses it so an offer shows its card at once instead of
  /// waiting for the next poll: a 25 second poll inside a 60 second offer
  /// window can waste more than half of the driver's time to answer.
  static void Function(Map<String, dynamic> data)? onData;

  /// Call once after Supabase is ready. Never throws.
  static Future<void> init({required String appVariant}) async {
    if (kIsWeb || _started) return;
    _started = true;
    _appVariant = appVariant;
    await _diagnose('start');
    try {
      await Firebase.initializeApp();
      // A tapped local notification (a mirrored foreground push) comes back
      // through the same door as a tray tap.
      NotificationService.onOpen = deliver;
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      await messaging.setAutoInitEnabled(true);
      // The token that exists at boot belongs to whoever is signed in, even
      // while the saved session is still restoring. _upload keeps it until the
      // phone is known, and sync() sends it the moment it is.
      final bootToken = await messaging.getToken();
      if (bootToken != null) await _upload(bootToken);
      FirebaseMessaging.instance.onTokenRefresh.listen(
        _upload,
        onError: (Object e) => debugPrint('PushService token refresh: $e'),
      );
      // Foreground: FCM does not show a tray notification while the app is
      // open, so mirror it into a local system notification ourselves, on the
      // channel the server named so the sound matches the server-side send.
      FirebaseMessaging.onMessage.listen((message) {
        onData?.call(message.data);
        final n = message.notification;
        if (n == null) return;
        NotificationService.instance.showPush(
          id: message.sentTime?.millisecondsSinceEpoch.remainder(1 << 31) ??
              DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
          title: n.title ?? 'عثمان ماركت',
          body: n.body ?? '',
          // The server names the channel, so a safety push rings the siren
          // even while the app is open. Without a name, the event type picks
          // the customer's chime. The whole data block rides along so a tap can
          // route on its type.
          channelId: n.android?.channelId ?? _channelFor(message),
          payload: message.data.isEmpty ? null : jsonEncode(message.data),
        );
      });
      // The session is the trigger, not the first frame of the app: on a cold
      // start the saved session is still restoring, so resolving the phone here
      // returns nothing and registration used to give up before it began.
      _watchAuthState();
      unawaited(_registerWhenReady());
      // Tapped while the app was in the background: the handler is already
      // registered, so it is called at once.
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        onData?.call(message.data);
        deliver(message.data);
      });
      // Tapped while the app was closed: this is what launched it, and nothing
      // may be registered yet, so deliver() keeps it until takePendingOpen().
      final initial = await messaging.getInitialMessage();
      if (initial != null) deliver(initial.data);
    } catch (e) {
      lastError = 'فايربيز مش متظبط على الجهاز ده';
      await _diagnose('firebase_init_failed', e);
      debugPrint('PushService init skipped: $e');
    }
  }

  /// Register whenever a session appears: the restored one at a cold start, or
  /// the one a login just created. Idempotent, because the upsert is keyed on
  /// the token and [_registering] stops two passes running at once.
  static void _watchAuthState() {
    if (_authSub != null) return;
    try {
      _authSub =
          Supabase.instance.client.auth.onAuthStateChange.listen((state) {
        if (state.session != null) unawaited(_registerWhenReady());
      });
    } catch (e) {
      debugPrint('PushService auth watch skipped: $e');
    }
  }

  /// Wait for a session and a resolvable phone, then register once.
  ///
  /// Signed out is not a failure and never warns: it is a device with nobody on
  /// it yet. A session that exists but carries no readable phone is the case the
  /// merchant app hit, and that one is reported as `no_phone`.
  static Future<void> _registerWhenReady() async {
    if (_registering) return;
    _registering = true;
    try {
      for (var attempt = 0; attempt < 8; attempt++) {
        final user = Supabase.instance.client.auth.currentUser;
        if (user != null) {
          final phone = await _resolvePhone();
          if (phone != null) {
            await sync(phone);
            return;
          }
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      if (Supabase.instance.client.auth.currentUser == null) {
        await _diagnose('no_session');
        return;
      }
      lastError = 'مفيش رقم على الحساب، فالتوكن مش هيتسجل';
      await _diagnose('no_phone');
    } finally {
      _registering = false;
    }
  }

  /// The phone this device should register under.
  ///
  /// The session claim is preferred. A staff account can also sign in with an
  /// email, and then the session carries no phone at all, which used to stop
  /// the token upload silently. In that case the phone is read from this user's
  /// own profile row, matched on the signed-in id and nothing looser.
  static Future<String?> _resolvePhone() async {
    final fromSession = _sessionPhone();
    if (fromSession != null) return fromSession;
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return null;
      final row = await Supabase.instance.client
          .from('profiles')
          .select('phone')
          .eq('id', user.id)
          .maybeSingle();
      final phone = normalizePhone('${row?['phone'] ?? ''}');
      return phone.isEmpty ? null : phone;
    } catch (e) {
      lastError = 'قراءة رقم الحساب فشلت: $e';
      await _diagnose('profile_unreadable', e);
      return null;
    }
  }

  /// The signed-in phone in the format device_tokens stores (01xxxxxxxxx), or
  /// null when the session has no phone claim.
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
    final phone = await _resolvePhone();
    if (phone == null) {
      lastError = 'الحساب ده مش مربوط برقم موبايل، فالتوكن مش هيتسجل';
      return;
    }
    await sync(phone);
  }

  /// The market's order-confirmed and substitution channel, so a card arriving
  /// sounds like the event it is rather than like a general update.
  static const String kOrderChimeChannel = 'osman_customer_chime_v2';

  static String _channelFor(RemoteMessage message) {
    final named = message.data['channel_id']?.toString() ?? '';
    if (named.isNotEmpty) return named;
    final type = message.data['type']?.toString().toLowerCase() ?? '';
    if (type == 'substitution' ||
        type == 'substitute_offer' ||
        type == 'order_confirmed') {
      return kOrderChimeChannel;
    }
    return 'osman_updates';
  }

  /// Call after a successful login so the token is tied to the account phone.
  static Future<void> sync(String phone) async {
    _phone = phone;
    if (kIsWeb) return;
    await _diagnose('sync_start');
    try {
      final token = await FirebaseMessaging.instance.getToken() ?? _lastToken;
      if (token == null) {
        lastError = 'فايربيز مرجّعش توكن للجهاز ده';
        await _diagnose('sync_no_token');
        return;
      }
      await _upload(token);
    } catch (e) {
      lastError = '$e';
      await _diagnose('firebase_error', e);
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

  /// What the token uploader can do at the moment a token arrives.
  static TokenUpload decideUpload({String? phone, String? token}) {
    if (token == null || token.isEmpty) return TokenUpload.nothing;
    if (phone == null || phone.isEmpty) return TokenUpload.buffer;
    return TokenUpload.upload;
  }

  static Future<void> _upload(String token) async {
    _lastToken = token;
    final phone = _phone;
    final decision = decideUpload(phone: phone, token: token);
    if (decision == TokenUpload.nothing) return;
    if (decision == TokenUpload.buffer) {
      // Nothing to send it to yet: sync() flushes it once boot knows who is
      // signed in. Dropping it here is a customer who never hears about an
      // order.
      lastStage = 'waiting_for_phone';
      return;
    }
    final client = Supabase.instance.client;
    try {
      // The server decides the phone, from the caller's own profile, and takes
      // the token as the capability. Writing the row straight from the app put
      // the phone in the client's hands, and a token that had already been
      // registered under another number on the same handset was refused by the
      // update policy, so that customer silently had no push at all.
      await client.rpc('register_device_token', params: {
        'p_token': token,
        'p_app': _appVariant,
        'p_platform': defaultTargetPlatform == TargetPlatform.android
            ? 'android'
            : 'other',
      });
      lastError = null;
      lastStage = 'rpc';
      await _diagnose('registered');
    } catch (e) {
      // One attempt, one write, one diagnostic. A second write here used to
      // turn one real refusal into two confusing errors.
      lastError = '$e';
      lastStage = 'upload_failed';
      await _diagnose('upload_failed', e);
      debugPrint('PushService token upload failed: $e');
    }
  }
}

/// What the token uploader can do at the moment a token arrives.
enum TokenUpload { upload, buffer, nothing }
