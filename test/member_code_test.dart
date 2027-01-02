import 'package:flutter_test/flutter_test.dart';

import 'package:osman_market/core/format.dart';
import 'package:osman_market/core/member_code.dart';

void main() {
  group('normalizePhone', () {
    test('every shape of the same number lands on the local form', () {
      for (final code in <String>[
        '01278290595',
        '+201278290595',
        '201278290595',
        '1278290595',
        '00201278290595',
        '0020 1278 290 595',
        'OTHMAN-MEMBER:01278290595',
        'othman-member:+201278290595',
        'M:01278290595',
        'm: 0127 829 0595',
        '  01278290595  ',
      ]) {
        expect(memberPhone(code), '01278290595', reason: code);
      }
    });

    test('a code with no digits at all comes out empty', () {
      expect(memberPhone(''), '');
      expect(memberPhone('M:'), '');
      expect(memberPhone('عثمان ماركت'), '');
    });

    test('a ten-digit code that is not a mobile stays unusable', () {
      // What the counter read off a card: one digit short of a mobile.
      final digits = memberPhone('0126703574');
      expect(digits, '0126703574');
      expect(isValidEgyptianPhone(digits), isFalse);
    });

    test('a profile phone that is not a phone is not read as one', () {
      final digits = memberPhone('a4f94397-9920-477c-8fb8-c9d9a7392a01');
      expect(isValidEgyptianPhone(digits), isFalse);
    });
  });

  group('memberQrPayload', () {
    test('the card carries the local number behind M:', () {
      expect(memberQrPayload('01278290595'), 'M:01278290595');
      expect(memberQrPayload('+201278290595'), 'M:01278290595');
      expect(memberQrPayload('1278290595'), 'M:01278290595');
    });

    test('no usable number means no code', () {
      expect(memberQrPayload(null), '');
      expect(memberQrPayload(''), '');
      expect(memberQrPayload('a4f94397-9920-477c-8fb8-c9d9a7392a01'), '');
      expect(memberQrPayload('0126703574'), '');
    });
  });

  test('a card written by the old app still reads on the counter', () {
    // The app used to write OTHMAN-MEMBER:<phone>; the shop phone strips it.
    expect(memberPhone('OTHMAN-MEMBER:01276035747'), '01276035747');
  });
}
