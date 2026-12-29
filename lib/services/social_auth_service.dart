import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config.dart';
import 'supabase_service.dart';

/// Signing in with Google or Facebook.
///
/// The app holds no provider secret. Supabase runs the whole round trip and
/// sends the customer back through the deep link this app registers in its
/// manifest (`<package name>://login-callback`). supabase_flutter watches that
/// link itself, swaps the code for a session and announces `signedIn`, so this
/// class only opens the browser, reads which providers the project has
/// switched on, and turns a failure into one sentence the screen can show.
class SocialAuthService {
  SocialAuthService._();

  static final SocialAuthService instance = SocialAuthService._();

  String? _lastError;
  String? _lastCode;
  String? _lastDetail;
  bool _nativeCancelled = false;

  /// True when he closed the provider's sheet himself. That is not a failure
  /// and must not put an error on the screen.
  bool get wasCancelled => _nativeCancelled;

  /// Test seam: the providers to answer with instead of asking the project.
  @visibleForTesting
  static Set<String>? debugProviders;

  /// Test seam: a failure to answer with instead of opening the provider's
  /// sheet, as (code, the provider's own words, the sentence). It lets the
  /// screens be checked for the line a screenshot has to carry.
  @visibleForTesting
  static (String, String, String)? debugFailure;

  /// The last failure in words, when there is one.
  String? get lastError => _lastError;

  /// A short machine code for the last failure, such as `fb:key-hash`, so a
  /// screenshot says which failure it was without guessing from the sentence.
  String? get lastCode => _lastCode;

  /// The provider's own words for the last failure, exactly as it sent them.
  String? get lastDetail => _lastDetail;

  /// The code and the provider's words in one line, for the small print under
  /// the sentence. Empty when the failure has neither.
  String get lastTrace => [
        if ((_lastCode ?? '').isNotEmpty) _lastCode!,
        if ((_lastDetail ?? '').isNotEmpty) _lastDetail!,
      ].join(' · ');

  bool get ready =>
      AppConfig.hasSupabase && SupabaseService.instance.client != null;


