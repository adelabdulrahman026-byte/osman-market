import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../core/config.dart';
import '../core/format.dart';
import 'supabase_service.dart';
import 'order_tracking_service.dart';
import 'push_service.dart';

class OtpChallenge {
  OtpChallenge({
    required this.phone,
    required this.code,
    required this.expiresAt,
    this.channel = 'sms',
    this.debugCode,
  });

  final String phone;
  final String code;
  final DateTime expiresAt;
  final String channel;

  /// Returned only in demo/dev so the flow can be reviewed before WhatsApp
  /// Pilot is connected. Never returned in production.
  final String? debugCode;

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

class AuthResult {
  const AuthResult({
    required this.name,
    required this.phone,
    this.verified = true,
  });

  final String name;
  final String phone;
  final bool verified;
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Phone + WhatsApp OTP authentication.
///
/// **Production path**: the app calls the `whatsapp-otp` and
/// `verify-whatsapp-otp` Edge Functions (see `supabase/functions/`). The
/// functions talk to WhatsApp Pilot with the server-only token, create/verify
/// the OTP row, and return a Supabase session.
///
/// **Demo path**: code is always `1234` (`AppConfig.demoOtpCode`).
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  OtpChallenge? _challenge;

  OtpChallenge? get pendingChallenge => _challenge;

  Future<OtpChallenge> requestOtp({
    required String phone,
    required String name,
    bool requireName = true,
    String channel = 'sms',
  }) async {
    final normalized = normalizePhone(phone);
    if (!isValidEgyptianPhone(normalized)) {
      throw const AuthFailure('اكتب رقم موبايل مصري صحيح (مثال: 01012345678)');
    }
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final server = await supabase.invoke(
        AppConfig.whatsappOtpFunction,
        {'phone': normalized, 'name': name.trim(), 'channel': channel},
      );
      if (server == null) {
        throw AuthFailure(
          'مقدرناش نبعت الكود. ${supabase.lastError ?? 'السيرفر مش بيرد'}',
        );
      }

      final debugCode = server['debug_code'] as String?;
      final challenge = OtpChallenge(
        phone: normalized,
        code: debugCode ?? '',
        expiresAt: DateTime.now().add(
          Duration(seconds: (server['expires_in'] as num?)?.toInt() ?? 120),
        ),
        channel: channel,
        debugCode: debugCode,
      );
      _challenge = challenge;
      return challenge;
    }

    if (requireName && name.trim().length < 3) {
      throw const AuthFailure('اكتب اسمك الأول والأخير');
    }

    final challenge = OtpChallenge(
      phone: normalized,
      code: AppConfig.demoOtpCode,
      expiresAt: DateTime.now().add(const Duration(minutes: 3)),
      channel: channel,
      debugCode: AppConfig.demoOtpCode,
    );
    _challenge = challenge;
    return challenge;
  }

  Future<AuthResult> verifyOtp({
    required String phone,
    required String code,
    required String name,
  }) async {
    final normalized = normalizePhone(phone);
    final challenge = _challenge;
    if (challenge == null || challenge.phone != normalized) {
      throw const AuthFailure('اطلب كود جديد الأول');
    }
    if (challenge.isExpired) {
      throw const AuthFailure('الكود انتهى، اطلب كود جديد');
    }

    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final server = await supabase.invoke(
        AppConfig.whatsappVerifyFunction,
        {'phone': normalized, 'code': code, 'name': name.trim()},
      );
      if (server != null && server['verified'] == true) {
        final accessToken = server['access_token'] as String?;
        final refreshToken = server['refresh_token'] as String?;
        if (accessToken != null && refreshToken != null) {
          try {
            await supabase.client!.auth.setSession(
              refreshToken,
              accessToken: accessToken,
            );
          } catch (error) {
            debugPrint('Could not set Supabase session: $error');
          }
        }
        _challenge = null;
        unawaited(PushService.sync(normalized));
        return AuthResult(name: name.trim(), phone: normalized);
      }
      // If the backend explicitly rejected, surface it.
      if (server != null && server['error'] != null) {
        throw AuthFailure(server['error'].toString());
      }
      if (server == null) {
        throw AuthFailure(
          'مشكلة في الاتصال بالسيرفر. ${supabase.lastError ?? 'جرّب تاني'}',
        );
      }
      throw const AuthFailure('الكود غلط، جرّب تاني');
    }

    if (code.trim() != challenge.code) {
      throw const AuthFailure('الكود غلط، جرّب تاني');
    }
    _challenge = null;
    unawaited(PushService.sync(normalized));
    return AuthResult(name: name.trim(), phone: normalized);
  }

  Future<void> signOut() async {
    await OrderTrackingService.instance.stop(reason: 'signed_out');
    _challenge = null;
    final client = SupabaseService.instance.client;
    if (client != null) {
      try {
        await client.auth.signOut();
      } catch (error) {
        debugPrint('Supabase sign out failed: $error');
      }
    }
  }

  String hashPin(String pin) {
    final digest = sha256.convert(utf8.encode('osman_market:$pin'));
    return digest.toString();
  }

  bool verifyPin(String pin, String? hash) {
    if (hash == null || hash.isEmpty) {
      return pin == AppConfig.demoPin;
    }
    return hashPin(pin) == hash;
  }
}
