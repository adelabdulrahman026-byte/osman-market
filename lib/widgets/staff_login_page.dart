import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../services/push_service.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import 'login_motion.dart';
import 'login_character.dart';

/// Password sign-in for provisioned staff accounts. Never assigns staff roles.
class StaffLoginPage extends StatefulWidget {
  const StaffLoginPage(
      {super.key,
      required this.driver,
      required this.onSignedIn,
      required this.onDemo});
  final bool driver;
  final Future<void> Function() onSignedIn;
  final VoidCallback onDemo;
  @override
  State<StaffLoginPage> createState() => _StaffLoginPageState();
}

class _StaffLoginPageState extends State<StaffLoginPage> {
  final _identity = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;
  String? _error;
  String? _pushWarning;

  @override
  void dispose() {
    _identity.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    final identity = _identity.text.trim();
    if (identity.isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'اكتب البريد أو الموبايل وكلمة المرور');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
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
      final row = await client
          .from('profiles')
          .select('role')
          .eq('id', client.auth.currentUser!.id)
          .single();
      if (row['role'] != (widget.driver ? 'driver' : 'merchant')) {
        await client.auth.signOut();
        throw StateError(
            'الحساب ده مش مفعّل ${widget.driver ? 'للمندوب' : 'للتاجر'}. راجع إدارة المتجر.');
      }
      await widget.onSignedIn();
      // Push registration used to fail with nothing on screen: a staff account
      // signed in by email has no phone in its session, the token was never
      // saved, and no alert would ever arrive. Ask once, and say so if it did
      // not land.
      await PushService.syncFromSession();
      final problem = PushService.lastError;
      if (mounted && problem != null) {
        setState(() => _pushWarning = problem);
      }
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
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: kBg,
          body: LoginMotion(
              child: SafeArea(
                  child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [kBlueDeep, kBlue],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                            color: kBlue.withValues(alpha: .2),
                            blurRadius: 28,
                            offset: const Offset(0, 12))
                      ],
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                              child: LoginCharacter(
                                  role: widget.driver ? 'driver' : 'merchant',
                                  height: 132)),
                          const SizedBox(height: 8),
                          const Text('عثمان ماركت',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 27,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 6),
                          Text(
                              widget.driver
                                  ? 'كل توصيلة بتفرق 🛵'
                                  : 'متجرك.. كله في إيدك ✨',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Text(
                              widget.driver
                                  ? 'طلباتك ومسارك ومتابعة التسليم في مكان واحد'
                                  : 'تابع الطلبات والمنتجات والتصنيفات بسهولة',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                        ]),
                  ),
                  const SizedBox(height: 22),
                  Text(
                      widget.driver
                          ? 'أهلاً يا كابتن 👋'
                          : 'أهلاً بشريك النجاح 👋',
                      style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          color: kInk)),
                  const SizedBox(height: 6),
                  const Text('سجّل دخولك بحسابك المفعّل من الإدارة',
                      style: TextStyle(color: kMuted)),
                  const SizedBox(height: 20),
                  AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(children: [
                        TextField(
                            controller: _identity,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                                labelText: 'البريد الإلكتروني أو الموبايل',
                                prefixIcon:
                                    Icon(Icons.person_outline_rounded))),
                        const SizedBox(height: 14),
                        TextField(
                            controller: _password,
                            obscureText: _hidden,
                            onSubmitted: (_) => _login(),
                            decoration: InputDecoration(
                                labelText: 'كلمة المرور',
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _hidden = !_hidden),
                                    icon: Icon(_hidden
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined)))),
                        if (_error != null)
                          Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(_error!,
                                  style: const TextStyle(color: kRose))),
                        const SizedBox(height: 20),
                        PrimaryButton(
                            label: 'دخول الحساب',
                            icon: Icons.arrow_back_rounded,
                            loading: _busy,
                            onTap: _login),
                      ])),
                  if (_pushWarning != null)
                    Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: kAmber.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(16)),
                          child: Row(children: [
                            const Icon(Icons.notifications_off_outlined,
                                color: kAmber),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Text(
                                    'الإشعارات مش متفعّلة على الجهاز ده، فممكن يوصلك طلب من غير تنبيه.\n$_pushWarning',
                                    style: const TextStyle(
                                        color: kInk, fontSize: 12))),
                          ]),
                        )),
                  if (AppConfig.isDemo)
                    Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: TextButton.icon(
                            onPressed: _busy ? null : widget.onDemo,
                            icon: const Icon(Icons.bolt_rounded),
                            label: const Text('دخول سريع للتجربة'))),
                  const SizedBox(height: 12),
                  const Text(
                      'حسابات الفريق بتتفعّل من إدارة المتجر لحماية بياناتك',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kMuted, fontSize: 11)),
                ]),
          ))),
        ),
      );
}
