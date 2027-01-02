/// The membership code, written by the customer app and read by the shop.
///
/// The QR on the customer's card carries his phone number, and the counter's
/// phone has to land on the same customer whatever shape arrived: the card the
/// app draws now, a card an older version of the app drew, and a card the shop
/// printed. One number in, one local eleven-digit number out.
library;

import 'format.dart';

/// What the code may carry in front of the number.
///
/// `M:` is what the app writes now. `OTHMAN-MEMBER:` is what it wrote before,
/// and a card printed in the shop may carry the bare number.
const List<String> memberCodePrefixes = ['OTHMAN-MEMBER:', 'M:'];

/// The code with any known prefix taken off, trimmed. Everything else is left
/// as it arrived, so the caller can tell a number from a word.
String stripMemberPrefix(String code) {
  final text = code.trim();
  final upper = text.toUpperCase();
  for (final prefix in memberCodePrefixes) {
    if (upper.startsWith(prefix)) {
      return text.substring(prefix.length).trim();
    }
  }
  return text;
}

/// The phone a membership code carries, in the local form the counter reads.
///
/// A code with no digits at all comes out empty, which is how the screen knows
/// the code was not a customer card at all.
String memberPhone(String code) => normalizePhone(stripMemberPrefix(code));

/// What the customer app puts in the QR: `M:` and the local number.
///
/// Empty when the profile has no usable number, so the card shows a hint
/// instead of a code that cannot be read.
String memberQrPayload(String? phone) {
  final value = normalizePhone(phone ?? '');
  if (!isValidEgyptianPhone(value)) return '';
  return 'M:$value';
}
