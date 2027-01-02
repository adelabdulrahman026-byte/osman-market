import 'package:flutter/painting.dart' show Color, TextStyle, TextDecoration;

import 'dart:math' as math;

String egp(num value) {
  final rounded = value.roundToDouble();
  final text = (value - rounded).abs() < .01
      ? rounded.toInt().toString()
      : value.toStringAsFixed(2);
  return '$text ج.م';
}

/// Stock as the merchant reads it: 3 stays «3», and a weighed 2.5 stays
/// «2.5». Never «3.0».
String stockText(num value) {
  final rounded = value.roundToDouble();
  if ((value - rounded).abs() < .0005) return rounded.toInt().toString();
  final text = value.toStringAsFixed(3);
  return text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

/// Money the Arabic way, for the screens the customer reads in Arabic:
/// ٥١٠ ج.م، ١٢٧٫٥٠ ج.م. Same rounding as [egp], only the digits and the
/// decimal separator change.
String egpAr(num value) {
  final text = toArabicDigits(_plainNumber(value)).replaceAll('.', '٫');
  // A negative amount is isolated left to right, or Arabic puts the minus at
  // the far end of the number and the customer reads «٣١٢٫٥٠-».
  return '${value < 0 ? '\u2066$text\u2069' : text} ج.م';
}

/// The number alone, no currency: 312.5, or ٣١٢٫٥ with Arabic digits. Used by
/// [signedMoney], which owns the sign and the currency word.
String amountNumberAr(num value) =>
    toArabicDigits(_plainNumber(value.abs())).replaceAll('.', '٫');

String amountNumberLatin(num value) => _plainNumber(value.abs());

String _plainNumber(num value) {
  final rounded = value.roundToDouble();
  final text = (value - rounded).abs() < .01
      ? rounded.toInt().toString()
      : value.toStringAsFixed(2);
  return value < 0 ? '-$text' : text;
}

/// Money the way English and French write it: Western digits with the
/// currency after the amount, so an English screen never carries «ج.م».
String egpLatin(num value) {
  final rounded = value.roundToDouble();
  final text = (value - rounded).abs() < .01
      ? rounded.toInt().toString()
      : value.toStringAsFixed(2);
  return '$text EGP';
}

String compactNumber(num value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}M';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(1)}K';
  }
  return value.toInt().toString();
}

String timeAgo(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 50) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
  if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
  if (diff.inDays == 1) return 'أمس';
  if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
  return '${time.day}/${time.month}/${time.year}';
}

String clockTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final suffix = time.hour < 12 ? 'ص' : 'م';
  return '$hour:$minute $suffix';
}

String shortDate(DateTime time) => '${time.day}/${time.month}/${time.year}';

