import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/safety/safety_status.dart';

void main() {
  const claim = 'تم إبلاغ';

  test('never claims the merchant was told before a recipient got it', () {
    const cases = <(SafetyEscalation, Duration?)>[
      (SafetyEscalation.none, Duration(seconds: 95)),
      (SafetyEscalation.none, null),
      (SafetyEscalation.sending, Duration(seconds: 30)),
      (SafetyEscalation.failed, null),
      (SafetyEscalation.failed, Duration(seconds: 5)),
    ];
    for (final (state, remaining) in cases) {
      for (final configured in [true, false]) {
        for (final recorded in [true, false]) {
          final line = safetyStatusLine(
            escalation: state,
            remaining: remaining,
            sentAt: null,
            recorded: recorded,
            supervisorChannel: configured,
          );
          expect(line.text.contains(claim), isFalse,
              reason: '$state must not claim help is coming');
          expect(line.note?.contains(claim) ?? false, isFalse,
              reason: '$state note must not claim help is coming');
        }
      }
    }
  });

  test('a record that landed while nobody was told is a failure, said plainly',
      () {
    final line = safetyStatusLine(
      escalation: SafetyEscalation.failed,
      remaining: null,
      sentAt: null,
      recorded: true,
      supervisorChannel: false,
    );
    expect(line.text, 'اتسجل التنبيه، بس مقدرناش نبلّغ المتجر');
    expect(line.tone, SafetyStatusTone.error);

    final nothingLanded = safetyStatusLine(
      escalation: SafetyEscalation.failed,
      remaining: null,
      sentAt: null,
      recorded: false,
      supervisorChannel: false,
    );
    expect(nothingLanded.text, 'مقدرناش نبلّغ المتجر');
  });

  test('the supervisor is never claimed without a channel for it', () {
    final withChannel = safetyStatusLine(
      escalation: SafetyEscalation.sent,
      remaining: null,
      sentAt: DateTime(2026, 12, 13, 10, 42),
      recorded: true,
      supervisorChannel: true,
    );
    expect(withChannel.note, contains('مشرف التوصيل اتبلّغ'));

    final without = safetyStatusLine(
      escalation: SafetyEscalation.sent,
      remaining: null,
      sentAt: DateTime(2026, 12, 13, 10, 42),
      recorded: true,
      supervisorChannel: false,
    );
    expect(without.note, contains('مفيش وسيلة إبلاغ'));
  });

  test('the order card label follows the same rule', () {
    expect(
      safetyOutcomeLabel(outcome: 'no_answer', pending: true, notifiedAt: null),
      'مفيش رد — بنحاول نبلّغ المتجر',
    );
    expect(
      safetyOutcomeLabel(outcome: 'no_answer', pending: false, notifiedAt: null),
      'مفيش رد — اتسجل، والمتجر لسه ما اتبلّغش',
    );
    expect(
      safetyOutcomeLabel(
        outcome: 'no_answer',
        pending: false,
        notifiedAt: DateTime(2026, 12, 13, 10, 42),
      ),
      'مفيش رد — المتجر اتبلّغ',
    );
    // The card never mentions the supervisor, because nothing contacts one.
    for (final notified in [null, DateTime(2026, 12, 13)]) {
      expect(
        safetyOutcomeLabel(
                outcome: 'no_answer', pending: false, notifiedAt: notified)
            .contains('مشرف'),
        isFalse,
      );
    }
  });

  test('says it only once the server call succeeded, with the time', () {
    final line = safetyStatusLine(
      escalation: SafetyEscalation.sent,
      remaining: null,
      sentAt: DateTime(2026, 12, 13, 10, 42),
      recorded: true,
      supervisorChannel: false,
    );
    expect(line.text, 'تم تسجيل التنبيه وإبلاغ المتجر الساعة 10:42');
    expect(line.tone, SafetyStatusTone.ok);
  });

  test('in flight reads as in flight', () {
    final line = safetyStatusLine(
      escalation: SafetyEscalation.sending,
      remaining: const Duration(seconds: 10),
      sentAt: null,
      recorded: false,
      supervisorChannel: true,
    );
    expect(line.text, 'جاري إبلاغ المتجر...');
    expect(line.tone, SafetyStatusTone.pending);
  });

  test('failure is stated plainly and points at a human', () {
    final withSupervisor = safetyStatusLine(
      escalation: SafetyEscalation.failed,
      remaining: null,
      sentAt: null,
      recorded: false,
      supervisorChannel: true,
    );
    expect(withSupervisor.text, contains('مقدرناش نبلّغ المتجر'));
    expect(withSupervisor.note, contains('بالمشرف'));
    expect(withSupervisor.tone, SafetyStatusTone.error);

    final withoutSupervisor = safetyStatusLine(
      escalation: SafetyEscalation.failed,
      remaining: null,
      sentAt: null,
      recorded: false,
      supervisorChannel: false,
    );
    expect(withoutSupervisor.text, contains('مقدرناش نبلّغ المتجر'));
    expect(withoutSupervisor.note, contains('بنحاول تاني'));
  });

  test('the countdown counts down', () {
    final line = safetyStatusLine(
      escalation: SafetyEscalation.none,
      remaining: const Duration(seconds: 95),
      sentAt: null,
      recorded: false,
      supervisorChannel: true,
    );
    expect(line.text, contains('01:35'));
  });
}
