import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:huawei_push/huawei_push.dart' as hms;

/// Push through Huawei's Push Kit, for the phones Firebase cannot reach.
///
/// A Huawei handset sold without Google services has no Firebase at all: the
/// token never arrives, so every notification this app sends stops at the door
/// — no new order for the shop, no "your order is on the way" for the
/// customer. Those phones are the ones AppGallery installs on, so the same
/// market has to be reachable there through Huawei's own service.
///
/// Nothing here runs on a phone that has Google services. The caller starts
/// this only after Firebase has failed to produce a token, which is exactly
/// the case of a device with no Google services, so the two channels never
/// compete and the one that works today keeps working.
class HuaweiPushService {
  HuaweiPushService._();

  /// The scope Huawei's own push service uses for a first-party token.
  static const String scope = 'HCM';

  static bool _started = false;
  static String? _token;
  static Completer<String?>? _tokenWait;
  static StreamSubscription<String>? _tokenSub;
  static StreamSubscription<hms.RemoteMessage>? _messageSub;
  static StreamSubscription<dynamic>? _openSub;

  /// The last thing that went wrong talking to Huawei, for the same reason
  /// PushService keeps one: a registration that fails silently looks exactly
  /// like a phone that simply has nothing to show.
  static String? lastError;

  /// The token this phone was given, once there is one.
  static String? get token => _token;

  /// The app id this build was configured with, or null when it has no Huawei
  /// configuration at all. Every build made before the AppGallery account
  /// exists lands here, and so does every phone that is not a Huawei.
  static Future<String?> appId() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final id = await hms.Push.getAppId();
      return id.isEmpty ? null : id;
    } catch (_) {
      // No agconnect-services.json in this build: the plugin has nothing to
      // read and throws. That is not a failure, it is a build without Huawei.
      return null;
    }
  }

  /// Whether this build carries a Huawei app configuration.
  static Future<bool> get isConfigured async => (await appId()) != null;

  /// Start Huawei push and hand everything it produces to the caller.
  ///
  /// Returns true when a token was obtained. A false return is a phone that
  /// cannot receive Huawei push either, and is reported rather than thrown:
  /// push must never take the app down.
  static Future<bool> start({
    required Future<void> Function(String token) onToken,
    required void Function(Map<String, dynamic> data) onMessage,
    required void Function(Map<String, dynamic> data) onOpen,
  }) async {
    if (_started) return _token != null;
    _started = true;
    final id = await appId();
    if (id == null) {
      lastError = 'ملف هواوي مش موجود في النسخة دي';
      return false;
    }
    try {
      // Data messages (the ones that carry no tray notification of their own)
      // arrive here, awake or in the background while the app is alive.
      _messageSub = hms.Push.onMessageReceivedStream.listen(
        (message) => onMessage(dataOf(message.dataOfMap ?? message.data)),
        onError: (Object e) => debugPrint('Huawei push data: $e'),
      );
      // A tray notification the customer taps while the app is running behind
      // the screen: the same door a Firebase tap comes through.
      _openSub = hms.Push.onNotificationOpenedApp.listen(
        (event) => onOpen(dataOf(event)),
        onError: (Object e) => debugPrint('Huawei push open: $e'),
      );
      await hms.Push.setAutoInitEnabled(true);
      await hms.Push.turnOnPush();
      _tokenSub = hms.Push.getTokenStream.listen(
        (token) {
          _token = token;
          final wait = _tokenWait;
          if (wait != null && !wait.isCompleted) wait.complete(token);
        },
        onError: (Object e) {
          lastError = 'هواوي مرجّعتش توكن: $e';
          debugPrint('Huawei push token: $e');
        },
      );
      hms.Push.getToken(scope);
      final token = await waitForToken();
      if (token != null) {
        await onToken(token);
        // The notification that launched the app is readable once, and only
        // after the app is up: taking it here is what opens the right screen
        // instead of the home page.
        await _deliverInitial(onOpen);
      }
      return _token != null;
    } catch (e) {
      lastError = 'إشعارات هواوي مش متظبطة على الجهاز ده';
      debugPrint('Huawei push start failed: $e');
      return false;
    }
  }

  /// The token, waited for. Huawei answers on a stream rather than a future,
  /// so this is what turns that into something a registration loop can await.
  static Future<String?> waitForToken(
      {Duration timeout = const Duration(seconds: 25)}) async {
    if (_token != null) return _token;
    final completer = _tokenWait ??= Completer<String?>();
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) completer.complete(null);
    });
    try {
      return await completer.future;
    } finally {
      timer.cancel();
    }
  }

  static Future<void> _deliverInitial(
      void Function(Map<String, dynamic> data) onOpen) async {
    try {
      final initial = await hms.Push.getInitialNotification();
      final data = dataOf(initial);
      if (data.isNotEmpty) onOpen(data);
    } catch (e) {
      debugPrint('Huawei initial notification: $e');
    }
  }

  /// The market's own data block, out of whatever shape a Huawei event arrives
  /// in. The plugin hands the payload over twice: once as the JSON string it
  /// arrived as (`data`) and once as that block parsed and encoded again
  /// (`dataOfMap`). A tapped notification adds one more wrapper, and the
  /// launch notification wraps it in another. All of them end here.
  static Map<String, dynamic> dataOf(dynamic event) {
    final source = asMap(event);
    final wrapped = asMap(source['remoteMessage']);
    final fields = wrapped.isNotEmpty ? wrapped : source;
    for (final key in const ['dataOfMap', 'data']) {
      final decoded = asMap(fields[key]);
      if (decoded.isNotEmpty) return decoded;
    }
    return <String, dynamic>{};
  }

  /// A map out of a map or a JSON string, and an empty map out of anything
  /// else. Never throws: an event this app does not understand is dropped.
  static Map<String, dynamic> asMap(dynamic value) {
    if (value is Map) {
      return value.map((key, v) => MapEntry(key.toString(), v));
    }
    if (value is String && value.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map) {
          return decoded.map((key, v) => MapEntry(key.toString(), v));
        }
      } catch (_) {
        // Not JSON: a data message whose payload is a plain string.
      }
    }
    return <String, dynamic>{};
  }

  /// Forget the listeners. Used by tests, and by nothing else: a phone keeps
  /// its channel for the life of the process.
  static Future<void> stopForTest() async {
    await _tokenSub?.cancel();
    await _messageSub?.cancel();
    await _openSub?.cancel();
    _tokenSub = null;
    _messageSub = null;
    _openSub = null;
    _tokenWait = null;
    _token = null;
    _started = false;
  }
}
