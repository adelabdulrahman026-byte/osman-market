/// Selling by weight.
///
/// A product is sold by weight when its unit is a weight unit («كيلو», «كجم»,
/// «كيلوجرام», «kg») or when it sits in the shop's «الأوزان» department. Every
/// other unit - «قطعة», an empty unit, «زجاجة», «عبوة», «طبق» - keeps the old
/// whole-number behaviour exactly as it was.
library;

import 'format.dart';

/// The names a shop gives its weighed-goods department. The shop calls it
/// «موازين» today; «الأوزان» and «ميزان» are the other spellings it has used.
const List<String> kWeightsCategoryNames = <String>[
  'موازين',
  'الأوزان',
  'ميزان'
];

/// The units that mean "sold by weight". Compared after trimming.
const List<String> _weightUnits = <String>[
  'كيلو',
  'كيلوجرام',
  'كجم',
  'كغ',
  'kg',
  'kilo',
];

/// True when this unit means the product is weighed at the counter.
bool isWeightUnit(String? unit) {
  final text = (unit ?? '').trim().toLowerCase();
  if (text.isEmpty) return false;
  return _weightUnits.contains(text);
}

/// True when the department name is the shop's «الأوزان» department. Written
/// with or without the article, and with the ة/ه spelling the catalogue uses.
bool isWeightsCategory(String? name) {
  final text = (name ?? '')
      .trim()
      .replaceAll('ة', 'ه')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا');
  if (text.isEmpty) return false;
  final bare = text.startsWith('ال') ? text.substring(2) : text;
  const accepted = <String>['موازين', 'ميزان', 'اوزان', 'وزن', 'موازن'];
  return accepted.contains(text) || accepted.contains(bare);
}

/// A quantity of a weighed product, to three decimals - grams.
double roundWeight(double value) {
  if (!value.isFinite) return 0;
  return (value * 1000).roundToDouble() / 1000;
}

/// Money, to the piastre. Every line total and every order total goes through
/// this, so a fractional weight cannot leave a third decimal in the total.
double roundMoney(double value) {
  if (!value.isFinite) return 0;
  return (value * 100).roundToDouble() / 100;
}

/// The weight a customer gets for a given amount of money: how much they asked
/// to spend divided by the price of one kilo, to the nearest gram.
double weightForAmount(double amount, double pricePerKilo) {
  if (pricePerKilo <= 0 || amount <= 0) return 0;
  return roundWeight(amount / pricePerKilo);
}

/// The money a weight costs at a price per kilo.
double amountForWeight(double weight, double pricePerKilo) {
  if (pricePerKilo <= 0 || weight <= 0) return 0;
  return roundMoney(weight * pricePerKilo);
}

/// «٢٥٠ جم» under a kilo, «١٫٢٥ كجم» above it, and a whole kilo reads «١ كجم».
String weightLabel(double kilos) {
  final value = roundWeight(kilos);
  if (value <= 0) return '٠ جم';
  if (value < 1) {
    final grams = (value * 1000).round();
    return '${toArabicDigits('$grams')} جم';
  }
  final whole = value == value.roundToDouble();
  final text =
      whole ? value.toStringAsFixed(0) : _trimZeros(value.toStringAsFixed(3));
  // The Arabic decimal separator, the way a price tag reads in Egypt.
  return '${toArabicDigits(text).replaceAll('.', '٫')} كجم';
}

/// The number a weight field should show when it opens: 0.25, 1, 1.5.
String weightInputValue(double kilos) {
  final value = roundWeight(kilos);
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return _trimZeros(value.toStringAsFixed(3));
}

String _trimZeros(String text) {
  var out = text;
  while (out.contains('.') && (out.endsWith('0') || out.endsWith('.'))) {
    out = out.substring(0, out.length - 1);
  }
  return out;
}

/// The quick weights the customer is offered before typing their own. A kilo
/// and more sit here on their own, not hidden behind a custom field.
/// The step the weight control moves by: a quarter of a kilo.
const double kWeightStep = 0.25;

const List<double> kQuickWeights = <double>[0.125, 0.25, 0.5, 1, 2, 3, 5, 10];

/// The line the customer reads before ordering anything that is weighed.
const String kWeightNotice =
    'الوزن النهائي ممكن يختلف بفرق بسيط، لأن اللي بيتوزن على الميزان مش بيتقدر بالظبط.';

/// What the weight includes, said plainly next to the choices.
const String kWeightIncludesPackaging = 'الوزن شامل وزن العبوة';

/// The same thing, short enough for one line in the cart.
const String kWeightCartNote = 'الوزن شامل العبوة، وممكن يختلف بفرق بسيط';
