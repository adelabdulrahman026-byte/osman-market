import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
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

  String? _redirect;
  String? _lastError;

  /// Test seam: the providers to answer with instead of asking the project.
  @visibleForTesting
  static Set<String>? debugProviders;

  /// The last failure in words, when there is one.
  String? get lastError => _lastError;

  bool get ready =>
      AppConfig.hasSupabase && SupabaseService.instance.client != null;

  /// Where Supabase sends the customer back to. The scheme is the running
  /// app's own package name, so the merchant and delivery builds never answer
  /// the customer app's sign-in link.
  Future<String> redirectUrl() async {
    final cached = _redirect;
    if (cached != null) return cached;
    var scheme = 'com.osmanmarket.osman_market';
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.packageName.trim().isNotEmpty) {
        scheme = info.packageName.trim();
      }
    } catch (error) {
      debugPrint('Package name unavailable: $error');
    }
    return _redirect = '$scheme://login-callback';
  }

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

  /// Opens the provider's page in the phone's browser. The session arrives
  /// through the deep link, never through this call's answer.
  Future<bool> start(String provider) async {
    _lastError = null;
    final client = SupabaseService.instance.client;
    if (client == null) {
      _lastError = 'الخادم مش متاح دلوقتي، جرّب تاني';
      return false;
    }
    try {
      final launched = await client.auth.signInWithOAuth(
        provider == 'facebook' ? OAuthProvider.facebook : OAuthProvider.google,
        redirectTo: await redirectUrl(),
        // Facebook shows its whole page away when the app asks for a scope it
        // has not been reviewed for, and «Invalid Scopes: email» is what the
        // customer saw. Accounts here are made with a phone number, so the
        // address is not needed: public_profile is all this app asks Facebook
        // for. Google is left on the client's own defaults.
        scopes: provider == 'facebook' ? 'public_profile' : null,
      );
      if (!launched) {
        _lastError = 'مفتحش المتصفح، جرّب تاني';
      }
      return launched;
    } on AuthException catch (error) {
      _lastError = _sentence(error.message);
      return false;
    } catch (error) {
      debugPrint('Social sign-in failed: $error');
      _lastError = 'مش قادر أفتح صفحة الدخول، جرّب تاني';
      return false;
    }
  }

  /// The server's own words are English plumbing; the customer gets a sentence
  /// he can act on.
  String _sentence(String serverMessage) {
    final text = serverMessage.toLowerCase();
    if (text.contains('not enabled') ||
        text.contains('unsupported provider') ||
        text.contains('provider is not enabled')) {
      return 'الدخول بالطريقة دي لسه مش مفعّل، استخدم رقم الموبايل دلوقتي';
    }
    if (text.contains('redirect') && text.contains('not allowed')) {
      return 'إعداد الرجوع للتطبيق ناقص على الخادم';
    }
    return serverMessage;
  }
}
