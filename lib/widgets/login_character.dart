import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/l10n.dart';

/// Vector-only character art: no image downloads or animation packages.
class LoginCharacter extends StatefulWidget {
  const LoginCharacter({super.key, this.role = 'customer', this.height = 150});
  final String role;
  final double height;
  @override
  State<LoginCharacter> createState() => _LoginCharacterState();
}

class _LoginCharacterState extends State<LoginCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3200));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = .5;
    } else if (_animation.value == 0) {
      _animation.forward();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
      label: tr('common.logoLabel'),
      image: true,
      child: SizedBox(
          height: widget.height,
          width: 260,
          child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                final progress = Curves.easeOutCubic
                    .transform((_animation.value * 3).clamp(0, 1));
                final bob = math.sin(_animation.value * math.pi * 2) * 4;
                return Opacity(
                    opacity: progress,
                    child: Transform.translate(
                        offset: Offset(0, 12 * (1 - progress) + bob),
                        child: Transform.rotate(
                            angle:
                                math.sin(_animation.value * math.pi * 2) * .025,
                            child: child)));
              },
              child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset('assets/othman_mascot.png',
                      fit: BoxFit.contain)))));
}
