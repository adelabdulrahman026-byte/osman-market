import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../services/biometric_service.dart';
import '../state/app_scope.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import '../widgets/login_motion.dart';
import '../widgets/login_character.dart';
import '../widgets/customer_reference_welcome.dart';
import '../widgets/customer_account_dialog.dart';
import '../services/customer_password_service.dart';
import '../services/social_auth_service.dart';
import '../services/storage_service.dart';
import '../services/supabase_service.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> with WidgetsBindingObserver {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _otp = TextEditingController();
  final TextEditingController _pin = TextEditingController();
  final _password = TextEditingController();
  bool _remember = true;

  int _step = 0;
  bool _loading = false;
  bool _biometricsAvailable = false;
  bool _biometricsOn = true;
  String? _error;
  OtpChallenge? _challenge;
  final FocusNode _otpFocus = FocusNode();

  /// Providers the project has switched on. Read from the server, so turning
  /// one on later needs no new build: the button lights up by itself.
  Set<String> _socialReady = const <String>{};
  StreamSubscription<AuthState>? _authSub;
  String? _socialPending;
  bool _socialDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    BiometricService.instance.isAvailable().then((value) {
      if (mounted) setState(() => _biometricsAvailable = value);
    });
    unawaited(_loadProviders());
    _watchSignIn();
    // An account made with Google or Facebook has no mobile number until the
    // customer gives one; the app asks as soon as it opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (AppScope.of(context, listen: false).needsMobileNumber) {
        unawaited(_afterSocialSignIn());
      }
    });
  }

  Future<void> _loadProviders() async {
    final providers = await SocialAuthService.instance.enabledProviders();
    if (mounted && providers != null) setState(() => _socialReady = providers);
  }

  void _watchSignIn() {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    _authSub = client.auth.onAuthStateChange.listen((change) {
      if (change.event == AuthChangeEvent.signedIn && change.session != null) {
        unawaited(_afterSocialSignIn());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Returning from WhatsApp (or any external app) can leave the platform
    // text-input connection dead: no keyboard opens for any field. Re-request
    // focus on the visible code field so typing works immediately.
    if (state == AppLifecycleState.resumed && _step == 2 && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _otpFocus.requestFocus();
      });
    }
    // He came back from the browser without finishing a Google or Facebook
    // sign-in. Forget it, so the next phone sign-in is not treated as one.
    if (state == AppLifecycleState.resumed &&
        _socialPending != null &&
        mounted &&
        !SupabaseService.instance.hasSession) {
      setState(() {
        _socialPending = null;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSub?.cancel();
    _otpFocus.dispose();
    _name.dispose();
    _phone.dispose();
    _otp.dispose();
    _pin.dispose();
    _password.dispose();
    super.dispose();
  }

  String _channel = 'sms';

  Future<void> _sendOtp({String channel = 'sms'}) async {
    final state = AppScope.of(context, listen: false);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final challenge = await state.requestOtp(
        phone: _phone.text,
        name: _name.text,
        channel: channel,
      );
      if (!mounted) return;
      setState(() {
        _challenge = challenge;
        _channel = channel;
        _step = 2;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is AuthFailure ? error.message : tr('auth.genericError');
      });
    }
  }

  Future<void> _verify() async {
    final state = AppScope.of(context, listen: false);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await state.verifyOtp(
        phone: _phone.text,
        code: _otp.text,
        name: _name.text,
      );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _step = 3;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error is AuthFailure ? error.message : tr('auth.wrongCode');
      });
    }
  }

  Future<void> _finish() async {
    if (_pin.text.length != 4) {
      setState(() => _error = tr('auth.pinFour'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final state = AppScope.of(context, listen: false);
    state.savePin(_pin.text);
    state.setBiometricsEnabled(_biometricsOn && _biometricsAvailable);
    if (_biometricsOn && _biometricsAvailable) {
      final result = await BiometricService.instance.authenticate(
        reason: tr('auth.biometricReason'),
      );
      if (result == BiometricOutcome.canceled) {
        // The user can still continue; the PIN remains the fallback.
      }
    }
    if (!mounted) return;
    state.finishAuth();
  }

  Future<void> _passwordLogin() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await CustomerPasswordService.instance
          .login(_phone.text, _password.text);
      if (!mounted) return;
      _password.clear();
      // Biometric is offered only when the customer confirms an order, so
      // signing in never asks for a fingerprint and never switches it on.
      await StorageService.writeFlag('customer.biometric', false);
      if (!mounted) return;
      await AppScope.of(context, listen: false)
          .acceptPasswordLogin(result, remember: _remember);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _biometricLogin() async {
    final client = SupabaseService.instance.client;
    if (client == null || !SupabaseService.instance.hasSession) {
      setState(() => _error = tr('auth.sessionEnded'));
      return;
    }
    final result =
        await BiometricService.instance.authenticate(biometricOnly: true);
    if (!mounted || result != BiometricOutcome.success) return;
    try {
      final auth = await client.auth.getUser();
      if (auth.user == null) throw AuthFailure(tr('auth.sessionEndedShort'));
      final p = await client
          .from('profiles')
          .select('name,phone,role,whatsapp_verified')
          .eq('id', auth.user!.id)
          .single();
      if (p['role'] != 'customer') throw AuthFailure(tr('auth.notCustomer'));
      if (!mounted) return;
      await AppScope.of(context, listen: false).acceptPasswordLogin(
          AuthResult(
              name: p['name']?.toString() ?? '',
              phone: p['phone']?.toString() ?? '',
              verified: p['whatsapp_verified'] == true),
          remember: true);
    } catch (_) {
      if (mounted) setState(() => _error = tr('auth.cannotOpen'));
    }
  }

  Future<void> _accountFlow(bool reset) async {
    final phone = await Navigator.of(context).push<String>(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, a, __) => FadeTransition(
            opacity: a,
            child: SlideTransition(
                position: Tween(begin: const Offset(0, .06), end: Offset.zero)
                    .animate(
                        CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                child: CustomerAccountDialog(reset: reset)))));
    if (!mounted || phone == null) return;
    setState(() {
      _phone.text = phone;
      _error = tr('auth.savedSignIn');
    });
  }

  /// The provider's own words for the last social failure, shown under the
  /// sentence so a screenshot carries the reason.
  String? _errorDetail;

  void _back() {
    if (_step == 0) return;
    setState(() {
      _error = null;
      _loading = false;
      _step = _step == 3 ? 2 : _step - 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 0) {
      return CustomerReferenceWelcome(
        onContinue: _passwordLogin,
        onSignup: () => _accountFlow(false),
        onForgot: () => _accountFlow(true),
        phoneController: _phone,
        passwordController: _password,
        onRememberChanged: (value) => _remember = value,
        loading: _loading,
        error: _error,
        errorDetail: _errorDetail,
        onBiometric: null,
        onGoogle: () => _startSocial('google'),
        onFacebook: () => _startSocial('facebook'),
        onDemo: AppConfig.isDemo
            ? () => AppScope.of(context, listen: false).quickDemoLogin()
            : null,
      );
    }
    return Scaffold(
      backgroundColor: kBlueDeep,
      body: Container(
        decoration: const BoxDecoration(gradient: kHeroGradient),
        child: Stack(
          children: [
            const _Backdrop(),
            LoginMotion(
                light: true,
                child: SafeArea(
                  child: Column(
                    children: [
                      _topBar(),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          child: _step == 0 ? _welcome() : _formSheet(),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: Row(
        children: [
          if (_step > 0)
            CircleIconButton(
              icon: backArrow(context),
              size: 38,
              background: Colors.white.withValues(alpha: .14),
              foreground: Colors.white,
              shadow: false,
              border: Border.all(color: Colors.white.withValues(alpha: .18)),
              onTap: _back,
            )
          else
            const OthmanLogo(size: 38),
          const SizedBox(width: 10),
          const Text(
            AppConfig.appName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          if (_step > 0)
            Text(
              '${_step + 1} / 4',
              style: TextStyle(
                color: Colors.white.withValues(alpha: .7),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }

  // ─────────────────────────────  Welcome  ─────────────────────────────

  Widget _welcome() {
    return ListView(
      key: const ValueKey('welcome'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      children: [
        SizedBox(height: 10),
        Center(child: LoginCharacter(height: 170)),
        SizedBox(height: 24),
        Text(
          tr('auth.heroTitle'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            height: 1.22,
            fontWeight: FontWeight.w900,
            letterSpacing: -.6,
          ),
        ),
        SizedBox(height: 10),
        Text(
          tr('auth.heroBody'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: .75),
            fontSize: 12.5,
            height: 1.7,
          ),
        ),
        SizedBox(height: 26),
        Row(
          children: [
            Expanded(
              child: _Feature(
                icon: Icons.bolt_rounded,
                title: tr('auth.featFast'),
                subtitle: tr('auth.featFastBody'),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _Feature(
                icon: Icons.local_offer_rounded,
                title: tr('auth.featDeals'),
                subtitle: tr('auth.featDealsBody'),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _Feature(
                icon: Icons.support_agent_rounded,
                title: tr('auth.featSupport'),
                subtitle: tr('auth.featSupportBody'),
              ),
            ),
          ],
        ),
        SizedBox(height: 28),
        PrimaryButton(
          label: tr('auth.startShopping'),
          icon: continueArrow(context),
          onTap: () => setState(() => _step = 1),
        ),
        SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => setState(() => _step = 1),
            child: Text(
              tr('auth.haveAccount'),
              style: TextStyle(
                color: Colors.white.withValues(alpha: .8),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        if (AppConfig.isDemo) ...[
          const SizedBox(height: 4),
          Center(
            child: TextButton.icon(
              onPressed: () {
                AppScope.of(context, listen: false).quickDemoLogin();
              },
              icon: Icon(
                Icons.flash_on_rounded,
                color: kSky,
                size: 17,
              ),
              label: Text(
                tr('auth.quickDemo'),
                style: const TextStyle(
                  color: kSky,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ─────────────────────────────  Form sheet  ─────────────────────────────

  Widget _formSheet() {
    return Container(
      key: ValueKey('form-$_step'),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_step == 1) _phoneStep(),
            if (_step == 2) _otpStep(),
            if (_step == 3) _securityStep(),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kRose.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kRose.withValues(alpha: .2)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: kRose,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: kRose,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _phoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('auth.welcomeTitle'),
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: kInk,
          ),
        ),
        SizedBox(height: 6),
        Text(
          tr('auth.phoneSub'),
          style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6),
        ),
        SizedBox(height: 24),
        _fieldLabel(tr('auth.yourName')),
        const SizedBox(height: 8),
        TextField(
          controller: _name,
          textInputAction: TextInputAction.next,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: kInk,
          ),
          decoration: InputDecoration(
            hintText: tr('auth.nameHint'),
            prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
          ),
        ),
        SizedBox(height: 16),
        _fieldLabel(tr('auth.phoneNumber')),
        const SizedBox(height: 8),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
            LengthLimitingTextInputFormatter(13),
          ],
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: kInk,
            letterSpacing: 1,
          ),
          decoration: InputDecoration(
            hintText: '01012345678',
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🇪🇬', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Text(
                    '+20',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: kMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(width: 1, height: 18, color: kLine),
                ],
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: const Color(0xFF25D366).withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.sms_outlined,
                size: 13,
                color: Color(0xFF1DA851),
              ),
            ),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                tr('auth.codeToNumber'),
                style: const TextStyle(fontSize: 10.5, color: kMuted),
              ),
            ),
          ],
        ),
        SizedBox(height: 26),
        PrimaryButton(
          label: tr('auth.sendCode'),
          icon: Icons.send_rounded,
          loading: _loading,
          onTap: _sendOtp,
        ),
        SizedBox(height: 18),
        _socialSection(),
        SizedBox(height: 12),
        Text(
          tr('auth.agreeTerms'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 9.5, color: kMuted, height: 1.6),
        ),
        if (AppConfig.isDemo) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kBlue.withValues(alpha: .05),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.science_outlined,
                  size: 18,
                  color: kBlue,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr('auth.demoCode', vars: {'code': AppConfig.demoOtpCode}),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: kBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _otpStep() {
    final challenge = _challenge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('auth.codeTitle'),
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: kInk,
          ),
        ),
        SizedBox(height: 6),
        Text(
          _channel == 'whatsapp'
              ? tr('auth.sentWhatsapp', vars: {'phone': maskPhone(_phone.text)})
              : tr('auth.sentToNumber',
                  vars: {'phone': maskPhone(_phone.text)}),
          style: const TextStyle(fontSize: 12, color: kMuted, height: 1.6),
        ),
        const SizedBox(height: 20),
        if (challenge?.debugCode != null)
          Container(
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kBlue.withValues(alpha: .06),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kBlue.withValues(alpha: .18)),
            ),
            child: Row(
              children: [
                Icon(Icons.science_outlined, size: 18, color: kBlue),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr('auth.demoCode',
                        vars: {'code': challenge?.debugCode ?? ''}),
                    style: const TextStyle(
                      fontSize: 11,
                      color: kBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        _CodeField(
            controller: _otp,
            obscure: false,
            maxLength: 6,
            focusNode: _otpFocus,
            autofocus: true),
        SizedBox(height: 18),
        PrimaryButton(
          label: tr('auth.confirmAccount'),
          icon: Icons.verified_rounded,
          loading: _loading,
          onTap: _verify,
        ),
        if (_channel != 'whatsapp') ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            decoration: BoxDecoration(
              color: const Color(0xFF25D366).withValues(alpha: .07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF25D366).withValues(alpha: .22),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('auth.noCode'),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('auth.sendOnWhatsappBody'),
                        style: const TextStyle(fontSize: 11, color: kMuted),
                      ),
                    ),
                    TextButton.icon(
                      onPressed:
                          _loading ? null : () => _sendOtp(channel: 'whatsapp'),
                      icon: Icon(
                        Icons.chat_rounded,
                        size: 15,
                        color: Color(0xFF1DA851),
                      ),
                      label: Text(
                        tr('auth.sendOnWhatsapp'),
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              tr('auth.codeNotArrived'),
              style: const TextStyle(fontSize: 11, color: kMuted),
            ),
            TextButton(
              onPressed: _loading ? null : _sendOtp,
              child: Text(
                tr('auth.resend'),
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _socialSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: kLine, height: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                tr('auth.orOtherAccount'),
                style: TextStyle(fontSize: 10.5, color: kMuted),
              ),
            ),
            Expanded(child: Divider(color: kLine, height: 1)),
          ],
        ),
        SizedBox(height: 12),
        _socialRow(
          label: tr('auth.google'),
          icon: Icons.g_mobiledata_rounded,
          color: const Color(0xFFDB4437),
          ready: _socialReady.contains('google'),
          onTap: () => _startSocial('google'),
        ),
        SizedBox(height: 8),
        _socialRow(
          label: tr('auth.facebook'),
          icon: Icons.facebook_rounded,
          color: const Color(0xFF1877F2),
          ready: _socialReady.contains('facebook'),
          onTap: () => _startSocial('facebook'),
        ),
        SizedBox(height: 8),
        _socialRow(
          label: tr('auth.apple'),
          icon: Icons.apple_rounded,
          color: kInk,
          ready: false,
          onTap: () => _socialSheet('apple'),
        ),
      ],
    );
  }

  Widget _socialRow({
    required String label,
    required IconData icon,
    required Color color,
    required bool ready,
    required VoidCallback onTap,
  }) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                ),
              ),
            ),
            if (!ready)
              Text(
                tr('auth.notReady'),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: kMuted,
                ),
              )
            else
              const Icon(Icons.chevron_right_rounded, size: 20, color: kMuted),
          ],
        ),
      ),
    );
  }

  Future<void> _socialSheet(String provider) async {
    final (title, body) = switch (provider) {
      'google' => (tr('auth.googleTitle'), tr('auth.googleBody')),
      'facebook' => (tr('auth.facebookTitle'), tr('auth.facebookBody')),
      _ => (tr('auth.appleTitle'), tr('auth.appleBody')),
    };
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: kInk,
              ),
            ),
            SizedBox(height: 10),
            Text(
              body,
              style: const TextStyle(fontSize: 12, color: kMuted, height: 1.8),
            ),
            SizedBox(height: 16),
            PrimaryButton(
              label: tr('auth.ok'),
              onTap: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    );
  }

  /// Google or Facebook. When the project has not switched the provider on
  /// yet, the tap explains that instead of opening a page that cannot work.
  Future<void> _startSocial(String provider) async {
    // This screen read the provider list when it opened. A provider switched on
    // a moment ago, or a read that failed at start-up, must not turn the
    // customer away, so ask once more before deciding.
    if (!_socialReady.contains(provider)) {
      final fresh = await SocialAuthService.instance.enabledProviders();
      if (!mounted) return;
      if (fresh != null) {
        setState(() => _socialReady = fresh);
        if (!fresh.contains(provider)) {
          await _socialSheet(provider);
          return;
        }
      }
      // The question could not be asked: let the server answer, not a guess.
    }
    setState(() {
      _loading = true;
      _error = null;
      _errorDetail = null;
      _socialPending = provider;
    });
    final launched = await SocialAuthService.instance.start(provider);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (!launched) {
        _socialPending = null;
        // Closing the sheet himself is not a failure.
        if (!SocialAuthService.instance.wasCancelled) {
          _error =
              SocialAuthService.instance.lastError ?? tr('auth.socialFailed');
          _errorDetail = SocialAuthService.instance.lastTrace;
        }
      }
    });
  }

  /// Runs when a session appears while this screen is up: the customer has come
  /// back from Google or Facebook. A phone-and-password sign-in also lands
  /// here, so anything without a social account behind it is left to the flow
  /// that owns it.
  Future<void> _afterSocialSignIn() async {
    if (_socialDone || !mounted) return;
    final client = SupabaseService.instance.client;
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    Map<String, dynamic>? row;
    try {
      row = await client
          .from('profiles')
          .select('name,phone,role,email,whatsapp_verified')
          .eq('id', user.id)
          .maybeSingle();
    } catch (error) {
      debugPrint('Profile read after sign-in failed: $error');
    }
    if (!mounted) return;
    if (row == null) {
      await client.auth.signOut();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _socialPending = null;
        _error = tr('auth.socialNoAccount');
      });
      return;
    }
    if (row['role'] != 'customer') {
      await client.auth.signOut();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _socialPending = null;
        _error = tr('auth.notCustomer');
      });
      return;
    }
    final email = (row['email'] ?? '').toString().trim();
    if (email.isEmpty && _socialPending == null) {
      // The ordinary phone sign-in, which finishes on its own screens.
      setState(() => _loading = false);
      return;
    }
    _socialDone = true;
    var name = (row['name'] ?? '').toString().trim();
    var phone = (row['phone'] ?? '').toString();
    if (!isValidEgyptianPhone(phone)) {
      final suggested = name.isNotEmpty
          ? name
          : (user.userMetadata?['full_name'] ??
                  user.userMetadata?['name'] ??
                  '')
              .toString();
      final filled = await _askMobile(suggested);
      if (filled == null) {
        // He skipped it. The account is already made and usable: the number is
        // only what the rider calls, so it is asked again the next time it is
        // needed instead of turning him away from his own account.
        if (!mounted) return;
        setState(() => _loading = false);
        phone = '';
      } else {
        name = filled['name'] ?? name;
        phone = filled['phone'] ?? phone;
      }
    }
    if (!isValidEgyptianPhone(phone)) phone = '';
    if (!mounted) return;
    await AppScope.of(context, listen: false).acceptPasswordLogin(
      AuthResult(
        name: name,
        phone: phone,
        verified: row['whatsapp_verified'] == true,
      ),
      remember: _remember,
    );
  }

  /// The one thing a Google or Facebook account is missing here: a mobile
  /// number the order and the rider can use. Saved on the account itself, so
  /// it is asked once.
  Future<Map<String, String>?> _askMobile(String suggested) async {
    final filled = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => _MobileNumberSheet(initialName: suggested),
    );
    if (filled == null || !mounted) return null;
    final client = SupabaseService.instance.client;
    if (client == null) return null;
    setState(() => _loading = true);
    try {
      await client.rpc(
        'customer_set_phone',
        params: {'p_phone': filled['phone']},
      );
      final uid = client.auth.currentUser?.id;
      if (uid != null) {
        await client
            .from('profiles')
            .update({'name': filled['name']}).eq('id', uid);
      }
    } catch (error) {
      if (!mounted) return null;
      final message = error is PostgrestException
          ? error.message
          : tr('auth.socialPhoneFailed');
      setState(() {
        _loading = false;
        _error = message;
      });
      return null;
    }
    return filled;
  }

  Widget _securityStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: GradientIcon(
            emoji: '🔐',
            colors: const [Color(0xFF6FD4FF), Color(0xFF1F5EFF)],
            size: 76,
            radius: 24,
            fontSize: 34,
          ),
        ),
        SizedBox(height: 16),
        Center(
          child: Text(
            tr('auth.secureAccount'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
        ),
        SizedBox(height: 6),
        Center(
          child: Text(
            tr('auth.secureBody'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: kMuted, height: 1.6),
          ),
        ),
        SizedBox(height: 22),
        _fieldLabel(tr('auth.pinFourLabel')),
        const SizedBox(height: 8),
        _CodeField(controller: _pin, obscure: true),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: kBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kLine),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kBlue.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  _biometricsAvailable
                      ? Icons.fingerprint_rounded
                      : Icons.info_outline_rounded,
                  color: kBlue,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('auth.fingerprint'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: kInk,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      _biometricsAvailable
                          ? tr('auth.fingerprintHere')
                          : tr('auth.fingerprintNotHere'),
                      style: const TextStyle(fontSize: 9.5, color: kMuted),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _biometricsOn && _biometricsAvailable,
                onChanged: _biometricsAvailable
                    ? (value) => setState(() => _biometricsOn = value)
                    : null,
              ),
            ],
          ),
        ),
        SizedBox(height: 24),
        PrimaryButton(
          label: tr('auth.enableAndStart'),
          icon: Icons.shield_rounded,
          loading: _loading,
          onTap: _finish,
        ),
        SizedBox(height: 10),
        Center(
          child: Text(
            tr('auth.changeLater'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9.5,
              color: kMuted.withValues(alpha: .9),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String value) {
    return Text(
      value,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w800,
        color: kInkSoft,
      ),
    );
  }
}

