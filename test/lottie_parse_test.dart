import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

/// Parses each bundled Lottie file with the same parser `Lottie.asset` uses at
/// runtime, so a composition the Dart package cannot read shows up here
/// instead of as a blank splash on a phone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const files = <String>[
    'assets/lottie/splash.json',
    'assets/lottie/cart_empty.json',
    'assets/lottie/order_success.json',
  ];

  for (final path in files) {
    test('$path parses with real content', () async {
      final data = await rootBundle.load(path);
      final composition =
          await LottieComposition.fromByteData(ByteData.view(data.buffer));
      // ignore: avoid_print
      print('$path duration=${composition.duration.inMilliseconds}ms '
          'frames=${composition.startFrame}-${composition.endFrame} '
          'fps=${composition.frameRate} '
          'layers=${composition.layers.length}');
      expect(composition.duration.inMilliseconds, greaterThan(500));
      expect(composition.layers.length, greaterThan(0));
      expect(composition.frameRate, greaterThan(0));
    });
  }
}
