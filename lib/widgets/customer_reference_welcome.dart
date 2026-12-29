import 'package:flutter/material.dart';

import '../core/l10n.dart';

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
      this.error,
      this.errorDetail});
  final VoidCallback onContinue;
  final VoidCallback? onDemo, onSignup, onForgot, onBiometric, onGoogle,
      onFacebook;
  final TextEditingController? phoneController, passwordController;
  final ValueChanged<bool>? onRememberChanged;
  final bool loading;
  final String? error;

  /// The provider's own words and a short code for the failure, in small
  /// print under [error], selectable so a screenshot can be read exactly.
  final String? errorDetail;
  @override
  State<CustomerReferenceWelcome> createState() =>
      _CustomerReferenceWelcomeState();
}

class _CustomerReferenceWelcomeState extends State<CustomerReferenceWelcome> {
  bool _hidden = true, _remember = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, size) {
          final width = size.maxWidth > 520 ? 520.0 : size.maxWidth;
          final pad = width < 360 ? 20.0 : 26.0;
          return Center(
            child: SizedBox(
              width: width,
              height: size.maxHeight,
              child: Column(
                children: [
                  // The artwork, whole: it is never cropped or zoomed, and it
                  // keeps the shop's own name and words as they were sent.
                  Image.asset(
                    'assets/customer_login_hero.jpg',
                    width: width,
                    fit: BoxFit.fitWidth,
                    alignment: Alignment.topCenter,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(pad, 18, pad, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            tr('login.signIn'),
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF06336F),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _field(tr('auth.phoneNumber'),
                              Icons.phone_android_rounded, false),
                          const SizedBox(height: 10),
                          _field(tr('signup.password'),
                              Icons.lock_outline_rounded, true),
                          Row(
                            children: [
                              Expanded(
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 24,
                                        child: Checkbox(
                                          value: _remember,
                                          activeColor: const Color(0xFF0053B5),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                          onChanged: (v) {
                                            setState(() => _remember = v ?? false);
                                            widget.onRememberChanged
                                                ?.call(_remember);
                                          },
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(tr('login.remember'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF162E4A),
                                                fontWeight: FontWeight.bold)),
                                      ),
                                    ]),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed:
                                    widget.onForgot ?? widget.onContinue,
                                child: Text(tr('login.forgot'),
                                    style: const TextStyle(
                                        decoration: TextDecoration.underline,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _primary(tr('login.signIn')),
                          const SizedBox(height: 20),
                          Row(children: [
                            const Expanded(
                                child: Divider(color: Color(0xFFE4EBF6))),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text('أو',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600)),
                            ),
                            const Expanded(
                                child: Divider(color: Color(0xFFE4EBF6))),
                          ]),
                          const SizedBox(height: 14),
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
                          if (widget.loading)
                            const Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: LinearProgressIndicator(minHeight: 3),
                            ),
                          if (widget.error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                widget.error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                          if ((widget.errorDetail ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: SelectableText(
                                widget.errorDetail!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Color(0xFF7A8494),
                                    fontSize: 9.5,
                                    height: 1.4),
                              ),
                            ),
                          if (widget.onBiometric != null)
                            TextButton.icon(
                              onPressed: widget.onBiometric,
                              icon: const Icon(Icons.fingerprint, size: 20),
                              label: Text(tr('login.biometric')),
                            ),
                          const SizedBox(height: 18),
                          Center(
                            child: TextButton(
                              onPressed: widget.loading
                                  ? null
                                  : (widget.onSignup ?? widget.onContinue),
                              child: Text(
                                tr('login.createAccount'),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0B5FD0),
                                ),
                              ),
                            ),
                          ),
                          // The demo door exists only in a build with no server
                          // behind it; a real shop never draws it.
                          if (widget.onDemo != null)
                            TextButton(
                              onPressed: widget.onDemo,
                              child: Text(
                                tr('login.quickDemo'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF7B879B),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _primary(String label) => SizedBox(
        height: 54,
        child: ElevatedButton(
          onPressed: widget.loading ? null : widget.onContinue,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0B5FD0),
            foregroundColor: Colors.white,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(width: 10),
              Icon(continueArrow(context), color: Colors.white, size: 22),
            ]),
          ),
        ),
      );

  Widget _field(String hint, IconData icon, bool password) => SizedBox(
      height: 48,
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
