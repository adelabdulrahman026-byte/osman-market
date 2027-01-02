import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import 'format.dart';
import 'legal_text.dart';

/// The three languages the customer app speaks.
///
/// Arabic is the shop's own language, English is what a phone that is neither
/// Arabic nor French opens with, and French is here because the owner asked for
/// it. The phone decides only the first open: once the customer picks a
/// language it is stored and the phone never overrides it again.
enum AppLang { ar, en, fr }

extension AppLangX on AppLang {
  String get code => switch (this) {
        AppLang.ar => 'ar',
        AppLang.en => 'en',
        AppLang.fr => 'fr',
      };

  Locale get locale => Locale(code);

  bool get isRtl => this == AppLang.ar;

  /// How the language names itself in the switcher.
  String get label => switch (this) {
        AppLang.ar => 'العربية',
        AppLang.en => 'English',
        AppLang.fr => 'Français',
      };
}

/// The stored key. A value here always wins over the phone's language.
const String kLanguageKey = 'app_language';

/// The department that holds Hany's grill counter. Everything in it comes
/// from his kitchen, so the product page says so on every item there.
const String kHanyDepartment = 'pos-cat-baladi';

class LanguageController extends ChangeNotifier {
  LanguageController._();

  static final LanguageController instance = LanguageController._();

  AppLang _lang = AppLang.ar;
  bool _ready = false;

  AppLang get lang => _lang;
  bool get ready => _ready;

  /// First open: the phone's language, or English when it is neither Arabic nor
  /// French. Every open after that: whatever the customer picked.
  Future<void> init() async {
    final stored = StorageService.read(kLanguageKey);
    if (stored != null && stored.isNotEmpty) {
      _lang = AppLang.values.firstWhere(
        (l) => l.code == stored,
        orElse: _deviceLang,
      );
    } else {
      _lang = _deviceLang();
    }
    _ready = true;
    notifyListeners();
  }

  static AppLang _deviceLang() =>
      languageFromDevice(PlatformDispatcher.instance.locale.languageCode);

  /// Applies the new language first and stores it afterwards.
  ///
  /// The rebuild must never wait on the phone's storage: on Android the write
  /// is a platform-channel call, and a screen that stays dark while it is in
  /// flight is what the owner saw when he changed the language. The write is
  /// fire-and-forget and every failure is already swallowed by
  /// [StorageService], so a phone that refuses the write keeps the language
  /// for this run instead of freezing.
  Future<void> set(AppLang lang) async {
    if (_lang == lang) return;
    _lang = lang;
    notifyListeners();
    try {
      await StorageService.write(kLanguageKey, lang.code);
    } catch (_) {
      // StorageService already swallows its own failures; this is belt and
      // braces so a change of language can never throw at the caller.
    }
  }

  /// Test and preview seam: set the language without touching storage.
  void setForTests(AppLang lang) {
    _lang = lang;
    _ready = true;
    notifyListeners();
  }
}

/// One string, by key, in the language the customer picked.
///
/// A missing translation returns the key itself, so a half-done screen shows
/// up in the app and in the tests instead of quietly falling back to Arabic.
String tr(String key, {Map<String, Object>? vars}) {
  final entry = kStrings[key];
  if (entry == null) return key;
  var text = entry[LanguageController.instance.lang.index];
  if (vars != null) {
    for (final pair in vars.entries) {
      text = text.replaceAll('{${pair.key}}', '${pair.value}');
    }
  }
  return text;
}

/// The words the till stores for units and sizes, said in the customer's own
/// language. This is display only: the database keeps the merchant's own word,
/// and anything not in this table is shown exactly as stored, because a unit
/// he invents is better shown than blanked.
const Map<String, List<String>> kUnitWords = {
  'قطعة': ['قطعة', 'piece', 'pièce'],
  'حبة': ['حبة', 'piece', 'pièce'],
  'كجم': ['كجم', 'kg', 'kg'],
  'كيلو': ['كيلو', 'kilo', 'kilo'],
  'جم': ['جم', 'g', 'g'],
  'جرام': ['جرام', 'g', 'g'],
  'كرتونة': ['كرتونة', 'carton', 'carton'],
  'علبة': ['علبة', 'box', 'boîte'],
  'كيس': ['كيس', 'bag', 'sac'],
  'زجاجة': ['زجاجة', 'bottle', 'bouteille'],
  'برطمان': ['برطمان', 'jar', 'bocal'],
  'ظرف': ['ظرف', 'sachet', 'sachet'],
  'وسط': ['وسط', 'Medium', 'Moyen'],
  'كبير': ['كبير', 'Large', 'Grand'],
  'صغير': ['صغير', 'Small', 'Petit'],
  '١/٢ فرخة': ['١/٢ فرخة', 'half chicken', 'demi poulet'],
  '١/٤ فرخة': ['١/٤ فرخة', 'quarter chicken', 'quart de poulet'],
  // The rest of the words the live catalogue actually carries, found by
  // reading every distinct unit and unit2_label on the rows rather than by
  // waiting for one of them to show up in Arabic on an English page.
  'طبق': ['طبق', 'plate', 'assiette'],
  'كرتون': ['كرتون', 'carton', 'carton'],
  'كرتونه Pure': ['كرتونه Pure', 'Pure carton', 'carton Pure'],
  'بالتة': ['بالتة', 'pallet', 'palette'],
  'كانز': ['كانز', 'can', 'canette'],
  'فرد': ['فرد', 'piece', 'pièce'],
  'ق': ['ق', 'pc', 'pc'],
  // Eggs are sold by the piece in the shop's own word, and the pack line
  // counts them, so the word has to be here for «6 pieces» to read right.
  'بيضة': ['بيضة', 'egg', 'œuf'],
  'بيض': ['بيض', 'eggs', 'œufs'],
};

/// The words inside a label the till built out of several: «عرض 4 قطع» is an
/// offer of four pieces, and only «قطع» needs a word of its own.
const Map<String, List<String>> kUnitPhraseWords = {
  'قطع': ['قطع', 'pcs', 'pcs'],
  'قطعة': ['قطعة', 'pcs', 'pcs'],
  'قطعه': ['قطعه', 'pcs', 'pcs'],
  'كيلو': ['كيلو', 'kilo', 'kilo'],
  'كجم': ['كجم', 'kg', 'kg'],
  'جرام': ['جرام', 'g', 'g'],
  'جم': ['جم', 'g', 'g'],
};

/// A stored unit or size word in the customer's language, or as stored when it
/// is a word this table does not know.
///
/// Arabic answers with the till's own word, untouched: the Arabic page must
/// read exactly as the merchant typed it, whatever this table says.
String displayUnitWord(String raw) {
  final word = raw.trim();
  final lang = LanguageController.instance.lang;
  if (lang == AppLang.ar) return word;
  return unitWordIn(word, lang);
}

/// One unit word in [lang]: the table first, then the two shapes the till
/// builds out of a number and a word, and the word itself when neither knows
/// it. A word the table does not know is never guessed at.
String unitWordIn(String word, AppLang lang) {
  final entry = kUnitWords[word];
  if (entry != null) return entry[lang.index];

  // An offer: «عرض 4 قطع», «عرض 5+1», «عرض 3», «عرض2 قطعة».
  final offer = RegExp(r'^عرض\s*(.*)$').firstMatch(word);
  if (offer != null) {
    final head = lang == AppLang.en ? 'Offer' : 'Offre';
    final rest = offer.group(1)!.trim();
    return rest.isEmpty ? head : '$head ${_phraseIn(rest, lang)}';
  }

  // A count and a unit: «1/2 كيلو», «1 كجم», «4 قطع».
  final count = RegExp(r'^([0-9]+(?:[./][0-9]+)?)\s*(\S.*)$').firstMatch(word);
  if (count != null) {
    final tail = unitWordIn(count.group(2)!.trim(), lang);
    return '${count.group(1)} $tail';
  }

  return word;
}

/// The words inside a phrase, each in its own language, with a space put back
/// where the till wrote «4قطع» as one word.
String _phraseIn(String phrase, AppLang lang) {
  var out = phrase;
  // Longest word first: «قطعة» has to win over «قطع», or replacing the short
  // one leaves its last letter behind.
  final words = kUnitPhraseWords.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final word in words) {
    out = out.replaceAll(word, kUnitPhraseWords[word]![lang.index]);
  }
  return out.replaceAllMapped(RegExp(r'(?<=[0-9])(?=[A-Za-z])'), (_) => ' ');
}

/// A count of units in the customer's language: «١٢ ظرف» in Arabic, «12
/// sachets» in the other two. The Arabic form is the one the shop has always
/// printed, so it is left to [packSizeLabel] rather than rebuilt here.
String packSizeText(double pieces, String unit) {
  final lang = LanguageController.instance.lang;
  if (lang == AppLang.ar) return packSizeLabel(pieces, unit);
  final word = unit.trim();
  final count = pieces == pieces.roundToDouble()
      ? pieces.toStringAsFixed(0)
      : pieces.toString();
  final single = unitWordIn(word.isEmpty ? 'حبة' : word, lang);
  return '$count ${_pluralIn(single, lang)}';
}

/// The plural of a unit word, which a count needs in English and French and
/// Arabic does not (it keeps the singular after a number).
String _pluralIn(String word, AppLang lang) {
  const invariant = {'kg', 'g', 'pcs', 'pc', 'kilo'};
  if (invariant.contains(word)) return word;
  if (lang == AppLang.en) {
    if (word.endsWith('s') ||
        word.endsWith('x') ||
        word.endsWith('ch') ||
        word.endsWith('sh')) {
      return '${word}es';
    }
    if (word.endsWith('y') &&
        word.length > 1 &&
        !'aeiou'.contains(word[word.length - 2])) {
      return '${word.substring(0, word.length - 1)}ies';
    }
    return '${word}s';
  }
  if (word.endsWith('s') || word.endsWith('x') || word.endsWith('z')) {
    return word;
  }
  if (word.endsWith('al')) return '${word.substring(0, word.length - 2)}aux';
  return '${word}s';
}

/// A number as the customer's language writes it: Arabic-Indic digits in
/// Arabic, Western digits in English and French.
///
/// Use it for counts, limits and versions, so a screen never mixes «٣» with
/// «3». Never use it for a phone number, a card's last four digits or an order
/// code: those read the same in every language.
/// How long ago, said the way the language says it.
///
/// Arabic counts in four forms, not two: one, two, three to ten, and eleven and
/// up. «قبل ٨ يوم» is wrong; it is «قبل ٨ أيام». English and French take the
/// singular for one and the plural for the rest. The number itself goes through
/// [trNum], so Arabic reads ٨ and English reads 8.
String trAgo(String unit, int count) {
  final form = switch ((LanguageController.instance.lang, count)) {
    (AppLang.ar, 1) => 'One',
    (AppLang.ar, 2) => 'Two',
    (AppLang.ar, <= 10) => 'Few',
    (AppLang.ar, _) => 'Many',
    (_, 1) => 'One',
    _ => 'Many',
  };
  return tr('review.$unit$form', vars: {'count': trNum(count)});
}

String trNum(Object value) {
  final text = '$value';
  if (LanguageController.instance.lang != AppLang.ar) return text;
  return toArabicDigits(text);
}

/// The language the legal pages are written in: the one the customer picked.
LegalLang legalLang() => switch (LanguageController.instance.lang) {
      AppLang.ar => LegalLang.ar,
      AppLang.en => LegalLang.en,
      AppLang.fr => LegalLang.fr,
    };

/// A catalogue name in the language the customer picked.
///
/// Categories, brands and products carry their names in the database, so the
/// app cannot translate them: the row holds the name in each language, and an
/// empty one means "not translated yet". Arabic is the fallback, so a
/// half-translated catalogue never shows a blank tile.
String nameInLang(String ar, String en, String fr) {
  final picked = switch (LanguageController.instance.lang) {
    AppLang.ar => ar,
    AppLang.en => en,
    AppLang.fr => fr,
  };
  return picked.trim().isEmpty ? ar : picked;
}

/// The comma that joins a list of names in the customer's language.
String listSep() =>
    LanguageController.instance.lang == AppLang.ar ? '، ' : ', ';

/// Money as the customer's language writes it: Arabic-Indic digits with the
/// currency after the amount in Arabic, Western digits in English and French.
/// Use this rather than [egp] on any screen the customer reads.
/// A signed amount: the sign in front of the digits, isolated left to right so
/// Arabic does not push it to the far end. «−٣١٢٫٥٠ ج.م», «+٢٤٫٠٠ ج.م».
String signedMoney(num value) {
  final arabic = LanguageController.instance.lang == AppLang.ar;
  final number =
      arabic ? amountNumberAr(value.abs()) : amountNumberLatin(value.abs());
  final sign = value < 0 ? '−' : '+';
  return '\u2066$sign$number\u2069 ${arabic ? 'ج.م' : 'EGP'}';
}

/// The clock in the digits of the screen: «6:20 م» in English, «٦:٢٠ م» in
/// Arabic. One page never mixes the two numeral systems.
/// The clock in the digits of the screen: «6:20 م» in Arabic, «6:20 PM» in
/// English and French. One page never mixes the two numeral systems, and an
/// English screen never carries an Arabic ص.
String clockText(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final morning = time.hour < 12;
  final suffix = switch (LanguageController.instance.lang) {
    AppLang.ar => morning ? 'ص' : 'م',
    AppLang.en || AppLang.fr => morning ? 'AM' : 'PM',
  };
  return trNum('$hour:$minute $suffix');
}

/// A short date in the digits of the screen: 24/12/2026 or ٢٤/١٢/٢٠٢٦.
String dateText(DateTime time) => trNum(shortDate(time));

/// How long ago, in the screen's own words: «منذ ٣ دقيقة», «3 minutes ago»,
/// «il y a 3 minutes».
String agoText(DateTime time) {
  final diff = DateTime.now().difference(time);
  final arabic = LanguageController.instance.lang == AppLang.ar;
  final french = LanguageController.instance.lang == AppLang.fr;
  if (diff.inSeconds < 50) return tr('order.now');
  if (diff.inMinutes < 60) {
    return trNum(arabic
        ? 'منذ ${diff.inMinutes} دقيقة'
        : french
            ? 'il y a ${diff.inMinutes} min'
            : '${diff.inMinutes} minutes ago');
  }
  if (diff.inHours < 24) {
    return trNum(arabic
        ? 'منذ ${diff.inHours} ساعة'
        : french
            ? 'il y a ${diff.inHours} h'
            : '${diff.inHours} hours ago');
  }
  if (diff.inDays == 1) return arabic ? 'أمس' : (french ? 'hier' : 'yesterday');
  if (diff.inDays < 7) {
    return trNum(arabic
        ? 'منذ ${diff.inDays} أيام'
        : french
            ? 'il y a ${diff.inDays} jours'
            : '${diff.inDays} days ago');
  }
  return dateText(time);
}

String money(num value) =>
    LanguageController.instance.lang == AppLang.ar ? egpAr(value) : egpLatin(value);

