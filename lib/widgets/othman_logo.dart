import 'package:flutter/material.dart';
import '../core/l10n.dart';

class OthmanLogo extends StatelessWidget {
  const OthmanLogo({super.key, this.size = 42});
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
      label: tr('common.logoLabel'),
      image: true,
      child: SizedBox(
          width: size * 1.6,
          height: size,
          child: Image.asset('assets/demo/logo.png',
              fit: BoxFit.contain, filterQuality: FilterQuality.high)));
}
