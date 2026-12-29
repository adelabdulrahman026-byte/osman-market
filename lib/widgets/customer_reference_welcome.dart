import 'package:flutter/material.dart';

import '../core/l10n.dart';
import 'motion.dart';

/// Native controls over the supplied artwork. Authentication is wired separately.
class CustomerReferenceWelcome extends StatefulWidget {
  const CustomerReferenceWelcome(
      {super.key,
      required this.onContinue,
      this.onDemo,
      this.onSignup,
      this.onForgot,
      this.onBiometric,
      this.onGoogle,
      this.onFacebook,
      this.phoneController,
      this.passwordController,
      this.onRememberChanged,
      this.loading = false,
      this.error});
  final VoidCallback onContinue;
  final VoidCallback? onDemo, onSignup, onForgot, onBiometric, onGoogle,
      onFacebook;
  final TextEditingController? phoneController, passwordController;
  final ValueChanged<bool>? onRememberChanged;
  final bool loading;
  final String? error;
  @override
  State<CustomerReferenceWelcome> createState() =>
      _CustomerReferenceWelcomeState();
}

class _CustomerReferenceWelcomeState extends State<CustomerReferenceWelcome> {
  bool _hidden = true, _remember = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFFF5F8FF),
        body: SafeArea(
          child: LayoutBuilder(builder: (context, size) {
            final width = size.maxWidth > 520 ? 520.0 : size.maxWidth;
            return SingleChildScrollView(
                child: Center(
                    child: SizedBox(
              width: width,
              child: ColoredBox(
                  color: const Color(0xFFF5F8FF),
                  child: Column(children: [
                    // The artwork carries the shop name, so it keeps its own
                    // aspect ratio: cover used to cut «عثمان ماركت» in half.
                    SlowZoom(
                        child: Image.asset('assets/customer_login_hero.jpg',
                            width: width,
                            height: width * .765,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter)),
                    Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: width < 360 ? 22 : 42),
                        child: Column(children: [
                          FadeSlideIn(
                              delay: const Duration(milliseconds: 150),
                              child: _field(tr('auth.phoneNumber'),
                                  Icons.phone_android_rounded, false)),
                          SizedBox(height: 10),
                          FadeSlideIn(
                              delay: const Duration(milliseconds: 250),
                              child: _field(tr('signup.password'),
                                  Icons.lock_outline_rounded, true)),
                          Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  SizedBox(
                                      width: 26,
                                      child: Checkbox(
                                          value: _remember,
                                          activeColor: const Color(0xFF0053B5),
                                          onChanged: (v) {
                                            setState(
                                                () => _remember = v ?? false);
                                            widget.onRememberChanged
                                                ?.call(_remember);
                                          })),
                                  Text(tr('login.remember'),
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF162E4A),
                                          fontWeight: FontWeight.bold))
                                ]),
                                TextButton(
                                    onPressed:
                                        widget.onForgot ?? widget.onContinue,
                                    child: Text(tr('login.forgot'),
                                        style: TextStyle(
                                            decoration:
                                                TextDecoration.underline,
                                            fontSize: 10))),
                              ]),
                          Container(
                              height: 48,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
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
                              child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                      borderRadius: BorderRadius.circular(28),
                                      onTap: widget.loading
                                          ? null
                                          : widget.onContinue,
                                      child: Center(
                                          child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(tr('login.signIn'),
                                                        style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 21,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w900)),
                                                    SizedBox(width: 14),
                                                    CircleAvatar(
                                                        radius: 15,
                                                        backgroundColor: Colors
                                                            .white,
                                                        child: Icon(
                                                            continueArrow(
                                                                context),
                                                            color: const Color(
                                                                0xFF0055BB),
                                                            size: 23))
                                                  ])))))),
                          const SizedBox(height: 13),
                          SizedBox(
                              height: 43,
                              width: double.infinity,
                              child: OutlinedButton(
                                  onPressed:
                                      widget.onSignup ?? widget.onContinue,
                                  style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: Color(0xFF17527F)),
                                      shape: const StadiumBorder()),
                                  child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(tr('login.createAccount'),
                                                style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w900,
                                                    color: Color(0xFF002664))),
                                            SizedBox(width: 10),
                                            Icon(Icons.person_add_alt_outlined,
                                                color: Color(0xFF002664),
                                                size: 25)
                                          ])))),
                        ])),
                    // The two providers, on the sign-in screen itself: a
                    // customer who has a Google or Facebook account should not
                    // have to walk into «إنشاء حساب» to find them.
                    if (widget.onGoogle != null || widget.onFacebook != null) ...[
                      const SizedBox(height: 4),
                      Row(children: [
                        Expanded(
                          child: _SocialPill(
                            label: tr('provider.google'),
                            icon: Icons.g_mobiledata_rounded,
                            color: const Color(0xFFDB4437),
                            onTap: widget.onGoogle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SocialPill(
                            label: tr('provider.facebook'),
                            icon: Icons.facebook_rounded,
                            color: const Color(0xFF1877F2),
                            onTap: widget.onFacebook,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 6),
                    ],
                    if (widget.onBiometric != null)
                      TextButton.icon(
                          onPressed: widget.onBiometric,
                          icon: Icon(Icons.fingerprint),
                          label: Text(tr('login.biometric'))),
                    if (widget.loading) const LinearProgressIndicator(),
                    if (widget.error != null)
                      Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(widget.error!,
                              style: const TextStyle(color: Colors.red))),
                    SizedBox(height: 10),
                    if (widget.onDemo != null)
                      TextButton(
                          onPressed: widget.onDemo,
                          style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF0053B5),
                              minimumSize: const Size(160, 40)),
                          child: Text(tr('login.quickDemo'),
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline))),
                    const SizedBox(height: 18),
                  ])),
            )));
          }),
        ));
  }

  Widget _field(String hint, IconData icon, bool password) => SizedBox(
      height: 43,
      child: TextField(
          controller:
              password ? widget.passwordController : widget.phoneController,
          obscureText: password && _hidden,
          keyboardType:
              password ? TextInputType.visiblePassword : TextInputType.phone,
          decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(fontSize: 15, color: Color(0xFF5D6677)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              filled: true,
              fillColor: const Color(0xFFEAF0FF),
              prefixIcon: Icon(icon, size: 23, color: const Color(0xFF162E4A)),
              suffixIcon: password
                  ? IconButton(
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: Icon(
                          _hidden
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 20,
                          color: const Color(0xFF687280)))
                  : null,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: Color(0xFFB1B9CB))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: Color(0xFFB1B9CB))))));
}

/// One provider, in the same outline as the screen's other buttons.
class _SocialPill extends StatelessWidget {
  const _SocialPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 43,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF17527F)),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Color(0xFF002664),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
