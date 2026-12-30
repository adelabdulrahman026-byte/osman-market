import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'motion.dart';

/// The sign-in screen the merchant and delivery apps share.
///
/// The layout is the one the store approved: the role's scene as artwork at
/// the top, fading into white, the greeting, one line under it, the two fields
/// and one blue button. Only the words and the scene differ between the two
/// apps; a rider can open an account from here, a merchant account is opened
/// by the store.
class StaffSignIn extends StatelessWidget {
  const StaffSignIn({
    super.key,
    required this.driver,
    required this.identity,
    required this.password,
    required this.hidden,
    required this.busy,
    required this.onToggleHidden,
    required this.onSubmit,
    this.error,
    this.errorDetail,
    this.pushWarning,
    this.onSignUp,
    this.onDemo,
  });

  final bool driver;
  final TextEditingController identity;
  final TextEditingController password;
  final bool hidden;
  final bool busy;
  final VoidCallback onToggleHidden;
  final VoidCallback onSubmit;
  final String? error;
  final String? errorDetail;
  final String? pushWarning;

  /// Riders apply from here. A merchant account is opened by the store, so the
  /// merchant app passes null and the link is not drawn.
  final VoidCallback? onSignUp;
  final VoidCallback? onDemo;

  static const _navy = Color(0xFF0B2A5B);
  static const _button = Color(0xFF11307C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(builder: (context, size) {
          final width = size.maxWidth > 520 ? 520.0 : size.maxWidth;
          final pad = width < 360 ? 20.0 : 28.0;
          // The scene takes the top of the screen; the words and fields take
          // the rest, so nothing scrolls on a normal phone.
          final heroHeight = (size.maxHeight * (driver ? .50 : .44))
              .clamp(180.0, 460.0);
          return Center(
            child: SizedBox(
              width: width,
              height: size.maxHeight,
              child: Column(
                children: [
                  _Hero(driver: driver, width: width, height: heroHeight),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(pad, 4, pad, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            driver ? 'أهلاً يا كابتن' : 'أهلاً يا تاجر',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: _navy,
                                height: 1.15),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            driver
                                ? 'سجّل دخولك وتشوف الطلبات اللي مستنياك'
                                : 'سجّل دخولك وتابع طلبات متجرك',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 13.5,
                                color: Color(0xFF7C879B),
                                height: 1.5),
                          ),
                          const SizedBox(height: 20),
                          _field(
                            controller: identity,
                            hint: 'رقم الموبايل أو الإيميل',
                            icon: Icons.phone_iphone_rounded,
                            keyboard: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),
                          _field(
                            controller: password,
                            hint: 'كلمة السر',
                            icon: Icons.lock_outline_rounded,
                            secret: true,
                            onSubmitted: (_) => onSubmit(),
                          ),
                          if (error != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Color(0xFFDC2626),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ),
                          if ((errorDetail ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: SelectableText(errorDetail!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Color(0xFF7A8494),
                                      fontSize: 9.5,
                                      height: 1.4)),
                            ),
                          const SizedBox(height: 18),
                          _primary(),
                          if (pushWarning != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                    color: kAmber.withValues(alpha: .12),
                                    borderRadius: BorderRadius.circular(14)),
                                child: Row(children: [
                                  const Icon(Icons.notifications_off_outlined,
                                      color: kAmber, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                        'الإشعارات مش متفعّلة على الجهاز ده، فممكن يوصلك طلب من غير تنبيه.\n$pushWarning',
                                        style: const TextStyle(
                                            color: kInk, fontSize: 11.5)),
                                  ),
                                ]),
                              ),
                            ),
                          if (onSignUp != null) ...[
                            const SizedBox(height: 6),
                            TextButton(
                              onPressed: busy ? null : onSignUp,
                              child: const Text('إنشاء حساب',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ],
                          if (onDemo != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: TextButton.icon(
                                  onPressed: busy ? null : onDemo,
                                  icon: const Icon(Icons.bolt_rounded),
                                  label: const Text('دخول سريع للتجربة')),
                            ),
                          const SizedBox(height: 14),
                          Text(
                            driver
                                ? 'عثمان ماركت • المندوب'
                                : 'عثمان ماركت • التاجر',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Color(0xFF9AA4B6), fontSize: 11.5),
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

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool secret = false,
    TextInputType? keyboard,
    ValueChanged<String>? onSubmitted,
  }) =>
      SizedBox(
        height: 56,
        child: TextField(
          controller: controller,
          obscureText: secret && hidden,
          keyboardType: keyboard ??
              (secret ? TextInputType.visiblePassword : TextInputType.text),
          onSubmitted: onSubmitted,
          textInputAction:
              secret ? TextInputAction.done : TextInputAction.next,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF8A94A6)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            filled: true,
            fillColor: const Color(0xFFF3F6FC),
            prefixIcon: Icon(icon, size: 21, color: const Color(0xFF46536B)),
            suffixIcon: secret
                ? IconButton(
                    onPressed: onToggleHidden,
                    icon: Icon(
                        hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: const Color(0xFF8A94A6)))
                : null,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _button, width: 1.6)),
          ),
        ),
      );

  Widget _primary() => Pressable(
        onTap: busy ? null : onSubmit,
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: busy ? const Color(0xFF9DB6D8) : _button,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: _button.withValues(alpha: .22),
                  blurRadius: 14,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: Colors.white))
              : const Text('دخول',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900)),
        ),
      );
}

/// The role's scene, filling the top of the screen and fading into the white
/// the fields sit on.
class _Hero extends StatelessWidget {
  const _Hero(
      {required this.driver, required this.width, required this.height});
  final bool driver;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(
            driver
                ? 'assets/delivery_login_hero.png'
                : 'assets/merchant_login_hero.png',
            fit: BoxFit.cover,
            alignment: driver ? const Alignment(0, -.12) : Alignment.topCenter,
          ),
          // The scene dissolves into the page instead of ending on a hard edge.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [.62, .9, 1],
                  colors: [
                    Color(0x00FFFFFF),
                    Color(0xCCFFFFFF),
                    Color(0xFFFFFFFF)
                  ]),
            ),
          ),
        ]),
      );
}
