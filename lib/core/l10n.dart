import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';

import '../services/storage_service.dart';
import 'format.dart';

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

  Future<void> set(AppLang lang) async {
    if (_lang == lang) return;
    _lang = lang;
    await StorageService.write(kLanguageKey, lang.code);
    notifyListeners();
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

/// A number as the customer's language writes it: Arabic-Indic digits in
/// Arabic, Western digits in English and French.
///
/// Use it for counts, limits and versions, so a screen never mixes «٣» with
/// «3». Never use it for a phone number, a card's last four digits or an order
/// code: those read the same in every language.
String trNum(Object value) {
  final text = '$value';
  if (LanguageController.instance.lang != AppLang.ar) return text;
  return toArabicDigits(text);
}

/// Every string the customer app shows, in the three languages, in one table.
///
/// The order inside each entry is Arabic, English, French — the same order as
/// [AppLang]. A key with an empty entry is not done yet, and the test beside
/// this file refuses it.
const Map<String, List<String>> kStrings = {
  // ── the bar ──────────────────────────────────────────────────────────────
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
  'pay.addCard': ['أضف كارت', 'Add card', 'Ajouter une carte'],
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
  'method.wallet': ['محفظة إلكترونية', 'Mobile wallet', 'Portefeuille mobile'],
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
    'من محفظتك الإلكترونية',
    'From your mobile wallet',
    'Depuis votre portefeuille mobile',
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
    'كود OTP على واتساب لتأكيد رقمك.',
    'An OTP code on WhatsApp to confirm your number.',
    'Un code OTP sur WhatsApp pour confirmer votre numéro.',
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
  'auth.featSupportBody': ['على واتساب', 'On WhatsApp', 'Sur WhatsApp'],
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
