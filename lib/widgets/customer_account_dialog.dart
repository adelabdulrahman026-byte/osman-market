import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/l10n.dart';
import '../services/social_auth_service.dart';
import '../core/legal_text.dart';
import '../pages/legal_page.dart';
import '../services/customer_password_service.dart';
import '../services/storage_service.dart';
import 'motion.dart';

/// The storage key that holds the terms version this phone accepted.
const String _kTermsAccepted = 'terms_accepted_version';

/// Signup / password recovery card. Same look as the customer login: mascot
/// header, pill fields, gradient button, waves. Step 1 collects the details
/// and password, step 2 takes the WhatsApp code in animated boxes.
class CustomerAccountDialog extends StatefulWidget {
  const CustomerAccountDialog({super.key, required this.reset});
  final bool reset;
  @override
  State<CustomerAccountDialog> createState() => _CustomerAccountDialogState();
}

class _CustomerAccountDialogState extends State<CustomerAccountDialog> {
  static const _ink = Color(0xFF002664);
  final phone = TextEditingController(),
      name = TextEditingController(),
      code = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool sent = false, busy = false, success = false, _hidden = true;
  String? error;
  int errorTick = 0, _left = 0;
  Timer? _timer;
  @override
  void dispose() {
    _timer?.cancel();
    phone.dispose();
    name.dispose();
    code.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _left = 180;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _left = _left > 0 ? _left - 1 : 0);
      if (_left == 0) t.cancel();
    });
  }

  String _msg(Object e) => e is FormatException
      ? e.message
      : e.toString().replaceFirst('Exception: ', '');

  /// Signup asks for the terms once, at the moment the account is made. The
  /// version accepted is stored, so a later change can ask again.
  bool accepted = false;

  Future<void> submit() async {
    if (busy || success) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final purpose = widget.reset ? 'reset' : 'signup';
      if (!sent) {
        if (!widget.reset && confirm.text != password.text) {
          throw FormatException(tr('signup.passwordMismatch'));
        }
        // No rule on the password itself: anything non-empty is accepted.
        if (password.text.isEmpty) {
          throw FormatException(tr('signup.passwordRequired'));
        }
        if (!widget.reset && name.text.trim().length < 3) {
          throw FormatException(tr('signup.nameRequired'));
        }
        await CustomerPasswordService.instance.request(phone.text, purpose);
        if (mounted) {
          setState(() => sent = true);
          _startCountdown();
        }
      } else {
        if (!widget.reset && !accepted) {
          throw FormatException(tr('signup.acceptTermsFirst'));
        }
        await CustomerPasswordService.instance.confirm(
            phone: phone.text,
            purpose: purpose,
            code: code.text,
            password: password.text,
            name: name.text);
        if (!mounted) return;
        if (!widget.reset) {
          await StorageService.write(_kTermsAccepted, kTermsVersion);
        }
        setState(() => success = true);
        await Future<void>.delayed(const Duration(milliseconds: 1400));
        if (mounted) Navigator.pop(context, phone.text);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = _msg(e);
          if (sent) {
            errorTick++;
            code.clear();
          }
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resend() async {
    if (_left > 0 || busy) return;
    setState(() {
      busy = true;
      error = null;
      code.clear();
    });
    try {
      await CustomerPasswordService.instance
          .request(phone.text, widget.reset ? 'reset' : 'signup');
      _startCountdown();
    } catch (e) {
      if (mounted) setState(() => error = _msg(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // Light page background: the content card used to end mid-screen and
        // leave a big empty blue area under it.
        backgroundColor: const Color(0xFFF5F8FF),
        body: SafeArea(child: LayoutBuilder(builder: (context, size) {
          final width = size.maxWidth > 520 ? 520.0 : size.maxWidth;
          // The artwork carries «عثمان ماركت» near its bottom edge, so it keeps
          // its own aspect ratio instead of being cropped to a quarter screen.
          final heroH = width * .765;
          return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Center(
                  child: SizedBox(
                      width: width,
                      child: ColoredBox(
                          color: const Color(0xFFF5F8FF),
                          child: Column(children: [
                            Stack(children: [
                              Image.asset('assets/customer_login_hero.jpg',
                                  width: width,
                                  height: heroH,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter),
                              PositionedDirectional(
                                  top: 6,
                                  start: 6,
                                  child: IconButton.filledTonal(
                                      tooltip: tr('common.back'),
                                      onPressed: busy
                                          ? null
                                          : () => Navigator.pop(context),
                                      icon: Icon(backArrow(context)))),
                            ]),
                            Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: width < 360 ? 22 : 38,
                                    vertical: 6),
                                child: AnimatedSize(
                                    duration: const Duration(milliseconds: 280),
                                    curve: Curves.easeOutCubic,
                                    alignment: Alignment.topCenter,
                                    child: AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 360),
                                        transitionBuilder: (c, a) =>
                                            FadeTransition(
                                                opacity: a,
                                                child: SlideTransition(
                                                    position: Tween(
                                                            begin: const Offset(
                                                                -.12, 0),
                                                            end: Offset.zero)
                                                        .animate(a),
                                                    child: c)),
                                        child: sent
                                            ? _otpStep()
                                            : _detailsStep()))),
                            if (error != null)
                              Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(24, 6, 24, 0),
                                  child: Text(error!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Color(0xFFDC2626),
                                          fontWeight: FontWeight.bold))),
                            if (busy) const LinearProgressIndicator(),
                            const SizedBox(height: 18),
                          ])))));
        })));
  }

  Widget _title(String t, String sub) => Column(children: [
        Text(t,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w900, color: _ink)),
        const SizedBox(height: 4),
        Text(sub,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF4B5870))),
        const SizedBox(height: 14),
      ]);

  Widget _detailsStep() => Column(key: const ValueKey('details'), children: [
        FadeSlideIn(
            child: _title(
                widget.reset
                    ? tr('signup.resetTitle')
                    : tr('signup.createTitle'),
                widget.reset ? tr('signup.resetSub') : tr('signup.createSub'))),
        if (!widget.reset) ...[
          FadeSlideIn(
              delay: const Duration(milliseconds: 80),
              child: _field(
                  name, tr('signup.fullName'), Icons.person_outline_rounded)),
          const SizedBox(height: 10),
        ],
        FadeSlideIn(
            delay: const Duration(milliseconds: 150),
            child: _field(
                phone, tr('auth.phoneNumber'), Icons.phone_android_rounded,
                keyboard: TextInputType.phone)),
        const SizedBox(height: 10),
        FadeSlideIn(
            delay: const Duration(milliseconds: 220),
            child: _field(
                password, tr('signup.password'), Icons.lock_outline_rounded,
                secret: true)),
        if (!widget.reset) ...[
          const SizedBox(height: 10),
          FadeSlideIn(
              delay: const Duration(milliseconds: 250),
              child: _field(confirm, tr('signup.passwordAgain'),
                  Icons.lock_outline_rounded,
                  secret: true, onChanged: (_) => setState(() {}))),
          // The mismatch words sit under the box, never inside it, so the
          // confirmation box stays the same size as every other box.
          AnimatedSize(
            duration: const Duration(milliseconds: 150),
            child: _confirmMismatch
                ? Padding(
                    padding: const EdgeInsets.only(top: 4, right: 14),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(tr('signup.passwordMismatch'),
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFDC2626))),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(
              delay: const Duration(milliseconds: 270), child: _termsRow()),
        ],
        const SizedBox(height: 16),
        FadeSlideIn(
            delay: const Duration(milliseconds: 300),
            child: _gradientButton(
                widget.reset
                    ? tr('signup.sendCode')
                    : tr('signup.createAccount'),
                continueArrow(context),
                enabled: widget.reset || !_confirmMismatch)),
        const SizedBox(height: 4),
        TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text(tr('common.cancel'))),
        if (!widget.reset) ...[
          const SizedBox(height: 14),
          _SignupOptions(onPhone: submit),
        ],
      ]);

  Widget _otpStep() => Column(key: const ValueKey('otp'), children: [
        FadeSlideIn(
            child: Floating(
                amplitude: 5,
                child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                            colors: [Color(0xFF19C5F3), Color(0xFF0061E9)])),
                    child: Icon(
                        success
                            ? Icons.verified_rounded
                            : Icons.mark_chat_read_rounded,
                        color: Colors.white,
                        size: 32)))),
        const SizedBox(height: 10),
        FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: _title(
                success ? tr('signup.confirmed') : tr('signup.enterCode'),
                success
                    ? tr('signup.preparing')
                    : tr('signup.codeSentTo', vars: {'phone': phone.text}))),
        if (AppConfig.isDemo && !success)
          Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(tr('signup.demoOnly'),
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF4B5870)))),
        Stack(alignment: Alignment.center, children: [
          OtpBoxes(
              controller: code,
              errorTick: errorTick,
              success: success,
              enabled: !busy && !success,
              onCompleted: (_) => Future<void>.delayed(
                  const Duration(milliseconds: 350), submit)),
          if (success) const ConfettiBurst(size: 260),
        ]),
        const SizedBox(height: 14),
        if (!success)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    value: _left / 180,
                    strokeWidth: 3,
                    color: const Color(0xFF0061E9),
                    backgroundColor: const Color(0xFFDCE8FF))),
            const SizedBox(width: 10),
            _left > 0
                ? Flexible(
                    child: Text(
                        tr('signup.resendIn', vars: {
                          'time':
                              '${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}'
                        }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF4B5870))))
                : Flexible(
                    child: TextButton(
                        onPressed: resend,
                        child: Text(tr('signup.resendNow')))),
          ]),
        const SizedBox(height: 10),
        if (!success)
          _gradientButton(tr('signup.confirmSave'), Icons.check_rounded),
        if (!success)
          TextButton(
              onPressed: busy
                  ? null
                  : () => setState(() {
                        sent = false;
                        error = null;
                        code.clear();
                        _timer?.cancel();
                      }),
              child: Text(tr('signup.editDetails'))),
      ]);

  /// One line, one box: the terms are agreed to here, and read from here.
  Widget _termsRow() {
    return Row(
      children: [
        SizedBox(
          width: 26,
          height: 26,
          child: Checkbox(
            value: accepted,
            onChanged: busy
                ? null
                : (value) => setState(() => accepted = value == true),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
            ),
            side: const BorderSide(color: Color(0xFFC9D6EC), width: 1.6),
            activeColor: const Color(0xFF0061E9),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                tr('signup.iAgree'),
                style: const TextStyle(fontSize: 12, color: Color(0xFF4B5870)),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LegalPage(doc: termsFor(legalLang())),
                  ),
                ),
                child: Text(
                  tr('account.terms'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0061E9),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(TextEditingController c, String hint, IconData icon,
          {TextInputType? keyboard,
          bool secret = false,
          ValueChanged<String>? onChanged}) =>
      SizedBox(
          height: 48,
          child: TextField(
              controller: c,
              onChanged: onChanged,
              obscureText: secret && _hidden,
              keyboardType: keyboard ??
                  (secret ? TextInputType.visiblePassword : TextInputType.text),
              decoration: InputDecoration(
                  labelText: hint,
                  labelStyle:
                      const TextStyle(fontSize: 14, color: Color(0xFF5D6677)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  filled: true,
                  fillColor: const Color(0xFFEAF0FF),
                  prefixIcon:
                      Icon(icon, size: 22, color: const Color(0xFF162E4A)),
                  suffixIcon: secret
                      ? IconButton(
                          onPressed: () => setState(() => _hidden = !_hidden),
                          icon: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 20, color: const Color(0xFF687280)))
                      : null,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: Color(0xFFB1B9CB))),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: Color(0xFFB1B9CB))),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: const BorderSide(color: Color(0xFF0061E9), width: 2)))));

  /// True while the confirmation box says something different from the
  /// password. Empty boxes are not a mismatch: the button stays on until he
  /// starts typing, and submit() refuses it either way.
  bool get _confirmMismatch =>
      !widget.reset &&
      confirm.text.isNotEmpty &&
      confirm.text != password.text;

  Widget _gradientButton(String label, IconData icon,
          {bool enabled = true}) =>
      Pressable(
      onTap: busy || !enabled ? null : submit,
      child: Container(
          height: 48,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: busy || !enabled
                      ? const [Color(0xFF9DB6D8), Color(0xFF7C94B8)]
                      : const [
                          Color(0xFF19C5F3),
                          Color(0xFF0061E9),
                          Color(0xFF002A96)
                        ]),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x33005ED5),
                    blurRadius: 12,
                    offset: Offset(0, 5))
              ]),
          child: Center(
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900))),
            const SizedBox(width: 10),
            CircleAvatar(
                radius: 14,
                backgroundColor: Colors.white,
                child: Icon(icon, color: const Color(0xFF0055BB), size: 21))
          ]))));
}