/// Arabic keyboards emit Arabic-Indic (U+0660..) or Extended Arabic-Indic
/// (U+06F0..) digits. Convert them to ASCII and drop anything that is not a
/// digit, so a code typed on any keyboard registers and verifies.
String asciiDigitsOnly(String input) {
  final buf = StringBuffer();
  for (final unit in input.codeUnits) {
    if (unit >= 0x0660 && unit <= 0x0669) {
      buf.write(unit - 0x0660);
    } else if (unit >= 0x06F0 && unit <= 0x06F9) {
      buf.write(unit - 0x06F0);
    } else if (unit >= 0x30 && unit <= 0x39) {
      buf.writeCharCode(unit);
    }
  }
  return buf.toString();
}

class _CodeField extends StatelessWidget {
  const _CodeField({
    required this.controller,
    required this.obscure,
    this.maxLength = 4,
    this.focusNode,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final bool obscure;
  final int maxLength;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        keyboardType: TextInputType.number,
        obscureText: obscure,
        maxLength: maxLength,
        textAlign: TextAlign.center,
        inputFormatters: [
          TextInputFormatter.withFunction((oldValue, newValue) {
            final text = asciiDigitsOnly(newValue.text);
            return TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            );
          }),
          LengthLimitingTextInputFormatter(maxLength),
        ],
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: kInk,
          letterSpacing: obscure ? 10 : 12,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          hintText: List.filled(maxLength, '•').join(),
          hintStyle: TextStyle(
            color: Color(0xFFC7D2E8),
            letterSpacing: 8,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: kSky, size: 18),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .55),
                    fontSize: 8.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    kSky.withValues(alpha: .22),
                    kSky.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -90,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kBlue.withValues(alpha: .18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asked once, right after a Google or Facebook sign-in: the name the order
/// should be under, and the mobile number the rider calls. The number goes onto
/// the account, not into a form, so the next order and the merchant see it.
class _MobileNumberSheet extends StatefulWidget {
  const _MobileNumberSheet({required this.initialName});

  final String initialName;

  @override
  State<_MobileNumberSheet> createState() => _MobileNumberSheetState();
}

class _MobileNumberSheetState extends State<_MobileNumberSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.initialName);
  final TextEditingController _phone = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final phone = normalizePhone(_phone.text);
    if (name.length < 3) {
      setState(() => _error = tr('auth.completeNameError'));
      return;
    }
    if (!isValidEgyptianPhone(phone)) {
      setState(() => _error = tr('auth.completePhoneError'));
      return;
    }
    Navigator.pop(context, {'name': name, 'phone': phone});
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 22 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('auth.completeTitle'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr('auth.completeBody'),
            style: const TextStyle(fontSize: 12, color: kMuted, height: 1.8),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: tr('auth.yourName'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: tr('auth.yourPhone'),
              hintText: '01xxxxxxxxx',
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _save(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFFD64545),
                height: 1.6,
              ),
            ),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: tr('auth.completeSave'),
            onTap: _save,
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                tr('auth.completeCancel'),
                style: const TextStyle(fontSize: 12, color: kMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
