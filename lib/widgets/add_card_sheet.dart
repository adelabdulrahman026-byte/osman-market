import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/card_gateway.dart';
import '../state/app_scope.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import 'othman_logo.dart';
import '../core/theme.dart';
import 'ui.dart';

/// The sheet that collects a card and hands it to [saveCardForLater].
///
/// The digits live in this widget's controllers and nowhere else: they are not
/// written to a file, to the app's storage, or to the shop's database. When the
/// sheet closes the controllers are disposed and the digits are gone.
class AddCardSheet extends StatefulWidget {
  const AddCardSheet({
    super.key,
    this.payAmount,
    this.includesDelivery = false,
  });

  /// When the sheet is the last step of a payment, the button says what is
  /// being paid. Null on the Osman Pay screen, where the button saves.
  final num? payAmount;
  final bool includesDelivery;

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet>
    with SingleTickerProviderStateMixin {
  final _number = TextEditingController();
  final _holder = TextEditingController();
  final _month = TextEditingController();
  final _year = TextEditingController();
  final _cvv = TextEditingController();

  final _numberFocus = FocusNode();
  final _holderFocus = FocusNode();
  final _monthFocus = FocusNode();
  final _yearFocus = FocusNode();
  final _cvvFocus = FocusNode();

  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  String? _error;
  String? _notice;
  bool _busy = false;

  bool get _showingBack => _flip.value >= 0.5;

  @override
  void initState() {
    super.initState();
    // The card turns its back exactly when the customer is typing the CVV, and
    // turns back the moment they leave that field.
    _cvvFocus.addListener(() {
      if (_cvvFocus.hasFocus) {
        _flip.forward();
      } else {
        _flip.reverse();
      }
      setState(() {});
    });
    for (final field in [_number, _holder, _month, _year]) {
      field.addListener(() => setState(() {}));
    }
    _cvv.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    // The digits die here, by design.
    _number.dispose();
    _holder.dispose();
    _month.dispose();
    _year.dispose();
    _cvv.dispose();
    _numberFocus.dispose();
    _holderFocus.dispose();
    _monthFocus.dispose();
    _yearFocus.dispose();
    _cvvFocus.dispose();
    _flip.dispose();
    super.dispose();
  }

  void _clearDigits() {
    _number.clear();
    _cvv.clear();
  }

  Future<void> _save() async {
    final digits = digitsOnly(_number.text);
    final month = _month.text.trim();
    final year = _year.text.trim();
    final cvv = digitsOnly(_cvv.text, max: 4);
    final holder = _holder.text.trim();

    String? problem;
    if (!isPlausibleCardNumber(digits)) {
      problem = 'رقم الكارت مش مظبوط — راجع الأرقام اللي كتبتها.';
    } else if (holder.length < 3) {
      problem = 'اكتب اسم صاحب الكارت زي ما هو مطبوع عليه.';
    } else if (!isLiveExpiry(month, year)) {
      problem = 'تاريخ الانتهاء مش صح أو الكارت منتهي.';
    } else if (cvv.length < 3) {
      problem = 'الـCVV تلات أو أربع أرقام اللي على ضهر الكارت.';
    }
    if (problem != null) {
      setState(() {
        _error = problem;
        _notice = null;
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final fee = feeAmount;
    final result = await saveCardForLater(
      CardDetails(
        number: digits,
        holder: holder,
        month: month,
        year: year,
        cvv: cvv,
      ),
      notConnectedMessage: fee == null
          ? 'الحفظ هيتفعّل أول ما نربط بوابة الدفع. الكارت اللي كتبته مش بيتحفظ ومش بيتبعت لحد دلوقتي.'
          : 'الحفظ هيتفعّل أول ما نربط بوابة الدفع. الكارت اللي كتبته مش بيتحفظ '
              'ومش بيتبعت لحد دلوقتي، ورسوم حفظ الكارت (${egpAr(fee)}) مش هتتحصل.',
      failedMessage: fee == null
          ? 'البوابة رفضت الكارت. راجع البيانات وجرّب تاني.'
          : 'البوابة رفضت الكارت، فمفيش كارت اتحفظ ورسوم الحفظ (${egpAr(fee)}) مش هتتحصل. راجع البيانات وجرّب تاني.',
      fee: fee == null ? null : CardSaveFee(fee),
    );
    if (!mounted) return;
    // Whatever the answer, the digits are cleared at once: there is no reason
    // to keep them on screen after the attempt.
    _clearDigits();
    setState(() {
      _busy = false;
      _notice = result.message;
      _error = null;
    });
  }

  String get _buttonLabel {
    final amount = widget.payAmount;
    if (amount == null) return 'حفظ الكارت';
    return 'ادفع ${egpAr(amount)}';
  }

  /// What the shop charges to keep a card, in its own words: an amount or a
  /// percentage, whichever the shop chose. Null when there is no such charge
  /// or when the sheet is shown outside the app's state.
  double? get feeAmount {
    final fee =
        context.getInheritedWidgetOfExactType<AppScope>()?.notifier?.cardSaveFee;
    if (fee == null) return null;
    // A save has no amount for a percentage to take a share of, so the shop
    // sets this one as an amount; anything else is read as an amount too.
    return fee.value;
  }

  String? get feeLine {
    final amount = feeAmount;
    return amount == null ? null : egpAr(amount);
  }

  @override
  Widget build(BuildContext context) {
    final digits = digitsOnly(_number.text);
    final brand = cardNetworkOf(digits);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: kLine,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'إضافة كارت',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 14),
              _FlippingCard(
                animation: _flip,
                digits: digits,
                holder: _holder.text,
                month: _month.text,
                year: _year.text,
                cvv: _cvv.text,
                brand: brand,
                onFlip: () {
                  if (_showingBack) {
                    _flip.reverse();
                  } else {
                    _flip.forward();
                  }
                  setState(() {});
                },
              ),
              const SizedBox(height: 16),
              _CardField(
                label: 'رقم الكارت',
                controller: _number,
                focus: _numberFocus,
                hint: '0000 0000 0000 0000',
                keyboard: TextInputType.number,
                trailing: _BrandMark(brand: brand, small: true),
                onChanged: (value) {
                  final only = digitsOnly(value);
                  final formatted = formatCardNumber(only);
                  if (formatted != _number.text) {
                    _number.value = TextEditingValue(
                      text: formatted,
                      selection:
                          TextSelection.collapsed(offset: formatted.length),
                    );
                  }
                },
              ),
              const SizedBox(height: 8),
              _CardField(
                label: 'اسم صاحب الكارت',
                controller: _holder,
                focus: _holderFocus,
                hint: 'زي ما هو مطبوع على الكارت',
                keyboard: TextInputType.name,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _CardField(
                      label: 'CVV',
                      controller: _cvv,
                      focus: _cvvFocus,
                      hint: '123',
                      keyboard: TextInputType.number,
                      digitsOnly: true,
                      maxLength: 4,
                      obscure: true,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CardField(
                      label: 'سنة',
                      controller: _year,
                      focus: _yearFocus,
                      hint: 'YY',
                      keyboard: TextInputType.number,
                      digitsOnly: true,
                      maxLength: 4,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _CardField(
                      label: 'شهر',
                      controller: _month,
                      focus: _monthFocus,
                      hint: 'MM',
                      keyboard: TextInputType.number,
                      digitsOnly: true,
                      maxLength: 2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _SecurityNote(),
              if (_error != null) ...[
                const SizedBox(height: 10),
                _Notice(
                    text: _error!,
                    color: kRose,
                    icon: Icons.error_outline_rounded),
              ],
              if (_notice != null) ...[
                const SizedBox(height: 10),
                _Notice(
                  text: _notice!,
                  color: kBlue,
                  icon: Icons.info_outline_rounded,
                ),
              ],
              if (widget.payAmount != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: kBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          egpAr(widget.payAmount!),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'الإجمالي',
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: kInk),
                          ),
                          if (widget.includesDelivery)
                            const Text(
                              'شامل التوصيل',
                              style:
                                  TextStyle(fontSize: 10.5, color: kMuted),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              if (feeLine != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: kBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          feeLine!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                      ),
                      const Text(
                        'رسوم حفظ الكارت',
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: kMuted),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              PrimaryButton(
                label: _busy ? '...' : _buttonLabel,
                onTap: _busy ? null : _save,
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────  The card itself  ─────────────────────────

/// The card the customer is filling in, drawn on both sides and turned over
/// with an animation. Its front reads what has been typed so far.
class _FlippingCard extends StatelessWidget {
  const _FlippingCard({
    required this.animation,
    required this.digits,
    required this.holder,
    required this.month,
    required this.year,
    required this.cvv,
    required this.brand,
    required this.onFlip,
  });

  final Animation<double> animation;
  final String digits;
  final String holder;
  final String month;
  final String year;
  final String cvv;
  final String brand;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.72,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final value = animation.value;
          final angle = value * math.pi;
          final showBack = value >= 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: showBack
                // The back is turned the other way round so its text is not
                // mirrored when the card has finished turning.
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _CardBack(cvv: cvv, onFlip: onFlip),
                  )
                : _CardFront(
                    digits: digits,
                    holder: holder,
                    month: month,
                    year: year,
                    brand: brand,
                    onFlip: onFlip,
                  ),
          );
        },
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({
    required this.digits,
    required this.holder,
    required this.month,
    required this.year,
    required this.brand,
    required this.onFlip,
  });

  final String digits;
  final String holder;
  final String month;
  final String year;
  final String brand;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    // The face is read left to right, like the plastic in the customer's hand,
    // even when the app around it is Arabic.
    final shown = digits.padRight(16, '\u2022');
    final grouped = formatCardNumber(shown);
    final expiry = (month.isEmpty && year.isEmpty)
        ? '\u2022\u2022/\u2022\u2022'
        : '${month.isEmpty ? '\u2022\u2022' : month.padLeft(2, '0')}/'
            '${year.isEmpty ? '\u2022\u2022' : (year.length > 2 ? year.substring(year.length - 2) : year.padLeft(2, '0'))}';
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF14337E), Color(0xFF2E63E0)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF14337E).withValues(alpha: .28),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final h = box.maxHeight;
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _CardWaves())),
                // Uncle Osman stands on the right, cut by the card's edge the
                // way the character is printed on the reference.
                Positioned(
                  right: w * 0.02,
                  bottom: -h * 0.12,
                  height: h * 1.0,
                  child: GestureDetector(
                    onTap: onFlip,
                    child: Image.asset(
                      'assets/demo/osman_character.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 26,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFF6D365), Color(0xFFD9A93B)],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.wifi_rounded,
                              color: Colors.white70, size: 20),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        width: w * 0.62,
                        child: Text(
                          grouped,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 17,
                            letterSpacing: 1.3,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: w * 0.62,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('\u0635\u0627\u0644\u062d \u062d\u062a\u0649',
                                    style: TextStyle(
                                        fontSize: 8.5, color: Colors.white70)),
                                Text(expiry,
                                    style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white)),
                                const SizedBox(height: 3),
                                SizedBox(
                                  width: 170,
                                  child: Text(
                                    holder.isEmpty
                                        ? '\u0627\u0633\u0645 \u0635\u0627\u062d\u0628 \u0627\u0644\u0643\u0627\u0631\u062a'
                                        : holder,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: holder.isEmpty
                                          ? Colors.white54
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 14,
                  bottom: 11,
                  child: _BrandMark(brand: brand, onDark: true),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The faint light band that sweeps across the card's blue.
class _CardWaves extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.5
      ..color = Colors.white.withValues(alpha: .055);
    canvas.drawArc(
      Rect.fromCircle(
          center: Offset(size.width * 0.15, size.height * 0.95),
          radius: size.height * 0.95),
      -1.5,
      1.15,
      false,
      paint,
    );
    final thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.16
      ..color = Colors.white.withValues(alpha: .045);
    canvas.drawArc(
      Rect.fromCircle(
          center: Offset(size.width * 0.05, size.height * 1.1),
          radius: size.height * 0.9),
      -1.45,
      1.0,
      false,
      thin,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.cvv, required this.onFlip});

  final String cvv;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF14337E), Color(0xFF2E63E0)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 26),
          Container(height: 40, color: const Color(0xFF0B1B33)),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Container(
                  width: 92,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    cvv.isEmpty ? '•••' : cvv,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text('CVV',
                    style: TextStyle(fontSize: 11, color: Colors.white70)),
                const Spacer(),
                GestureDetector(
                  onTap: onFlip,
                  child: const Icon(Icons.autorenew_rounded,
                      color: Colors.white70, size: 20),
                ),
              ],
            ),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 0, 22, 18),
            child: Text(
              'عثمان ماركت • Alexandria',
              style: TextStyle(fontSize: 10, color: Colors.white54),
            ),
          ),
        ],
      ),
    );
  }
}