/// The sign-in routes under the form: three equal, full-width pill buttons in
/// the same shape, one per route. The phone route is the live one; the other
/// two answer with a single line on screen until their accounts are wired up.
class _SignupOptions extends StatelessWidget {
  const _SignupOptions({required this.onPhone});

  final VoidCallback onPhone;

  void _say(BuildContext context, String message, {String? detail}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF162E4A),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
            // The provider's own words and a short code, so a screenshot says
            // which failure it was instead of only the sentence.
            if ((detail ?? '').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: SelectableText(
                  detail!,
                  style: const TextStyle(
                      color: Color(0xFFBFD3EC), fontSize: 9.5, height: 1.3),
                ),
              ),
          ],
        ),
      ));
  }

  void _notReady(BuildContext context, String provider) => _say(
      context, tr('signup.providerNotReady', vars: {'provider': provider}));

  /// Google or Facebook. The screen was built before the shop may have
  /// switched the provider on, so the project is read again here: a stale
  /// screen must never tell the customer his sign-in is unavailable.
  Future<void> _social(BuildContext context, String provider) async {
    final providers = await SocialAuthService.instance.enabledProviders();
    if (!context.mounted) return;
    // Null is "the project could not be asked", which is not the same as "the
    // provider is off": let the server answer rather than turning him away.
    if (providers != null && !providers.contains(provider)) {
      _notReady(context, tr('provider.$provider'));
      return;
    }
    final launched = await SocialAuthService.instance.start(provider);
    if (!context.mounted) return;
    if (!launched) {
      // Closing the sheet himself is not a failure.
      if (!SocialAuthService.instance.wasCancelled) {
        _say(context,
            SocialAuthService.instance.lastError ?? tr('auth.socialFailed'),
            detail: SocialAuthService.instance.lastTrace);
      }
      return;
    }
    // The browser is up and the customer comes back through the deep link.
    // Step back so the sign-in screen behind this dialog finishes the sign-in.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PillButton(
          label: tr('signup.continuePhone'),
          leading: const _PhoneMark(),
          onTap: onPhone,
        ),
        const SizedBox(height: 10),
        _PillButton(
          label: tr('signup.continueGoogle'),
          leading: const _GoogleMark(),
          onTap: () => _social(context, 'google'),
        ),
        const SizedBox(height: 10),
        _PillButton(
          label: tr('signup.continueFacebook'),
          leading: const SizedBox(
            width: 20,
            height: 20,
            child: Icon(Icons.facebook_rounded,
                size: 20, color: Color(0xFF1877F2)),
          ),
          onTap: () => _social(context, 'facebook'),
        ),
      ],
    );
  }
}

