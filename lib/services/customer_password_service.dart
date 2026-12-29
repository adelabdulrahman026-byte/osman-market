import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import 'push_service.dart';

import '../core/config.dart';
import '../core/l10n.dart';
import '../core/format.dart';
import 'auth_service.dart';
import 'supabase_service.dart';

class CustomerPasswordService {
  static final instance = CustomerPasswordService();
  static const demoCode = '123456';
  String? _demoPhone, _demoPurpose;
  final Map<String, String> _demoPasswords = {};
  final Map<String, String> _demoNames = {};
  DateTime? _demoExpires;
  int _demoAttempts = 0;
  Future<void> request(String phone, String purpose) async {
    final value = normalizePhone(phone);
    if (!isValidEgyptianPhone(value))
      throw const AuthFailure('اكتب رقم موبايل مصري صحيح');
    if (!['signup', 'reset'].contains(purpose))
      throw const AuthFailure('طلب غير صحيح');
    if (AppConfig.isDemo) {
      _demoExpires = DateTime.now().add(const Duration(minutes: 3));
      _demoAttempts = 0;
      _demoPhone = value;
      _demoPurpose = purpose;
      return;
    }
    final r = await SupabaseService.instance.invokeKeepingErrors(
        'customer-auth',
        {'action': 'request', 'phone': value, 'purpose': purpose});
    if (r?['whatsapp_first'] == true) {
      final s = await SupabaseService.instance.invokeKeepingErrors(
          'wa-otp-start', {'phone': value, 'purpose': purpose});
      if (s?['ok'] == true && s?['already_issued'] == true) {
        // A valid code is already with the customer: skip the WhatsApp hop
        // entirely and let them type the code they have.
        return;
      }
      final waUrl = s?['wa_url']?.toString();
      if (s?['ok'] == true && waUrl != null) {
        // Open wa.me in an in-app browser view instead of switching to the
        // WhatsApp app: the external-app switch kills the soft keyboard when
        // the customer comes back (no field can regain focus).
        await launchUrl(Uri.parse(waUrl), mode: LaunchMode.inAppBrowserView);
        return;
      }
      throw AuthFailure(
          s?['error']?.toString() ?? 'تعذر فتح واتساب. حاول تاني');
    }
    if (r?['ok'] != true)
      throw AuthFailure(
          r?['error']?.toString() ?? 'تعذر إرسال الكود. راجع الاتصال');
  }

  Future<void> confirm(
      {required String phone,
      required String purpose,
      required String code,
      required String password,
      String name = ''}) async {
    final value = normalizePhone(phone);
    // No rule on the password itself: anything non-empty is accepted, the
    // same as the create-account screen says.
    if (password.trim().isEmpty)
      throw const AuthFailure('اكتب كلمة المرور');
    if (purpose == 'signup' && name.trim().length < 3)
      throw const AuthFailure('اكتب اسمك الكامل');
    if (AppConfig.isDemo) {
      if (_demoPhone != value ||
          _demoPurpose != purpose ||
          _demoExpires == null ||
          DateTime.now().isAfter(_demoExpires!) ||
          _demoAttempts >= 5)
        throw const AuthFailure('الكود غير صحيح أو انتهى');
      _demoAttempts++;
      if (code != demoCode) throw const AuthFailure('الكود غير صحيح');
      if (purpose == 'reset' && !_demoPasswords.containsKey(value))
        throw const AuthFailure('اعمل حساب تجريبي الأول');
      if (purpose == 'signup' && _demoPasswords.containsKey(value))
        throw const AuthFailure('الرقم له حساب تجريبي بالفعل');
      _demoPasswords[value] = password;
      if (purpose == 'signup') _demoNames[value] = name.trim();
      _demoPurpose = null;
      return;
    }
    final r =
        await SupabaseService.instance.invokeKeepingErrors('customer-auth', {
      'action': 'confirm',
      'phone': value,
      'purpose': purpose,
      'code': code,
      'password': password,
      'name': name.trim()
    });
    if (r?['ok'] != true)
      throw AuthFailure(
          r?['error']?.toString() ?? 'تعذر تأكيد الحساب. حاول تاني');
  }

  Future<AuthResult> login(String phone, String password) async {
    final value = normalizePhone(phone);
    if (!isValidEgyptianPhone(value) || password.isEmpty)
      throw const AuthFailure('اكتب رقم الموبايل وكلمة المرور');
    if (AppConfig.isDemo) {
      if (value != _demoPhone || password != _demoPasswords[value])
        throw AuthFailure(tr('demo.signInHint'));
      return AuthResult(name: _demoNames[value] ?? 'عميل تجريبي', phone: value);
    }
    final client = SupabaseService.instance.client;
    if (client == null) throw const AuthFailure('السيرفر غير متصل');
    try {
      final r = await SupabaseService.instance.invokeKeepingErrors(
          'customer-login', {'phone': value, 'password': password});
      if (r == null) throw const AuthFailure('تعذر تسجيل الدخول. راجع الاتصال');
      if (r['ok'] != true || r['refresh_token'] is! String) {
        throw AuthFailure(
            r['error']?.toString() ?? 'الرقم أو كلمة المرور غير صحيحة');
      }
      final session =
          await client.auth.setSession(r['refresh_token'] as String);
      if (session.user == null)
        throw const AuthFailure('الرقم أو كلمة المرور غير صحيحة');
      final r2 = session;
      final p = await client
          .from('profiles')
          .select('name,role,whatsapp_verified')
          .eq('id', r2.user!.id)
          .single();
      // One account per phone across apps: any registered profile may shop.
      unawaited(PushService.sync(value));
      return AuthResult(
          name: p['name']?.toString() ?? '',
          phone: value,
          verified: p['whatsapp_verified'] == true);
    } on AuthFailure {
      rethrow;
    } catch (_) {
      await client.auth.signOut();
      throw const AuthFailure('تعذر تسجيل الدخول. راجع البيانات والاتصال');
    }
  }
}
