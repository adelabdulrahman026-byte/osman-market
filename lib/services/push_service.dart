import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/format.dart';
import '../pages/ringing_nudge_page.dart';
import 'huawei_push_service.dart';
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
/// The app's navigator, so a push can put a screen in front of whatever the
/// customer is looking at. Set on the MaterialApp in main.dart.
final GlobalKey<NavigatorState> pushNavigatorKey = GlobalKey<NavigatorState>();

class PushService {
  PushService._();

  /// A nudge about a pending substitute offer: the shop pressed its button, and
  /// the customer gets the ringing screen rather than a banner. Returns true
  /// when it took the call, so the ordinary routing leaves it alone.
  static bool _ringingIfNudge(Map<String, dynamic> data) {
    if ((data['nudge'] ?? '').toString() != '1') return false;
    final orderId = (data['order_id'] ?? '').toString().trim();
    if (orderId.isEmpty) return false;
    final nav = pushNavigatorKey.currentState;
    if (nav == null) return false;
    nav.push(MaterialPageRoute<void>(
      builder: (_) => RingingNudgePage(
        orderId: orderId,
        orderCode: (data['order_code'] ?? '').toString().trim().isEmpty
            ? null
            : data['order_code'].toString().trim(),
        alternative: (data['alternative'] ?? '').toString().trim().isEmpty
            ? null
            : data['alternative'].toString().trim(),
      ),
    ));
    return true;
  }

  static bool _started = false;
  static bool _registering = false;
  static bool _ensuring = false;

  /// Who this device is registered for right now, and when it last landed.
  /// Kept so a resume can tell "already done" from "never happened", instead of
  /// writing the same row every time the app comes back to the screen.
  static _ResumeWatcher? _resumeWatcher;
  static String? _registeredFor;
  static DateTime? _registeredAt;

  /// How many times a registration is tried before it is reported as given up.
  static const int _maxAttempts = 4;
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
    // A notification the shop wrote has no order: it carries where it opens
    // instead, and dropping it here was why a tapped broadcast did nothing.
    final hasOrder = (data['order_id']?.toString().trim() ?? '').isNotEmpty;
    final hasDestination =
        (data['destination_kind']?.toString().trim() ?? '').isNotEmpty;
    if (!hasOrder && !hasDestination) return;
    // A nudge is answered on the ringing screen, not by opening the chat
    // straight away: the customer should see what is being asked first.
    if (_ringingIfNudge(data)) return;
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

  /// Which service this phone's token belongs to: 'fcm' for every phone with
  /// Google services, 'hms' for a Huawei phone without them. The server needs
  /// it, because a Huawei token is sent through Huawei's API and a Firebase
  /// token through Google's, and neither accepts the other.
  static String provider = 'fcm';

  /// Whether Huawei's channel has been tried on this phone, so a phone that
  /// has neither service is not asked again on every resume.
  static bool _huaweiTried = false;
  static bool _huaweiOn = false;

  static String _appVariant = 'customer';

  /// Last failure seen while registering, for diagnostics. Registration used
  /// to fail silently (e.g. the device_tokens RLS block) which made push look
  /// "just broken" with no signal anywhere.
  static String? lastError;

  /// Notifications turned off for this app in the phone's own settings. A
  /// token that is perfectly registered still delivers nothing in that state.
  static bool permissionDenied = false;

