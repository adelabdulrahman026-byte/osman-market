import 'package:flutter/material.dart';

import '../core/config.dart';
import '../services/push_service.dart';
import '../services/supabase_service.dart';
import 'staff_sign_in.dart';

/// Password sign-in for provisioned staff accounts. Never assigns staff roles.
///
/// The screen is the customer app's sign-in screen in the same order and
/// styling, so the three apps look like one family. What stays the same is
/// everything that worked before: the email-or-mobile and password fields, the
/// role check after the password is accepted, the push warning, and the demo
/// door when the build is a demo.
class StaffLoginPage extends StatefulWidget {
  const StaffLoginPage(
      {super.key,
      required this.driver,
      required this.onSignedIn,
      required this.onDemo,
      this.onSignUp});
  final bool driver;
  final Future<void> Function() onSignedIn;
  final VoidCallback onDemo;

  /// Riders apply from the sign-in screen; the merchant app passes null.
  final VoidCallback? onSignUp;
  @override
  State<StaffLoginPage> createState() => _StaffLoginPageState();
}

class _StaffLoginPageState extends State<StaffLoginPage> {
  final _identity = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;
  String? _error;
  String? _errorDetail;
  String? _pushWarning;

  String get _role => widget.driver ? 'driver' : 'merchant';

  @override
  void dispose() {
    _identity.dispose();
    _password.dispose();
    super.dispose();
  }

  /// What the account is allowed to do, checked the same way after a password
  /// sign-in and after a provider sign-in.
  Future<bool> _acceptRole() async {
    final client = SupabaseService.instance.client!;
    final row = await client
        .from('profiles')
        .select('role')
        .eq('id', client.auth.currentUser!.id)
        .single();
    if (row['role'] == _role) return true;
    await client.auth.signOut();
    _error = widget.driver
        ? 'الحساب ده مش مفعّل للمندوب. راجع إدارة المتجر.'
        : 'الحساب ده مش مفعّل للتاجر. راجع إدارة المتجر.';
    return false;
  }

  Future<void> _afterSignIn() async {
    await widget.onSignedIn();
    await PushService.syncFromSession();
    final problem = PushService.lastError;
    if (mounted && problem != null) setState(() => _pushWarning = problem);
  }

  Future<void> _login() async {
    if (_busy) return;
    final identity = _identity.text.trim();
    if (identity.isEmpty || _password.text.isEmpty) {
      setState(() {
        _error = 'اكتب البريد أو الموبايل وكلمة المرور';
        _errorDetail = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _errorDetail = null;
    });
    try {
      final service = SupabaseService.instance;
      await service.init();
      final client = service.client;
      if (client == null)
        throw StateError(
            'الخدمة غير متصلة. استخدم دخول التجربة أو راجع إعدادات السيرفر.');
      final email = identity.contains('@');
      var phone = identity.replaceAll(RegExp(r'[\s()-]'), '');
      if (phone.startsWith('01')) phone = '+20${phone.substring(1)}';
      await client.auth.signInWithPassword(
        email: email ? identity : null,
        phone: email ? null : phone,
        password: _password.text,
      );
      if (!await _acceptRole()) return;
      await _afterSignIn();
    } catch (_) {
      await SupabaseService.instance.client?.auth.signOut();
      if (mounted)
        setState(() => _error =
            'تعذر الدخول. راجع البيانات وصلاحية الحساب واتصال السيرفر.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => StaffSignIn(
        driver: widget.driver,
        identity: _identity,
        password: _password,
        hidden: _hidden,
        busy: _busy,
        onToggleHidden: () => setState(() => _hidden = !_hidden),
        onSubmit: _login,
        error: _error,
        errorDetail: _errorDetail,
        pushWarning: _pushWarning,
        onSignUp: widget.onSignUp,
        onDemo: AppConfig.isDemo ? widget.onDemo : null,
      );
}