/// Visa, MasterCard or meeza, drawn from type so no artwork is shipped.
class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.brand, this.small = false, this.onDark = false});

  final String brand;
  final bool small;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (brand.isEmpty) {
      return Icon(Icons.credit_card_rounded,
          size: small ? 20 : 26,
          color: onDark ? Colors.white70 : kMuted);
    }
    if (brand == 'mastercard') {
      return SizedBox(
        width: small ? 34 : 44,
        height: small ? 20 : 26,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: small ? 10 : 14,
              child: _dot(const Color(0xFFEB001B), small ? 18 : 24),
            ),
            Positioned(
              left: small ? 10 : 14,
              child: _dot(const Color(0xFFF79E1B), small ? 18 : 24),
            ),
          ],
        ),
      );
    }
    if (brand == 'meeza') {
      return Text(
        'meeza',
        style: TextStyle(
          fontSize: small ? 13 : 16,
          fontWeight: FontWeight.w900,
          color: onDark ? Colors.white : const Color(0xFF6B2C91),
          fontStyle: FontStyle.italic,
        ),
      );
    }
    return Text(
      'VISA',
      style: TextStyle(
        fontSize: small ? 13 : 17,
        fontWeight: FontWeight.w900,
        letterSpacing: 1,
        fontStyle: FontStyle.italic,
        color: onDark ? Colors.white : const Color(0xFF1A1F71),
      ),
    );
  }

  Widget _dot(Color color, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

// ─────────────────────────  The fields  ─────────────────────────

class _CardField extends StatelessWidget {
  const _CardField({
    required this.label,
    required this.controller,
    required this.hint,
    this.focus,
    this.keyboard,
    this.digitsOnly = false,
    this.maxLength,
    this.obscure = false,
    this.trailing,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final FocusNode? focus;
  final TextInputType? keyboard;
  final bool digitsOnly;
  final int? maxLength;
  final bool obscure;
  final Widget? trailing;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLine),
      ),
      child: Row(
        children: [
          if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              keyboardType: keyboard,
              obscureText: obscure,
              onChanged: onChanged,
              // The card is read left to right, so the value is too, even
              // inside an RTL app: digits must not come out reversed.
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              inputFormatters: [
                if (digitsOnly) FilteringTextInputFormatter.digitsOnly,
                if (maxLength != null)
                  LengthLimitingTextInputFormatter(maxLength),
              ],
              style: const TextStyle(
                  fontSize: 14.5, fontWeight: FontWeight.w800, color: kInk),
              decoration: InputDecoration(
                labelText: label,
                hintText: hint,
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                labelStyle: const TextStyle(fontSize: 11.5, color: kMuted),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SecurityNote extends StatelessWidget {
  const _SecurityNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCFE2FF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_rounded, size: 18, color: Color(0xFF1BA24B)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'بياناتك مشفرة وآمنة. مش بتمر على أي حد من فريق عثمان ماركت، '
              'ومحدش مننا هيكلمك ويطلب منك رقم الكارت.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.6,
                fontWeight: FontWeight.w700,
                color: kInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color, required this.icon});

  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: .30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.55,
                fontWeight: FontWeight.w700,
                color: kInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
