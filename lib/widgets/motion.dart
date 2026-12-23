import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../core/l10n.dart';
import 'package:flutter/services.dart';

/// Small motion kit used across the customer app. Everything here is plain
/// Flutter animation, no extra packages and no network.

/// Fades and slides a child in once, after an optional delay. Use [delay] to
/// stagger list items.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.offset = const Offset(0, 24),
  });
  final Widget child;
  final Duration delay, duration;
  final Offset offset;
  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _curve =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (_, child) => Opacity(
          opacity: _curve.value,
          child: Transform.translate(
              offset: widget.offset * (1 - _curve.value), child: child)));
}

/// Gentle endless float and tilt, for mascots and icons.
class Floating extends StatefulWidget {
  const Floating(
      {super.key,
      required this.child,
      this.amplitude = 7,
      this.tilt = .03,
      this.period = const Duration(milliseconds: 2600)});
  final Widget child;
  final double amplitude, tilt;
  final Duration period;
  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period)
        ..repeat(reverse: true);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect "remove animations" (also lets UI automation see a still screen).
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) {
        final t = Curves.easeInOut.transform(_c.value) * 2 - 1;
        return Transform.translate(
            offset: Offset(0, -t * widget.amplitude),
            child: Transform.rotate(angle: t * widget.tilt, child: child));
      });
}

/// Scales down while pressed and gives a light haptic tap.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedScale(
          scale: _down ? .95 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: widget.child));
}

/// Six-box one-time code entry. A hidden text field takes the keyboard input;
/// the boxes pop each digit in, glow on the active slot, shake on [errorTick]
/// changes and turn green with a check when [success] is true.
class OtpBoxes extends StatefulWidget {
  const OtpBoxes(
      {super.key,
      required this.controller,
      this.length = 6,
      this.errorTick = 0,
      this.success = false,
      this.onCompleted,
      this.enabled = true});
  final TextEditingController controller;
  final int length;
  final int errorTick;
  final bool success, enabled;
  final ValueChanged<String>? onCompleted;
  @override
  State<OtpBoxes> createState() => _OtpBoxesState();
}

class _OtpBoxesState extends State<OtpBoxes>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  final FocusNode _focus = FocusNode();
  late final AnimationController _shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 460));
  late final AnimationController _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);
  String _last = '';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_changed);
    _focus.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) _tapToType();
    });
  }

  /// Focus the field and explicitly ask the platform to show the keyboard.
  /// Some OEM keyboards (Samsung/Xiaomi) stay closed on bare requestFocus.
  void _tapToType() {
    _focus.requestFocus();
    SystemChannels.textInput.invokeMethod<void>('TextInput.show');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from WhatsApp or any pause: if the field still owns focus, make
    // sure the keyboard actually comes back up.
    if (state == AppLifecycleState.resumed &&
        widget.enabled &&
        _focus.hasFocus) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    }
  }

  void _changed() {
    final v = widget.controller.text;
    if (v.length > _last.length) HapticFeedback.lightImpact();
    if (v.length == widget.length && _last.length != widget.length) {
      widget.onCompleted?.call(v);
    }
    _last = v;
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(OtpBoxes old) {
    super.didUpdateWidget(old);
    if (old.errorTick != widget.errorTick) {
      HapticFeedback.heavyImpact();
      _shake.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect "remove animations" (also lets UI automation see a still screen).
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_changed);
    _focus.dispose();
    _shake.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    final failed = _shake.isAnimating;
    // The painted boxes are a non-interactive overlay; a real, full-size but
    // transparent TextField sits on top so every tap lands on a normal
    // editable and the keyboard always opens. The old 1px / 1%-opacity field
    // made OEM keyboards refuse to open even though focus succeeded.
    final boxes = IgnorePointer(
        child: AnimatedBuilder(
            animation: _shake,
            builder: (_, child) => Transform.translate(
                offset: Offset(
                    math.sin(_shake.value * math.pi * 6) *
                        10 *
                        (1 - _shake.value),
                    0),
                child: child),
            child: Directionality(
                textDirection: TextDirection.ltr,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < widget.length; i++)
                            _box(i, text, failed),
                        ])))));
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Stack(alignment: Alignment.center, children: [
        boxes,
        SizedBox(
            height: 58,
            width: double.infinity,
            child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                enabled: widget.enabled,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                autocorrect: false,
                enableSuggestions: false,
                showCursor: false,
                cursorColor: Colors.transparent,
                // No selection handles: a handle rendered as a blue blob at
                // the end of the typed digits over the boxes.
                enableInteractiveSelection: false,
                style: const TextStyle(color: Colors.transparent, fontSize: 20),
                // The app theme fills every TextField white; opt out
                // explicitly or the field paints a white bar over the boxes.
                decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    fillColor: Colors.transparent,
                    counterText: '',
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero),
                maxLength: widget.length,
                inputFormatters: [
                  const _OtpDigitsFormatter(),
                  LengthLimitingTextInputFormatter(widget.length),
                ])),
      ]),
      if (widget.enabled && !widget.success)
        TextButton(
            onPressed: _tapToType,
            style: TextButton.styleFrom(
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            child: Text(tr('common.keyboardHint'),
                style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF0061E9),
                    decoration: TextDecoration.underline))),
    ]);
  }

  Widget _box(int i, String text, bool failed) {
    final filled = i < text.length;
    final active = _focus.hasFocus &&
        widget.enabled &&
        !widget.success &&
        i == math.min(text.length, widget.length - 1);
    final color = widget.success
        ? const Color(0xFF16A34A)
        : failed
            ? const Color(0xFFDC2626)
            : active
                ? const Color(0xFF0061E9)
                : const Color(0xFFB1B9CB);
    return AnimatedBuilder(
        animation: _pulse,
        builder: (_, __) => AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 44,
            height: 54,
            transform: Matrix4.identity()
              ..translateByDouble(0.0, active ? -3.0 : 0.0, 0.0, 1.0),
            decoration: BoxDecoration(
                color: widget.success
                    ? const Color(0xFFE8F8EE)
                    : filled
                        ? const Color(0xFFDCE8FF)
                        : const Color(0xFFEAF0FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color, width: active ? 2.2 : 1.4),
                boxShadow: active
                    ? [
                        BoxShadow(
                            color: const Color(0xFF0061E9)
                                .withValues(alpha: .15 + .2 * _pulse.value),
                            blurRadius: 10 + 8 * _pulse.value)
                      ]
                    : const []),
            alignment: Alignment.center,
            child: widget.success
                ? TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Duration(milliseconds: 260 + i * 70),
                    curve: Curves.elasticOut,
                    builder: (_, v, __) => Transform.scale(
                        scale: v,
                        child: const Icon(Icons.check_rounded,
                            color: Color(0xFF16A34A), size: 26)))
                : filled
                    ? TweenAnimationBuilder<double>(
                        key: ValueKey('d$i${text[i]}'),
                        tween: Tween(begin: .3, end: 1),
                        duration: const Duration(milliseconds: 320),
                        curve: Curves.elasticOut,
                        builder: (_, v, __) => Transform.scale(
                            scale: v,
                            child: Text(text[i],
                                style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF002664)))))
                    : active
                        ? Container(
                            width: 2,
                            height: 24 * (.5 + .5 * _pulse.value),
                            color: const Color(0xFF0061E9))
                        : null));
  }
}

