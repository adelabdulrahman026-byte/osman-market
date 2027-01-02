/// The one place that turns typed card details into a card the shop keeps.
///
/// **Nothing typed here is stored, sent or logged.** The form hands the digits
/// to [saveCardForLater] and the digits die with the form's controllers. That
/// is the rule the shop promised its customers, and it holds even after the
/// gateway is connected: the card number and the CVV go from the phone to
/// PayMob, never to this app's database and never to this device's storage.
///
/// When PayMob tokenization is switched on, this function is the only thing
/// that changes. It will hand the details to the gateway, and what comes back
/// is the token plus what the shop is allowed to keep: the last four digits,
/// the network (Visa / MasterCard / Meeza), the expiry month and year, and the
/// holder's name. The sheet, the validation and the Osman Pay screen stay
/// exactly as they are.
library;

import 'dart:async';

/// What came of a save attempt.
enum CardSaveStatus {
  /// The gateway took the card and the server kept the token. Not reachable
  /// yet: the gateway is not connected.
  saved,

  /// The gateway is not connected, so nothing was sent and nothing was kept.
  notConnected,

  /// The details failed the check before they left the phone.
  invalid,

  /// The gateway or the server refused the card.
  failed,
}

/// What the shop charges for keeping a card. A save is not a purchase, so the
/// charge is a fixed amount the shop sets; a percentage would have no amount
/// to take its share of.
class CardSaveFee {
  const CardSaveFee(this.amount);

  final double amount;

  bool get applies => amount > 0;
}

class CardSaveResult {
  const CardSaveResult(this.status, this.message, {this.feeCharged = 0});

  final CardSaveStatus status;

  /// A sentence the customer reads, already in their language.
  final String message;

  /// What the gateway actually took for keeping the card. Zero unless the card
  /// was saved: a refused save leaves no card and no charge behind.
  final double feeCharged;

  bool get saved => status == CardSaveStatus.saved;
}

/// The four fields the sheet collects, exactly as typed.
class CardDetails {
  const CardDetails({
    required this.number,
    required this.holder,
    required this.month,
    required this.year,
    required this.cvv,
  });

  final String number;
  final String holder;
  final String month;
  final String year;
  final String cvv;

  /// Digits only: what a gateway expects.
  String get digits => number.replaceAll(RegExp(r'[^0-9]'), '');

  /// The card's own expiry, as the gateway will store it.
  String get expiryLabel =>
      '${month.padLeft(2, '0')}/${year.length > 2 ? year.substring(year.length - 2) : year.padLeft(2, '0')}';

  @override
  String toString() => 'CardDetails(holder: $holder, expiry: $expiryLabel)';
}

/// The seam. Today: no gateway, so nothing leaves the phone.
///
/// Deliberately keeps no copy of [details]: no field, no cache, no file, no
/// log line. A future version posts them to the gateway and stores the token
/// on the server; the number and the CVV are still never written down here.
Future<CardSaveResult> saveCardForLater(
  CardDetails details, {
  required String notConnectedMessage,
  required String failedMessage,
  CardSaveFee? fee,
}) async {
  // Nothing to do with the digits. They are dropped when the caller's
  // controllers are disposed, which happens when the sheet closes.
  //
  // The fee, when the shop sets one, is authorised on the same card inside the
  // same call the moment a gateway is connected: one card, one call, and a
  // refusal leaves neither a card nor a charge. Until then nothing is sent, so
  // nothing is charged — the message says so instead of pretending.
  return CardSaveResult(CardSaveStatus.notConnected, notConnectedMessage);
}

// ─────────────────────────────  Checks  ─────────────────────────────

/// The networks the shop accepts, by their first digits.
const Map<String, List<String>> _prefixes = {
  'visa': ['4'],
  'mastercard': ['51', '52', '53', '54', '55', '22', '23', '24', '25', '26', '27'],
  'meeza': ['5078', '5079', '5080', '5081', '5082', '5083', '5084', '5085',
    '5086', '5087', '5088', '5089', '5090'],
};

/// `visa`, `mastercard`, `meeza` or an empty string when the digits fit none.
String cardNetworkOf(String digits) {
  for (final entry in _prefixes.entries) {
    for (final prefix in entry.value) {
      if (digits.startsWith(prefix)) return entry.key;
    }
  }
  return '';
}

/// The number's own check digit. A typo in one digit is caught here, before
/// anything is sent anywhere.
bool passesLuhn(String digits) {
  if (digits.length < 13) return false;
  var sum = 0;
  var double = false;
  for (var i = digits.length - 1; i >= 0; i--) {
    var value = int.tryParse(digits[i]);
    if (value == null) return false;
    if (double) {
      value *= 2;
      if (value > 9) value -= 9;
    }
    sum += value;
    double = !double;
  }
  return sum % 10 == 0;
}

/// Whether the number is a length a real card has and passes its own check.
bool isPlausibleCardNumber(String digits) {
  if (digits.length < 13 || digits.length > 19) return false;
  return passesLuhn(digits);
}

/// Whether the month is 1-12 and the card has not expired.
bool isLiveExpiry(String month, String year, {DateTime? now}) {
  final m = int.tryParse(month.trim());
  if (m == null || m < 1 || m > 12) return false;
  final rawYear = int.tryParse(year.trim());
  if (rawYear == null) return false;
  final today = now ?? DateTime.now();
  final fullYear = rawYear < 100 ? 2000 + rawYear : rawYear;
  if (fullYear < today.year) return false;
  if (fullYear > today.year + 20) return false;
  if (fullYear == today.year && m < today.month) return false;
  return true;
}

/// Groups the digits the way a card is printed, so the customer can check what
/// they typed against the plastic in their hand.
String formatCardNumber(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && i % 4 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Keeps only digits and cuts the field at the longest real card.
String digitsOnly(String input, {int max = 19}) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.length > max ? digits.substring(0, max) : digits;
}