/// The arrow that means "go on" in the language the customer picked: it points
/// left in Arabic and right in English and French, so a button never points
/// backwards.
IconData continueArrow(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
        ? Icons.arrow_back_rounded
        : Icons.arrow_forward_rounded;

/// The chevron that means "on to the next thing": it points with the reading
/// direction, so a row never points backwards in English.
IconData forwardChevron(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;

/// The arrow that means "back", the other way round.
IconData backArrow(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
        ? Icons.arrow_forward_rounded
        : Icons.arrow_back_rounded;

/// Every string the customer app shows, in the three languages, in one table.
///
/// The order inside each entry is Arabic, English, French — the same order as
/// [AppLang]. A key with an empty entry is not done yet, and the test beside
/// this file refuses it.
const Map<String, List<String>> kStrings = {
  // ── the preview (demo) build ─────────────────────────────────────────────
  'demo.welcomeTitle': [
    'أهلًا بيك في عثمان ماركت',
    'Welcome to Osman Market',
    'Bienvenue chez Osman Market'
  ],
  'demo.welcomeBody': [
    'وضع التجربة شغال. كل الميزات متاحة للتجربة قبل الربط.',
    'Preview mode is on. Every feature is here to try before the server is connected.',
    "Le mode aperçu est activé. Toutes les fonctions sont là pour essayer avant la connexion au serveur."
  ],
  'demo.signInHint': [
    'وضع التجربة: اعمل حساب تجريبي الأول، أو استخدم الدخول السريع',
    'Preview mode: make a demo account first, or use the quick login',
    "Mode aperçu : créez d'abord un compte de démo, ou utilisez la connexion rapide"
  ],
  // ── small shared words ───────────────────────────────────────────────────
  'common.ninePlus': ['٩+', '9+', '9+'],
  'common.close': ['إغلاق', 'Close', 'Fermer'],
  'common.logoLabel': [
    'شعار عثمان ماركت',
    'Osman Market logo',
    'Logo Osman Market'
  ],
  'common.initial': ['ع', 'O', 'O'],
  'common.keyboardHint': [
    'لو الكيبورد مش ظاهرة، اضغط هنا',
    "If the keyboard isn't showing, tap here",
    "Si le clavier n'apparaît pas, touchez ici"
  ],
  'provider.google': ['جوجل', 'Google', 'Google'],
  'provider.facebook': ['فيسبوك', 'Facebook', 'Facebook'],
  'place.locating': [
    'بنحدد موقعك...',
    'Finding your place…',
    'Localisation en cours…'
  ],
  'place.youAreIn': ['أنت في {p}', 'You are in {p}', 'Vous êtes à {p}'],
  'place.turnOn': [
    'فعّل الموقع علشان نعرف أنت فين',
    'Turn on location so we know where you are',
    'Activez la localisation pour que nous sachions où vous êtes'
  ],
  'offers.orderNow': ['اطلب الان', 'Order now', 'Commander'],
  'offers.newOffer': ['عرض جديد', 'New offer', 'Nouvelle offre'],
  'offers.code': ['كود الخصم: {code}', 'Code: {code}', 'Code : {code}'],
  'offline.semantics': [
    'لا يوجد اتصال بالإنترنت. يرجى التحقق من اتصالك بالإنترنت وحاول مرة أخرى.',
    'There is no internet connection. Please check your connection and try again.',
    "Il n'y a pas de connexion internet. Vérifiez votre connexion et réessayez."
  ],
  'offline.title': [
    'لا يوجد اتصال\nبالإنترنت',
    'No internet\nconnection',
    'Pas de connexion\ninternet'
  ],
  'offline.body': [
    'يرجى التحقق من اتصالك بالإنترنت\nوحاول مرة أخرى',
    'Please check your connection\nand try again',
    'Vérifiez votre connexion\net réessayez'
  ],
  'offline.retry': ['إعادة المحاولة', 'Try again', 'Réessayer'],
  'splash.tagline': [
    'كل احتياجاتك في مكان واحد',
    'Everything you need in one place',
    'Tout ce qu’il vous faut au même endroit'
  ],
  'rate.loadError': [
    'مقدرناش نحمّل التقييم. جرّب تفتح الطلب تاني',
    "We couldn't load the rating. Try opening the order again.",
    "Impossible de charger l'évaluation. Rouvrez la commande."
  ],
  'rate.saveError': [
    'التقييم متحفظش. لازم الطلب يكون متسلّم ومتسجل عليه كابتن',
    "The rating was not saved. The order has to be delivered and have a driver on it.",
    "L'évaluation n'a pas été enregistrée. La commande doit être livrée et avoir un chauffeur."
  ],
  'rate.thanks': [
    'شكرًا على تقييمك',
    'Thank you for your rating',
    'Merci pour votre évaluation'
  ],
  'rate.prompt': [
    'قيّم تجربة التوصيل',
    'Rate the delivery',
    'Évaluez la livraison'
  ],
  'rate.starOf': ['{i} من {n}', '{i} of {n}', '{i} sur {n}'],
  'rate.comment': [
    'تعليق اختياري',
    'Comment (optional)',
    'Commentaire (facultatif)'
  ],
  'rate.send': ['إرسال التقييم', 'Send the rating', "Envoyer l'évaluation"],
  'rate.demoNote': [
    'تقييم تجريبي محفوظ على الجهاز فقط',
    'A demo rating kept on this phone only',
    'Une évaluation de démo gardée sur ce téléphone seulement'
  ],
  'rate.reload': [
    'إعادة تحميل التقييم',
    'Reload the rating',
    "Recharger l'évaluation"
  ],
  'rate.summary': [
    '{a} من 5 • {n} تقييم',
    '{a} of 5 • {n} ratings',
    '{a} sur 5 • {n} évaluations'
  ],
  'rate.summaryNone': [
    'لسه مفيش متوسط تقييم متاح',
    'No average rating yet',
    "Pas encore de note moyenne"
  ],
  'pay.dateLine': ['{d} {m}، {t}', '{d} {m}, {t}', '{d} {m}, {t}'],
  // ── the lock screen ──────────────────────────────────────────────────────
  'lock.reason': [
    'افتح عثمان ماركت ببصمة إصبعك',
    'Open Osman Market with your fingerprint',
    "Ouvrir Osman Market avec votre empreinte"
  ],
  'lock.error': [
    'مقدرناش نتأكد من البصمة. جرّب تاني.',
    "We couldn't check the fingerprint. Try again.",
    "Impossible de vérifier l'empreinte. Réessayez."
  ],
  'lock.welcomeBack': ['أهلاً بيك تاني', 'Welcome back', 'Bon retour'],
  'lock.welcome': ['أهلاً {name}', 'Welcome, {name}', 'Bienvenue, {name}'],
  'lock.prompt': [
    'المس البصمة علشان تفتح التطبيق',
    'Touch the fingerprint to open the app',
    "Touchez l'empreinte pour ouvrir l'application"
  ],
  'lock.opening': ['بنفتح...', 'Opening…', 'Ouverture…'],
  'lock.open': [
    'افتح بالبصمة',
    'Open with the fingerprint',
    "Ouvrir avec l'empreinte"
  ],
  'lock.usePin': ['استخدم رقمك السري', 'Use your PIN', 'Utiliser votre code'],
  // ── the product gallery ──────────────────────────────────────────────────
  'gallery.unavailable': [
    'المنتج ده مش متاح دلوقتي',
    'This product is not available right now',
    "Ce produit n'est pas disponible pour l'instant"
  ],
  'gallery.tagline': [
    'كل اللي أنت محتاجه في مكان واحد',
    'Everything you need in one place',
    'Tout ce qu’il vous faut au même endroit'
  ],
  'gallery.count': ['{n} صورة', '{n} photos', '{n} photos'],
  'gallery.empty': [
    'مفيش صور دلوقتي',
    'No photos right now',
    "Pas de photos pour l'instant"
  ],
  'gallery.emptyBody': [
    'لسه بنجهز صور المنتجات. جرّب تاني بعد شوية.',
    'We are still preparing the product photos. Try again in a little while.',
    "Nous préparons encore les photos des produits. Réessayez dans un moment."
  ],
  'gallery.outOfStock': ['غير متوفر', 'Out of stock', 'Indisponible'],
  // ── brands, home, offers, the card checkout ──────────────────────────────
  'brands.note': [
    'المنتجات بتتحدث من كتالوج الماركت.',
    "The products are updated from the market's catalogue.",
    'Les produits sont mis à jour depuis le catalogue du marché.'
  ],
  'brands.more': ['حمّل المزيد', 'Load more', 'Charger plus'],
  'product.category': ['القسم: {c}', 'Section: {c}', 'Rayon : {c}'],
  'product.perUnit': ['للوحدة', 'per unit', "l'unité"],
  'home.otherBrands': ['ماركات تانية', 'Other brands', "D'autres marques"],
  'offers.title': ['عروض خاصة', 'Special offers', 'Offres spéciales'],
  'pay.cardTitle': ['الدفع بالكارد', 'Pay by card', 'Payer par carte'],
  // ── the account page, its sheets and its forms ───────────────────────────
  'account.favTitle': ['المفضلة', 'Favourites', 'Favoris'],
  'account.favEmpty': [
    'مفيش مفضلة لسه',
    'No favourites yet',
    'Pas encore de favoris'
  ],
  'account.favEmptyBody': [
    'دوس على القلب في أي منتج وهتلاقيه هنا.',
    'Tap the heart on any product and you will find it here.',
    'Touchez le cœur sur un produit et vous le trouverez ici.'
  ],
  'account.payProtection': [
    'حماية الدفع',
    'Payment protection',
    'Protection du paiement'
  ],
  'account.payProtectionBody': [
    '١. بتأكد العملية بالبصمة أو Face ID أو رقمك السري.\n\n{charge}\n\n٣. المتجر بيراجع الطلب ويأكد التوفر.\n\n{merchant}\n\n{refund}',
    '1. You confirm the payment with your fingerprint, Face ID or your PIN.\n\n{charge}\n\n3. The shop reviews the order and confirms it is available.\n\n{merchant}\n\n{refund}',
    "1. Vous confirmez le paiement par empreinte, Face ID ou votre code.\n\n{charge}\n\n3. La boutique vérifie la commande et confirme la disponibilité.\n\n{merchant}\n\n{refund}"
  ],
  'account.aboutTagline': [
    'تسوق أسرع، دفع أأمن، وتوصيل لحد باب البيت.',
    'Faster shopping, safer payment, delivery to your door.',
    'Des courses plus rapides, un paiement plus sûr, la livraison à votre porte.'
  ],
  'account.whatsappSignup': [
    'تأكيد رقمك',
    'Number confirmation',
    'Confirmation du numéro'
  ],
  'account.zonesGpsBody': [
    'تحديد منطقتك تلقائيًا والتصويت للمناطق الجديدة.',
    'Your zone found for you, and a vote for new areas.',
    'Votre zone trouvée automatiquement et un vote pour les nouveaux quartiers.'
  ],
  'account.logoutTitle': ['تسجيل الخروج؟', 'Sign out?', 'Se déconnecter ?'],
  'account.logoutBody': [
    'هتخرج من حسابك، والسلة والطلبات المحلية هتتمسح من الجهاز.',
    'You will leave your account, and the cart and local orders will be cleared from this phone.',
    'Vous quitterez votre compte, et le panier et les commandes locales seront effacés de ce téléphone.'
  ],
  'account.pinWrongCurrent': [
    'الرقم السري الحالي غلط',
    'The current PIN is wrong',
    'Le code actuel est faux'
  ],
  'account.pinMismatch': [
    'الرقمين مش متطابقين',
    'The two PINs do not match',
    'Les deux codes ne correspondent pas'
  ],
  'account.pinChangeTitle': [
    'تغيير الرقم السري',
    'Change the PIN',
    'Changer le code'
  ],
  'account.pinChangeSub': [
    '٤ أرقام تستخدمها في تأكيد الدفع',
    '4 digits you use to confirm a payment',
    '4 chiffres que vous utilisez pour confirmer un paiement'
  ],
  'account.pinCurrent': ['الرقم الحالي', 'Current PIN', 'Code actuel'],
  'account.pinNew': ['الرقم الجديد', 'New PIN', 'Nouveau code'],
  'account.pinConfirm': [
    'تأكيد الرقم الجديد',
    'Confirm the new PIN',
    'Confirmer le nouveau code'
  ],
  'account.pinSave': ['حفظ الرقم السري', 'Save the PIN', 'Enregistrer le code'],
  'account.addrTitle': [
    'عنوان التوصيل',
    'Delivery address',
    'Adresse de livraison'
  ],
  'account.addrZone': ['الزون: {z}', 'Zone: {z}', 'Zone : {z}'],
  'account.addrReceiver': [
    'اسم المستلم',
    'Receiver name',
    'Nom du destinataire'
  ],
  'account.addrPhone': ['رقم الموبايل', 'Mobile number', 'Numéro de mobile'],
  'account.addrLabel': [
    'اسم العنوان (البيت / الشغل)',
    'Address name (home / work)',
    "Nom de l'adresse (maison / travail)"
  ],
  'account.addrDetails': [
    'تفاصيل العنوان',
    "The address's details",
    "Détails de l'adresse"
  ],
  'account.addrSave': [
    'حفظ العنوان',
    "Save the address",
    "Enregistrer l'adresse"
  ],
  'account.addrHome': ['البيت', 'Home', 'Maison'],
  // ── عثمان باي, the wallet ────────────────────────────────────────────────
  'pay.brand': ['عثمان باي', 'Osman Pay', 'Osman Pay'],
  'pay.customerDefault': ['عميل عثمان', 'Osman customer', 'Client Osman'],
  'pay.errPrimary': [
    'مقدرناش نخليه أساسي. جرّب تاني.',
    "We couldn't make it the main card. Try again.",
    "Impossible d'en faire la carte principale. Réessayez."
  ],
  'pay.errDelete': [
    'مقدرناش نمسح الكارت. جرّب تاني.',
    "We couldn't delete the card. Try again.",
    'Impossible de supprimer la carte. Réessayez.'
  ],
  'pay.addCard': ['إضافة كارت', 'Add a card', 'Ajouter une carte'],
  'pay.addCardSub': [
    'الكارت بيتحفظ أول ما تدفع بيه في طلب.',
    'The card is saved as soon as you pay for an order with it.',
    'La carte est enregistrée dès que vous payez une commande avec.'
  ],
  'pay.addCardBody': [
    'حفظ الكروت لسه مش مفعّل في النسخة دي. أول ما يتفعّل، هيتحفظ كارتك لوحده أول ما تدفع، وتلاقيه هنا.',
    'Saving cards is not switched on in this version yet. Once it is, your card is kept on its own the first time you pay, and you will find it here.',
    "L'enregistrement des cartes n'est pas encore activé dans cette version. Dès qu'il le sera, votre carte sera conservée dès votre premier paiement et vous la trouverez ici."
  ],
  'pay.noEntries': [
    'مفيش حركات في الفلتر ده',
    'No movements in this filter',
    'Aucun mouvement dans ce filtre'
  ],
  'pay.itemsOne': ['منتج واحد', '1 item', '1 article'],
  'pay.itemsTwo': ['منتجين', '2 items', '2 articles'],
  'pay.itemsMany': ['{n} منتجات', '{n} items', '{n} articles'],
  // ── signing in with a social account ─────────────────────────────────────
  'auth.googleTitle': [
    'الدخول بحساب جوجل',
    'Sign in with Google',
    'Se connecter avec Google'
  ],
  'auth.googleBody': [
    'محتاج المتجر يعمل مشروع في Google Cloud ويطلع Client ID للتطبيق، وبعدها بيتحط في إعدادات البناء. الإعداد مجاني وبياخد حوالي ٢٠ دقيقة، وبعدها الدخول بيبقى بضغطة واحدة. لحد ساعتها سجّل برقم الموبايل، وهو شغال عادي من غير أي تكلفة.',
    'The shop needs a Google Cloud project and a Client ID for the app, which then goes into the build settings. The setup is free and takes about 20 minutes, and after that signing in is one tap. Until then, sign up with your mobile number; it works normally at no cost.',
    "La boutique a besoin d'un projet Google Cloud et d'un Client ID pour l'application, ajouté ensuite aux réglages de build. La configuration est gratuite et prend environ 20 minutes ; ensuite la connexion se fait en un geste. D'ici là, inscrivez-vous avec votre numéro de mobile, qui fonctionne normalement et sans frais."
  ],
  'auth.facebookTitle': [
    'الدخول بفيسبوك',
    'Sign in with Facebook',
    'Se connecter avec Facebook'
  ],
  'auth.facebookBody': [
    'محتاج المتجر يعمل تطبيق في Facebook for Developers وياخد App ID ويعدّي مراجعة الأذونات. مجاني، بس المراجعة بتاخد كام يوم. لحد ساعتها سجّل برقم الموبايل.',
    'The shop needs an app in Facebook for Developers, an App ID and a pass through the permission review. It is free, but the review takes a few days. Until then, sign up with your mobile number.',
    "La boutique a besoin d'une application dans Facebook for Developers, d'un App ID et de passer la revue des autorisations. C'est gratuit, mais la revue prend quelques jours. D'ici là, inscrivez-vous avec votre numéro de mobile."
  ],
  'auth.appleTitle': [
    'الدخول بآي كلاود (Apple)',
    'Sign in with Apple',
    'Se connecter avec Apple'
  ],
  'auth.appleBody': [
    'تسجيل الدخول بآي كلاود على أندرويد محتاج حساب Apple Developer مدفوع (٩٩ دولار في السنة) وSign in with Apple مفعّل. من غير الحساب المدفوع الاختيار ده مش بيشتغل على أندرويد خالص، وعلى الآيفون بس هو اللي بيشتغل. عشان كده الأسهل دلوقتي: سجّل برقم الموبايل.',
    'Sign in with Apple on Android needs a paid Apple Developer account (99 dollars a year) and Sign in with Apple switched on. Without the paid account this option does not work on Android at all, and on iPhone it is the only one that works. So for now the easy way is to sign up with your mobile number.',
    "Se connecter avec Apple sur Android exige un compte Apple Developer payant (99 dollars par an) et l'option Sign in with Apple activée. Sans le compte payant, cette option ne fonctionne pas du tout sur Android, et sur iPhone c'est la seule qui marche. Pour l'instant, le plus simple est donc de s'inscrire avec votre numéro de mobile."
  ],
  // ── address on the map ───────────────────────────────────────────────────
  'map.title': [
    'حدد عنوانك على الخريطة',
    'Set your address on the map',
    'Placez votre adresse sur la carte'
  ],
  'map.gpsHint': [
    'موقعك من الـ GPS، أو اضغط على الخريطة',
    'Your GPS position, or tap the map',
    'Votre position GPS, ou touchez la carte'
  ],
  'map.searchByName': ['ابحث بالاسم', 'Search by name', 'Chercher par nom'],
  'map.locating': [
    'بنحدد موقعك',
    'Finding your location',
    'Localisation en cours'
  ],
  'map.myLocation': [
    'حدد مكاني الحالي',
    'Use my current place',
    'Utiliser ma position'
  ],
  'map.exactPoint': [
    'النقطة بالظبط: {p}',
    'The exact point: {p}',
    'Le point exact : {p}'
  ],
  'map.noPoint': [
    'لسه محددتش مكان الاستلام',
    'You have not picked the pickup place yet',
    "Vous n'avez pas encore choisi le lieu de retrait"
  ],
  'map.outOfZone': [
    'المكان خارج نطاق التوصيل حاليًا',
    'This place is outside the delivery area right now',
    "Ce lieu est hors de la zone de livraison pour l'instant"
  ],
  'map.zoneLine': [
    '{z} • التوصيل {f} • {m} دقيقة',
    '{z} • Delivery {f} • {m} min',
    '{z} • Livraison {f} • {m} min'
  ],
  'map.confirm': ['تأكيد المكان', 'Confirm the place', 'Confirmer le lieu'],
  // ── address search and the home-pin check ────────────────────────────────
  'addrSearch.noResults': [
    'مفيش نتايج. جرّب تكتب اسم الشارع أو المنطقة.',
    'No results. Try the street or area name.',
    "Aucun résultat. Essayez le nom de la rue ou du quartier."
  ],
  'addrSearch.hint': [
    'اكتب اسم الشارع أو المنطقة',
    'Type the street or area name',
    'Saisissez la rue ou le quartier'
  ],
  'addrSearch.confirmTitle': [
    'تأكيد مكان البيت',
    'Confirm the home place',
    'Confirmer le lieu du domicile'
  ],
  'addrSearch.far': [
    'النقطة دي بعيدة عن أي شارع معروف. لو ده مكان البيت فعلًا كمّل، وإلا ارجع وحرّك الدبوس.',
    'This point is far from any known street. If this really is the home, go on; otherwise go back and move the pin.',
    "Ce point est loin de toute rue connue. Si c'est vraiment le domicile, continuez ; sinon revenez et déplacez le repère."
  ],
  'addrSearch.near': [
    'أقرب عنوان معروف على بعد {d} متر ({a}). لو ده مكان البيت فعلًا كمّل.',
    'The nearest known address is {d} m away ({a}). If this really is the home, go on.',
    "L'adresse connue la plus proche est à {d} m ({a}). Si c'est vraiment le domicile, continuez."
  ],
  'addrSearch.adjust': [
    'هرجع أظبط الدبوس',
    'I will adjust the pin',
    'Je vais ajuster le repère'
  ],
  'addrSearch.yes': [
    'أيوه، ده مكان البيت',
    'Yes, this is the home',
    "Oui, c'est le domicile"
  ],
  // ── notifications ────────────────────────────────────────────────────────
  'notif.title': ['الإشعارات', 'Notifications', 'Notifications'],
  'notif.subNew': [
    'عندك {n} إشعار جديد',
    'You have {n} new notifications',
    'Vous avez {n} nouvelles notifications'
  ],
  'notif.subAll': [
    'كل حاجة متابعة أول بأول',
    'Everything follows along as it happens',
    'Tout suit au fur et à mesure'
  ],
  'notif.markAll': ['تعليم الكل', 'Mark all', 'Tout marquer'],
  'notif.fAll': ['الكل', 'All', 'Tout'],
  'notif.fOrders': ['الطلبات', 'Orders', 'Commandes'],
  'notif.fPay': ['الدفع', 'Payment', 'Paiement'],
  'notif.fOffers': ['العروض', 'Offers', 'Offres'],
  'notif.fAccount': ['الحساب', 'Account', 'Compte'],
  'notif.fZone': ['الزون', 'Zone', 'Zone'],
  'notif.empty': [
    'مفيش إشعارات هنا',
    'No notifications here',
    'Aucune notification ici'
  ],
  'notif.emptyBody': [
    'هنبلغك أول ما يحصل جديد في طلباتك أو عروضنا أو منطقتك.',
    'We will tell you as soon as something new happens with your orders, our offers or your zone.',
    'Nous vous préviendrons dès que du nouveau arrive sur vos commandes, nos offres ou votre zone.'
  ],
  // ── عثمان, the assistant ─────────────────────────────────────────────────
  'assist.intro': [
    'أهلاً بيك. أنا عثمان، مساعدك في عثمان ماركت. اسألني عن طلبك، التوصيل، العروض، أو أي منتج بتدور عليه.',
    'Welcome. I am Osman, your assistant at Osman Market. Ask me about your order, delivery, the offers, or any product you are looking for.',
    'Bienvenue. Je suis Osman, votre assistant chez Osman Market. Posez-moi une question sur votre commande, la livraison, les offres ou un produit que vous cherchez.'
  ],
  'assist.openOrders': [
    'افتح طلباتي',
    'Open my orders',
    'Ouvrir mes commandes'
  ],
  'assist.openCart': ['افتح السلة', 'Open the cart', 'Ouvrir le panier'],
  'assist.openOffers': ['شوف العروض', 'See the offers', 'Voir les offres'],
  'assist.openSupport': [
    'الدعم والشكاوى',
    'Support and complaints',
    'Aide et réclamations'
  ],
  'assist.open': ['افتح', 'Open', 'Ouvrir'],
  'assist.initial': ['ع', 'O', 'O'],
  'assist.name': ['عثمان', 'Osman', 'Osman'],
  'assist.role': [
    'مساعدك في الماركت',
    'Your assistant in the market',
    'Votre assistant au marché'
  ],
  'assist.hint': ['اسأل عثمان…', 'Ask Osman…', 'Demandez à Osman…'],
  // ── the bar ──────────────────────────────────────────────────────────────
  'account.ordersWord': ['طلب', 'Orders', 'Commandes'],
  'account.pointsWord': ['نقطة', 'Points', 'Points'],
  'account.savedWord': ['وفّرت', 'Saved', 'Économisé'],
  'login.remember': ['تذكرني', 'Remember me', 'Se souvenir de moi'],
  'login.forgot': [
    'هل نسيت كلمة المرور؟',
    'Forgot the password?',
    'Mot de passe oublié ?'
  ],
  'login.signIn': ['تسجيل الدخول', 'Sign in', 'Se connecter'],
  'login.createAccount': [
    'إنشاء حساب جديد',
    'Create a new account',
    'Créer un compte'
  ],
  'login.biometric': [
    'دخول بالبصمة أو Face ID',
    'Sign in with the fingerprint or Face ID',
    'Connexion par empreinte ou Face ID'
  ],
  'login.quickDemo': [
    'دخول سريع للتجربة',
    'Quick demo login',
    'Connexion démo rapide'
  ],
  'shop.name': ['عثمان ماركت', 'Osman Market', 'Osman Market'],
  'nav.home': ['الرئيسية', 'Home', 'Accueil'],
  'nav.categories': ['الفئات', 'Categories', 'Catégories'],
  'nav.orders': ['الطلبات', 'Orders', 'Commandes'],
  'nav.pay': ['عثمان باي', 'Osman Pay', 'Osman Pay'],
  'nav.cart': ['السلة', 'Cart', 'Panier'],
  'nav.more': ['المزيد', 'More', 'Plus'],

  // ── the language switch itself ───────────────────────────────────────────
  'lang.title': ['اللغة', 'Language', 'Langue'],
  'lang.subtitle': [
    'التطبيق هيفتح باللغة دي في كل مرة',
    'The app opens in this language from now on',
    'L\'application s\'ouvrira dans cette langue',
  ],

  // ── عثمان باي ────────────────────────────────────────────────────────────
  'pay.cards': ['كروتك', 'Your cards', 'Vos cartes'],
  // The count on its own. The limit is not a second fact to read here: it
  // lives with the add button, where it explains why the button is off.
  'pay.noCards': [
    'مفيش كروت محفوظة',
    'No saved cards',
    'Aucune carte enregistrée'
  ],
  'pay.oneCard': ['كارت واحد محفوظ', 'One saved card', 'Une carte enregistrée'],
  'pay.twoCards': [
    'كرتين محفوظين',
    'Two saved cards',
    'Deux cartes enregistrées'
  ],
  'pay.cardsCount': [
    '{count} كروت محفوظة',
    '{count} saved cards',
    '{count} cartes enregistrées',
  ],
  'pay.delete': ['امسح', 'Delete', 'Supprimer'],
  'pay.makePrimary': ['خليه أساسي', 'Make primary', 'Définir par défaut'],
  'pay.limit': [
    'وصلت للحد الأقصى — ٣ كروت. امسح كارت عشان تضيف جديد.',
    'You have reached the limit of 3 cards. Delete one to add another.',
    'Vous avez atteint la limite de 3 cartes. Supprimez-en une pour en ajouter une autre.',
  ],
  'pay.emptyTitle': [
    'لسه مفيش كارت محفوظ',
    'No saved card yet',
    'Aucune carte enregistrée',
  ],
  'pay.emptyBody': [
    'أول ما تدفع بكارت في طلب، بنسألك تحفظه هنا عشان تدفع أسرع المرة الجاية.',
    'When you pay by card on an order, we offer to save it here so the next payment is faster.',
    'Lors d\'un paiement par carte, nous vous proposons de l\'enregistrer ici pour payer plus vite la prochaine fois.',
  ],
  'pay.transactions': [
    'معاملاتك مع عثمان',
    'Your movements',
    'Vos mouvements',
  ],
  'pay.allMovements': ['كل الحركات', 'See all', 'Tout voir'],
  'pay.filterAll': ['الكل', 'All', 'Tout'],
  'pay.filterPaid': ['مدفوع', 'Paid', 'Payé'],
  'pay.filterRefunded': ['مسترد', 'Refunded', 'Remboursé'],
  'pay.filterAdjust': ['تعديل سعر', 'Price change', 'Ajustement'],
  'pay.noMovements': [
    'لسه مفيش حركات على كروتك',
    'No movements yet',
    'Aucun mouvement pour l\'instant',
  ],
  'pay.noMovementsBody': [
    'أول ما تدفع بكارت في طلب، هتلاقي الحركة هنا.',
    'Your first card payment will appear here.',
    'Votre premier paiement par carte apparaîtra ici.',
  ],
  'pay.accountEntry': [
    'حسابي وبياناتي',
    'My account',
    'Mon compte',
  ],
  'pay.accountEntryBody': [
    'العنوان، النقاط، كارت العضوية، الإشعارات والدعم',
    'Address, points, membership card, notifications and support',
    'Adresse, points, carte de fidélité, notifications et support',
  ],
  'pay.holder': ['حامل الكارت', 'Card holder', 'Titulaire'],
  'pay.expires': ['ينتهي', 'Expires', 'Expire'],
  'pay.secureWallet': ['محفظة آمنة', 'Secure wallet', 'Portefeuille sécurisé'],
  'pay.confirmDeleteTitle': [
    'تمسح الكارت؟',
    'Delete this card?',
    'Supprimer cette carte ?',
  ],
  'pay.confirmDeleteBody': [
    'الكارت اللي آخره {last4} هيتشال من هنا. الطلبات اللي اتدفعت بيه مش هتتأثر.',
    'The card ending {last4} will be removed. Orders you paid with it are not affected.',
    'La carte se terminant par {last4} sera supprimée. Les commandes payées avec elle ne changent pas.',
  ],
  'common.back': ['رجوع', 'Back', 'Retour'],
  'common.cancel': ['إلغاء', 'Cancel', 'Annuler'],
  'common.delete': ['امسح', 'Delete', 'Supprimer'],
  'common.ok': ['تمام', 'OK', 'D\'accord'],

  // ── order status ─────────────────────────────────────────────────────────
  'status.awaitingPayment': [
    'بانتظار الدفع',
    'Awaiting payment',
    'En attente de paiement'
  ],
  'status.awaitingMerchant': [
    'بانتظار تأكيد المتجر',
    'Awaiting the shop',
    'En attente de la boutique'
  ],
  'status.confirmed': [
    'تم تأكيد الطلب',
    'Order confirmed',
    'Commande confirmée'
  ],
  'status.preparing': ['جاري التجهيز', 'Being prepared', 'En préparation'],
  'status.onTheWay': ['في الطريق إليك', 'On the way', 'En route'],
  'status.delivered': ['تم التوصيل', 'Delivered', 'Livrée'],
  'status.cancelled': ['ملغي', 'Cancelled', 'Annulée'],

  'statusHint.awaitingPayment': [
    'الطلب لسه موصلش للمتجر. كمّل الدفع وطلبك يروح على طول.',
    'The order has not reached the shop yet. Finish the payment and it goes straight through.',
    'La commande n est pas encore arrivée à la boutique. Terminez le paiement et elle part aussitôt.',
  ],
  'statusHint.awaitingMerchant': [
    'فلوسك محجوزة فقط، ومش هتتخصم غير لما المتجر يأكد الطلب.',
    'Your money is only held, and is charged once the shop confirms the order.',
    'Votre argent est seulement réservé et sera débité quand la boutique confirme.',
  ],
  'statusHint.confirmed': [
    'المتجر وافق على طلبك وبدأ التجهيز.',
    'The shop accepted your order and started preparing it.',
    'La boutique a accepté votre commande et a commencé à la préparer.',
  ],
  'statusHint.preparing': [
    'بنجهز طلبك بأسرع وقت.',
    'We are preparing your order as fast as we can.',
    'Nous préparons votre commande au plus vite.',
  ],
  'statusHint.onTheWay': [
    'الكابتن في الطريق ليك.',
    'The captain is on the way to you.',
    'Le livreur est en route.',
  ],
  'statusHint.delivered': [
    'بالهنا والشفا! نورتنا.',
    'Enjoy it! Thanks for shopping with us.',
    'Bon appétit ! Merci de votre visite.',
  ],
  'statusHint.cancelled': [
    'تم إلغاء الطلب وإرجاع المبلغ المحجوز.',
    'The order was cancelled and the money released.',
    'La commande a été annulée et le montant libéré.',
  ],

  // ── how the money stands ─────────────────────────────────────────────────
  'payState.none': ['لم يتم الدفع', 'Not paid', 'Non payé'],
  'payState.authorized': ['المبلغ محجوز', 'Amount held', 'Montant réservé'],
  'payState.captured': ['تم الخصم', 'Charged', 'Débité'],
  'payState.cashOnDelivery': [
    'كاش عند الاستلام',
    'Cash on delivery',
    'Paiement à la livraison'
  ],
  'payState.failed': ['فشلت العملية', 'Payment failed', 'Paiement échoué'],
  'payState.refunded': ['تم الاسترجاع', 'Refunded', 'Remboursé'],

  // ── how the customer pays ────────────────────────────────────────────────
  'method.cash': [
    'الدفع عند الاستلام',
    'Cash on delivery',
    'Paiement à la livraison'
  ],
  'method.card': ['بطاقة بنكية', 'Bank card', 'Carte bancaire'],
  'method.fawry': ['فوري', 'Fawry', 'Fawry'],
  'method.wallet': [
    'محفظة إلكترونية',
    'Mobile wallet',
    'Portefeuille mobile',
  ],
  'method.osmanPay': [
    'محفظة عثمان باي',
    'Osman Pay wallet',
    'Portefeuille Osman Pay',
  ],
  'method.walletBalance': [
    'رصيدك {balance}',
    'Your balance: {balance}',
    'Votre solde : {balance}',
  ],
  'method.walletShort': [
    'رصيدك {balance} ومش كافي لطلب {total}',
    'Your balance {balance} does not cover the {total} order',
    'Votre solde {balance} ne couvre pas la commande de {total}',
  ],
  'method.cashSub': [
    'ادفع كاش للمندوب بعد تأكيد الطلب',
    'Pay the captain in cash after the order is confirmed',
    'Payez le livreur en espèces après confirmation',
  ],
  'method.cardSub': [
    'فيزا / ماستركارد',
    'Visa / Mastercard',
    'Visa / Mastercard'
  ],
  'method.fawrySub': [
    'كود دفع من أي منفذ فوري',
    'A payment code from any Fawry outlet',
    'Un code de paiement dans n importe quel point Fawry',
  ],
  'method.walletSub': [
    'فودافون كاش · أورنج كاش · وي كاش · اتصالات كاش',
    'Vodafone Cash · Orange Cash · WE Pay · Etisalat Cash',
    'Vodafone Cash · Orange Cash · WE Pay · Etisalat Cash',
  ],
  'method.osmanPaySub': [
    'سهل وسريع',
    'Quick and easy',
    'Simple et rapide',
  ],
  // ── orders ───────────────────────────────────────────────────────────────
  'orders.title': ['طلباتي', 'My orders', 'Mes commandes'],
  'orders.subtitleEmpty': [
    'تابع طلبك خطوة بخطوة',
    'Follow your order step by step',
    'Suivez votre commande étape par étape'
  ],
  'orders.subtitleActive': [
    'عندك {count} طلب شغّال',
    'You have {count} orders in progress',
    'Vous avez {count} commandes en cours',
  ],
  'orders.subtitleCounts': [
    '{active} طلب جاري · {past} سابق',
    '{active} in progress · {past} past',
    '{active} en cours · {past} passées',
  ],
  'orders.heroTitle': [
    'طلبك في أيد أمينة',
    'Your order is in safe hands',
    'Votre commande est entre de bonnes mains',
  ],
  'orders.heroBody': [
    'مش هيتخصم غير بعد تأكيد المتجر',
    'You are only charged after the shop confirms',
    'Vous ne payez qu\'après confirmation du magasin',
  ],
  'orders.emptyPastTitle': [
    'مفيش طلبات سابقة',
    'No past orders',
    'Aucune commande passée'
  ],
  'orders.emptyNowTitle': [
    'مفيش طلبات جارية',
    'No orders in progress',
    'Aucune commande en cours'
  ],
  'orders.emptyPastBody': [
    'أول ما تخلص أول طلب، هتلاقيه هنا مع كل التفاصيل.',
    'Your first finished order will be here with every detail.',
    'Votre première commande terminée apparaîtra ici avec tous les détails.',
  ],
  'orders.emptyNowBody': [
    'اختار اللي نفسك فيه من الأقسام، وطلبك هيظهر هنا لحظة بلحظة.',
    'Pick what you like from the categories and your order appears here, moment by moment.',
    'Choisissez ce qui vous plaît dans les catégories et votre commande apparaîtra ici, au fur et à mesure.',
  ],
  'orders.orderNow': ['اطلب دلوقتي', 'Order now', 'Commander'],
  'orders.startShopping': [
    'ابدأ التسوق',
    'Start shopping',
    'Commencer les achats'
  ],
  'orders.unsent': [
    '{count} طلب لسه ما وصلش للمتجر',
    '{count} orders have not reached the shop yet',
    '{count} commandes ne sont pas encore arrivées à la boutique',
  ],
  'orders.protected': [
    'الدفع محمي: مش بيتخصم غير بعد تأكيد المتجر.',
    'Payment protected: nothing is charged before the shop confirms.',
    'Paiement protégé : rien nest débité avant la confirmation de la boutique.',
  ],
  'orders.synced': ['تم المزامنة', 'Synced', 'Synchronisé'],
  'orders.chat': ['محادثة الطلب', 'Order chat', 'Discussion de la commande'],
  'orders.chatFor': [
    'محادثة طلب {code}',
    'Chat for order {code}',
    'Discussion de la commande {code}'
  ],
  'orders.items': ['{count} منتج', '{count} items', '{count} articles'],
  'orders.showPast': ['السابقة', 'Past', 'Passées'],
  'orders.showNow': ['الجارية', 'In progress', 'En cours'],
  // ── home ─────────────────────────────────────────────────────────────────
  'home.locate': ['تحديد', 'Locate', 'Localiser'],
  'home.locating': ['بندور...', 'Locating…', 'Localisation…'],
  'home.searchResults': [
    'نتائج البحث ({count})',
    'Search results ({count})',
    'Résultats de recherche ({count})',
  ],
  'home.noResults': [
    'مفيش نتائج لـ "{query}"',
    'No results for "{query}"',
    'Aucun résultat pour « {query} »',
  ],
  // ── shared bits of a card ────────────────────────────────────────────────
  'ui.discount': ['خصم {percent}%', '{percent}% off', '-{percent}%'],
  'ui.discountWord': ['خصم', 'OFF', 'REMISE'],
  'ui.percentOnly': ['{percent}٪', '{percent}%', '{percent}%'],
  'ui.savedAmount': [
    'وفّرت {amount} جنيه',
    'You saved {amount}',
    'Économisé {amount}',
  ],
  'ui.minutes': ['{count} دقيقة', '{count} min', '{count} min'],
  'ui.km': ['{count} كم', '{count} km', '{count} km'],
  // ── account ──────────────────────────────────────────────────────────────
  'account.title': ['حسابي', 'My account', 'Mon compte'],
  'account.subtitle': [
    'كل حاجة عنك في مكان واحد',
    'Everything about you in one place',
    'Tout sur vous au même endroit'
  ],
  'account.security': [
    'الأمان والخصوصية',
    'Security and privacy',
    'Sécurité et confidentialité'
  ],
  'account.help': ['المساعدة', 'Help', 'Aide'],
  'account.version': [
    'الإصدار {version}',
    'Version {version}',
    'Version {version}'
  ],
  'account.points': [
    '{points} نقطة • اضغط لتكبير الكود',
    '{points} points • tap to enlarge the code',
    '{points} points • appuyez pour agrandir le code',
  ],
  'account.biometricsOn': ['مفعّلة', 'On', 'Activée'],
  'account.biometricsOff': ['مقفولة', 'Off', 'Désactivée'],
  'account.biometricsLock': [
    'اقفل البصمة',
    'Lock with biometrics',
    'Verrouiller par biométrie'
  ],
  'account.biometricsEnable': [
    'فعّل البصمة',
    'Turn on biometrics',
    'Activer la biométrie'
  ],
  'account.about': [
    'عن التطبيق',
    'About the app',
    'À propos de l\'application'
  ],
  'account.terms': [
    'الشروط والأحكام',
    'Terms and conditions',
    'Conditions générales'
  ],
  'account.termsSub': [
    'الدفع، الوزن، التوصيل، الإلغاء والشكاوى',
    'Payment, weights, delivery, cancellation and complaints',
    'Paiement, poids, livraison, annulation et réclamations',
  ],
  'account.privacy': [
    'سياسة الخصوصية',
    'Privacy policy',
    'Politique de confidentialité'
  ],
  'account.privacySub': [
    'اللي بنجمعه واللي مش بنجمعه',
    'What we collect and what we do not',
    'Ce que nous collectons et ce que nous ne collectons pas',
  ],
  'account.addedToCart': [
    'تمت إضافة {name} للسلة',
    '{name} added to the cart',
    '{name} ajouté au panier',
  ],
  'account.whatsappOtp': [
    'كود بيوصلك على رقمك لتأكيده.',
    'A code sent to your number to confirm it.',
    'Un code envoyé sur votre numéro pour le confirmer.',
  ],
  'account.zonesGps': ['زونات و GPS', 'Zones and GPS', 'Zones et GPS'],
  'account.pushAll': [
    'إشعارات فورية',
    'Instant notifications',
    'Notifications instantanées'
  ],
  'account.pushAllBody': [
    'جوه التطبيق وبره التطبيق لكل تحديث.',
    'In the app and outside it, for every update.',
    'Dans l\'application et en dehors, pour chaque mise à jour.',
  ],
  'account.twoStep': [
    'دفع على مرحلتين',
    'Two-step payment',
    'Paiement en deux étapes'
  ],
  'pay.fraudWarning': [
    'عثمان ماركت عمره ما هيتصل بيك يطلب بيانات الكارت. أي حد يطلبها منك مش من عندنا — اقفل وكلّمنا.',
    'Osman Market never calls you asking for card details. Anyone who does is not us: hang up and reach us in the app.',
    'Osman Market ne vous appelle jamais pour demander des données de carte. Toute personne qui le fait n\'est pas nous : raccrochez et contactez-nous dans l\'application.',
  ],
  // ── the first screen ─────────────────────────────────────────────────────
  'auth.heroTitle': [
    'كل احتياجاتك\nفي مكان واحد',
    'Everything you need\nin one place',
    'Tout ce qu\'il vous faut\nau même endroit',
  ],
  'auth.heroBody': [
    'بقالة، خضار، ألبان وأكتر — من عثمان ماركت لباب بيتك في دقايق.',
    'Groceries, vegetables, dairy and more — from Osman Market to your door in minutes.',
    'Épicerie, légumes, produits laitiers et plus — d\'Osman Market à votre porte en quelques minutes.',
  ],
  'auth.featFast': ['توصيل سريع', 'Fast delivery', 'Livraison rapide'],
  'auth.featFastBody': ['في نفس اليوم', 'Same day', 'Le jour même'],
  'auth.featDeals': [
    'عروض كل يوم',
    'Offers every day',
    'Des offres chaque jour'
  ],
  'auth.featDealsBody': [
    'خصومات حقيقية',
    'Real discounts',
    'De vraies remises'
  ],
  'auth.featSupport': ['دعم ٢٤/٧', 'Support 24/7', 'Assistance 24/7'],
  'auth.featSupportBody': ['في التطبيق', 'In the app', "Dans l'application"],
  'auth.startShopping': ['ابدأ التسوق', 'Start shopping', 'Commencer'],
  'auth.haveAccount': [
    'عندك حساب؟ سجّل دخول',
    'Have an account? Sign in',
    'Vous avez un compte ? Connectez-vous',
  ],
  'auth.quickDemo': [
    'دخول سريع للتجربة',
    'Quick demo login',
    'Connexion démo rapide'
  ],
  // ── signing up ───────────────────────────────────────────────────────────
  'auth.welcomeTitle': ['أهلاً بيك', 'Welcome', 'Bienvenue'],
  'auth.phoneSub': [
    'سجّل برقم موبايلك، وهنبعتلك كود تأكيد على رقمك.',
    'Sign up with your mobile number and we will send a confirmation code to it.',
    'Inscrivez-vous avec votre numéro de mobile et nous vous enverrons un code de confirmation.',
  ],
  'auth.yourName': ['اسمك', 'Your name', 'Votre nom'],
  'auth.nameHint': [
    'مثال: محمد أحمد',
    'e.g. Mohamed Ahmed',
    'ex. Mohamed Ahmed'
  ],
  'auth.phoneNumber': ['رقم الموبايل', 'Mobile number', 'Numéro de mobile'],
  'auth.codeToNumber': [
    'الكود بيوصلك على رقمك خلال ثواني',
    'The code reaches your number in seconds',
    'Le code arrive sur votre numéro en quelques secondes',
  ],
  'auth.sendCode': ['أرسل كود التحقق', 'Send the code', 'Envoyer le code'],
  'auth.agreeTerms': [
    'بالمتابعة أنت موافق على الشروط وسياسة الخصوصية.',
    'By continuing you agree to the terms and the privacy policy.',
    'En continuant, vous acceptez les conditions et la politique de confidentialité.',
  ],
  'auth.orOtherAccount': [
    'أو سجّل بحساب تاني',
    'Or sign up with another account',
    'Ou inscrivez-vous avec un autre compte',
  ],
  'auth.google': ['جوجل (Gmail)', 'Google (Gmail)', 'Google (Gmail)'],
  'auth.facebook': ['فيسبوك', 'Facebook', 'Facebook'],
  'auth.apple': ['آي كلاود (Apple)', 'iCloud (Apple)', 'iCloud (Apple)'],
  'auth.ready': ['متاح', 'Ready', 'Disponible'],
  'auth.notReady': ['محتاج إعداد', 'Needs setup', 'À configurer'],
  'auth.socialFailed': [
    'الدخول مشتغلش، جرّب تاني',
    'That sign-in did not go through. Try again.',
    "Cette connexion n'a pas abouti. Réessayez.",
  ],
  'auth.socialNoAccount': [
    'مقدرناش نكمّل الحساب. جرّب تاني أو سجّل برقم الموبايل',
    'We could not finish the account. Try again, or sign up with your mobile number.',
    "Nous n'avons pas pu finaliser le compte. Réessayez ou inscrivez-vous avec votre numéro de mobile.",
  ],
  'auth.socialPhoneFailed': [
    'مقدرناش نحفظ الرقم، جرّب تاني',
    'We could not save the number. Try again.',
    "Nous n'avons pas pu enregistrer le numéro. Réessayez.",
  ],
  'auth.completeTitle': [
    'كمّل حسابك',
    'Finish your account',
    'Terminez votre compte',
  ],
  'auth.completeBody': [
    'حساب جوجل/فيسبوك مش فيه رقم موبايل، وبنحتاجه عشان الطلب يوصلك والطيار يكلّمك.',
    'A Google or Facebook account carries no mobile number, and the order and the rider need one.',
    "Un compte Google ou Facebook n'a pas de numéro de mobile, et la commande comme le livreur en ont besoin.",
  ],
  'auth.yourPhone': ['رقم الموبايل', 'Mobile number', 'Numéro de mobile'],
  'auth.completeSave': ['يلا نكمّل', 'Save and continue', 'Enregistrer et continuer'],
  'auth.completeCancel': ['إلغاء', 'Cancel', 'Annuler'],
  'auth.completeNameError': [
    'اكتب اسمك الأول والأخير',
    'Write your first and last name',
    'Écrivez votre prénom et nom',
  ],
  'auth.completePhoneError': [
    'اكتب رقم موبايل مصري صحيح (مثال: 01012345678)',
    'Write a valid Egyptian mobile number (for example 01012345678)',
    'Écrivez un numéro de mobile égyptien valide (par exemple 01012345678)',
  ],
  'auth.codeTitle': [
    'كود التأكيد',
    'Confirmation code',
    'Code de confirmation'
  ],
  'auth.sentWhatsapp': [
    'بعتنالك الكود على واتساب رقم {phone}.',
    'We sent the code to your WhatsApp, {phone}.',
    'Nous avons envoyé le code sur votre WhatsApp, {phone}.',
  ],
  'auth.sentToNumber': [
    'بعتنالك كود على رقم {phone}.',
    'We sent a code to {phone}.',
    'Nous avons envoyé un code au {phone}.',
  ],
  'auth.demoCode': [
    'وضع التجربة: كود التأكيد {code}',
    'Demo mode: the confirmation code is {code}',
    'Mode démo : le code est {code}',
  ],
  'auth.confirmAccount': [
    'تأكيد الحساب',
    'Confirm the account',
    'Confirmer le compte'
  ],
  'auth.noCode': ['مستلمتش كود؟', 'Did not get a code?', 'Pas de code ?'],
  'auth.sendOnWhatsappBody': [
    'نبعتلك نفس الكود على واتساب بدل الرسالة.',
    'We can send the same code on WhatsApp instead of the message.',
    'Nous pouvons envoyer le même code sur WhatsApp au lieu du message.',
  ],
  'auth.sendOnWhatsapp': [
    'ابعتلي واتساب',
    'Send it on WhatsApp',
    'Envoyer sur WhatsApp'
  ],
  'auth.codeNotArrived': [
    'الكود موصلش؟',
    'Code not arrived?',
    'Le code n\'arrive pas ?'
  ],
  'auth.resend': ['أرسله تاني', 'Send it again', 'Renvoyer'],
  // ── the sign-up sheet ────────────────────────────────────────────────────
  'signup.createTitle': [
    'إنشاء حساب جديد',
    'Create a new account',
    'Créer un compte'
  ],
  'signup.resetTitle': [
    'استرجاع كلمة المرور',
    'Recover your password',
    'Récupérer votre mot de passe',
  ],
  'signup.createSub': [
    'اكتب بياناتك وكلمة المرور، وهنبعتلك كود تأكيد على رقمك',
    'Enter your details and a password, and we will send a confirmation code to your number',
    'Entrez vos informations et un mot de passe, et nous enverrons un code de confirmation à votre numéro',
  ],
  'signup.resetSub': [
    'اكتب رقمك وكلمة المرور الجديدة، وبعدها أكد التغيير بكود واتساب',
    'Enter your number and a new password, then confirm the change with a WhatsApp code',
    'Entrez votre numéro et un nouveau mot de passe, puis confirmez avec un code WhatsApp',
  ],
  'signup.fullName': ['الاسم الكامل', 'Full name', 'Nom complet'],
  'signup.passwordAgain': [
    'تأكيد كلمة المرور',
    'Confirm the password',
    'Confirmez le mot de passe',
  ],
  'signup.passwordMismatch': [
    'كلمتا المرور مش متطابقتين',
    'The two passwords do not match',
    'Les deux mots de passe ne correspondent pas',
  ],
  'signup.password': ['كلمة المرور', 'Password', 'Mot de passe'],
  'signup.passwordRequired': [
    'اكتب كلمة المرور',
    'Enter a password',
    'Saisissez un mot de passe',
  ],
  'signup.createAccount': [
    'إنشاء الحساب',
    'Create the account',
    'Créer le compte'
  ],
  'signup.sendCode': [
    'أرسل كود التأكيد',
    'Send the confirmation code',
    'Envoyer le code de confirmation',
  ],
  'signup.enterCode': [
    'اكتب كود التأكيد',
    'Enter the confirmation code',
    'Entrez le code de confirmation',
  ],
  'signup.confirmed': [
    'تم تأكيد حسابك',
    'Your account is confirmed',
    'Votre compte est confirmé'
  ],
  'signup.preparing': [
    'جاري تجهيز تسجيل الدخول',
    'Signing you in',
    'Connexion en cours',
  ],
  'signup.codeSentTo': [
    'هنبعتلك كود من ٦ أرقام على {phone}',
    'We will send a 6-digit code to {phone}',
    'Nous enverrons un code à 6 chiffres au {phone}',
  ],
  'signup.demoOnly': [
    'عرض تجريبي فقط. الكود 123456، لا يتم إرسال واتساب',
    'Demo only. The code is 123456, nothing is sent on WhatsApp',
    'Démo uniquement. Le code est 123456, rien n\'est envoyé sur WhatsApp',
  ],
  'signup.resendIn': [
    'إعادة الإرسال بعد {time}',
    'Resend in {time}',
    'Renvoyer dans {time}',
  ],
  'signup.resendNow': [
    'مستلمتش كود؟ ابعت تاني',
    'No code? Send it again',
    'Pas de code ? Renvoyer',
  ],
  'signup.confirmSave': [
    'تأكيد وحفظ',
    'Confirm and save',
    'Confirmer et enregistrer'
  ],
  'signup.editDetails': [
    'تعديل البيانات',
    'Edit the details',
    'Modifier les informations'
  ],
  'signup.iAgree': ['أوافق على ', 'I agree to ', 'J\'accepte '],
  'signup.nameRequired': [
    'اكتب اسمك الكامل',
    'Enter your full name',
    'Entrez votre nom complet'
  ],
  'signup.acceptTermsFirst': [
    'وافق على الشروط والأحكام الأول',
    'Accept the terms first',
    'Acceptez d\'abord les conditions',
  ],
  'signup.providerNotReady': [
    'الدخول ب{provider} لسه مش متاح، استخدم رقم موبايلك',
    'Signing in with {provider} is not available yet, use your mobile number',
    'La connexion avec {provider} n\'est pas encore disponible, utilisez votre numéro',
  ],
  'signup.continuePhone': [
    'متابعة برقم الموبايل',
    'Continue with the mobile number',
    'Continuer avec le numéro de mobile',
  ],
  'signup.continueGoogle': [
    'متابعة بجوجل',
    'Continue with Google',
    'Continuer avec Google'
  ],
  'signup.continueFacebook': [
    'متابعة بفيسبوك',
    'Continue with Facebook',
    'Continuer avec Facebook',
  ],
  // ── the cart ─────────────────────────────────────────────────────────────
  'cart.title': ['السلة', 'Cart', 'Panier'],
  'cart.empty': ['السلة فاضية', 'The cart is empty', 'Le panier est vide'],
  'cart.emptyBody': [
    'لسه مضفتش حاجة. لف على الأقسام واختار اللي نفسك فيه، وهنجهزه لك في دقايق.',
    'Nothing added yet. Go through the sections and pick what you like, and we will have it ready in minutes.',
    'Rien encore. Parcourez les rayons et choisissez ce qui vous plaît, nous le préparons en quelques minutes.',
  ],
  'cart.addFirst': [
    'ضيف أول منتج وابدأ',
    'Add the first item and start',
    'Ajoutez le premier article',
  ],
  'cart.reviewOrder': [
    'راجع طلبك قبل الدفع',
    'Review your order before paying',
    'Vérifiez votre commande avant de payer',
  ],
  'cart.continueOrder': [
    'متابعة الطلب • {total}',
    'Continue the order • {total}',
    'Continuer la commande • {total}',
  ],
  'cart.productsCount': ['{count} منتج', '{count} items', '{count} articles'],
  'cart.signInFirst': [
    'سجّل دخولك الأول عشان تكمل الطلب',
    'Sign in first to finish the order',
    'Connectez-vous d\'abord pour terminer la commande',
  ],
  'cart.goneFirst': [
    'شيل من السلة الأول: {names} — خلص من المتجر',
    'Take out of the cart first: {names} — sold out',
    'Retirez d\'abord du panier : {names} — épuisé',
  ],
  'cart.clearTitle': ['تفضي السلة؟', 'Empty the cart?', 'Vider le panier ?'],
  'cart.clearBody': [
    'كل المنتجات هتتشال من السلة.',
    'Every item will be taken out of the cart.',
    'Tous les articles seront retirés du panier.',
  ],
  'cart.delivery': ['التوصيل', 'Delivery', 'Livraison'],
  'cart.deliveryTo': [
    'التوصيل إلى {zone}',
    'Delivery to {zone}',
    'Livraison à {zone}'
  ],
  'cart.deliveryFee': [
    'رسوم التوصيل {fee}',
    'Delivery fee {fee}',
    'Frais de livraison {fee}'
  ],
  'cart.deliveryDrivers': [
    'التوصيل ({count} مندوبين)',
    'Delivery ({count} drivers)',
    'Livraison ({count} livreurs)',
  ],
  'cart.code': ['كود {code}', 'Code {code}', 'Code {code}'],
  'cart.discount': ['خصم {code}', 'Discount {code}', 'Remise {code}'],
  'cart.promoQuestion': [
    'عندك كود خصم؟',
    'Have a discount code?',
    'Vous avez un code ?'
  ],
  'cart.promoHint': ['مثال: OSMAN20', 'e.g. OSMAN20', 'ex. OSMAN20'],
  'cart.apply': ['تطبيق', 'Apply', 'Appliquer'],
  'cart.promoLine': [
    'جرّب OSMAN20 لخصم ٢٠٪ أو FREEDEL للتوصيل المجاني',
    'Try OSMAN20 for 20% off, or FREEDEL for free delivery',
    'Essayez OSMAN20 pour 20 % de remise, ou FREEDEL pour la livraison gratuite',
  ],
  'cart.qtyAdjusted': [
    'الكمية اتعدلت حسب المتاح',
    'The quantity was lowered to what is available',
    'La quantité a été réduite au disponible',
  ],
  'cart.cutLine': [
    '«{name}» متوفر {qty} بس، فقللناه للكمية المتاحة',
    'Only {qty} of «{name}» is left, so we lowered the quantity',
    'Il ne reste que {qty} de «{name}», la quantité a été réduite',
  ],
  'cart.pricesUnconfirmed': [
    'مش قادرين نتأكد من الأسعار دلوقتي',
    'We cannot confirm the prices right now',
    'Impossible de confirmer les prix maintenant',
  ],
  'cart.unavailable': [
    'غير متوفر حاليًا على الماركت: {names}',
    'Not available in the market right now: {names}',
    'Indisponible en boutique pour le moment : {names}',
  ],
  'cart.unchecked': [
    'مش قادرين نتأكد من سعر: {names}. هيتأكد عند الدفع.',
    'We cannot confirm the price of: {names}. It will be confirmed at checkout.',
    'Impossible de confirmer le prix de : {names}. Il sera confirmé au paiement.',
  ],
  'cart.subtotal': ['المجموع الفرعي', 'Subtotal', 'Sous-total'],
  'cart.free': ['مجاني', 'Free', 'Gratuit'],
  'cart.total': ['الإجمالي', 'Total', 'Total'],
  // ── the product page ─────────────────────────────────────────────────────
  'product.save': ['وفّر {amount}', 'Save {amount}', 'Économisez {amount}'],
  'product.alternatives': [
    'بدائل متوفرة من نفس القسم',
    'Alternatives from the same section',
    'Des alternatives du même rayon',
  ],
  'product.mightLike': [
    'حاجات ممكن تعجبك',
    'You might like',
    'Vous aimerez peut-être'
  ],
  'product.closestPrice': [
    'الأقرب في السعر',
    'Closest in price',
    'Le plus proche en prix'
  ],
  'product.sameSection': [
    'من نفس القسم',
    'From the same section',
    'Du même rayon'
  ],
  'product.details': ['تفاصيل المنتج', 'Product details', 'Détails du produit'],
  'product.share': [
    'شوف {name} على عثمان ماركت 🛒',
    'Look at {name} on Osman Market 🛒',
    'Regardez {name} sur Osman Market 🛒',
  ],
  'product.linkCopied': [
    'تم نسخ لينك المنتج',
    'The product link is copied',
    'Le lien du produit est copié',
  ],
  'product.weight': ['الوزن', 'Weight', 'Poids'],
  'product.section': ['القسم', 'Section', 'Rayon'],
  'product.state': ['الحالة', 'Availability', 'Disponibilité'],
  'product.available': ['متوفر', 'Available', 'Disponible'],
  'product.unavailable': ['غير متوفر', 'Not available', 'Indisponible'],
  'product.outNow': [
    'غير متوفر حاليًا. نبلّغك أول ما يرجع.',
    'Not available right now. We will tell you as soon as it is back.',
    'Indisponible pour le moment. Nous vous préviendrons dès son retour.',
  ],
  'product.signInToNotify': [
    'سجّل دخولك الأول علشان نبلغك على تليفونك',
    'Sign in first so we can tell you on your phone',
    'Connectez-vous d\'abord pour être prévenu sur votre téléphone',
  ],
  'product.notifySet': [
    'تمام. هنبلغك أول ما المنتج يرجع.',
    'Done. We will tell you as soon as it is back.',
    'C\'est noté. Nous vous préviendrons dès son retour.',
  ],
  'product.notifyFailed': [
    'مش قادرين نسجّل التنبيه دلوقتي. جرّب تاني.',
    'We cannot set the alert right now. Try again.',
    'Impossible d\'enregistrer l\'alerte. Réessayez.',
  ],
  'product.watching': ['هنبلغك', 'We will tell you', 'Vous serez prévenu'],
  'product.notifyMe': ['بلّغني', 'Tell me', 'Prévenez-moi'],
  'product.visit': ['زيارة', 'Visit', 'Visiter'],
  'product.reviews': [
    'تقييمات العملاء',
    'Customer reviews',
    'Avis des clients'
  ],
  'product.about': ['عن المنتج', 'About the product', 'À propos du produit'],
  'product.unitLabel': ['الوحدة', 'Unit', 'Unité'],
  'product.sizeMedium': ['وسط', 'Medium', 'Moyen'],
  'category.baladi': ['لحوم بلدي', 'Local meat', 'Viande locale'],
  'product.hanySource': [
    'من مشويات هاني',
    "From Hany's grills",
    'Des grillades de Hany'
  ],
  'product.unit': ['الوحدة', 'Unit', 'Unité'],
  'product.price': ['السعر', 'Price', 'Prix'],
  'product.addedToCart': [
    'تمت إضافة {name} للسلة',
    '{name} was added to the cart',
    '{name} a été ajouté au panier',
  ],
  'product.outNowShort': [
    'غير متوفر حاليًا',
    'Not available now',
    'Indisponible'
  ],
  'product.moreWeight': ['زوّد الوزن', 'Add more weight', 'Ajouter du poids'],
  'product.setWeight': ['حدد الوزن', 'Set the weight', 'Choisir le poids'],
  'product.addToCart': ['أضف للسلة', 'Add to the cart', 'Ajouter au panier'],
  'product.addOneMore': [
    'أضف واحدة كمان',
    'Add one more',
    'Ajouter une de plus'
  ],
  // ── checkout ─────────────────────────────────────────────────────────────
  'checkout.goneFirst': [
    'مش هينفع نكمل: {names} خلص من المتجر',
    'We cannot go on: {names} is sold out',
    'Impossible de continuer : {names} est épuisé',
  ],
  'checkout.promoRejected': [
    'كود الخصم مش مقبول — شيله أو صححه.',
    'The discount code is not accepted — remove it or correct it.',
    'Le code de remise n\'est pas accepté — retirez-le ou corrigez-le.',
  ],
  'checkout.title': ['إتمام الطلب', 'Checkout', 'Paiement'],
  'checkout.subtitle': [
    'خطوة واحدة ويوصلك',
    'One step and it is on its way',
    'Une étape et c\'est parti'
  ],
  'checkout.paymentMethod': [
    'طريقة الدفع',
    'Payment method',
    'Moyen de paiement'
  ],
  'checkout.notes': [
    'ملاحظات للمتجر',
    'Notes for the shop',
    'Note pour la boutique'
  ],
  'checkout.notesHint': [
    'مثال: من فضلك اتصل قبل الوصول',
    'e.g. please call before arriving',
    'ex. merci d\'appeler avant d\'arriver',
  ],
  'checkout.total': ['الإجمالي', 'Total', 'Total'],
  'checkout.checkingPrices': [
    'بنتأكد من الأسعار...',
    'Checking the prices…',
    'Vérification des prix…',
  ],
  'checkout.confirmOrder': [
    'تأكيد الطلب',
    'Confirm the order',
    'Confirmer la commande'
  ],
  'checkout.confirmAndPay': [
    'تأكيد ودفع',
    'Confirm and pay',
    'Confirmer et payer'
  ],
  'checkout.addAddress': [
    'أضف عنوان التوصيل',
    'Add the delivery address',
    'Ajouter l\'adresse de livraison',
  ],
  'checkout.tapToSetPlace': [
    'اضغط لتحديد مكان التوصيل',
    'Tap to set the delivery place',
    'Touchez pour choisir le lieu de livraison',
  ],
  // A social account arrives without a phone number. Delivery is the first
  // thing that needs one, so it is asked here, once, and saved on the account.
  'checkout.addPhoneTitle': [
    'رقم الموبايل للتوصيل',
    'Delivery mobile number',
    'Numéro de téléphone pour la livraison',
  ],
  'checkout.addPhoneBody': [
    'ضيفه عشان الطيار يوصلك، وهيتحفظ على حسابك',
    'Add it so the rider can reach you, and it is saved to your account',
    'Ajoutez-le pour que le livreur vous joigne, il est enregistré sur votre compte',
  ],
  'checkout.addPhoneField': [
    'رقم الموبايل',
    'Mobile number',
    'Numéro de mobile',
  ],
  'checkout.setLocation': [
    'حدد موقعك',
    'Set your location',
    'Choisir votre position'
  ],
  'checkout.deliveryAddress': [
    'عنوان التوصيل',
    'Delivery address',
    'Adresse de livraison',
  ],
  'checkout.weDeliverTo': [
    'نوصل لعنوانك',
    'We deliver to your address',
    'Nous livrons à votre adresse'
  ],
  'checkout.needAddress': [
    'محتاجين عنوان نوصل عليه',
    'We need an address to deliver to',
    'Nous avons besoin d\'une adresse',
  ],
  'checkout.change': ['تغيير', 'Change', 'Changer'],
  'checkout.add': ['أضف', 'Add', 'Ajouter'],
  'checkout.zoneLine': [
    '{zone} • {minutes} دقيقة • {fee}',
    '{zone} • {minutes} min • {fee}',
    '{zone} • {minutes} min • {fee}',
  ],
  'checkout.zoneLineNoFee': [
    '{zone} • {minutes} دقيقة',
    '{zone} • {minutes} min',
    '{zone} • {minutes} min',
  ],
  'checkout.protectedPayment': [
    'حماية الدفع على عثمان',
    'Payment protection at Osman',
    'Paiement protégé chez Osman',
  ],
  'checkout.cashOnDelivery': [
    'الدفع عند الاستلام',
    'Cash on delivery',
    'Paiement à la livraison',
  ],
  'checkout.cashBody': [
    'هتدفع {total} كاش للمندوب عند الاستلام. وممكن تأكد الطلب بالبصمة أو الرقم السري لحماية حسابك.',
    'You pay {total} in cash to the driver on delivery. You can confirm the order with the fingerprint or the PIN to protect your account.',
    'Vous payez {total} en espèces au livreur à la livraison. Vous pouvez confirmer par empreinte ou code pour protéger votre compte.',
  ],
  'checkout.confirm': ['تأكيد', 'Confirm', 'Confirmer'],
  'checkout.hold': ['حجز', 'Hold', 'Réserver'],
  'checkout.collect': ['استلام', 'Collect', 'Encaisser'],
  'checkout.discount': ['خصم', 'Discount', 'Remise'],
  'checkout.pay': ['دفع', 'Pay', 'Payer'],
  'checkout.promoTitle': ['كود الخصم', 'Discount code', 'Code de remise'],
  'checkout.promoSub': [
    'لو معاك كود من عرض أو حملة',
    'If you have a code from an offer or a campaign',
    'Si vous avez un code d\'une offre ou d\'une campagne',
  ],
  'checkout.promoFieldHint': [
    'اكتب الكود هنا',
    'Type the code here',
    'Saisissez le code ici'
  ],
  'checkout.checkingCode': [
    'بنتأكد من الكود…',
    'Checking the code…',
    'Vérification du code…',
  ],
  'checkout.codeRejected': [
    'الكود مش مقبول',
    'The code is not accepted',
    'Le code est refusé'
  ],
  'checkout.summary': ['ملخص الطلب', 'Order summary', 'Récapitulatif'],
  'checkout.lineItem': ['{name} × {qty}', '{name} × {qty}', '{name} × {qty}'],
  'checkout.moreItems': [
    '+ {count} منتجات أخرى',
    '+ {count} more items',
    '+ {count} autres articles',
  ],
  'checkout.vat': ['ضريبة القيمة المضافة', 'VAT', 'TVA'],
  'checkout.vatIncluded': [
    'الضريبة مشمولة في أسعار المنتجات',
    'VAT is included in the product prices',
    'La TVA est incluse dans les prix',
  ],
  'checkout.vatAdded': [
    'الضريبة المضافة للإجمالي: {amount}',
    'VAT added to the total: {amount}',
    'TVA ajoutée au total : {amount}',
  ],
  'checkout.promoServerNote': [
    'كود {code} بيتحسب على السيرفر وقت تأكيد الطلب، والإجمالي النهائي بيظهر في الطلب.',
    'The code {code} is applied on the server when the order is confirmed, and the final total shows in the order.',
    'Le code {code} est appliqué sur le serveur à la confirmation, le total final apparaît dans la commande.',
  ],
  'checkout.addressOutOfZone': [
    'العنوان خارج نطاق التوصيل أو محتاج نقطة على الخريطة. عدّله الأول',
    'The address is outside the delivery zone or needs a point on the map. Fix it first.',
    'L\'adresse est hors de la zone de livraison ou demande un point sur la carte. Corrigez-la.',
  ],
  'checkout.awayKm': ['يبعد {km} كم', '{km} km away', 'à {km} km'],
  'checkout.minutes': ['{minutes} دقيقة', '{minutes} min', '{minutes} min'],
  'checkout.pickAddress': [
    'اختار العنوان اللي نوصّل عليه',
    'Pick the address we deliver to',
    'Choisissez l\'adresse de livraison',
  ],
  'checkout.addNewAddress': [
    'أضف عنوان جديد',
    'Add a new address',
    'Ajouter une adresse'
  ],
  'checkout.addressWord': ['عنوان', 'Address', 'Adresse'],
  'checkout.confirmDetails': [
    'أكد بياناتك قبل الدفع',
    'Check your details before paying',
    'Vérifiez vos informations avant de payer',
  ],
  'checkout.recipientName': [
    'اسم المستلم',
    'Recipient name',
    'Nom du destinataire'
  ],
  'checkout.addressLabel': [
    'اسم العنوان (البيت / الشغل)',
    'Label (home / work)',
    'Libellé (maison / travail)',
  ],
  'checkout.street': [
    'الشارع وتفاصيل الوصول',
    'Street and how to reach it',
    'Rue et accès',
  ],
  'checkout.building': ['رقم العمارة', 'Building number', 'Numéro d\'immeuble'],
  'checkout.floor': ['الدور', 'Floor', 'Étage'],
  'checkout.apartment': ['رقم الشقة', 'Apartment', 'Appartement'],
  'checkout.arrivalNotes': [
    'ملاحظات الوصول (اختياري)',
    'Arrival notes (optional)',
    'Notes d\'accès (facultatif)',
  ],
  'checkout.pickOnMap': [
    'حدد مكان الاستلام على الخريطة',
    'Set the pickup place on the map',
    'Choisir le lieu sur la carte',
  ],
  'checkout.changeOnMap': [
    'تغيير مكان الاستلام على الخريطة',
    'Change the pickup place on the map',
    'Changer le lieu sur la carte',
  ],
  'checkout.saveAddress': [
    'حفظ العنوان',
    'Save the address',
    'Enregistrer l\'adresse'
  ],
  'checkout.needPin': [
    'حدد نقطة على الخريطة',
    'Set a point on the map',
    'Choisissez un point sur la carte'
  ],
  'checkout.needDetails': [
    'اكتب تفاصيل العنوان',
    'Write the address details',
    'Écrivez les détails de l\'adresse',
  ],
  'checkout.home': ['البيت', 'Home', 'Maison'],
  'checkout.pricesChanged': [
    'الأسعار اتغيرت',
    'The prices changed',
    'Les prix ont changé'
  ],
  'checkout.pricesChangedSub': [
    'موقع الماركت بقى بسعر تاني',
    'The market site now shows another price',
    'Le site affiche un autre prix',
  ],
  'checkout.newTotal': ['الإجمالي الجديد', 'The new total', 'Le nouveau total'],
  'checkout.acceptPrice': [
    'موافق على السعر الجديد',
    'I accept the new price',
    'J\'accepte le nouveau prix',
  ],
  'checkout.editCart': ['تعديل السلة', 'Edit the cart', 'Modifier le panier'],
  'checkout.pricesUnknown': [
    'مقدرناش نتأكد من الأسعار',
    'We could not confirm the prices',
    'Impossible de confirmer les prix',
  ],
  'checkout.pricesUnknownSub': [
    'موقع الماركت مش بيرد دلوقتي',
    'The market site is not answering right now',
    'Le site ne répond pas pour le moment',
  ],
  'checkout.pricesUnknownBody': [
    'مش قادرين نطابق سعر {names} مع موقع الماركت دلوقتي. لو كمّلت، الطلب هيتسجل بسعر الكتالوج والتاجر هو اللي بيأكد الطلب.',
    'We cannot match the price of {names} with the market site right now. If you go on, the order is recorded at the catalogue price and the shop confirms it.',
    'Impossible de comparer le prix de {names} avec le site. Si vous continuez, la commande est enregistrée au prix du catalogue et la boutique la confirme.',
  ],
  'checkout.continueCatalogue': [
    'كمّل بسعر الكتالوج',
    'Continue at the catalogue price',
    'Continuer au prix du catalogue',
  ],
  'checkout.biometricReason': [
    'أكد دفع {amount} في عثمان ماركت',
    'Confirm the payment of {amount} at Osman Market',
    'Confirmez le paiement de {amount} chez Osman Market',
  ],
  'checkout.confirmCancelled': [
    'تم إلغاء التأكيد. جرّب تاني.',
    'The confirmation was cancelled. Try again.',
    'Confirmation annulée. Réessayez.',
  ],
  'checkout.fingerprintLocked': [
    'البصمة مقفولة مؤقتًا. استخدم الرقم السري.',
    'The fingerprint is locked for now. Use the PIN.',
    'Empreinte bloquée. Utilisez le code.',
  ],
  'checkout.fingerprintFailed': [
    'البصمة مش متطابقة. جرّب تاني أو استخدم PIN.',
    'The fingerprint did not match. Try again or use the PIN.',
    'Empreinte incorrecte. Réessayez ou utilisez le code.',
  ],
  'checkout.pinWrong': [
    'الرقم السري غلط',
    'The PIN is wrong',
    'Code incorrect'
  ],
  'checkout.orderTimedOut': [
    'الطلب اتأخر عن الرد. متقلقش، متكررش الطلب، جرّب تاني بعد شوية.',
    'The order took too long to answer. Do not worry, do not order again, try again in a moment.',
    'La commande a mis trop de temps. Ne recommencez pas, réessayez dans un instant.',
  ],
  'checkout.cannotFinish': [
    'مقدرناش نكمل العملية. جرّب تاني.',
    'We could not finish. Try again.',
    'Nous n\'avons pas pu terminer. Réessayez.',
  ],
  'checkout.confirmPayment': [
    'تأكيد الدفع',
    'Confirm the payment',
    'Confirmer le paiement'
  ],
  'checkout.payCash': [
    'تدفع كاش عند الاستلام',
    'You pay cash on delivery',
    'Vous payez en espèces'
  ],
  'checkout.moneyHeld': [
    'فلوسك محجوزة بأمان ومش هتتخصم إلا بعد ما المتجر يأكد طلبك.',
    'Your money is held safely and is only taken once the shop confirms your order.',
    'Votre argent est retenu en sécurité et n\'est débité qu\'après confirmation.',
  ],
  'checkout.cashAtDoor': [
    'هنبلغ المتجر يجهز طلبك، وهتدفع للمندوب عند الباب.',
    'We tell the shop to prepare your order, and you pay the driver at the door.',
    'Nous prévenons la boutique, et vous payez le livreur à la porte.',
  ],
  'checkout.enterPin': [
    'أدخل الرقم السري',
    'Enter the PIN',
    'Saisissez le code'
  ],
  'checkout.demoPin': [
    'وضع التجربة: الرقم السري {pin}',
    'Demo mode: the PIN is {pin}',
    'Mode démo : le code est {pin}',
  ],
  'checkout.useFingerprint': [
    'استخدم البصمة بدلًا من كده',
    'Use the fingerprint instead',
    'Utiliser l\'empreinte à la place',
  ],
  'checkout.touchFingerprint': [
    'المس البصمة لتأكيد الدفع',
    'Touch the fingerprint to confirm the payment',
    'Touchez l\'empreinte pour confirmer',
  ],
  'checkout.checkingPayment': [
    'بنتأكد من الدفع...',
    'Confirming the payment…',
    'Confirmation du paiement…',
  ],
  'checkout.confirmBiometric': [
    'تأكيد بالبصمة / Face ID',
    'Confirm with the fingerprint / Face ID',
    'Confirmer par empreinte / Face ID',
  ],
  'checkout.usePin': ['استخدم الرقم السري', 'Use the PIN', 'Utiliser le code'],
  'checkout.confirmHint': [
    'اتأكد بالبصمة أو Face ID أو رقمك السري',
    'Confirm with the fingerprint, Face ID, or your PIN',
    'Confirmez par empreinte, Face ID ou votre code',
  ],
  'checkout.orderReceived': [
    'تم استلام طلبك',
    'Your order is received',
    'Votre commande est reçue',
  ],
  'checkout.orderNumber': [
    'طلب رقم {code}',
    'Order number {code}',
    'Commande numéro {code}'
  ],
  'checkout.awaitingShop': [
    'بانتظار تأكيد المتجر',
    'Waiting for the shop to confirm',
    'En attente de la boutique',
  ],
  'checkout.cashOrderBody': [
    'هنبلغ المتجر يجهز طلبك. الدفع {total} كاش عند الاستلام.',
    'We tell the shop to prepare your order. You pay {total} in cash on delivery.',
    'Nous prévenons la boutique. Vous payez {total} en espèces à la livraison.',
  ],
  'checkout.instapay': ['كود فوري', 'Fawry code', 'Code Fawry'],
  'checkout.instapayHint': [
    'افتح كود فوري خلال ٢٠ دقيقة',
    'Open the Fawry code within 20 minutes',
    'Ouvrez le code Fawry sous 20 minutes',
  ],
  'checkout.payOnline': [
    'أكمل الدفع أونلاين',
    'Finish the payment online',
    'Terminer le paiement en ligne'
  ],
  'checkout.trackOrder': [
    'تتبع الطلب',
    'Track the order',
    'Suivre la commande'
  ],
  'checkout.keepShopping': [
    'متابعة التسوق',
    'Keep shopping',
    'Continuer les achats'
  ],
  // ── the order page ───────────────────────────────────────────────────────
  'order.notFound': [
    'الطلب مش موجود',
    'The order is not here',
    'Commande introuvable'
  ],
  'order.notFoundBody': [
    'ممكن يكون اتشال أو حصلت مشكلة في تحميله. ارجع لطلباتك وجرب تاني.',
    'It may have been removed or failed to load. Go back to your orders and try again.',
    'Elle a peut-être été retirée ou n\'a pas pu se charger. Revenez à vos commandes.',
  ],
  'order.details': ['تفاصيل الطلب', 'Order details', 'Détails de la commande'],
  'order.itemsCount': ['{count} منتج', '{count} items', '{count} articles'],
  'order.vatIncluded': [
    'الضريبة مشمولة في الأسعار',
    'VAT is included in the prices',
    'La TVA est incluse dans les prix',
  ],
  'order.vatAdded': [
    'المضاف للإجمالي: {amount}',
    'Added to the total: {amount}',
    'Ajoutée au total : {amount}',
  ],
  'order.orderCode': ['طلب {code}', 'Order {code}', 'Commande {code}'],
  'order.swapped': [
    'اتبدل بموافقتك',
    'Swapped with your approval',
    'Remplacé avec votre accord'
  ],
  'order.removed': [
    'اتشال من الطلب',
    'Removed from the order',
    'Retiré de la commande'
  ],
  'order.weightMore': [' زيادة', ' more', ' de plus'],
  'order.weightLess': [' أقل', ' less', ' de moins'],
  'tip.title': ['إكرامية للطيار', 'Tip the captain', 'Pourboire au livreur'],
  'tip.none': ['من غير إكرامية', 'No tip', 'Sans pourboire'],
  'tip.noTip': ['بدون', 'None', 'Aucun'],
  'tip.custom': ['مبلغ تاني', 'Other amount', 'Autre montant'],
  'tip.optional': ['(اختياري)', '(optional)', '(facultatif)'],
  'tip.unit': [
    'جنيه • من ٥ لـ١٠٠',
    'EGP • 5 to 100',
    'EGP • de 5 à 100'
  ],
  'tip.onTotal': ['على الإجمالي', 'on the total', 'sur le total'],
  'tip.totalIs': ['الإجمالي', 'Total', 'Total'],
  'tip.customTitle': [
    'الإكرامية كام؟',
    'How much is the tip?',
    'Combien de pourboire ?'
  ],
  'tip.range': [
    'من ٥ لـ١٠٠ جنيه',
    '5 to 100 EGP',
    'De 5 à 100 EGP'
  ],
  'order.savedTotal': [
    'إجمالي اللي وفّرته',
    'Total saved',
    'Total économisé',
  ],
  'order.shopSuggestsCount': [
    'المتجر بيقترح {count} بدائل',
    'The shop suggests {count} alternatives',
    'La boutique propose {count} alternatives',
  ],
  'order.shopSuggestsOne': [
    'المتجر بيقترح بديل',
    'The shop suggests an alternative',
    'La boutique propose une alternative',
  ],
  'order.substituteOne': [
    '«{name}» مش متوفر. البديل المقترح: «{substitute}» بسعر {price}.',
    '«{name}» is not available. The suggested alternative is «{substitute}» at {price}.',
    '«{name}» est indisponible. Alternative proposée : «{substitute}» à {price}.',
  ],
  'order.substituteChoose': [
    '«{name}» مش متوفر. اختار البديل اللي يناسبك:',
    '«{name}» is not available. Pick the alternative you want:',
    '«{name}» est indisponible. Choisissez une alternative :',
  ],
  'order.acceptSubstitute': [
    'وافق على البديل',
    'Accept the alternative',
    'Accepter l\'alternative'
  ],
  'order.reject': ['ارفض', 'Reject', 'Refuser'],
  'order.rejectAll': [
    'ارفض كل البدائل',
    'Reject every alternative',
    'Refuser toutes'
  ],
  'order.acceptThis': ['وافق على ده', 'Accept this one', 'Accepter celui-ci'],
  'order.acceptedChosen': [
    'وافقت على البديل المختار ✅',
    'You accepted the chosen alternative ✅',
    'Vous avez accepté l\'alternative choisie ✅',
  ],
  'order.acceptedOne': [
    'وافقت على البديل ✅',
    'You accepted the alternative ✅',
    'Vous avez accepté l\'alternative ✅',
  ],
  'order.rejectedLine': [
    'رفضت البديل واتشال من الطلب',
    'You rejected the alternative and it was removed from the order',
    'Vous avez refusé l\'alternative, elle a été retirée',
  ],
  'order.somethingWrong': [
    'حصلت مشكلة — جرّب تاني',
    'Something went wrong — try again',
    'Un problème est survenu — réessayez',
  ],
  'order.rejectAllQuestion': [
    'رفض كل البدائل؟',
    'Reject every alternative?',
    'Refuser toutes les alternatives ?',
  ],
  'order.rejectQuestion': [
    'رفض البديل؟',
    'Reject the alternative?',
    'Refuser l\'alternative ?'
  ],
  'order.rejectAllBody': [
    '«{name}» هيتشال من طلبك وكل بدائله هتترفض. لو رفضت كل الأصناف الطلب هيتلغي وأي مبلغ محجوز هيرجع لك.',
    '«{name}» is removed from your order and every alternative is rejected. If you reject every item the order is cancelled and any held amount comes back to you.',
    '«{name}» est retiré et toutes les alternatives sont refusées. Si vous refusez tout, la commande est annulée et le montant retenu vous revient.',
  ],
  'order.rejectBody': [
    '«{name}» هيترفض وهيتشال من طلبك. لو رفضت كل الأصناف الطلب هيتلغي وأي مبلغ محجوز هيرجع لك.',
    '«{name}» is rejected and removed from your order. If you reject every item the order is cancelled and any held amount comes back to you.',
    '«{name}» est refusé et retiré. Si vous refusez tout, la commande est annulée et le montant retenu vous revient.',
  ],
  'order.rejectSubstitute': [
    'ارفض البديل',
    'Reject the alternative',
    'Refuser l\'alternative'
  ],
  'order.plateLine': [
    'لوحة {plate} • {model}',
    'Plate {plate} • {model}',
    'Plaque {plate} • {model}',
  ],
  'order.driverPickedUp': [
    'استلم طلبك من المتجر وجاي لك',
    'He picked your order up and is on his way',
    'Il a récupéré votre commande et arrive',
  ],
  // The same card after the order arrived: the captain no longer "is on his
  // way", so the line says what he did.
  'order.driverDelivered': [
    'سلّم طلبك',
    'He delivered your order',
    'Il a livré votre commande',
  ],
  'order.driverPicking': [
    'بيستلم طلبك من المتجر دلوقتي',
    'He is picking your order up now',
    'Il récupère votre commande maintenant',
  ],
  'order.chatWithDriver': [
    'محادثة مع الكابتن',
    'Chat with the driver',
    'Discuter avec le livreur'
  ],
  'order.chatTitle': [
    'محادثة طلب {code}',
    'Order {code} chat',
    'Discussion de la commande {code}',
  ],
  'order.callDriver': [
    'اتصل بالكابتن',
    'Call the driver',
    'Appeler le livreur'
  ],
  'order.pickupPhoto': [
    'صورة طلبك عند الاستلام من المتجر 📷',
    'A photo of your order at pickup 📷',
    'Une photo de votre commande au retrait 📷',
  ],
  'order.paidAfterCancel': [
    'الدفع اتأكد بعد إلغاء الطلب',
    'The payment went through after the order was cancelled',
    'Le paiement est passé après l\'annulation',
  ],
  'order.paidAfterCancelBody': [
    'الفلوس اتخصمت والطلب ملغي. بنراجعه ونرجّعلك المبلغ.',
    'The money was taken and the order is cancelled. We are reviewing it and refunding you.',
    'L\'argent a été débité et la commande annulée. Nous remboursons.',
  ],
  'order.cashBody': [
    'جهّز {total} كاش للمندوب. مفيش أي خصم من حسابك.',
    'Have {total} in cash ready for the driver. Nothing is taken from your account.',
    'Préparez {total} en espèces pour le livreur. Rien n\'est débité.',
  ],
  // After delivery the cash is no longer "ready", it is handed over.
  'order.cashPaid': [
    'اتدفع {total} كاش للمندوب.',
    'Paid {total} in cash to the driver.',
    'Payé {total} en espèces au livreur.',
  ],
  'order.paymentFailed': [
    'العملية فشلت',
    'The payment failed',
    'Le paiement a échoué'
  ],
  'order.paymentFailedBody': [
    'حصلت مشكلة في الدفع. جرّب طريقة تانية.',
    'Something went wrong with the payment. Try another way.',
    'Un problème est survenu. Essayez un autre moyen.',
  ],
  'order.awaitingPayment': [
    'بانتظار الدفع',
    'Waiting for the payment',
    'En attente du paiement'
  ],
  'order.awaitingPaymentBody': [
    'طلبك لسه موصلش للمتجر. لو مكملتش الدفع، هيتلغي لوحده ومش هيوصل للمتجر خالص.',
    'Your order has not reached the shop yet. If you do not finish the payment it cancels itself and never reaches the shop.',
    'Votre commande n\'est pas encore arrivée. Sans paiement, elle s\'annule et n\'arrive jamais.',
  ],
  'order.notPaid': ['لم يتم الدفع', 'Not paid', 'Non payé'],
  'order.notPaidOnline': [
    'مفيش عملية دفع مسجلة.',
    'No payment is recorded.',
    'Aucun paiement enregistré.'
  ],
  'order.reference': [
    'رقم المرجع: {ref}',
    'Reference: {ref}',
    'Référence : {ref}'
  ],
  'order.fawryForPayment': [
    'كود فوري للدفع',
    'Fawry code for the payment',
    'Code Fawry pour le paiement'
  ],
  'order.copy': ['نسخ', 'Copy', 'Copier'],
  'order.fawryCopied': [
    'تم نسخ كود فوري',
    'The Fawry code is copied',
    'Le code Fawry est copié'
  ],
  'order.stepReceived': ['استلام الطلب', 'Order received', 'Commande reçue'],
  'order.stepReceivedBody': [
    'طلبك وصل للمتجر',
    'Your order reached the shop',
    'Votre commande est arrivée'
  ],
  'order.stepConfirmed': [
    'تأكيد المتجر',
    'Shop confirmed',
    'Boutique confirmée'
  ],
  'order.stepPreparing': ['التجهيز', 'Preparing', 'Préparation'],
  'order.stepPreparingBody': [
    'بنجهز طلبك بأسرع وقت',
    'We are preparing your order',
    'Nous préparons votre commande'
  ],
  'order.stepOnTheWay': ['في الطريق', 'On the way', 'En route'],
  'order.stepOnTheWayBody': [
    'الكابتن في الطريق ليك',
    'The driver is on his way',
    'Le livreur arrive'
  ],
  'order.stepDelivered': ['التسليم', 'Delivered', 'Livrée'],
  'order.stepDeliveredBody': ['بالهنا والشفا', 'Enjoy it', 'Bon appétit'],
  'order.track': ['تتبع الطلب', 'Track the order', 'Suivre la commande'],
  'order.now': ['الآن', 'Now', 'Maintenant'],
  'order.orderAgain': [
    'اطلب نفس الأوردر',
    'Order the same again',
    'Commander à nouveau'
  ],
  'order.haveProblem': ['عندي مشكلة', 'I have a problem', 'J\'ai un problème'],
  'order.cancel': ['إلغاء', 'Cancel', 'Annuler'],
  'order.keepShopping': [
    'متابعة التسوق',
    'Keep shopping',
    'Continuer les achats'
  ],
  'order.cancelQuestion': [
    'تلغي الطلب؟',
    'Cancel the order?',
    'Annuler la commande ?'
  ],
  'order.cancelOrder': [
    'إلغاء الطلب',
    'Cancel the order',
    'Annuler la commande'
  ],
  'order.cancelFailed': [
    'مقدرناش نلغي الطلب. جرّب تاني.',
    'We could not cancel the order. Try again.',
    'Impossible d\'annuler la commande. Réessayez.',
  ],
  'order.cancelledRefundCard': [
    'اتلغى الطلب وبدأنا إرجاع المبلغ على الكارت',
    'The order is cancelled and the refund to the card has started',
    'Commande annulée, le remboursement a commencé',
  ],
  'order.cancelledReleased': [
    'اتلغى الطلب وتحرر المبلغ المحجوز',
    'The order is cancelled and the held amount is released',
    'Commande annulée, le montant retenu est libéré',
  ],
  'order.cancelled': [
    'اتلغى الطلب',
    'The order is cancelled',
    'Commande annulée'
  ],
  // ── zones and the address ────────────────────────────────────────────────
  'zone.savedHere': [
    'اتحدّث عنوانك على موقعك الحالي ✅',
    'Your address is updated to where you are ✅',
    'Votre adresse est mise à jour ✅',
  ],
  'zone.savedNeedPick': [
    'اتحفظ موقعك، وزونك لسه محتاج تختاره يدوي',
    'Your location is saved, your zone still needs picking',
    'Position enregistrée, choisissez encore votre zone',
  ],
  'zone.title': ['الزونات', 'Zones', 'Zones'],
  'zone.subtitle': [
    'اختار زونك أو صوّت لمنطقتك',
    'Pick your zone or vote for your area',
    'Choisissez votre zone ou votez pour votre quartier',
  ],
  'zone.activated': [
    'تم تفعيل زون {zone} ✅',
    'Zone {zone} is on ✅',
    'Zone {zone} activée ✅'
  ],
  'zone.notThere': [
    'منطقتك مش موجودة؟',
    'Your area is not there?',
    'Votre quartier manque ?'
  ],
  'zone.tellUs': [
    'قول لنا اسم المنطقة وهنوصلها قريب',
    'Tell us the name and we will reach it soon',
    'Dites-nous le nom, nous arriverons bientôt',
  ],
  'zone.areaNameHint': [
    'اسم المنطقة (مثال: العبور)',
    'Area name (e.g. El Obour)',
    'Nom du quartier (ex. El Obour)'
  ],
  'zone.landmarkHint': [
    'علامة مميزة (اختياري)',
    'Landmark (optional)',
    'Point de repère (facultatif)'
  ],
  'zone.voteSubmit': [
    'سجّل طلبك وصوّت',
    'Send your request and vote',
    'Envoyez et votez'
  ],
  'zone.voteLine': [
    'كل صوت بيقرّبنا من فتح فرع جديد في منطقتك ❤️',
    'Every vote brings a new branch in your area closer ❤️',
    'Chaque vote rapproche une nouvelle boutique ❤️',
  ],
  'zone.deliveryZone': ['منطقة التوصيل', 'Delivery zone', 'Zone de livraison'],
  'zone.available': ['متاح', 'Available', 'Disponible'],
  'zone.needsPick': ['محتاج تحديد', 'Needs picking', 'À choisir'],
  'zone.youAreIn': [
    'أنت في زون {zone}',
    'You are in zone {zone}',
    'Vous êtes dans la zone {zone}'
  ],
  'zone.setLocation': [
    'حدد موقعك الحالي',
    'Set your location',
    'Choisir votre position'
  ],
  'zone.deliveryIn': [
    'التوصيل متاح خلال {minutes} دقيقة',
    'Delivery is available in {minutes} min',
    'Livraison en {minutes} min',
  ],
  'zone.gpsAuto': [
    'GPS هيتحدد تلقائيًا وتختار الزون المناسب',
    'GPS finds you and you pick the right zone',
    'Le GPS vous trouve et vous choisissez la zone',
  ],
  'zone.findingYou': [
    'بندور على موقعك...',
    'Finding you…',
    'Recherche de votre position…'
  ],
  'zone.findMe': ['حدد موقعي تلقائيًا', 'Find me', 'Me localiser'],
  'zone.currentZone': ['زونك الحالي', 'Your zone', 'Votre zone'],
  'zone.deliveryAvailable': [
    'توصيل متاح',
    'Delivery available',
    'Livraison disponible'
  ],
  'zone.votes': [
    '{city} • {count} صوت',
    '{city} • {count} votes',
    '{city} • {count} voix'
  ],
  'zone.deliveryMinutes': [
    'توصيل {minutes} دقيقة',
    'Delivery {minutes} min',
    'Livraison {minutes} min'
  ],
  'zone.soon': ['قريبًا', 'Soon', 'Bientôt'],
  'zone.yourZone': ['زونك', 'Your zone', 'Votre zone'],
  'zone.pick': ['اختار', 'Pick', 'Choisir'],
  'zone.voted': ['تم التصويت', 'Voted', 'Voté'],
  'zone.vote': ['صوّت', 'Vote', 'Voter'],
  // ── the security step and the sign-in errors ─────────────────────────────
  'auth.genericError': [
    'حصلت مشكلة، جرّب تاني',
    'Something went wrong, try again',
    'Un problème est survenu, réessayez',
  ],
  'auth.wrongCode': [
    'الكود مش صح، جرّب تاني',
    'The code is wrong, try again',
    'Le code est incorrect, réessayez',
  ],
  'auth.pinFour': [
    'اكتب رقم سري من ٤ أرقام',
    'Enter a 4-digit PIN',
    'Saisissez un code à 4 chiffres'
  ],
  'auth.biometricReason': [
    'فعّل حماية حسابك في عثمان ماركت',
    'Protect your account at Osman Market',
    'Protégez votre compte Osman Market',
  ],
  'auth.sessionEnded': [
    'الجلسة انتهت. سجّل بكلمة المرور الأول',
    'The session ended. Sign in with your password first',
    'Session terminée. Connectez-vous avec votre mot de passe',
  ],
  'auth.sessionEndedShort': [
    'الجلسة انتهت',
    'The session ended',
    'Session terminée'
  ],
  'auth.notCustomer': [
    'ده مش حساب عميل',
    'This is not a customer account',
    'Ce n\'est pas un compte client'
  ],
  'auth.cannotOpen': [
    'تعذر فتح الجلسة. استخدم كلمة المرور',
    'We could not open the session. Use the password',
    'Impossible d\'ouvrir la session. Utilisez le mot de passe',
  ],
  'auth.savedSignIn': [
    'تم الحفظ. سجّل دخول بكلمة المرور الجديدة',
    'Saved. Sign in with the new password',
    'Enregistré. Connectez-vous avec le nouveau mot de passe',
  ],
  'auth.ok': ['تمام', 'OK', 'D\'accord'],
  'auth.secureAccount': [
    'أمّن حسابك',
    'Secure your account',
    'Sécurisez votre compte'
  ],
  'auth.secureBody': [
    'كل عملية دفع بتتأكد بالبصمة أو Face ID أو الرقم السري.',
    'Every payment is confirmed with the fingerprint, Face ID, or the PIN.',
    'Chaque paiement est confirmé par empreinte, Face ID ou code.',
  ],
  'auth.pinFourLabel': [
    'الرقم السري (٤ أرقام)',
    'The PIN (4 digits)',
    'Le code (4 chiffres)'
  ],
  'auth.fingerprint': [
    'بصمة الإصبع / Face ID',
    'Fingerprint / Face ID',
    'Empreinte / Face ID'
  ],
  'auth.fingerprintHere': [
    'متاحة على جهازك — هنستخدمها أول حاجة',
    'Available on your phone — we use it first',
    'Disponible sur votre téléphone — utilisée en premier',
  ],
  'auth.fingerprintNotHere': [
    'مش متاحة هنا، الرقم السري هو البديل',
    'Not available here, the PIN is the fallback',
    'Indisponible ici, le code est le repli',
  ],
  'auth.enableAndStart': [
    'فعّل الحماية وابدأ',
    'Turn on protection and start',
    'Activer la protection et commencer',
  ],
  'auth.changeLater': [
    'تقدر تغيّر الرقم السري أو تقفل البصمة من حسابي › الأمان',
    'You can change the PIN or turn off the fingerprint from Account › Security',
    'Vous pouvez changer le code ou l\'empreinte dans Compte › Sécurité',
  ],
  // ── home ─────────────────────────────────────────────────────────────────
  'home.recentSearches': [
    'عمليات بحث سابقة',
    'Recent searches',
    'Recherches récentes'
  ],
  'home.topSearches': ['الأكثر بحثًا', 'Most searched', 'Les plus recherchés'],
  'home.deliveryEta': [
    'التوصيل {range} دقيقة',
    'Delivery {range} min',
    'Livraison {range} min'
  ],
  'home.askMe': ['اسألني', 'Ask me', 'Demandez-moi'],
  'home.searchHint': [
    'ابحث عن أي منتج',
    'Search for anything',
    'Rechercher un produit'
  ],
  'home.welcomeTo': ['أهلاً بيك في', 'Welcome to', 'Bienvenue chez'],
  'home.easyNeeds': [
    'كل احتياجاتك .. بسهولة',
    'Everything you need, easily',
    'Tout ce qu\'il vous faut'
  ],
  'home.setZone': [
    'حدد موقعك علشان نعرف الزون',
    'Set your location so we know the zone',
    'Choisissez votre position'
  ],
  'home.zoneDiffers': [
    'التوصيل بيختلف حسب منطقتك',
    'Delivery differs by your area',
    'La livraison dépend de votre quartier',
  ],
  'home.noResultsShort': ['مفيش نتائج', 'No results', 'Aucun résultat'],
  'home.emptyFeed': [
    'مفيش منتجات تظهر دلوقتي. جرّب تحدّث الصفحة.',
    'Nothing to show right now. Try again.',
    'Rien à afficher pour le moment. Réessayez.',
  ],
  'home.retry': ['إعادة المحاولة', 'Try again', 'Réessayer'],
  'home.specialOffers': ['عروض خاصة', 'Special offers', 'Offres spéciales'],
  'home.seeAll': ['عرض الكل', 'See all', 'Tout voir'],
  'home.mostOrdered': [
    'المنتجات الأكثر طلب',
    'Most ordered products',
    'Les plus commandés'
  ],
  'home.mostOrderedSub': [
    'اللي العملاء بيطلبوه أكتر',
    'What customers order most',
    'Ce que les clients commandent le plus',
  ],
  'home.showAll': ['شوف الكل', 'Show all', 'Voir tout'],
  'home.allInOne': [
    'كل اللي أنت محتاجه في مكان واحد',
    'Everything you need in one place',
    'Tout ce qu\'il vous faut au même endroit',
  ],
  'home.restock': ['اللي ناقصك', 'Running low', 'Bientôt épuisé'],
  'home.restockSub': [
    'على حسب اللي بتشتريه كل أسبوع',
    'Based on what you buy week after week',
    'Selon vos achats habituels',
  ],
  'home.restockToday': [
    'آخر مرة النهاردة',
    'Last bought today',
    'Dernier achat aujourd\'hui',
  ],
  'home.restockLast': [
    'آخر مرة {ago}',
    'Last bought {ago}',
    'Dernier achat {ago}',
  ],
  'home.restockAddAll': [
    'ضيف كل اللي ناقص',
    'Add everything missing',
    'Tout ajouter',
  ],
  'home.productsAsIs': [
    'المنتجات زي ما هي عندنا',
    'The products exactly as we have them',
    'Les produits tels quels',
  ],
  'home.tryOtherWord': [
    'جرّب كلمة تانية أو اختار من الأقسام',
    'Try another word or pick from the sections',
    'Essayez un autre mot ou les rayons',
  ],
  'home.foundThese': [
    'لقينا الحاجات دي ليك',
    'We found these for you',
    'Nous avons trouvé ceci'
  ],
  'home.clearSearch': [
    'امسح البحث',
    'Clear the search',
    'Effacer la recherche'
  ],
  'home.maybeWeBring': [
    'ممكن نجيبها لك؟ اطلب من الدعم أو دوّر بكلمة تانية.',
    'Should we bring it for you? Ask support or search another word.',
    'On vous le procure ? Demandez au support ou cherchez autre chose.',
  ],
  'home.sections': ['الأقسام', 'Sections', 'Rayons'],
  'home.byBrand': ['تسوق حسب الماركة', 'Shop by brand', 'Acheter par marque'],
  'home.byBrandSub': [
    'اختار الشركة وشوف منتجاتها',
    'Pick the brand and see its products',
    'Choisissez la marque et ses produits',
  ],
  'home.allCategories': ['كل الأقسام', 'All sections', 'Tous les rayons'],
  'home.allItem': ['الكل', 'All', 'Tout'],
  'home.allBrands': ['كل الماركات', 'All brands', 'Toutes les marques'],
  'home.offersNote': ['{count} عرض', '{count} offers', '{count} offres'],
  'home.todayOffers': ['عروض النهاردة', 'Today\'s offers', 'Offres du jour'],
  // ── support and complaints ───────────────────────────────────────────────
  'support.reasonLate': [
    'الأوردر اتأخر',
    'The order is late',
    'Commande en retard'
  ],
  'support.reasonMissing': [
    'منتج ناقص أو مختلف',
    'An item is missing or different',
    'Un article manque ou diffère',
  ],
  'support.reasonQuality': [
    'جودة المنتج',
    'The quality of a product',
    'La qualité d\'un produit'
  ],
  'support.reasonDriver': [
    'تعامل المندوب',
    'The driver\'s conduct',
    'Le comportement du livreur',
  ],
  'support.reasonPayment': [
    'مشكلة في الدفع',
    'A payment problem',
    'Un problème de paiement'
  ],
  'support.reasonOther': ['حاجة تانية', 'Something else', 'Autre chose'],
  'support.received': [
    'وصلتنا شكوتك',
    'We have your complaint',
    'Nous avons votre réclamation'
  ],
  'support.willReview': [
    'هنراجعها ونرد عليك من هنا في أقرب وقت.',
    'We will review it and answer you here as soon as we can.',
    'Nous allons l\'examiner et vous répondre ici.',
  ],
  'support.orderLogged': [
    'شكوتك على الأوردر {code} اتسجلت، وهنرد عليك من هنا.',
    'Your complaint on order {code} is recorded, and we answer you here.',
    'Votre réclamation sur la commande {code} est enregistrée.',
  ],
  'support.ok': ['تمام', 'OK', 'D\'accord'],
  'support.newComplaint': [
    'شكوى جديدة',
    'A new complaint',
    'Une nouvelle réclamation'
  ],
  'support.complaintOn': [
    'شكوى على الأوردر {code}',
    'A complaint on order {code}',
    'Une réclamation sur la commande {code}',
  ],
  'support.pickReason': [
    'اختار السبب واكتب التفاصيل، وهنرد عليك من داخل التطبيق.',
    'Pick the reason and write the details, and we answer you inside the app.',
    'Choisissez le motif et écrivez les détails, nous répondons dans l\'application.',
  ],
  'support.detailsHint': [
    'اكتب لنا اللي حصل بالتفصيل',
    'Tell us what happened in detail',
    'Décrivez ce qui s\'est passé',
  ],
  'support.sendComplaint': [
    'ابعت الشكوى',
    'Send the complaint',
    'Envoyer la réclamation'
  ],
  'support.savedOffline': [
    'رسالتك محفوظة على الموبايل وهتتبعت أول ما النت يرجع',
    'Your message is saved on the phone and goes out when the connection is back',
    'Votre message est enregistré et partira au retour de la connexion',
  ],
  'support.messageReceived': [
    'وصلتنا رسالتك. هنرد عليك في أقرب وقت.',
    'We have your message. We answer as soon as we can.',
    'Nous avons votre message. Nous répondons au plus vite.',
  ],
  'support.title': [
    'الدعم والشكاوى',
    'Support and complaints',
    'Support et réclamations'
  ],
  'support.myComplaints': ['شكاويّ', 'My complaints', 'Mes réclamations'],
  'support.registered': ['اتسجلت', 'Recorded', 'Enregistrée'],
  'support.willBeSent': ['هتتبعت', 'Will be sent', 'Sera envoyée'],
  'support.talkHere': ['كلمنا من هنا', 'Talk to us here', 'Parlez-nous ici'],
  'support.talkHereBody': [
    'اكتب مشكلتك أو سؤالك وهنرد عليك في نفس الشاشة، من غير واتساب ولا مكالمات.',
    'Write your problem or question and we answer on the same screen, no WhatsApp and no calls.',
    'Écrivez votre problème, nous répondons sur le même écran, sans WhatsApp ni appels.',
  ],
  'support.messageHint': [
    'اكتب رسالتك',
    'Write your message',
    'Écrivez votre message'
  ],
  'support.haveComplaint': [
    'عندي شكوى',
    'I have a complaint',
    'J\'ai une réclamation'
  ],
  // ── the orders list ──────────────────────────────────────────────────────
  'orders.notSent': [
    'الطلب متسجل على جهازك بس، ومش موجود عند المتجر. جرّب ترسله تاني.',
    'The order is only on your phone, it did not reach the shop. Try sending it again.',
    'La commande est seulement sur votre téléphone, envoyez-la à nouveau.',
  ],
  'orders.line': [
    'طلب {code} • {total}',
    'Order {code} • {total}',
    'Commande {code} • {total}'
  ],
  'orders.codeOnly': ['طلب {code}', 'Order {code}', 'Commande {code}'],
  'orders.send': ['إرسال', 'Send', 'Envoyer'],
  'orders.tryAgain': ['حاول تاني', 'Try again', 'Réessayer'],
  'orders.allDelivered': [
    'كل طلباتك وصلت 🎉',
    'All your orders arrived 🎉',
    'Toutes vos commandes sont livrées 🎉'
  ],
  'orders.safe': [
    'طلبك في أيد أمينة',
    'Your order is in good hands',
    'Votre commande est entre de bonnes mains'
  ],
  'orders.orderWord': ['طلب', 'Order', 'Commande'],
  'orders.current': ['الجارية', 'Current', 'En cours'],
  'orders.past': ['السابقة', 'Past', 'Passées'],
  'orders.track': ['تتبع الطلب', 'Track the order', 'Suivre la commande'],
  'orders.orderAgain': ['اطلب تاني', 'Order again', 'Commander encore'],
  'orders.details': ['التفاصيل', 'Details', 'Détails'],
  'orders.chatShort': ['محادثة', 'Chat', 'Discussion'],
  'orders.complaintQuestion': [
    'عندك شكوى على الأوردر؟',
    'Do you have a complaint about the order?',
    'Une réclamation sur la commande ?',
  ],
  'orders.stepShop': [
    'بانتظار المتجر',
    'Waiting for the shop',
    'En attente de la boutique'
  ],
  'orders.stepConfirmed': ['تم التأكيد', 'Confirmed', 'Confirmée'],
  'orders.stepOnTheWay': ['في الطريق', 'On the way', 'En route'],
  'orders.stepDelivered': ['التسليم', 'Delivered', 'Livrée'],
  // ── the tracking map and the weight sheet ────────────────────────────────
  'track.followAuto': [
    'متابعة الكابتن والبيت تلقائيًا',
    'Follow the driver and the house automatically',
    'Suivre le livreur et la maison',
  ],
  'track.showBoth': [
    'عرض مكان الكابتن والبيت',
    'Show the driver and the house',
    'Voir le livreur et la maison',
  ],
  'track.close': ['إغلاق', 'Close', 'Fermer'],
  'track.unavailable': [
    'التتبع مش متاح دلوقتي. جرّب تفتح الطلب تاني',
    'Tracking is not available now. Open the order again',
    'Le suivi est indisponible. Rouvrez la commande',
  ],
  'track.zoom': ['تكبير الخريطة', 'Zoom the map', 'Agrandir la carte'],
  'track.straightLine': [
    'المتبقي بخط مستقيم تقريبًا: {meters} متر. مش مسار طرق',
    'About {meters} m left in a straight line. Not the road route',
    'Environ {meters} m à vol d\'oiseau. Pas l\'itinéraire routier',
  ],
  'track.legend': [
    'الموتوسيكل: آخر موقع للكابتن. الخط الأزرق: المسار اللي مشيه',
    'The motorbike: the driver\'s last position. The blue line: the path he took',
    'La moto : dernière position. La ligne bleue : le trajet suivi',
  ],
  'track.lastUpdate': [
    'آخر تحديث {time} • دقة تقريبية {meters} متر',
    'Last update {time} • about {meters} m accuracy',
    'Dernière mise à jour {time} • précision {meters} m',
  ],
  'track.etaNote': [
    'الوصول المتوقع مبني على آخر نقطة معروفة',
    'The arrival estimate is based on the last known point',
    'L\'arrivée estimée se base sur le dernier point connu',
  ],
  'track.stopped': [
    'الكابتن وقف مشاركة موقعه',
    'The driver stopped sharing',
    'Le livreur a cessé le partage'
  ],
  'track.atShop': [
    'الكابتن في المتجر لسه — هيظهر موقعه هنا أول ما يخرج بالطلب',
    'The driver is still at the shop — his position shows here once he leaves with the order',
    'Le livreur est encore à la boutique — sa position apparaîtra au départ',
  ],
  'track.unknown': [
    'موقع الكابتن مش متاح دلوقتي — كلمه لو محتاج تعرف هو فين',
    'The driver\'s position is not available — call him if you need to know',
    'Position indisponible — appelez-le si besoin',
  ],
  'track.duringDelivery': [
    'موقع الكابتن أثناء التوصيل',
    'The driver\'s position during the delivery',
    'Position du livreur pendant la livraison',
  ],
  'track.minute': ['دقيقة', 'minute', 'minute'],
  'track.twoMinutes': ['دقيقتين', 'two minutes', 'deux minutes'],
  'track.fewMinutes': ['دقايق', 'a few minutes', 'quelques minutes'],
  'track.ageMinutes': [
    'آخر تحديث للموقع قبل {age} {word}',
    'The position last updated {age} {word} ago',
    'Position mise à jour il y a {age} {word}',
  ],
  'track.callDriver': [
    'اتصل بالكابتن',
    'Call the driver',
    'Appeler le livreur'
  ],
  'weight.quarter': [
    'زوّد أو قلل ربع كيلو',
    'Add or drop a quarter kilo',
    'Ajouter ou retirer un quart'
  ],
  'weight.between': [
    'اكتب مبلغ بين {min} و{max}',
    'Write an amount between {min} and {max}',
    'Écrivez un montant entre {min} et {max}',
  ],
  'weight.min': [
    'أقل مبلغ {min}',
    'The least amount is {min}',
    'Le montant minimal est {min}'
  ],
  'weight.max': [
    'أقصى مبلغ {max}',
    'The most amount is {max}',
    'Le montant maximal est {max}'
  ],
  'weight.perKilo': ['{price} للكيلو', '{price} per kilo', '{price} le kilo'],
  'weight.orAmount': [
    'أو اكتب المبلغ اللي عايزه',
    'Or write the amount you want',
    'Ou écrivez le montant voulu',
  ],
  'weight.currency': ['ج.م', 'EGP', 'EGP'],
  'weight.forAmount': [
    '{weight} مقابل {amount}',
    '{weight} for {amount}',
    '{weight} pour {amount}'
  ],
  'weight.times': [
    '{weight} × {price}',
    '{weight} × {price}',
    '{weight} × {price}'
  ],
  'weight.added': [
    'تمت إضافة {weight} من {name}',
    '{weight} of {name} was added',
    '{weight} de {name} ajouté',
  ],
  'weight.addToCart': [
    'أضف {weight} للسلة · {total}',
    'Add {weight} to the cart · {total}',
    'Ajouter {weight} au panier · {total}',
  ],
  'weight.tooMuch': [
    'الوزن المطلوب أكبر من المتاح',
    'That is more weight than is available',
    'Ce poids dépasse le disponible',
  ],
  // ── reviews ──────────────────────────────────────────────────────────────
  'review.productTitle': [
    'تقييمات العملاء',
    'Customer reviews',
    'Avis des clients'
  ],
  'review.shopTitle': [
    'آراء عملائنا',
    'What our customers say',
    'L\'avis de nos clients'
  ],
  'review.write': ['اكتب تقييمك', 'Write your review', 'Écrire votre avis'],
  'review.summary': [
    '{average} • {count} تقييم',
    '{average} • {count} reviews',
    '{average} • {count} avis'
  ],
  'review.today': ['النهاردة', 'Today', 'Aujourd\'hui'],
  'review.yesterday': ['امبارح', 'Yesterday', 'Hier'],
  'review.daysAgo': [
    'قبل {count} يوم',
    '{count} days ago',
    'il y a {count} jours'
  ],
  'review.daysAgoOne': ['قبل يوم', '{count} day ago', 'il y a {count} jour'],
  'review.daysAgoTwo': ['قبل يومين', '{count} days ago', 'il y a {count} jours'],
  'review.daysAgoFew': [
    'قبل {count} أيام',
    '{count} days ago',
    'il y a {count} jours'
  ],
  'review.daysAgoMany': [
    'قبل {count} يوم',
    '{count} days ago',
    'il y a {count} jours'
  ],
  'review.monthsAgo': [
    'قبل {count} شهر',
    '{count} months ago',
    'il y a {count} mois'
  ],
  'review.monthsAgoOne': ['قبل شهر', '{count} month ago', 'il y a {count} mois'],
  'review.monthsAgoTwo': [
    'قبل شهرين',
    '{count} months ago',
    'il y a {count} mois'
  ],
  'review.monthsAgoFew': [
    'قبل {count} شهور',
    '{count} months ago',
    'il y a {count} mois'
  ],
  'review.monthsAgoMany': [
    'قبل {count} شهر',
    '{count} months ago',
    'il y a {count} mois'
  ],
  'review.yearsAgo': [
    'قبل {count} سنة',
    '{count} years ago',
    'il y a {count} ans'
  ],
  'review.yearsAgoOne': ['قبل سنة', '{count} year ago', 'il y a {count} an'],
  'review.yearsAgoTwo': ['قبل سنتين', '{count} years ago', 'il y a {count} ans'],
  'review.yearsAgoFew': [
    'قبل {count} سنين',
    '{count} years ago',
    'il y a {count} ans'
  ],
  'review.yearsAgoMany': [
    'قبل {count} سنة',
    '{count} years ago',
    'il y a {count} ans'
  ],
  'review.yours': ['تقييمك', 'Your review', 'Votre avis'],
  'review.notSaved': [
    'التقييم ماطلعش للسيرفر. جرّب تاني.',
    'The review did not reach the server. Try again.',
    'L\'avis n\'a pas atteint le serveur. Réessayez.',
  ],
  'review.thanksShown': [
    'شكراً على تقييمك. ظهر مع تقييمات المنتج.',
    'Thank you for your review. It shows with the product reviews.',
    'Merci pour votre avis. Il apparaît avec ceux du produit.',
  ],
  'review.none': [
    'لسه مفيش تقييمات. قيّم المنتج وكن أول واحد.',
    'No reviews yet. Rate the product and be the first.',
    'Aucun avis. Notez le produit et soyez le premier.',
  ],
  'review.tellUs': [
    'قولنا رأيك في {name}',
    'Tell us what you think of {name}',
    'Dites-nous ce que vous pensez de {name}'
  ],
  'review.tellUsProduct': [
    'قولنا رأيك في المنتج',
    'Tell us what you think of it',
    'Dites-nous ce que vous en pensez'
  ],
  'review.publish': ['انشر التقييم', 'Publish the review', 'Publier l\'avis'],
  'review.thanks': [
    'شكراً على تقييمك',
    'Thank you for your review',
    'Merci pour votre avis'
  ],
  'review.yoursShown': [
    'تقييمك بقى ظاهر في آراء عملائنا.',
    'Your review now shows in what our customers say.',
    'Votre avis apparaît maintenant dans nos avis clients.',
  ],
  'review.rateExperience': [
    'قيّم تجربتك مع عثمان ماركت',
    'Rate your experience with Osman Market',
    'Notez votre expérience Osman Market',
  ],
  'review.shopHint': [
    'اكتب رأيك في الخدمة والطلب والتوصيل',
    'Write about the service, the order and the delivery',
    'Écrivez sur le service, la commande et la livraison',
  ],
  'review.ok': ['تمام', 'OK', 'D\'accord'],
  'review.rate': ['قيّم {name}', 'Rate {name}', 'Noter {name}'],
  'review.tellUsShop': [
    'قولنا رأيك في عثمان ماركت',
    'Tell us what you think of Osman Market',
    'Dites-nous ce que vous pensez d\'Osman Market',
  ],
  'review.shopBody': [
    'اكتب تجربتك مع الطلب والتوصيل، وتقييمك بيظهر هنا.',
    'Write about your experience with the order and the delivery, and your review shows here.',
    'Écrivez votre expérience, votre avis apparaîtra ici.',
  ],
  // ── the order chat ───────────────────────────────────────────────────────
  'chat.roleDriver': ['الكابتن', 'The driver', 'Le livreur'],
  'chat.roleShop': ['المتجر', 'The shop', 'La boutique'],
  'chat.roleCustomer': ['العميل', 'The customer', 'Le client'],
  'chat.alternative': ['عرض بديل', 'An alternative', 'Une alternative'],
  'chat.outOfStock': [
    '«{name}» مش متوفر',
    '«{name}» is not available',
    '«{name}» est indisponible'
  ],
  'chat.dontWant': ['مش عايزه', 'I do not want it', 'Je n\'en veux pas'],
  'chat.answered': ['تم الرد', 'Answered', 'Répondu'],
  'chat.accept': ['موافق', 'Accept', 'Accepter'],
  'chat.notSent': [
    'الرسالة ما اتبعتتش — جرّب تاني',
    'The message was not sent — try again',
    'Le message n\'est pas parti — réessayez',
  ],
  'chat.replyFailed': [
    'تعذر إرسال ردك — جرّب تاني',
    'Your answer was not sent — try again',
    'Votre réponse n\'est pas partie — réessayez',
  ],
  'chat.alreadyAnswered': [
    'تم الرد على العرض بالفعل',
    'The offer was already answered',
    'L\'offre a déjà reçu une réponse',
  ],
  'chat.startTitle': [
    'ابدأ المحادثة',
    'Start the conversation',
    'Commencez la discussion'
  ],
  'chat.startBody': [
    'أي رسالة هنا بتخص الطلب ده بس.',
    'Every message here is about this order only.',
    'Chaque message ici concerne cette commande.',
  ],
  // ── the shell, the gates and the zone strip ──────────────────────────────
  'shell.rateCheckTitle': [
    'محتاجين نتأكد من تقييم آخر توصيل',
    'We need to check the last delivery\'s rating',
    'Nous devons vérifier la note de la dernière livraison',
  ],
  'shell.rateCheckFailed': [
    'التحقق فشل. راجع الإنترنت وحاول تاني علشان تكمّل.',
    'The check failed. Check the connection and try again to continue.',
    'La vérification a échoué. Vérifiez la connexion et réessayez.',
  ],
  'shell.later': ['لاحقاً', 'Later', 'Plus tard'],
  'shell.retry': ['إعادة المحاولة', 'Try again', 'Réessayer'],
  'shell.rateLast': [
    'طلبك الأخير {code} وصل. قيّم الكابتن',
    'Your last order {code} arrived. Rate the driver',
    'Votre dernière commande {code} est arrivée. Notez le livreur',
  ],
  'shell.mustRate': [
    'لازم تسجّل تقييمك علشان تكمّل',
    'You have to leave your rating to go on',
    'Vous devez noter pour continuer',
  ],
  'shell.myAccount': ['حسابي', 'My account', 'Mon compte'],
  'shell.myOrders': ['طلباتي', 'My orders', 'Mes commandes'],
  'shell.gateOrders': [
    'سجّل دخولك عشان تشوف طلباتك وتتابع التوصيل ومحادثات الطلبات.',
    'Sign in to see your orders, follow the delivery and the order chats.',
    'Connectez-vous pour voir vos commandes et suivre la livraison.',
  ],
  'shell.gatePay': [
    'سجّل دخولك عشان تشوف كروتك المحفوظة وحركاتك، وحسابك وعنوانك ونقاطك.',
    'Sign in to see your saved cards and movements, your account, address and points.',
    'Connectez-vous pour voir vos cartes, votre compte et vos points.',
  ],
  'shell.gateAccount': [
    'سجّل دخولك عشان تشوف حسابك وعنوانك وكارت العضوية ونقاطك.',
    'Sign in to see your account, address, membership card and points.',
    'Connectez-vous pour voir votre compte et vos points.',
  ],
  'shell.needsSignIn': [
    'محتاج تسجيل دخول',
    'Needs signing in',
    'Connexion requise'
  ],
  'shell.signInFirst': [
    'سجّل دخولك الأول',
    'Sign in first',
    'Connectez-vous d\'abord'
  ],
  'shell.signIn': ['تسجيل الدخول', 'Sign in', 'Se connecter'],
  'shell.newOffer': ['عرض جديد', 'A new offer', 'Une nouvelle offre'],
  'shell.orderNow': ['اطلب دلوقتي', 'Order now', 'Commander'],
  'zone.enableLocation': [
    'فعّل الموقع للتوصيل',
    'Turn on location for delivery',
    'Activez la position'
  ],
  // ── the account page ─────────────────────────────────────────────────────
  'account.changePin': [
    'تغيير الرقم السري',
    'Change the PIN',
    'Changer le code'
  ],
  'account.changePinSub': [
    '٤ أرقام لتأكيد الدفع وفتح الحساب',
    '4 digits to confirm payments and open the account',
    '4 chiffres pour confirmer et ouvrir le compte',
  ],
  'account.twoStepTitle': [
    'حماية الدفع على مرحلتين',
    'Two-step payment protection',
    'Protection en deux étapes',
  ],
  'invoices.title': ['سجل فواتير', 'Invoice history', 'Historique des factures'],
  'invoices.sub': [
    'كل طلب بفاتورته. اضغط على أي طلب تشوف الفاتورة وتنزّلها PDF.',
    'Every order with its invoice. Tap an order to see it and download the PDF.',
    'Chaque commande avec sa facture. Touchez une commande pour la voir et télécharger le PDF.',
  ],
  'invoices.empty': [
    'مفيش فواتير لسه',
    'No invoices yet',
    'Aucune facture pour le moment',
  ],
  'invoices.emptySub': [
    'أول ما تعمل طلب، فاتورته هتظهر هنا وتقدر تنزّلها في أي وقت.',
    'Once you place an order, its invoice appears here and you can download it any time.',
    'Dès votre première commande, sa facture apparaîtra ici et vous pourrez la télécharger à tout moment.',
  ],
  'invoices.open': ['اعرض', 'Open', 'Ouvrir'],
  'account.invoices': ['سجل فواتير', 'Invoice history', 'Historique des factures'],
  'account.invoicesSub': [
    'كل فاتورة لطلب قديم أو جديد — وتنزّلها PDF',
    'Every invoice, old or new — downloadable as PDF',
    'Toutes vos factures, anciennes ou récentes — téléchargeables en PDF',
  ],
  'invoice.eco': [
    'حفاظاً على البيئة، فاتورتك الإلكترونية',
    'To protect the environment, this is your electronic invoice',
    'Pour protéger l\'environnement, ceci est votre facture électronique',
  ],
  'account.askOthman': ['اسأل عثمان', 'Ask Othman', 'Demandez à Othman'],
  'account.askOthmanSub': [
    'مساعدك في الماركت، بيجاوب من طلبك وسلتك',
    'Your assistant in the market, answering from your order and cart',
    'Votre assistant, il répond depuis votre commande et votre panier',
  ],
  'account.supportTitle': [
    'الدعم والشكاوى',
    'Support and complaints',
    'Support et réclamations'
  ],
  'account.supportSub': [
    'كلمنا وابعت شكوى من جوه التطبيق',
    'Talk to us and send a complaint from inside the app',
    'Parlez-nous et envoyez une réclamation',
  ],
  'account.callUs': ['اتصل بينا', 'Call us', 'Appelez-nous'],
  'account.phoneCopied': [
    'تم نسخ رقم الدعم',
    'The support number is copied',
    'Le numéro est copié'
  ],
  // Deleting the account. The body says exactly what goes and what stays,
  // because the orders stay on the server and the customer must know that
  // before he taps.
  'account.deleteAccount': [
    'حذف حسابي',
    'Delete my account',
    'Supprimer mon compte',
  ],
  'account.deleteAccountBody': [
    'هيتحذف حسابك نهائي: رقمك وكلمة المرور والرقم السري والعنوان والنقط والمفضلة. مفيش رجوع بعد الحذف.',
    'Your account goes for good: your number, password, PIN, address, points and favourites. This cannot be undone.',
    'Votre compte sera supprimé définitivement : numéro, mot de passe, code, adresse, points et favoris. Action irréversible.',
  ],
  'account.deleteAccountConfirm': [
    'احذف حسابي',
    'Delete',
    'Supprimer',
  ],
  'account.logout': ['تسجيل الخروج', 'Sign out', 'Se déconnecter'],
  'account.guest': [
    'أنت بتتفرج كزائر',
    'You are browsing as a guest',
    'Vous naviguez en invité'
  ],
  'account.guestSub': [
    'سجّل دخولك علشان تتابع طلباتك ونقطك',
    'Sign in to follow your orders and your points',
    'Connectez-vous pour suivre vos commandes et vos points',
  ],
  'account.signInOrCreate': [
    'سجّل دخولك أو اعمل حساب جديد',
    'Sign in or create a new account',
    'Connectez-vous ou créez un compte',
  ],
  'account.verifiedWhatsapp': [
    'موثّق',
    'Verified',
    'Vérifié'
  ],
  'account.edit': ['تعديل', 'Edit', 'Modifier'],
  'account.membershipCard': [
    'بطاقة العضوية',
    'Membership card',
    'Carte de membre'
  ],
  'account.membershipShort': [
    'بطاقة عضوية عثمان',
    'Your Osman membership card',
    'Votre carte Osman'
  ],
  'account.membershipHint': [
    'وري الكود للكاشير في المحل عشان يضيف نقطك',
    'Show the code to the cashier so he adds your points',
    'Montrez le code au caissier pour vos points',
  ],
  'account.addresses': ['العناوين', 'Addresses', 'Adresses'],
  'account.favourites': ['المفضلة', 'Favourites', 'Favoris'],
  'account.noFavourites': [
    'لسه مفيش مفضلة',
    'No favourites yet',
    'Aucun favori'
  ],
  'account.productsCount': [
    '{count} منتج',
    '{count} products',
    '{count} produits'
  ],
  'account.myZone': ['منطقتي', 'My zone', 'Ma zone'],
  'account.fingerprintLock': [
    'قفل البصمة',
    'Fingerprint lock',
    'Verrouillage par empreinte'
  ],
  'account.fingerprintOn': [
    'التطبيق مقفول بالبصمة. افتحه بلمسة واحدة.',
    'The app is locked with the fingerprint. Open it with one touch.',
    'L\'application est verrouillée. Ouvrez d\'une touche.',
  ],
  'account.fingerprintOff': [
    'فعّل البصمة وقفل التطبيق على حسابك وطلباتك.',
    'Turn on the fingerprint and lock the app on your account and orders.',
    'Activez l\'empreinte et verrouillez l\'application.',
  ],
  'account.fingerprintLockedToast': [
    'قفلنا البصمة. الرقم السري شغال.',
    'The fingerprint is off. The PIN still works.',
    'Empreinte désactivée. Le code fonctionne.',
  ],
  'account.fingerprintUnavailable': [
    'البصمة مش متاحة على الجهاز ده. الرقم السري هو البديل.',
    'The fingerprint is not available here. The PIN is the fallback.',
    'Empreinte indisponible. Le code est le repli.',
  ],
  'account.fingerprintReason': [
    'فعّل البصمة لحماية حسابك',
    'Turn on the fingerprint to protect your account',
    'Activez l\'empreinte pour protéger votre compte',
  ],
  'account.fingerprintOnToast': [
    'البصمة اتفعّلت ✅',
    'The fingerprint is on ✅',
    'Empreinte activée ✅',
  ],
  'account.fingerprintFailed': [
    'مقدرناش نفعّل البصمة. جرّب تاني.',
    'We could not turn the fingerprint on. Try again.',
    'Impossible d\'activer l\'empreinte. Réessayez.',
  ],
  'account.pinChanged': [
    'تم تغيير الرقم السري ✅',
    'The PIN is changed ✅',
    'Code modifié ✅',
  ],
  'account.editName': ['تعديل الاسم', 'Edit the name', 'Modifier le nom'],
  'update.title': [
    'فيه نسخة جديدة من التطبيق',
    'There is a new version of the app',
    'Une nouvelle version de l’application est là',
  ],
  'update.body': [
    'لازم تحدّث عشان تكمّل. النسخة اللي معاك قديمة ومش هتشتغل.',
    'Update to carry on. The version you have is out of date and will not run.',
    'Mettez à jour pour continuer. Votre version est trop ancienne.',
  ],
  'update.yours': ['نسختك', 'Yours', 'La vôtre'],
  'update.required': ['المطلوبة', 'Required', 'Requise'],
  'update.button': ['حدّث دلوقتي', 'Update now', 'Mettre à jour'],
  'account.avatarTitle': ['صورتك', 'Your picture', 'Votre photo'],
  'account.avatarHint': [
    'اختار صورة من الستة، بتتحفظ على طول',
    'Pick one of the six, it saves itself',
    'Choisissez une des six, elle est enregistrée aussitôt',
  ],
  'account.yourName': ['اسمك', 'Your name', 'Votre nom'],
  'account.cancel': ['إلغاء', 'Cancel', 'Annuler'],
  'account.save': ['حفظ', 'Save', 'Enregistrer'],
  'account.nameUpdated': [
    'تم تحديث الاسم ✅',
    'The name is updated ✅',
    'Nom mis à jour ✅'
  ],
  'account.photosFailed': [
    'مش قادرين نفتح الصور، جرّب تاني',
    'We cannot open the photos, try again',
    'Impossible d\'ouvrir les photos, réessayez',
  ],
  'account.photoUpdated': [
    'تم تحديث صورتك ✅',
    'Your photo is updated ✅',
    'Photo mise à jour ✅'
  ],
  'account.addressUpdated': [
    'تم تحديث عنوان التوصيل ✅',
    'The delivery address is updated ✅',
    'Adresse mise à jour ✅',
  ],
  'account.favouritesEmpty': [
    'لسه مضفتش حاجة',
    'Nothing added yet',
    'Rien encore'
  ],
  'account.favouritesCount': [
    '{count} منتج بتحبهم',
    '{count} products you like',
    '{count} produits que vous aimez',
  ],
  // ── the strips, the sections page and the brands ─────────────────────────
  'zone.needLocationFirst': [
    'محتاجين نحدد موقعك الأول',
    'We need your location first',
    'Nous avons besoin de votre position',
  ],
  'zone.signInToVote': [
    'سجل دخولك الأول علشان صوتك يوصل للماركت',
    'Sign in first so your vote reaches the market',
    'Connectez-vous pour que votre vote compte',
  ],
  'zone.cannotName': [
    'مش قادرين نحدد اسم منطقتك، جرّب تحديث الموقع',
    'We cannot name your area, try updating the location',
    'Impossible de nommer votre quartier, actualisez la position',
  ],
  'zone.locating': [
    'بنحدد موقعك...',
    'Finding your location…',
    'Localisation…'
  ],
  'zone.outOfRange': [
    'خارج نطاق التوصيل',
    'Outside the delivery zone',
    'Hors zone de livraison'
  ],
  'zone.availableIn': [
    'التوصيل متاح • {minutes} دقيقة',
    'Delivery available • {minutes} min',
    'Livraison disponible • {minutes} min',
  ],
  'zone.voteButton': ['صوّت', 'Vote', 'Voter'],
  'zone.locate': ['تحديد', 'Locate', 'Localiser'],
  'sections.all': ['كل الأقسام', 'All sections', 'Tous les rayons'],
  'sections.title': ['الأقسام', 'Sections', 'Rayons'],
  'sections.subtitle': [
    'كل حاجة محتاجها في مكان واحد',
    'Everything you need in one place',
    'Tout ce qu\'il vous faut au même endroit',
  ],
  'sections.searchHint': [
    'دوّر داخل الأقسام...',
    'Search the sections…',
    'Chercher dans les rayons…'
  ],
  'sections.allProducts': ['كل المنتجات', 'All products', 'Tous les produits'],
  'sections.results': [
    'نتائج "{query}"',
    'Results for "{query}"',
    'Résultats pour « {query} »'
  ],
  'sections.cheapest': ['الأقل سعرًا', 'Lowest price', 'Prix le plus bas'],
  'sections.emptyTitle': [
    'القسم ده فاضي دلوقتي',
    'This section is empty right now',
    'Ce rayon est vide',
  ],
  'sections.emptyBody': [
    'بنجهز منتجات جديدة. جرّب قسم تاني أو ابحث باسم المنتج.',
    'We are adding new products. Try another section or search by name.',
    'Nous ajoutons des produits. Essayez un autre rayon ou cherchez.',
  ],
  'sections.loadMore': ['حمّل المزيد', 'Load more', 'Charger plus'],
  'brands.title': ['تسوق حسب الماركة', 'Shop by brand', 'Acheter par marque'],
  'brands.subtitle': [
    'اختار الشركة وشوف كل منتجاتها',
    'Pick the brand and see all its products',
    'Choisissez la marque et ses produits',
  ],
  'brands.comingSoon': [
    'الماركات لسه بتتنزل',
    'The brands are still arriving',
    'Les marques arrivent'
  ],
  'brands.comingSoonBody': [
    'أول ما تتوفر ماركات الشركات هتلاقيها هنا.',
    'As soon as brand names are available you will find them here.',
    'Dès que les marques seront disponibles, vous les trouverez ici.',
  ],
  'brands.productsOf': [
    'منتجات الماركة',
    'Brand products',
    'Produits de la marque'
  ],
  'brands.productsOfCount': [
    'منتجات الماركة · {count}',
    'Brand products · {count}',
    'Produits de la marque · {count}',
  ],
  'brands.none': [
    'مفيش منتجات للماركة دي',
    'No products for this brand',
    'Aucun produit'
  ],
  'ui.searchHint': [
    'دوّر على منتج أو متجر...',
    'Search a product or a shop…',
    'Chercher un produit ou une boutique…'
  ],
  'ui.outOfStock': ['غير متوفر', 'Not available', 'Indisponible'],
  'ui.featured': ['مميز', 'Featured', 'En vedette'],
  'ui.productWord': ['منتج', 'Product', 'Produit'],
  'account.socialTitle': [
    'صفحاتنا الرسمية على السوشيال ميديا',
    'Our official social pages',
    'Nos pages officielles sur les réseaux',
  ],
  'account.socialBody': [
    'أي حساب تاني مش تبعنا.',
    'Any other account is not ours.',
    'Tout autre compte n\'est pas le nôtre.',
  ],

  // ── how paying behaves today, on every money screen ──────────────────────
  'pay.sheetAmountNote': [
    'هيتخصم المبلغ دلوقتي، ويرجع كامل لو المتجر رفض',
    'The amount is charged now and refunded in full if the store rejects the order.',
    "Le montant est débité maintenant et remboursé en totalité si le magasin refuse la commande."
  ],
  'pay.sheetAmountNoteHold': [
    'سيتم حجز المبلغ فقط',
    'The amount is only held for now.',
    "Le montant est seulement réservé pour l'instant."
  ],
  'pay.sheetNote': [
    'هيتخصم {amount} من وسيلة الدفع دلوقتي. لو المتجر رفض طلبك أو ألغيته، المبلغ بيرجعلك كامل.',
    '{amount} is charged to your payment method now. If the store rejects or cancels your order, you get the full amount back.',
    "{amount} est débité de votre moyen de paiement maintenant. Si le magasin refuse ou annule votre commande, vous êtes remboursé en totalité."
  ],
  'pay.sheetNoteHold': [
    'هنحجز {amount} فقط على وسيلة الدفع، ولن يتم خصم أي مبلغ إلا بعد موافقة المتجر على طلبك. لو المتجر رفض أو ألغيت الطلب، المبلغ بيتحرر تلقائيًا.',
    'We only hold {amount} on your payment method. Nothing is charged until the store approves your order. If the store rejects it or you cancel, the hold is released automatically.',
    "Nous réservons seulement {amount} sur votre moyen de paiement. Rien n'est débité avant l'accord du magasin. S'il refuse ou si vous annulez, la réservation est libérée automatiquement."
  ],
  'pay.successNote': [
    'خصمنا {amount} من وسيلة الدفع. لو المتجر رفض أو ألغيته، المبلغ بيرجعلك كامل.',
    'We charged {amount} to your payment method. If the store rejects or cancels your order, you get the full amount back.',
    "Nous avons débité {amount} de votre moyen de paiement. Si le magasin refuse ou annule votre commande, vous êtes remboursé en totalité."
  ],
  'pay.successNoteHold': [
    'حجزنا {amount} فقط، ومش هتتخصم غير لما طلبك يجهز.',
    'We only held {amount}. Nothing is charged until your order is ready.',
    "Nous avons seulement réservé {amount}. Rien n'est débité avant que votre commande soit prête."
  ],
  'pay.cartNote': [
    'فلوسك بأمان: في الدفع أونلاين بيتخصم المبلغ دلوقتي، ولو المتجر رفض أو الطلب اتلغى بيرجعلك كامل.',
    'Your money is safe: online payment charges the amount now, and if the store rejects or cancels the order you get it all back.',
    "Votre argent est en sécurité : le paiement en ligne débite le montant maintenant, et si le magasin refuse ou annule la commande, tout vous est remboursé."
  ],
  'pay.cartNoteHold': [
    'فلوسك بأمان: في الدفع أونلاين بنحجز المبلغ فقط، ومش بيتخصم غير بعد ما المتجر يأكد طلبك.',
    'Your money is safe: online payment only holds the amount, and it is charged only after the store confirms your order.',
    "Votre argent est en sécurité : le paiement en ligne réserve seulement le montant, débité uniquement après confirmation du magasin."
  ],
  'pay.orderedTitle': [
    'تم خصم {amount} بأمان',
    '{amount} charged safely',
    '{amount} débité en toute sécurité'
  ],
  'pay.orderedTitleHold': [
    'تم حجز {amount} بأمان',
    '{amount} held safely',
    '{amount} réservé en toute sécurité'
  ],
  'pay.orderedBody': [
    'اتخصم {amount} من وسيلتك. لو المتجر رفض طلبك، المبلغ بيرجعلك كامل.',
    '{amount} was charged to your payment method. If the store rejects your order, you get the full amount back.',
    "{amount} a été débité de votre moyen de paiement. Si le magasin refuse votre commande, vous êtes remboursé en totalité."
  ],
  'pay.orderedBodyHold': [
    'المبلغ محجوز على {method} ومش هيتخصم غير بعد تأكيد المتجر.',
    'The amount is held on {method} and charged only after the store confirms.',
    "Le montant est réservé sur {method} et débité seulement après confirmation du magasin."
  ],
  'pay.helpCharge': [
    '٢. في الدفع أونلاين بيتخصم المبلغ ساعة الطلب.',
    '2. With online payment the amount is charged at the moment you order.',
    "2. Avec le paiement en ligne, le montant est débité au moment de la commande."
  ],
  'pay.helpChargeHold': [
    '٢. في الدفع أونلاين بنحجز المبلغ فقط — مش بنخصمه.',
    '2. With online payment we only hold the amount, we do not charge it.',
    "2. Avec le paiement en ligne, nous réservons seulement le montant, sans le débiter."
  ],
  'pay.helpMerchant': [
    '٤. بعد كده المتجر بيراجع الطلب ويجهزه.',
    '4. The store then reviews and prepares your order.',
    '4. Le magasin vérifie ensuite et prépare votre commande.'
  ],
  'pay.helpMerchantHold': [
    '٤. بعد التأكيد بيتم خصم المبلغ.',
    '4. After confirmation the amount is charged.',
    '4. Après confirmation, le montant est débité.'
  ],
  'pay.helpRefund': [
    '٥. لو المتجر رفض أو الطلب اتلغى، المبلغ بيرجعلك كامل.',
    '5. If the store rejects or the order is cancelled, you get the full amount back.',
    "5. Si le magasin refuse ou si la commande est annulée, vous êtes remboursé en totalité."
  ],
  'pay.helpRefundHold': [
    '٥. لو الطلب اتلغى أو المتجر رفض، الحجز بيتحرر تلقائيًا ومش هتتدفع حاجة.',
    '5. If the order is cancelled or the store rejects it, the hold is released automatically and you pay nothing.',
    "5. Si la commande est annulée ou refusée par le magasin, la réservation est libérée automatiquement et vous ne payez rien."
  ],
  'pay.accountRow': [
    'المبلغ بيتخصم عند الطلب ويرجع لو المتجر رفض',
    'Charged when you order, refunded if the store rejects it',
    'Débité à la commande, remboursé si le magasin refuse'
  ],
  'pay.accountRowHold': [
    'حجز المبلغ ثم خصمه بعد تأكيد المتجر',
    'Amount held, then charged after the store confirms',
    'Montant réservé, puis débité après confirmation du magasin'
  ],
  'pay.trackerConfirm': [
    'بعد كده بنجهز طلبك',
    'Then we prepare your order',
    'Ensuite nous préparons votre commande'
  ],
  'pay.trackerConfirmHold': [
    'بعد التأكيد بيتم خصم المبلغ',
    'After confirmation the amount is charged',
    'Après confirmation, le montant est débité'
  ],
  'pay.cancelNote': [
    'المبلغ هيرجعلك كامل ومش هيتخصم منك حاجة.',
    'You get the full amount back and nothing is charged.',
    'Vous êtes remboursé en totalité et rien ne vous est débité.'
  ],
  'pay.cancelNoteHold': [
    'الحجز هيتحرر فورًا ومش هيتخصم منك أي مبلغ.',
    'The hold is released at once and nothing is charged to you.',
    'La réservation est libérée immédiatement et rien ne vous est débité.'
  ],
  'pay.paidTitle': ['تم الدفع', 'Paid', 'Payé'],
  'pay.paidBody': [
    'اتخصم {amount} من وسيلة الدفع.',
    '{amount} was charged to your payment method.',
    '{amount} a été débité de votre moyen de paiement.'
  ],
  'pay.paidBodyAt': [
    'اتخصم {amount} من وسيلة الدفع الساعة {at}.',
    '{amount} was charged to your payment method at {at}.',
    '{amount} a été débité de votre moyen de paiement à {at}.'
  ],
  'pay.paidBodyHold': [
    'تم خصم {amount} لما طلبك جهز.',
    '{amount} was charged when your order was ready.',
    '{amount} a été débité quand votre commande a été prête.'
  ],
  'pay.paidBodyHoldAt': [
    'تم خصم {amount} في {at} لما طلبك جهز.',
    '{amount} was charged at {at} when your order was ready.',
    '{amount} a été débité à {at}, quand votre commande a été prête.'
  ],
  'pay.refundedTitle': ['تم استرجاع المبلغ', 'Amount refunded', 'Montant remboursé'],
  'pay.refundedTitleHold': ['تم تحرير المبلغ', 'Amount released', 'Montant libéré'],
  'pay.refundedBody': [
    'المبلغ رجعلك كامل.',
    'You got the full amount back.',
    'Vous avez été remboursé en totalité.'
  ],
  'pay.refundedBodyHold': [
    'الحجز اتلغى ومش هيتخصم منك أي مبلغ.',
    'The hold was released and nothing is charged to you.',
    'La réservation a été annulée et rien ne vous est débité.'
  ],
  'pay.authorizedTitle': [
    'المبلغ محجوز — مش متخصوم',
    'Amount held, not charged',
    'Montant réservé, non débité'
  ],
  'pay.authorizedBody': [
    'حجزنا {amount} على {method}. الخصم بيتم لما طلبك يجهز. لو الطلب اتلغى، الحجز بيتحرر تلقائيًا.',
    'We held {amount} on {method}. It is charged when your order is ready. If the order is cancelled, the hold is released automatically.',
    "Nous avons réservé {amount} sur {method}. Le débit a lieu quand votre commande est prête. Si la commande est annulée, la réservation est libérée automatiquement."
  ],

  // ── محفظة عثمان ───────────────────────────────────────────────────────────
  'wallet.title': ['محفظة عثمان', 'Osman wallet', 'Portefeuille Osman'],
  'wallet.pointsLine': [
    'عندك {points} نقطة',
    'You have {points} points',
    'Vous avez {points} points'
  ],
  'wallet.convert': ['حوّل نقاط لفلوس', 'Convert points', 'Convertir des points'],
  'wallet.convertTitle': [
    'تحويل النقاط لرصيد',
    'Points to balance',
    'Points en solde'
  ],
  'wallet.rateLine': [
    'كل {rate} نقطة = جنيه واحد',
    'Every {rate} points = 1 EGP',
    '{rate} points = 1 EGP'
  ],
  'wallet.pointsField': ['عدد النقاط', 'Points', 'Points'],
  'wallet.available': [
    'المتاح {points} نقطة',
    '{points} points available',
    '{points} points disponibles'
  ],
  'wallet.enterPoints': [
    'اكتب عدد نقاط صحيح',
    'Enter a whole number of points',
    'Entrez un nombre entier de points'
  ],
  'wallet.notEnough': ['النقاط مش كفاية', 'Not enough points', 'Points insuffisants'],
  'wallet.convertFailed': [
    'مقدرناش نحول النقاط، جرب تاني',
    'Could not convert, try again',
    'Conversion impossible, réessayez'
  ],
  'wallet.converted': [
    'اتحوّل {amount} ورصيدك بقى {balance}',
    '{amount} converted, your balance is {balance}',
    '{amount} convertis, votre solde est {balance}'
  ],
  'wallet.convertAction': ['حوّل', 'Convert', 'Convertir'],
};

/// The language the app should open in, from a phone's language code.
/// `ar`, `ar-EG`, `fr`, `fr-CA` — the region never matters, the language does,
/// and anything that is neither Arabic nor French opens in English.
AppLang languageFromDevice(String code) {
  final lower = code.toLowerCase().split(RegExp('[-_]')).first;
  if (lower == 'ar') return AppLang.ar;
  if (lower == 'fr') return AppLang.fr;
  return AppLang.en;
}