  /// The providers the project has switched on, read from the project itself:
  /// one turned on later lights its button up without a new build.
  ///
  /// Null means the question could not be asked at all (no network, a slow
  /// start, an answer without the block we read). That is deliberately not the
  /// same as "no providers": the sign-in screen lets the server answer rather
  /// than telling the customer a provider is unavailable because one request
  /// failed.
  Future<Set<String>?> enabledProviders() async {
    final seam = debugProviders;
    if (seam != null) return seam;
    if (!AppConfig.hasSupabase) return const <String>{};
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await http.get(
          Uri.parse('${AppConfig.supabaseUrl}/auth/v1/settings'),
          headers: {'apikey': AppConfig.supabaseAnonKey},
        ).timeout(const Duration(seconds: 8));
        if (response.statusCode == 200) {
          final body = jsonDecode(response.body);
          final external = body is Map ? body['external'] : null;
          if (external is Map) {
            return <String>{
              for (final entry in external.entries)
                if (entry.value == true) entry.key.toString(),
            };
          }
          debugPrint('Sign-in providers: the answer carried no external block');
        } else {
          debugPrint('Sign-in providers: HTTP ${response.statusCode}');
        }
      } catch (error) {
        debugPrint('Could not read the sign-in providers: $error');
      }
      if (attempt == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 900));
      }
    }
    return null;
  }

  /// Signs the customer in with the provider's own sheet, inside the app.
  ///
  /// Google answers with an id token for the shop's Web client and Facebook
  /// with an access token; Supabase checks either one and creates the session
  /// itself, so nothing leaves the app and there is no browser and no deep
  /// link in the way. Returns false when the provider's sheet could not be
  /// used, and leaves the reason in [lastError].
  Future<bool> _startNative(String provider) async {
    final client = SupabaseService.instance.client;
    if (client == null) return false;
    if (provider == 'google') {
      if (!AppConfig.googleSignInReady) return false;
      try {
        final google = GoogleSignIn(
          scopes: const ['email', 'profile'],
          serverClientId: AppConfig.googleServerClientId,
        );
        final account = await google.signIn();
        if (account == null) {
          // He closed the sheet himself: nothing to say, and no browser on top.
          _nativeCancelled = true;
          _lastError = null;
          return false;
        }
        final auth = await account.authentication;
        final idToken = auth.idToken;
        if (idToken == null || idToken.isEmpty) {
          _lastError = 'جوجل مارجّعش بيانات الدخول، جرّب تاني';
          return false;
        }
        await client.auth.signInWithIdToken(
          provider: OAuthProvider.google,
          idToken: idToken,
          accessToken: auth.accessToken,
        );
        return true;
      } catch (error) {
        debugPrint('Native Google sign-in failed: $error');
        _lastError = 'مش قادر أفتح حساب جوجل، جرّب تاني';
        return false;
      }
    }
    if (!AppConfig.facebookSignInReady) {
      _lastCode = 'fb:no-app-id';
      _lastDetail = 'AppConfig.facebookAppId is empty';
      _lastError = 'إعداد فيسبوك في التطبيق ناقص (App ID)';
      return false;
    }
    try {
      final result = await FacebookAuth.instance
          .login(permissions: const ['public_profile']);
      if (result.status == LoginStatus.cancelled) {
        _nativeCancelled = true;
        _lastError = null;
        return false;
      }
      final token = result.accessToken?.tokenString;
      if (result.status != LoginStatus.success || token == null) {
        _facebookFailure(result.message);
        return false;
      }
      try {
        await client.auth.signInWithIdToken(
          provider: OAuthProvider.facebook,
          idToken: token,
        );
      } on AuthException catch (error) {
        // Facebook handed over a token and the project refused it. The
        // project's own words are what says which side is misconfigured.
        _lastCode = 'supabase:${error.statusCode ?? 'rejected'}';
        _lastDetail = error.message;
        _lastError = 'فيسبوك رجّع توكن، والخادم رفضه';
        debugPrint('Supabase refused the Facebook token: ${error.message}');
        return false;
      }
      return true;
    } on PlatformException catch (error) {
      _facebookFailure(error.message, code: error.code);
      return false;
    } catch (error) {
      _facebookFailure(error.toString());
      return false;
    }
  }

  /// Which Facebook failure the SDK's own words describe.
  ///
  /// The SDK reports every failure through one error, so this reads its
  /// message. Exposed for tests so the mapping is checked without a phone.
  @visibleForTesting
  static String facebookFailureCode(String? message) {
    final words = (message ?? '').toLowerCase();
    bool has(List<String> needles) => needles.any(words.contains);
    if (has(['key hash', 'keyhash', 'key_hash'])) return 'fb:key-hash';
    if (has([
      'activitynotfound',
      'unable to find explicit activity',
      'activity not found',
    ])) {
      return 'fb:no-activity';
    }
    if (has([
      'client token',
      'clienttoken',
      'app id',
      'appid',
      'application id',
      'not initialized',
      'misconfig',
      'invalid application',
      'no app',
    ])) {
      return 'fb:config';
    }
    if (has([
      'not active',
      'development mode',
      'in development',
      'not available',
      'tester',
      'in review',
      'app not active',
    ])) {
      return 'fb:app-not-active';
    }
    if (has(['permission', 'scope', 'public_profile'])) return 'fb:permission';
    if (has([
      'network',
      'socket',
      'unable to resolve host',
      'timeout',
      'timed out',
      'connection',
      'failed to connect',
      'ssl',
      'offline',
    ])) {
      return 'fb:network';
    }
    return 'fb:failed';
  }

  /// The one Arabic sentence the screen shows for a Facebook failure code.
  static String facebookSentence(String code) => switch (code) {
        'fb:key-hash' =>
          'مفتاح التطبيق مش مسجّل عند فيسبوك (Key hash)',
        'fb:no-activity' =>
          'شاشة فيسبوك مش مسجّلة في التطبيق (FacebookActivity)',
        'fb:config' =>
          'إعداد فيسبوك في التطبيق غلط (App ID أو Client token)',
        'fb:app-not-active' =>
          'تطبيق فيسبوك لسه مش متاح للحساب ده (وضع التطوير أو مش tester)',
        'fb:permission' =>
          'فيسبوك رفض الصلاحية المطلوبة (public_profile)',
        'fb:network' =>
          'مفيش اتصال بفيسبوك، اتأكد من النت وجرّب تاني',
        _ => 'مش قادر أفتح حساب فيسبوك، جرّب تاني',
      };

  /// Records a Facebook failure: the code, the SDK's own words, and the
  /// sentence the screen shows.
  void _facebookFailure(String? message, {String? code}) {
    final raw = (message ?? '').trim();
    var mapped = facebookFailureCode(raw);
    if (mapped == 'fb:failed' && code != null && code.isNotEmpty) {
      mapped = 'fb:$code';
    }
    _lastCode = mapped;
    _lastError = facebookSentence(mapped);
    _lastDetail = raw.isEmpty ? null : raw;
    debugPrint('Facebook sign-in failed [$mapped]: $raw');
  }

  /// Signs in with the provider's own sheet, inside the app, and nothing else.
  ///
  /// There is no browser path any more. It was the thing that asked Facebook
  /// for the customer's email address, which this app never uses and has not
  /// been reviewed for, and Facebook answered the whole page with «Invalid
  /// Scopes: email» instead of signing him in. When the sheet cannot finish,
  /// the customer gets a sentence, not a page he cannot use.
  Future<bool> start(String provider) async {
    _lastError = null;
    _lastCode = null;
    _lastDetail = null;
    _nativeCancelled = false;
    final seam = debugFailure;
    if (seam != null) {
      _lastCode = seam.$1;
      _lastDetail = seam.$2;
      _lastError = seam.$3;
      return false;
    }
    try {
      // The provider's own sheet can stop answering, and a button that spins
      // for ever is worse than a sentence: the customer gets the sentence.
      return await _startNative(provider).timeout(const Duration(seconds: 60));
    } on TimeoutException {
      _lastCode = 'timeout';
      _lastDetail = 'no answer from $provider in 60s';
      _lastError = provider == 'facebook'
          ? 'فيسبوك ماردش، جرّب تاني'
          : 'جوجل ماردش، جرّب تاني';
      return false;
    }
    final client = SupabaseService.instance.client;
    if (client == null) {
      _lastError = 'الخادم مش متاح دلوقتي، جرّب تاني';
      return false;
    }
    return _startNative(provider);
  }

}
