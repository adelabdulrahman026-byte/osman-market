import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The new-order alert must be a real, loud sound, not a placeholder. This
/// test fails if the bundled file goes missing, gets quiet, gets very short,
/// or stops being plain 44.1 kHz mono PCM that Android can play from res/raw.
void main() {
  test('new order alert sound is loud, short and valid PCM', () {
    final file = File('android/app/src/main/res/raw/order_alert.wav');
    expect(file.existsSync(), isTrue,
        reason: 'order_alert.wav is the new-order alert and must exist');
    final bytes = file.readAsBytesSync();

    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');

    final channels = bytes[22] | (bytes[23] << 8);
    final rate = bytes[24] |
        (bytes[25] << 8) |
        (bytes[26] << 16) |
        (bytes[27] << 24);
    final bits = bytes[34] | (bytes[35] << 8);
    expect(channels, 1, reason: 'mono keeps it small and plays on any phone');
    expect(rate, 44100);
    expect(bits, 16);

    // The data chunk follows the fmt chunk; find it rather than assume 44.
    var at = 12;
    var dataStart = -1;
    var dataLen = 0;
    while (at + 8 <= bytes.length) {
      final id = String.fromCharCodes(bytes.sublist(at, at + 4));
      final len = bytes[at + 4] |
          (bytes[at + 5] << 8) |
          (bytes[at + 6] << 16) |
          (bytes[at + 7] << 24);
      if (id == 'data') {
        dataStart = at + 8;
        dataLen = len;
        break;
      }
      at += 8 + len + (len.isOdd ? 1 : 0);
    }
    expect(dataStart, greaterThan(0), reason: 'no data chunk');

    final samples = dataLen ~/ 2;
    final seconds = samples / rate;
    expect(seconds, greaterThan(1.0), reason: 'too short to notice');
    expect(seconds, lessThan(3.0), reason: 'a loop this long is a nuisance');

    var peak = 0;
    var sumSquares = 0.0;
    for (var i = 0; i < samples; i++) {
      final o = dataStart + i * 2;
      var v = bytes[o] | (bytes[o + 1] << 8);
      if (v >= 0x8000) v -= 0x10000;
      final a = v.abs();
      if (a > peak) peak = a;
      sumSquares += (v * v).toDouble();
    }
    final rms = (sumSquares / samples).abs();
    expect(peak, greaterThan(0.85 * 32767),
        reason: 'peak must be near full scale so it is loud on a phone');
    expect(rms, greaterThan(0.20 * 32767),
        reason: 'average level must be high, not a quiet blip');
  });
}
