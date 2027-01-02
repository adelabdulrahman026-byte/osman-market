/// Where the escalation stands. Only [SafetyEscalation.sent] means the market
/// actually received the alert, and that is set only when the server reports at
/// least one merchant notified.
enum SafetyEscalation { none, sending, sent, failed }

/// How a status line should look.
enum SafetyStatusTone { neutral, pending, ok, error }

class SafetyStatusLine {
  const SafetyStatusLine({
    required this.text,
    required this.tone,
    this.note,
  });

  final String text;
  final SafetyStatusTone tone;

  /// A second, smaller line for something the driver should know but that must
  /// not be folded into the main claim.
  final String? note;
}

String _clock(DateTime time) {
  final h = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final m = time.minute.toString().padLeft(2, '0');
  return '$h:$m ${time.hour < 12 ? 'ص' : 'م'}';
}

/// The line under the headline of the check-in.
///
/// Three different facts, and none of them may stand for another:
///  * the record reached the server ([recorded]);
///  * the merchant was actually notified (only ever [SafetyEscalation.sent]);
///  * the supervisor was contacted, which never appears here: there is no
///    supervisor channel yet, so the sheet does not mention one at all.
SafetyStatusLine safetyStatusLine({
  required SafetyEscalation escalation,
  required Duration? remaining,
  required DateTime? sentAt,
  required bool recorded,
}) {
  switch (escalation) {
    case SafetyEscalation.sending:
      return const SafetyStatusLine(
        text: 'جاري إبلاغ المتجر...',
        tone: SafetyStatusTone.pending,
      );
    case SafetyEscalation.sent:
      final at = sentAt == null ? '' : ' الساعة ${_clock(sentAt)}';
      return SafetyStatusLine(
        text: 'تم تسجيل التنبيه وإبلاغ المتجر$at',
        tone: SafetyStatusTone.ok,
      );
    case SafetyEscalation.failed:
      return SafetyStatusLine(
        text: recorded
            ? 'اتسجل التنبيه، بس مقدرناش نبلّغ المتجر'
            : 'مقدرناش نبلّغ المتجر',
        tone: SafetyStatusTone.error,
        note: 'بنحاول تاني في الخلفية. اتصل بالطوارئ لو محتاج مساعدة.',
      );
    case SafetyEscalation.none:
      final left = remaining;
      if (left == null) {
        return const SafetyStatusLine(
          text: 'لو مفيش رد هنبلّغ المتجر.',
          tone: SafetyStatusTone.neutral,
        );
      }
      final seconds = left.isNegative ? 0 : left.inSeconds;
      final m = (seconds ~/ 60).toString().padLeft(2, '0');
      final s = (seconds % 60).toString().padLeft(2, '0');
      return SafetyStatusLine(
        text: 'لو مفيش رد خلال $m:$s هنبلّغ المتجر.',
        tone: SafetyStatusTone.neutral,
      );
  }
}

/// The one rule for the label on a safety row of an order. The card and the
/// sheet both come through here so neither can claim more than happened.
String safetyOutcomeLabel({
  required String outcome,
  required bool pending,
  required DateTime? notifiedAt,
}) {
  if (pending) return 'مفيش رد — بنحاول نبلّغ المتجر';
  switch (outcome) {
    case 'accident_ok':
      return 'الكابتن قال إنه تعرّض لحادث وهو بخير';
    case 'emergency_call':
      return 'الكابتن طلب الاتصال بالطوارئ';
    default:
      return notifiedAt == null
          ? 'مفيش رد — اتسجل، والمتجر لسه ما اتبلّغش'
          : 'مفيش رد — المتجر اتبلّغ';
  }
}
