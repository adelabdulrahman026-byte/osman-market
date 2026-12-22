import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../models.dart';
import 'supabase_service.dart';

class PaymentAuthorization {
  const PaymentAuthorization({
    required this.ok,
    required this.state,
    this.reference,
    this.fawryCode,
    this.paymentPageUrl,
    this.simulated = false,
    this.error,
  });

  final bool ok;
  final PaymentState state;
  final String? reference;
  final String? fawryCode;

  /// Hosted payment page (Paymob checkout) the customer must open to pay.
  final String? paymentPageUrl;

  /// True when no gateway was called and the order was only marked as paid.
  /// The server decides this (public.payment_settings), never the app.
  final bool simulated;
  final String? error;

  String? get message => error;
}

class PaymentCapture {
  const PaymentCapture({required this.ok, this.error});

  final bool ok;
  final String? error;
}

/// Two-phase payment service.
///
/// 1. **authorize** — puts a hold on the customer's money. No deduction yet.
/// 2. **capture** — called only after the market confirms the order.
///
/// Cash on delivery skips the gateway entirely.
///
/// The gateway contract (Fawry / cards) is intentionally simple so it can be
/// implemented either by your own backend or by the bundled Edge Functions:
///
/// ```http
/// POST {PAYMENT_BASE_URL}/v1/payments/authorize
/// Authorization: Bearer {PAYMENT_PUBLIC_KEY}
/// { "order_id": "...", "amount": 240.5, "currency": "EGP",
///   "method": "card|fawry", "customer_phone": "010..." }
/// → { "authorized": true, "reference": "...", "fawry_code": "12345678" }
///
/// POST {PAYMENT_BASE_URL}/v1/payments/capture
/// { "reference": "...", "order_id": "...", "amount": 240.5 }
/// → { "captured": true }
/// ```
class PaymentService {
  PaymentService._();

  static final PaymentService instance = PaymentService._();

  final Random _random = Random();

  Future<PaymentAuthorization> authorize({
    required String orderId,
    required double amount,
    required PaymentMethod method,
    String? customerPhone,
  }) async {
    if (method == PaymentMethod.cash) {
      return const PaymentAuthorization(
        ok: true,
        state: PaymentState.cashOnDelivery,
      );
    }

    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final response = await supabase.invoke(
        AppConfig.paymentAuthorizeFunction,
        {
          'order_id': orderId,
          'amount': amount,
          'currency': 'EGP',
          'method': method.name,
          'customer_phone': customerPhone,
        },
      );
      if (response != null) {
        final ok = response['authorized'] == true;
        return PaymentAuthorization(
          ok: ok,
          state: ok ? PaymentState.authorized : PaymentState.failed,
          reference: response['reference'] as String?,
          fawryCode: response['fawry_code'] as String?,
          paymentPageUrl: response['payment_page_url'] as String?,
          simulated: response['simulated'] == true,
          error: ok ? null : response['error']?.toString() ?? 'تم رفض العملية',
        );
      }
      return const PaymentAuthorization(
        ok: false,
        state: PaymentState.failed,
        error: 'مقدرناش نوصل لبوابة الدفع. جرّب تاني.',
      );
    }

    if (AppConfig.paymentBaseUrl.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${AppConfig.paymentBaseUrl}/v1/payments/authorize',
        );
        final response = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                if (AppConfig.paymentPublicKey.isNotEmpty)
                  'Authorization': 'Bearer ${AppConfig.paymentPublicKey}',
              },
              body: jsonEncode({
                'order_id': orderId,
                'amount': amount,
                'currency': 'EGP',
                'method': method.name,
                'customer_phone': customerPhone,
              }),
            )
            .timeout(const Duration(seconds: 20));
        final data = jsonDecode(response.body);
        if (data is Map && data['authorized'] == true) {
          return PaymentAuthorization(
            ok: true,
            state: PaymentState.authorized,
            reference: data['reference'] as String?,
            fawryCode: data['fawry_code'] as String?,
          );
        }
        final error = data is Map ? data['error']?.toString() : null;
        return PaymentAuthorization(
          ok: false,
          state: PaymentState.failed,
          error: error ?? 'تم رفض العملية من البنك',
        );
      } catch (error) {
        debugPrint('Authorize failed: $error');
        return const PaymentAuthorization(
          ok: false,
          state: PaymentState.failed,
          error: 'مشكلة في الاتصال ببوابة الدفع. جرّب تاني.',
        );
      }
    }

    // Demo gateway: authorize only, never capture until merchant confirms.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final reference =
        'DEMO-${DateTime.now().millisecondsSinceEpoch}-${_random.nextInt(900)}';
    final fawryCode = method == PaymentMethod.fawry
        ? (10000000 + _random.nextInt(89999999)).toString()
        : null;
    return PaymentAuthorization(
      ok: true,
      state: PaymentState.authorized,
      reference: reference,
      fawryCode: fawryCode,
      simulated: true,
    );
  }

  Future<PaymentCapture> capture({
    required String orderId,
    required String? reference,
    required double amount,
  }) async {
    if (reference == null || reference.startsWith('DEMO-')) {
      await Future<void>.delayed(const Duration(milliseconds: 650));
      return const PaymentCapture(ok: true);
    }

    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final response = await supabase.invoke(
        AppConfig.paymentCaptureFunction,
        {'order_id': orderId, 'reference': reference, 'amount': amount},
      );
      return PaymentCapture(
        ok: response?['captured'] == true,
        error: response?['error']?.toString(),
      );
    }

    if (AppConfig.paymentBaseUrl.trim().isNotEmpty) {
      try {
        final uri = Uri.parse(
          '${AppConfig.paymentBaseUrl}/v1/payments/capture',
        );
        final response = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                if (AppConfig.paymentPublicKey.isNotEmpty)
                  'Authorization': 'Bearer ${AppConfig.paymentPublicKey}',
              },
              body: jsonEncode({
                'reference': reference,
                'order_id': orderId,
                'amount': amount,
              }),
            )
            .timeout(const Duration(seconds: 20));
        final data = jsonDecode(response.body);
        return PaymentCapture(
          ok: data is Map && data['captured'] == true,
          error: data is Map ? data['error']?.toString() : null,
        );
      } catch (error) {
        debugPrint('Capture failed: $error');
        return const PaymentCapture(
          ok: false,
          error: 'فشل تأكيد الخصم. جرّب تاني.',
        );
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 500));
    return const PaymentCapture(ok: true);
  }

  Future<void> voidHold({required String? reference}) async {
    if (reference == null || reference.startsWith('DEMO-')) return;
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      await supabase.invoke(AppConfig.paymentCaptureFunction, {
        'reference': reference,
        'action': 'void',
      });
      return;
    }
    if (AppConfig.paymentBaseUrl.trim().isEmpty) return;
    try {
      await http
          .post(
            Uri.parse('${AppConfig.paymentBaseUrl}/v1/payments/void'),
            headers: {
              'Content-Type': 'application/json',
              if (AppConfig.paymentPublicKey.isNotEmpty)
                'Authorization': 'Bearer ${AppConfig.paymentPublicKey}',
            },
            body: jsonEncode({'reference': reference}),
          )
          .timeout(const Duration(seconds: 15));
    } catch (error) {
      debugPrint('Void failed: $error');
    }
  }
}