String normalizeDigits(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final arabicIndex = arabic.indexOf(char);
    final persianIndex = persian.indexOf(char);
    if (arabicIndex >= 0) {
      buffer.write(arabicIndex);
    } else if (persianIndex >= 0) {
      buffer.write(persianIndex);
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

/// One number, however it was written: `01XXXXXXXXX`, `+201XXXXXXXXX`,
/// `201XXXXXXXXX`, `1XXXXXXXXX` and `0020…` all come back as the local
/// eleven-digit form. Anything that is not a number comes back with whatever
/// digits it had, which the callers treat as unusable.
String normalizePhone(String input) {
  var value = normalizeDigits(input).replaceAll(RegExp(r'[^0-9]'), '');
  if (value.startsWith('00')) value = value.substring(2);
  if (value.startsWith('20') && value.length == 12) {
    value = '0${value.substring(2)}';
  }
  // The number without its leading zero: 1XXXXXXXXX.
  if (value.length == 10 && value.startsWith('1')) value = '0$value';
  return value;
}

bool isValidEgyptianPhone(String input) =>
    RegExp(r'^01[0125][0-9]{8}$').hasMatch(normalizePhone(input));

String maskPhone(String phone) {
  final value = normalizePhone(phone);
  if (value.length < 7) return value;
  return '${value.substring(0, 3)}••••${value.substring(value.length - 3)}';
}

String? validatePin(String pin) {
  if (!RegExp(r'^[0-9]{4}$').hasMatch(pin)) {
    return 'الرقم السري لازم يكون ٤ أرقام';
  }
  return null;
}

double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371.0;
  final dLat = _radians(lat2 - lat1);
  final dLng = _radians(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_radians(lat1)) *
          math.cos(_radians(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _radians(double degrees) => degrees * math.pi / 180;

String newOrderCode(int sequence) => 'OSM-${(1000 + sequence).toString()}';

String newId() {
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final random = math.Random().nextInt(9999);
  return '${stamp}_$random';
}

/// RFC-4122 v4 UUID. Orders use these as their ids so the Supabase
/// `orders.id` (uuid primary key) accepts client-generated ids directly.
String newUuid() {
  final random = math.Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // variant 1
  String hex(int b) => b.toRadixString(16).padLeft(2, '0');
  final h = bytes.map(hex).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

bool isUuid(String value) => RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(value);

/// Numbers that exist only as placeholders in this app's history. They pass the
/// shape check, so they have to be named and refused by name.
const placeholderPhones = {'01000000000', '201000000000'};

/// A phone that is both well formed and not one of the placeholders.
bool isUsablePhone(String input) =>
    isValidEgyptianPhone(input) &&
    !placeholderPhones.contains(normalizePhone(input));

/// What is wrong with an address's receiver and phone, or null when both are
/// usable. The order carries these to the market and the driver, so an empty
/// name or a number that fails the app's own phone check stops the save here
/// instead of becoming a wrong order later.
String? validateReceiverPhone(
    {required String receiver, required String phone}) {
  if (receiver.trim().isEmpty) return 'اكتب اسم المستلم';
  if (receiver.trim().length < 3) return 'اسم المستلم قصير جدًا';
  if (phone.trim().isEmpty) return 'اكتب رقم الموبايل';
  if (!isUsablePhone(phone)) return 'رقم الموبايل مش صحيح';
  return null;
}

/// The same text with Western digits turned into Arabic-Indic ones, which is
/// what an Arabic sentence should carry: «٢٥ دقيقة», not «25 دقيقة».
String toArabicDigits(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final digit = '0123456789'.indexOf(char);
    buffer.write(digit >= 0 ? arabic[digit] : char);
  }
  return buffer.toString();
}

/// Names a server or a fallback may hand us that are not a name.
bool _isPlaceholderName(String value) {
  final text = value.trim().toLowerCase();
  if (text.isEmpty) return true;
  const placeholders = {
    'unknown',
    'unknown unknown',
    'null',
    'null null',
    'undefined',
    'n/a',
    '-',
    'غير معروف',
  };
  if (placeholders.contains(text)) return true;
  // A repeated word is the same placeholder twice: «unknown unknown».
  final words = text.split(RegExp(r'\s+'));
  return words.length > 1 && words.toSet().length == 1;
}

/// What to call the captain on screen. A real name is used as it is; a missing
/// or placeholder one is not printed at all, because «الكابتن unknown unknown»
/// tells the customer nothing and makes the app look broken.
String captainLabel(String rawName) {
  final name = rawName.trim();
  if (_isPlaceholderName(name)) return 'الكابتن';
  return 'الكابتن $name';
}

/// The honest arrival line. Minutes are minutes, in Arabic numerals, and an
/// estimate that is missing or not credible says so instead of inventing one.
/// Anything past three hours is not an estimate a shop can stand behind.
String etaLine(int? minutes, {bool withPrefix = true}) {
  if (minutes == null || minutes <= 0 || minutes > 180) {
    return 'مفيش تقدير دقيق للوصول دلوقتي';
  }
  final text = '${toArabicDigits('$minutes')} دقيقة';
  return withPrefix ? 'الوصول بعد $text' : text;
}

/// The small line under the single-unit option: the shop's own word for one
/// unit with «ال» on it («الظرف», «البيضة», «الكيس»). No unit word on the
/// product keeps the old «الحبة» rather than inventing one.
String unitInsideLabel(String unit) {
  final word = unit.trim();
  if (word.isEmpty) return 'الحبة';
  return word.startsWith('ال') ? word : 'ال$word';
}

/// The small line under the second-unit option: how many of the single unit
/// sit inside it, in the product's own word («١٢ ظرف», «٦ بيضة», «٣٠ كيس»).
String packSizeLabel(double pieces, String unit) {
  final count = pieces == pieces.roundToDouble()
      ? pieces.toStringAsFixed(0)
      : pieces.toString();
  final word = unit.trim();
  return '${toArabicDigits(count)} ${word.isEmpty ? 'حبة' : word}';
}

// ─────────────────────────────  Zero amounts  ─────────────────────────────

/// A row whose amount is zero is drawn with a red line under the whole row,
/// label and amount together, so it stands out to the customer in the normal
/// app. The text keeps its own colour and the amount keeps its own value.
/// This is the one place the treatment is defined.
const Color kZeroAmountRed = Color(0xFFE23D3D);

/// A row takes the pen stroke when its amount is zero **and it shows that
/// amount as a number**. A row that shows a word instead - «مجاني» on a free
/// delivery line, or any other wording - stays clean: a word is not a zero
/// being hidden, so there is nothing to cross out.
bool isZeroAmount(double amount) => amount == 0;
