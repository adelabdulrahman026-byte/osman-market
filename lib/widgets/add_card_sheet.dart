import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/card_gateway.dart';
import '../core/theme.dart';
import 'ui.dart';

/// The sheet that collects a card and hands it to [saveCardForLater].
///
/// The digits live in this widget's controllers and nowhere else: they are not
/// written to a file, to the app's storage, or to the shop's database. When the
/// sheet closes the controllers are disposed and the digits are gone.
class AddCardSheet extends StatefulWidget {
  const AddCardSheet({super.key});

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  final _number = TextEditingController();
  final _holder = TextEditingController();
  final _month = TextEditingController();
  final _year = TextEditingController();
  final _cvv = TextEditingController();
  final _numberFocus = FocusNode();
  final _cvvFocus = FocusNode();

  String? _error;
  String? _notice;
  bool _busy = false;

  @override
  void dispose() {
    // The digits die here, by design.
    _number.dispose();
    _holder.dispose();
    _month.dispose();
    _year.dispose();
    _cvv.dispose();
    _numberFocus.dispose();
    _cvvFocus.dispose();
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
    final result = await saveCardForLater(
      CardDetails(
        number: digits,
        holder: holder,
        month: month,
        year: year,
        cvv: cvv,
      ),
      notConnectedMessage:
          'الحفظ هيتفعّل أول ما نربط بوابة الدفع. الكارت اللي كتبته مش بيتحفظ ومش بيتبعت لحد دلوقتي.',
      failedMessage: 'البوابة رفضت الكارت. راجع البيانات وجرّب تاني.',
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          22, 18, 22, 26 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: 'إضافة كارت',
              subtitle: 'بيانات الكارت بتروح لبوابة الدفع مباشرة، وإحنا بنحفظ '
                  'آخر ٤ أرقام ونوع الكارت والشهر والسنة بس.',
            ),
            const SizedBox(height: 14),
            _Field(
              label: 'رقم الكارت',
              hint: '0000 0000 0000 0000',
              controller: _number,
              focus: _numberFocus,
              keyboard: TextInputType.number,
              digitsOnly: true,
              maxLength: 19,
              onChanged: (value) {
                final digits = digitsOnly(value);
                final formatted = formatCardNumber(digits);
                if (formatted != _number.text) {
                  _number.value = TextEditingValue(
                    text: formatted,
                    selection: TextSelection.collapsed(offset: formatted.length),
                  );
                }
              },
            ),
            const SizedBox(height: 10),
            _Field(
              label: 'اسم صاحب الكارت',
              hint: 'زي ما هو مطبوع على الكارت',
              controller: _holder,
              keyboard: TextInputType.name,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Field(
                    label: 'الشهر',
                    hint: 'MM',
                    controller: _month,
                    keyboard: TextInputType.number,
                    digitsOnly: true,
                    maxLength: 2,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Field(
                    label: 'السنة',
                    hint: 'YY',
                    controller: _year,
                    keyboard: TextInputType.number,
                    digitsOnly: true,
                    maxLength: 4,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Field(
                    label: 'CVV',
                    hint: '123',
                    controller: _cvv,
                    focus: _cvvFocus,
                    keyboard: TextInputType.number,
                    digitsOnly: true,
                    maxLength: 4,
                    obscure: true,
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              _Notice(text: _error!, color: kRose, icon: Icons.error_outline_rounded),
            ],
            if (_notice != null) ...[
              const SizedBox(height: 10),
              _Notice(
                text: _notice!,
                color: kBlue,
                icon: Icons.info_outline_rounded,
              ),
            ],
            const SizedBox(height: 16),
            PrimaryButton(
              label: _busy ? '...' : 'حفظ الكارت',
              onTap: _busy ? null : _save,
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.controller,
    this.focus,
    this.keyboard,
    this.digitsOnly = false,
    this.maxLength,
    this.obscure = false,
    this.onChanged,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FocusNode? focus;
  final TextInputType? keyboard;
  final bool digitsOnly;
  final int? maxLength;
  final bool obscure;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focus,
      keyboardType: keyboard,
      obscureText: obscure,
      onChanged: onChanged,
      inputFormatters: [
        if (digitsOnly) FilteringTextInputFormatter.digitsOnly,
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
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