/// Accepts ASCII and Arabic-Indic digits (٠-٩ and ۰-۹), normalizes them to
/// ASCII and drops anything else. FilteringTextInputFormatter.digitsOnly
/// silently rejects Arabic keyboard digits, which read as "typing does
/// nothing" on Arabic-first devices.
class _OtpDigitsFormatter extends TextInputFormatter {
  const _OtpDigitsFormatter();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final buf = StringBuffer();
    for (final unit in newValue.text.codeUnits) {
      if (unit >= 0x30 && unit <= 0x39) {
        buf.writeCharCode(unit);
      } else if (unit >= 0x0660 && unit <= 0x0669) {
        buf.write(unit - 0x0660);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        buf.write(unit - 0x06F0);
      }
    }
    final text = buf.toString();
    return TextEditingValue(
        text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

/// Burst of confetti dots, plays once when built. Wrap a success panel.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.size = 220});
  final double size;
  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500))
    ..forward();
  final _rnd = math.Random(7);
  late final List<_Dot> _dots = List.generate(
      36,
      (_) => _Dot(
          _rnd.nextDouble() * math.pi * 2,
          .35 + _rnd.nextDouble() * .65,
          3 + _rnd.nextDouble() * 4,
          _rnd.nextInt(5)));
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
      child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) =>
                  CustomPaint(painter: _ConfettiPainter(_dots, _c.value)))));
}

class _Dot {
  _Dot(this.angle, this.speed, this.radius, this.color);
  final double angle, speed, radius;
  final int color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.dots, this.t);
  final List<_Dot> dots;
  final double t;
  static const colors = [
    Color(0xFF19C5F3),
    Color(0xFF0061E9),
    Color(0xFFFFC53D),
    Color(0xFF22C55E),
    Color(0xFFFF6B6B)
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final e = Curves.easeOutCubic.transform(t);
    for (final d in dots) {
      final dist = e * d.speed * size.width / 2 + 9 * t * t * size.width / 10;
      final p = c +
          Offset(
              math.cos(d.angle) * dist, math.sin(d.angle) * dist + 30 * t * t);
      canvas.drawCircle(p, d.radius * (1 - t * .5),
          Paint()..color = colors[d.color].withValues(alpha: 1 - t * t));
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => o.t != t;
}

/// Very slow zoom in and out, for hero artwork.
class SlowZoom extends StatefulWidget {
  const SlowZoom({super.key, required this.child, this.to = 1.07});
  final Widget child;
  final double to;
  @override
  State<SlowZoom> createState() => _SlowZoomState();
}

class _SlowZoomState extends State<SlowZoom>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 9))
        ..repeat(reverse: true);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect "remove animations" (also lets UI automation see a still screen).
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
      child: AnimatedBuilder(
          animation: _c,
          child: widget.child,
          builder: (_, child) => Transform.scale(
              scale: 1 + (widget.to - 1) * Curves.easeInOut.transform(_c.value),
              alignment: Alignment.bottomCenter,
              child: child)));
}
