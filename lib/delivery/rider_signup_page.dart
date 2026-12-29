import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/auth_service.dart';
import '../services/customer_password_service.dart';
import '../widgets/login_character.dart';
import '../widgets/motion.dart';

/// A rider applies for an account himself: name, mobile, password, then the
/// same WhatsApp code the customer app uses to prove the number.
///
/// The account this creates is not a working captain account on its own: the
/// store still has to approve it before he can take work, and the screen says
/// so at the end rather than letting him believe he is in.
class RiderSignupPage extends StatefulWidget {
  const RiderSignupPage({super.key});

  @override
  State<RiderSignupPage> createState() => _RiderSignupPageState();
}

class _RiderSignupPageState extends State<RiderSignupPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _code = TextEditingController();

  bool _sent = false;
  bool _busy = false;
  bool _done = false;
  bool _hidden = true;
  String? _error;

  bool get _mismatch =>
      _confirm.text.isNotEmpty && _confirm.text != _password.text;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    _code.dispose();
    super.dispose();
  }

  String _message(Object error) => error is AuthFailure
      ? error.message
      : error.toString().replaceFirst('Exception: ', '');

  Future<void> _submit() async {
    if (_busy || _done) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!_sent) {
        if (_name.text.trim().length < 3) {
          throw const AuthFailure('اكتب اسمك بالكامل');
        }
        if (_password.text.isEmpty) {
          throw const AuthFailure('اكتب كلمة المرور');
        }
        if (_confirm.text != _password.text) {
          throw const AuthFailure('كلمتا المرور مش متطابقتين');
        }
        await CustomerPasswordService.instance
            .request(_phone.text, 'signup');
        if (mounted) setState(() => _sent = true);
      } else {
        await CustomerPasswordService.instance.confirm(
          phone: _phone.text,
          purpose: 'signup',
          code: _code.text,
          password: _password.text,
          name: _name.text,
        );
        if (mounted) setState(() => _done = true);
      }
    } catch (e) {
      if (mounted) setState(() => _error = _message(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width > 520
        ? 520.0
        : MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SizedBox(
            width: width,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
              children: [
                Row(children: [
                  IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_forward_rounded)),
                  const Spacer(),
                ]),
                if (!_done) ...[
                  Center(
                      child: LoginCharacter(role: 'driver', height: 104)),
                  const SizedBox(height: 8),
                  const Text('إنشاء حساب كابتن',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF002664))),
                  const SizedBox(height: 6),
                  const Text(
                      'اكتب بياناتك، وهنبعتلك كود على واتساب، وبعدها المتجر يعتمد حسابك.',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 12.5, color: Color(0xFF6B7A93))),
                  const SizedBox(height: 18),
                  if (!_sent) ...[
                    _field(_name, 'الاسم الكامل', Icons.person_outline_rounded),
                    const SizedBox(height: 10),
                    _field(_phone, 'رقم الموبايل', Icons.phone_android_rounded,
                        keyboard: TextInputType.phone),
                    const SizedBox(height: 10),
                    _field(_password, 'كلمة المرور', Icons.lock_outline_rounded,
                        secret: true),
                    const SizedBox(height: 10),
                    _field(_confirm, 'تأكيد كلمة المرور',
                        Icons.lock_outline_rounded,
                        secret: true),
                    if (_mismatch)
                      const Padding(
                        padding: EdgeInsets.only(top: 6, right: 14),
                        child: Text('كلمتا المرور مش متطابقتين',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFDC2626))),
                      ),
                  ] else
                    _field(_code, 'كود التأكيد', Icons.sms_outlined,
                        keyboard: TextInputType.number),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Color(0xFFDC2626),
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ),
                  const SizedBox(height: 16),
                  Pressable(
                    onTap: _busy || _mismatch ? null : _submit,
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _busy || _mismatch
                            ? const Color(0xFF9DB6D8)
                            : const Color(0xFF0053B5),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Text(
                          _sent ? 'تأكيد وإنشاء الحساب' : 'أبعت كود التأكيد',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                      'بالتسجيل أنت موافق على شروط وأحكام عثمان ماركت.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kMuted, fontSize: 11)),
                ] else ...[
                  const SizedBox(height: 20),
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF12A150), size: 64),
                  const SizedBox(height: 12),
                  const Text('تم إنشاء حسابك',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF002664))),
                  const SizedBox(height: 10),
                  const Text(
                      'حسابك مستني اعتماد المتجر. أول ما يتعتمد هتقدر تدخل بنفس الرقم وكلمة المرور وتستلم طلبات.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 13, color: Color(0xFF162E4A), height: 1.7)),
                  const SizedBox(height: 20),
                  TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('رجوع لتسجيل الدخول')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint, IconData icon,
          {bool secret = false, TextInputType? keyboard}) =>
      SizedBox(
        height: 48,
        child: TextField(
          controller: controller,
          obscureText: secret && _hidden,
          keyboardType: keyboard ??
              (secret ? TextInputType.visiblePassword : TextInputType.text),
          onChanged: (_) => setState(() {}),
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
                borderSide: const BorderSide(color: Color(0xFFB1B9CB))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide:
                    const BorderSide(color: Color(0xFF0061E9), width: 2)),
          ),
        ),
      );
}