  /// What to show a person who is not receiving alerts: a registration that
  /// failed, or the phone's own permission being off.
  static String? get problem =>
      lastError ??
      (permissionDenied
          ? 'الإشعارات مرفوضة من إعدادات الموبايل — فعّلها من إعدادات الجهاز'
          : null);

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
      // A phone that has notifications turned off receives nothing however
      // well the token is registered, and nothing on the screen used to say so.
      final settings = await messaging.requestPermission();
      permissionDenied =
          settings.authorizationStatus == AuthorizationStatus.denied;
      if (permissionDenied) await _diagnose('permission_denied');
      await messaging.setAutoInitEnabled(true);
      // The token that exists at boot belongs to whoever is signed in, even
      // while the saved session is still restoring. _upload keeps it until the
      // phone is known, and sync() sends it the moment it is.
      final bootToken = await messaging.getToken();
      if (bootToken != null) {
        await _upload(bootToken);
      } else {
        // Firebase started but handed out no token at all: this is a phone
        // with no Google services, which is every new Huawei handset. Huawei's
        // own push service is the only way an order reaches it.
        unawaited(startHuawei());
      }
      FirebaseMessaging.instance.onTokenRefresh.listen(
        _upload,
        onError: (Object e) => debugPrint('PushService token refresh: $e'),
      );
      // Foreground: FCM does not show a tray notification while the app is
      // open, so mirror it into a local system notification ourselves, on the
      // channel the server named so the sound matches the server-side send.
      FirebaseMessaging.onMessage.listen((message) {
        onData?.call(message.data);
        if ((message.data['nudge'] ?? '').toString() == '1') {
          // The shop nudged the customer while the app was open: ring, and put
          // the screen in front of whatever is on it.
          final n = message.notification;
          NotificationService.instance.showRinging(
            id: message.sentTime?.millisecondsSinceEpoch.remainder(1 << 31) ??
                DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
            title: n?.title ?? 'عثمان ماركت بيسألك على طلبك',
            body: n?.body ?? 'فيه بديل مستني ردك',
            payload: jsonEncode(message.data),
          );
          _ringingIfNudge(message.data);
          return;
        }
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
      _watchResume();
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
      // Firebase cannot start on this phone, which on a Huawei without Google
      // services is the normal case rather than a fault. Huawei push takes
      // over from here.
      unawaited(startHuawei());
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

  /// Register this device until it lands, or until it is clear it cannot.
  ///
  /// This is the one path: boot, a fresh login, a restored session and coming
  /// back to the app all call it. A merchant who logs out and back in, or who
  /// installs the app and signs in for the first time, must end up with a
  /// working token without doing anything, so the loop is written to converge
  /// rather than to try once and hope:
  ///
  ///  - a token can be null for a moment after Firebase starts, so it is asked
  ///    for again on the next pass instead of being treated as "no token";
  ///  - a phone can be unreadable for a moment after a login, same;
  ///  - a failed write is retried with a growing pause.
  ///
  /// Every attempt writes a diagnostic row, so a device that never registers
  /// says which step it stopped on.
  static Future<void> ensureRegistered({String reason = 'boot'}) async {
    if (kIsWeb || _ensuring) return;
    _ensuring = true;
    try {
      for (var attempt = 0; attempt < _maxAttempts; attempt++) {
        final user = Supabase.instance.client.auth.currentUser;
        final phone = user == null ? null : await _resolvePhone();
        final token = user == null ? null : await _currentToken();
        final step = nextStep(
          hasSession: user != null,
          phone: phone,
          token: token,
          attempt: attempt,
        );
        if (step == RegisterStep.signedOut) {
          await _diagnose('no_session');
          return;
        }
        if (step == RegisterStep.upload) {
          _phone = phone;
          final ok = await _uploadOnce(token!);
          if (ok) {
            _registeredFor = phone;
            _registeredAt = DateTime.now();
            return;
          }
        }
        if (step == RegisterStep.giveUp) break;
        // A pause that grows: half a second, one, two, three.
        await Future<void>.delayed(
            Duration(milliseconds: 500 * (attempt + 1)));
      }
      await _diagnose('register_gave_up');
      lastError ??= 'الإشعارات مش متسجلة على الجهاز ده';
    } finally {
      _ensuring = false;
    }
  }

  /// Bring up Huawei's push service on a phone Firebase could not reach.
  ///
  /// This is the whole second channel: Huawei hands over a token, the token is
  /// written to the same device_tokens table marked as Huawei's, and a tap or a
  /// data message goes through exactly the same routing as a Firebase one, so
  /// every screen that reacts to a push keeps working without knowing which
  /// service woke it.
  static Future<bool> startHuawei() async {
    if (kIsWeb || _huaweiTried) return _huaweiOn;
    _huaweiTried = true;
    if (!await HuaweiPushService.isConfigured) {
      // This build carries no Huawei app configuration, so the phone is on
      // Firebase alone, exactly as every build before AppGallery was.
      await _diagnose('huawei_not_configured');
      return false;
    }
    final ok = await HuaweiPushService.start(
      onToken: (token) async {
        provider = 'hms';
        _lastToken = token;
        final phone = _phone ?? await _resolvePhone();
        if (phone == null || phone.isEmpty) {
          // Same rule as the Firebase path: the token is kept, not dropped,
          // and the next registration sends it once the phone is known.
          lastStage = 'waiting_for_phone';
          return;
        }
        _phone = phone;
        await _uploadOnce(token);
      },
      onMessage: (data) {
        if (data.isEmpty) return;
        onData?.call(data);
        // Huawei draws an ordinary notification itself. Only a data message
        // reaches the app, and the one the market sends that way is the shop's
        // nudge about a substitution, which has to ring.
        if ((data['nudge'] ?? '').toString() == '1') {
          NotificationService.instance.showRinging(
            id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
            title: (data['title'] ?? 'عثمان ماركت بيسألك على طلبك').toString(),
            body: (data['body'] ?? 'فيه بديل مستني ردك').toString(),
            payload: jsonEncode(data),
          );
          _ringingIfNudge(data);
        }
      },
      onOpen: (data) {
        if (data.isEmpty) return;
        onData?.call(data);
        deliver(data);
      },
    );
    _huaweiOn = ok;
    if (ok) {
      lastError = null;
      permissionDenied = false;
      await _diagnose('huawei_registered');
    } else {
      lastError ??= HuaweiPushService.lastError ??
          'إشعارات هواوي مش متسجلة على الجهاز ده';
      await _diagnose('huawei_failed');
    }
    return ok;
  }

  /// The token, asked for again when the service that owns it has not produced
  /// one yet. Which service that is has already been decided by the time this
  /// is called: Huawei only takes over after Firebase has failed.
  static Future<String?> _currentToken() async {
    if (provider == 'hms') {
      return await HuaweiPushService.waitForToken() ?? _lastToken;
    }
    try {
      return await FirebaseMessaging.instance.getToken() ?? _lastToken;
    } catch (e) {
      lastError = 'فايربيز مرجّعش توكن للجهاز ده';
      return _lastToken;
    }
  }

  /// Coming back to the app is a good moment to notice a token that never
  /// landed — after a login that raced Firebase, or a write that failed while
  /// the phone was offline. It does nothing when the device is already
  /// registered for the account that is signed in.
  static Future<void> refreshIfNeeded() async {
    if (kIsWeb) return;
    final phone = await _resolvePhone();
    if (phone == null) return;
    final settled = _registeredFor == phone &&
        lastError == null &&
        _registeredAt != null &&
        DateTime.now().difference(_registeredAt!) < const Duration(minutes: 10);
    if (settled) return;
    await ensureRegistered(reason: 'resume');
  }

  /// Coming back to the app is a second chance for a token that never landed,
  /// which is the case a logout and a fresh login leave behind.
  static void _watchResume() {
    if (_resumeWatcher != null) return;
    try {
      final watcher = _ResumeWatcher();
      WidgetsBinding.instance.addObserver(watcher);
      _resumeWatcher = watcher;
    } catch (e) {
      debugPrint('PushService resume watch skipped: $e');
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
      await ensureRegistered(reason: 'auth');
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
    await ensureRegistered(reason: 'session');
  }

  /// The market's order-confirmed and substitution channel, so a card arriving
  /// sounds like the event it is rather than like a general update.
  static const String kOrderChimeChannel = 'osman_customer_chime_v2';

  static String _channelFor(RemoteMessage message) {
    final named = message.data['channel_id']?.toString() ?? '';
    if (named.isNotEmpty) return named;
    final type = message.data['type']?.toString().toLowerCase() ?? '';
    // A customer's message to the shop has a channel and a sound of its own in
    // the merchant app. Without this the foreground mirror fell through to the
    // merchant's updates channel, which is the order xylophone: the customer's
    // message rang like a new order. The id is ignored by a variant that does
    // not create it, which falls back to its own updates channel as before.
    if (type == 'customer_message') return kMerchantMessageChannelId;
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
    await ensureRegistered(reason: 'sync');
  }

  /// Request the OS notification permission, fetch the FCM token and upload
  /// it tied to [phone]. Returns true when the token landed server-side.
  static Future<bool> ensurePermissionAndSync(String phone) async {
    _phone = phone;
    if (kIsWeb) return false;
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      // A phone that has notifications turned off receives nothing however
      // well the token is registered, and nothing on the screen used to say so.
      final settings = await messaging.requestPermission();
      permissionDenied =
          settings.authorizationStatus == AuthorizationStatus.denied;
      if (permissionDenied) await _diagnose('permission_denied');
      final token = await messaging.getToken();
      if (token == null) {
        // No Firebase token at all: a Huawei phone with no Google services.
        // Huawei's service is the only one that can answer here.
        final ok = await startHuawei();
        lastError =
            ok ? null : (HuaweiPushService.lastError ?? 'FCM returned no token');
        return ok;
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

  /// What the registration loop should do on this pass.
  ///
  /// Signed out is not a failure: there is nobody to register for. Anything
  /// else that is not ready — no phone yet, no token yet — is a reason to try
  /// again, and only running out of attempts is a reason to give up and say so.
  static RegisterStep nextStep({
    required bool hasSession,
    required String? phone,
    required String? token,
    required int attempt,
    int maxAttempts = _maxAttempts,
  }) {
    if (!hasSession) return RegisterStep.signedOut;
    final hasPhone = phone != null && phone.isNotEmpty;
    final hasToken = token != null && token.isNotEmpty;
    if (hasPhone && hasToken) return RegisterStep.upload;
    return attempt + 1 < maxAttempts ? RegisterStep.retry : RegisterStep.giveUp;
  }

  /// What the token uploader can do at the moment a token arrives.
  static TokenUpload decideUpload({String? phone, String? token}) {
    if (token == null || token.isEmpty) return TokenUpload.nothing;
    if (phone == null || phone.isEmpty) return TokenUpload.buffer;
    return TokenUpload.upload;
  }

  /// The token-refresh listener: a token that arrives while nobody is signed
  /// in is kept, not dropped, and the next registration sends it.
  static Future<void> _upload(String token) async {
    _lastToken = token;
    final decision = decideUpload(phone: _phone, token: token);
    if (decision == TokenUpload.nothing) return;
    if (decision == TokenUpload.buffer) {
      // Nothing to send it to yet: the next registration sends it once boot
      // knows who is signed in. Dropping it here is a customer who never hears
      // about an order.
      lastStage = 'waiting_for_phone';
      return;
    }
    await _uploadOnce(token);
  }

  /// One write, and whether it landed.
  static Future<bool> _uploadOnce(String token) async {
    _lastToken = token;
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
        // Which service the token belongs to. The server sends a Huawei token
        // through Huawei and a Firebase token through Google; a row that does
        // not say which one it is cannot be sent at all.
        'p_provider': provider,
      });
      lastError = null;
      lastStage = 'rpc';
      await _diagnose('registered');
      return true;
    } catch (e) {
      lastError = '$e';
      lastStage = 'upload_failed';
      await _diagnose('upload_failed', e);
      debugPrint('PushService token upload failed: $e');
      return false;
    }
  }
}

/// Re-registers when the app comes back to the screen, so a device that missed
/// its registration once does not stay silent until the next install.
class _ResumeWatcher with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(PushService.refreshIfNeeded());
    }
  }
}

/// What the registration loop should do on this pass.
enum RegisterStep { signedOut, retry, upload, giveUp }


/// What the token uploader can do at the moment a token arrives.
enum TokenUpload { upload, buffer, nothing }