/// One outlined pill: thin grey outline, white fill, mark then label.
class _PillButton extends StatelessWidget {
  const _PillButton(
      {required this.label, required this.leading, required this.onTap});

  final String label;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFFCBD5E4), width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF162E4A)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The handset, sized to the same optical box as the Google and Facebook
/// marks so the three pills carry marks of one weight.
class _PhoneMark extends StatelessWidget {
  const _PhoneMark();

  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 20,
        height: 20,
        child: Icon(Icons.phone_rounded, size: 20, color: Color(0xFF162E4A)),
      );
}

/// The four-colour Google G, drawn so it needs no asset.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) => const SizedBox(
        width: 20,
        height: 20,
        child: CustomPaint(painter: _GooglePainter()),
      );
}

class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * .46;
    final rect = Rect.fromCircle(center: c, radius: r);
    const stroke = 4.0;
    final deg = math.pi / 180;

    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawArc(
        rect, -140 * deg, 100 * deg, false, arc(const Color(0xFFEA4335)));
    canvas.drawArc(
        rect, 140 * deg, 60 * deg, false, arc(const Color(0xFFFBBC05)));
    canvas.drawArc(
        rect, 52 * deg, 88 * deg, false, arc(const Color(0xFF34A853)));
    canvas.drawArc(
        rect, -40 * deg, 92 * deg, false, arc(const Color(0xFF4285F4)));
    canvas.drawRect(
      Rect.fromLTWH(c.dx - 0.5, c.dy - stroke / 2, r + 0.5, stroke),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_GooglePainter old) => false;
}
