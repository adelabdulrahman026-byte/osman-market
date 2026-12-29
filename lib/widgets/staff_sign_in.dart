import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'login_character.dart';
import 'motion.dart';

/// The sign-in screen the merchant and delivery apps share.
///
/// It is the customer app's sign-in screen, in the same order: the artwork
/// whole at the top, white under it, the heading, the two fields, one big blue
/// button, the «أو» divider and the two provider pills. What differs is only
/// what belongs to each app: the character, the words, and the line at the
/// bottom (a rider can apply; a merchant account is opened by the store).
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
  /// merchant app passes null and gets the line that says so instead.
  final VoidCallback? onSignUp;
  final VoidCallback? onDemo;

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
                  // The character, whole: never cropped and never zoomed.
                  _Hero(driver: driver, width: width),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(pad, 20, pad, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'تسجيل الدخول',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF002664)),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            driver
                                ? 'دخول الكابتن بحسابك المفعّل من المتجر'
                                : 'دخول المتجر بحسابك المفعّل من الإدارة',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12.5, color: Color(0xFF6B7A93)),
                          ),
                          const SizedBox(height: 18),
                          _field(
                            controller: identity,
                            hint: 'البريد الإلكتروني أو الموبايل',
                            icon: Icons.person_outline_rounded,
                            keyboard: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 10),
                          _field(
                            controller: password,
                            hint: 'كلمة المرور',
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
                          const SizedBox(height: 16),
                          _primary(),
                          const SizedBox(height: 18),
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
                          const SizedBox(height: 16),
                          if (onSignUp != null)
                            TextButton(
                              onPressed: busy ? null : onSignUp,
                              child: const Text('إنشاء حساب',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800)),
                            ),
                          Text(
                            onSignUp != null
                                ? 'لو لسه معندكش حساب، سجّل بياناتك والمتجر هيعتمدك قبل ما تقدر تستلم طلبات.'
                                : 'حسابات المتجر بتتفعّل من إدارة المتجر، مفيش تسجيل من هنا.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: kMuted, fontSize: 11, height: 1.6),
                          ),
                          if (onDemo != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: TextButton.icon(
                                  onPressed: busy ? null : onDemo,
                                  icon: const Icon(Icons.bolt_rounded),
                                  label: const Text('دخول سريع للتجربة')),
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
        height: 48,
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
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF5D6677)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            filled: true,
            fillColor: const Color(0xFFEAF0FF),
            prefixIcon: Icon(icon, size: 22, color: const Color(0xFF162E4A)),
            suffixIcon: secret
                ? IconButton(
                    onPressed: onToggleHidden,
                    icon: Icon(
                        hidden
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
                borderSide: const BorderSide(color: Color(0xFFB1B9CB))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide:
                    const BorderSide(color: Color(0xFF0061E9), width: 2)),
          ),
        ),
      );

  Widget _primary() => Pressable(
        onTap: busy ? null : onSubmit,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: busy ? const Color(0xFF9DB6D8) : const Color(0xFF0053B5),
            borderRadius: BorderRadius.circular(28),
          ),
          child: busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: Colors.white))
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('دخول الحساب',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900)),
                    SizedBox(width: 10),
                    Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 20),
                  ],
                ),
        ),
      );

}

/// The top band: the role's character on the shop's blue, the shop's name and
/// one line about the app. It fills the width and is never cropped.
class _Hero extends StatelessWidget {
  const _Hero({required this.driver, required this.width});
  final bool driver;
  final double width;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              colors: [kBlueDeep, kBlue],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft),
        ),
        child: Column(children: [
          LoginCharacter(role: driver ? 'driver' : 'merchant', height: 118),
          const SizedBox(height: 6),
          const Text('عثمان ماركت',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(
            driver ? 'كل توصيلة بتفرق' : 'متجرك.. كله في إيدك',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700),
          ),
        ]),
      );
}
