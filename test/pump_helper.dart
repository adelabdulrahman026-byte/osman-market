import 'package:flutter_test/flutter_test.dart';

extension PumpFor on WidgetTester {
  /// Like pumpAndSettle, but safe with looping animations.
  Future<void> settleFor([int ms = 3000]) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }
}
