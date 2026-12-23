/// الشروط والأحكام وسياسة الخصوصية — in one place, in the three languages the
/// app speaks.
///
/// Nothing here is written from a template and nothing is borrowed from another
/// company: every line describes something this app actually does. If a line
/// stops being true, it changes here and nowhere else — the screens only draw
/// what they find in these lists.
///
/// The text is written by section so a translator, or the owner, can replace a
/// paragraph without touching a widget.
library;

/// The version shown on the screen and stored with an acceptance. Bump it when
/// the meaning of the terms changes, not when a word is fixed.
const String kTermsVersion = '1.0';

/// 'ar', 'en' or 'fr' — the same keys the app's language setting uses.
enum LegalLang { ar, en, fr }

class LegalSection {
  const LegalSection({
    required this.title,
    required this.body,
    this.warn = false,
    this.facts = false,
  });

  final String title;
  final String body;

  /// A warning the customer must not miss. Drawn in red, so it reads as a
  /// warning and not as one more paragraph.
  final bool warn;

  /// Draw the shop's registration details under the text. Nothing is drawn
  /// while they are still empty.
  final bool facts;
}

class LegalDoc {
  const LegalDoc({
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final List<LegalSection> sections;
}

/// Where the shop can be reached. Kept here so the terms and the contact button
/// can never disagree.
const String kSupportPhone = '+201093139047';

/// The same number as it reads inside a sentence. In Arabic the leading plus is
/// a neutral character and would be pushed to the wrong side of the digits, so
/// the number is isolated left-to-right for display. The dialable value stays
/// [kSupportPhone].
const String kSupportPhoneDisplay = '\u2066$kSupportPhone\u2069';

/// One official page of the shop: a name the customer reads and the address it
/// opens. [id] is what the code asks for by name, so the terms can point at the
/// Facebook page without holding a second copy of its address.
class ShopSocialPage {
  const ShopSocialPage({
    required this.id,
    required this.label,
    required this.url,
  });

  final String id;
  final String label;
  final String url;
}

/// The shop's official pages, in the order the customer sees them.
///
/// The owner's own pages, in the order he gave them. Adding or removing a page
/// is a change here and nowhere else: the terms read the Facebook entry from
/// this same list, so there is one address to keep right. If the list is ever
/// emptied the section in «حول التطبيق» disappears instead of showing blanks.
///
/// The addresses are used clean, without the share and tracking parameters
/// they were forwarded with.
const List<ShopSocialPage> kShopSocialPages = <ShopSocialPage>[
  ShopSocialPage(
    id: 'facebook',
    label: 'فيسبوك',
    url: 'https://www.facebook.com/share/1FVHGc5jLa/',
  ),
  ShopSocialPage(
    id: 'instagram',
    label: 'إنستجرام',
    url: 'https://www.instagram.com/osman.market2021',
  ),
  ShopSocialPage(
    id: 'tiktok',
    label: 'تيك توك',
    url: 'https://www.tiktok.com/@osmanmarket6',
  ),
];

/// The address of one page by [id], or an empty string when it is not set yet.
/// An empty result means the screen draws nothing rather than a dead link.
String shopPageUrl(String id) {
  for (final page in kShopSocialPages) {
    if (page.id == id) return page.url.trim();
  }
  return '';
}

/// The shop's Facebook page, as the terms point at it.
String get kShopFacebookUrl => shopPageUrl('facebook');

const String kShopFacebookLabel = 'صفحتنا على فيسبوك';

/// The shop as it is registered, exactly as the owner gave it. The tax card
/// number is the one line still missing; it stays empty and its row stays
/// hidden until he has it, so nothing here reads as a number we made up.
const String kBusinessName = 'عثمان ماركت (OSMAN Market)';
const String kCommercialRegisterNo = '56171';
const String kEntityNationalId = '584692358';
const String kBusinessActivity =
    'تجارة البقالة والمواد الغذائية بالجملة والتجزئة';
const String kBusinessAddress =
    'الإسكندرية، المنترة، شارع مدرسة القدس من مصطفى كامل، برج ميامي';
const String kBusinessStartDate = '٩ يوليو ٢٠٢٠';
const String kTaxCardNo = '';

/// The registration rows that are actually filled, labelled in [lang] — 0
/// Arabic, 1 English, 2 French, the same order as the rest of the app. A row
/// with no value is left out entirely rather than shown with a blank beside it.
List<MapEntry<String, String>> businessFactsFor(int lang) {
  final l = lang < 0 || lang > 2 ? 0 : lang;
  final rows = <MapEntry<String, String>>[];
  void add(List<String> labels, String value) {
    final v = value.trim();
    if (v.isNotEmpty) rows.add(MapEntry(labels[l], v));
  }

  add(const ['الاسم التجاري', 'Trade name', 'Nom commercial'], kBusinessName);
  add(const ['السجل التجاري', 'Commercial register', 'Registre du commerce'],
      kCommercialRegisterNo);
  add(const [
    'الرقم القومي للمنشأة',
    'Entity national ID',
    'Identifiant national de l’entité',
  ], kEntityNationalId);
  add(const ['النشاط', 'Activity', 'Activité'], kBusinessActivity);
  add(const ['الفرع الرئيسي', 'Main branch', 'Succursale principale'],
      kBusinessAddress);
  add(const ['بداية النشاط', 'Start of activity', 'Début d’activité'],
      kBusinessStartDate);
  add(const ['البطاقة الضريبية', 'Tax card', 'Carte fiscale'], kTaxCardNo);
  return rows;
}

const String kShopName = 'عثمان ماركت';

const LegalDoc termsAr = LegalDoc(
  title: 'الشروط والأحكام',
  subtitle: 'آخر تحديث: ديسمبر ٢٠٢٦ · الإصدار $kTermsVersion',
  sections: [
    LegalSection(
      title: 'مين إحنا',
      facts: true,
      body:
          'عثمان ماركت هو البقال اللي بيبيع لك المنتجات. التطبيق ده وسيلة الطلب '
          'والمتابعة، والبائع هو المحل نفسه، وده اللي بيجهّز الطلب وبيتسلم منه '
          'الفلوس في حالة الدفع عند الاستلام.\n\n'
          'تقدر توصلنا من صفحتنا على فيسبوك، أو من صفحة الطلب نفسه، أو من '
          '«اسأل عثمان» جوه التطبيق.',
    ),
    LegalSection(
      title: 'تحذير من النصب',
      warn: true,
      body:
          'محدش من عثمان ماركت هيتصل بيك يطلب منك بيانات الفيزا أو الكارت، ولا '
          'يطلب منك تحديث بياناتك، ولا أي حاجة من النوع ده. إحنا عمرنا ما بنطلب '
          'رقم كارتك في مكالمة.\n\n'
          'أي حد يتصل بيك ويطلب منك حاجة زي دي مش من عندنا، وده نصب. اقفل '
          'المكالمة، وكلّمنا إحنا من التطبيق.',
    ),
    LegalSection(
      title: 'الحساب والدخول',
      body:
          'التسجيل في التطبيق برقم الموبايل، أو بحساب جوجل، أو بحساب فيسبوك. أي '
          'طريقة تختارها آمنة ومتوافقة مع المعايير والشروط، ومفيش أي اختراق '
          'للحسابات ولا حاجة من النوع ده.\n\n'
          'محدش من عثمان ماركت هيطلب منك كلمة السر بتاعتك، لا في مكالمة ولا في '
          'رسالة. أقصى حاجة ممكن موظف يطلبها منك هي اسم المستخدم بتاعك في المحل، '
          'ومش أكتر من كده.',
    ),
    LegalSection(
      title: 'الطلب والدفع',
      body:
          'إجمالي الطلب بيتخصم كامل على الكارت وقت ما تأكد الطلب، مش وقت التوصيل.\n\n'
          'لو اخترت الدفع عند الاستلام، مفيش أي فلوس بتتحرك على الكارت، حتى لو '
          'عندك كارت محفوظ. الاختيار لكل طلب لوحده، مش إعداد ثابت.\n\n'
          'الكارت مش بيتخزن عندنا. بياناته بتتحفظ عند بوابة الدفع، وإحنا بنحتفظ '
          'بآخر أربع أرقام واسم الشبكة وتاريخ الانتهاء عشان تقدر تفرّق بين كروتك.',
    ),
    LegalSection(
      title: 'الوزن والأسعار',
      body:
          'الخضار والفاكهة واللحوم والمنتجات اللي بتتوزن بتتوزن عند المحل بعد '
          'الطلب، مش وقت الطلب.\n\n'
          'لو الوزن الفعلي خلّى السعر أعلى، بنخصم الفرق من نفس الكارت اللي دفعت '
          'بيه. ولو خلّاه أقل، بنرجّع الفرق على نفس الكارت.\n\n'
          'بنبلغك بالفرق في الحالتين على التطبيق، وبتلاقيه مكتوب في صفحة الطلب '
          'وفي «عثمان باي» تحت حركاتك.',
    ),
    LegalSection(
      title: 'الأسعار والعملة',
      body:
          'كل الأسعار بالجنيه المصري. الأسعار ممكن تتغير، والسعر اللي بيفرق هو '
          'اللي بيتحسب عليه الطلب.\n\n'
          'المحل من حقه يرفض طلب أو يوقفه، مثلًا لو الصنف خلص أو لو فيه مشكلة في '
          'العنوان. لو الطلب كان مدفوع واترفض، الفلوس بترجع على الكارت.',
    ),
    LegalSection(
      title: 'التوصيل',
      body: 'بنوصّل في المناطق المحددة اللي بتظهر لك وقت الطلب. لو منطقتك مش '
          'ظاهرة، معناها إنها مش متاحة حاليًا.\n\n'
          'الوقت اللي بتشوفه تقديري، بيتأثر بالزحمة والجو وتجهيز الطلب، ومش ميعاد '
          'مضمون.\n\n'
          'لو المحل مقفول، مش هتقدر تبعت طلب، ومش هيتم استلامه.',
    ),
    LegalSection(
      title: 'الأصناف اللي خلصت',
      body:
          'لو صنف خلص بعد ما طلبت، المحل بيقترح بديل بنفس الفئة وسعره ظاهر لك. '
          'انت اللي بتقرر: تقبل البديل أو ترفضه.\n\n'
          'لو رفضت، الصنف بيتشال من الطلب والإجمالي بيقل، والفرق بيرجع على الكارت '
          'لو الطلب كان مدفوع بكارت. لو كل الأصناف اتشالت، الطلب بيتلغي.',
    ),
    LegalSection(
      title: 'الإلغاء والاسترداد',
      body: 'تقدر تلغي الطلب من صفحة الطلب قبل ما يتسلم.\n\n'
          'لو الطلب مدفوع بكارت، المبلغ بيرجع على نفس الكارت. الإرجاع بيتم عن '
          'طريق PayMob، وممكن ياخد أكتر من يوم لحد ما يظهر في حسابك، على حسب '
          'البنك ووقت معالجة PayMob.\n\n'
          'بعد التسليم مش ممكن تلغي من التطبيق. لو فيه مشكلة في الطلب اللي وصلك، '
          'كلمنا ونشوفها.',
    ),
    LegalSection(
      title: 'الشكاوى',
      body:
          'لو حصلت مشكلة في طلب، ابعت لنا من صفحة الطلب، أو من «اسأل عثمان» جوه '
          'التطبيق، أو من صفحتنا على فيسبوك.\n\n'
          'بنفتح شكوتك وبنرد عليك في أقرب وقت، وبنقولك إحنا عملنا إيه.',
    ),
    LegalSection(
      title: 'بياناتك',
      body:
          'بنحتفظ باسمك ورقم تليفونك وعنوانك وطلباتك عشان نقدر ننفّذ الطلب ونتواصل '
          'معاك.\n\n'
          'بيانات الكارت نفسها مش عندنا. بوابة الدفع هي اللي بتحتفظ بها.\n\n'
          'لو عايز تمسح حسابك، كلمنا وهنمسح بياناتك اللي مش لازم نحتفظ بيها '
          'بأي التزام قانوني.',
    ),
    LegalSection(
      title: 'تغيير الشروط',
      body:
          'لو الشروط اتغيرت بشكل يخص فلوسك أو طلباتك، بنبلغك جوه التطبيق قبل ما '
          'تنطبق عليك.',
    ),
  ],
);

const LegalDoc termsEn = LegalDoc(
  title: 'Terms and Conditions',
  subtitle: 'Last updated: December 2026 · Version $kTermsVersion',
  sections: [
    LegalSection(
      title: 'Who we are',
      facts: true,
      body:
          'Osman Market is the grocer that sells you the goods. This app is how '
          'you order and follow the order; the shop is the seller, and the shop '
          'prepares the order and receives the money when you pay cash on delivery.\n\n'
          'You can reach us on our Facebook page, from the order page, or through '
          '«اسأل عثمان» (Ask Othman) inside the app.',
    ),
    LegalSection(
      title: 'Fraud warning',
      warn: true,
      body:
          'Nobody from Osman Market will ever call you asking for your Visa or '
          'card details, to update your details, or for anything of that kind. '
          'We never ask for a card number over the phone.\n\n'
          'Anyone who calls you asking for that is not from the shop, and it is a '
          'scam. Hang up, and reach us through the app instead.',
    ),
    LegalSection(
      title: 'Account and sign-in',
      body:
          'You sign up with your mobile number, with a Google account, or with a '
          'Facebook account. Whichever way you choose, it is secure and follows '
          'the applicable standards and terms, and there is no breach of accounts '
          'or anything of that kind.\n\n'
          'Nobody from Osman Market will ever ask you for your password, not on a '
          'call and not in a message. The most an employee may ask you for is your '
          'username in the market, and nothing more.',
    ),
    LegalSection(
      title: 'Ordering and payment',
      body:
          'The full order total is charged to the card when you place the order, '
          'not when it is delivered.\n\n'
          'If you choose cash on delivery, no money moves on the card, even if you '
          'have a saved card. The choice is per order, not a setting.\n\n'
          'We do not store your card. The card details are held by the payment '
          'gateway; we keep only the last four digits, the card network and the '
          'expiry so you can tell your cards apart.',
    ),
    LegalSection(
      title: 'Weights and prices',
      body:
          'Fresh goods, loose goods, meat and anything sold by weight is weighed '
          'at the shop after you order, not when you order.\n\n'
          'If the actual weight makes the price higher, the difference is charged '
          'to the same card you paid with. If it makes it lower, the difference is '
          'returned to the same card.\n\n'
          'We tell you about the difference either way in the app, and you can see '
          'it on the order page and under your movements in Osman Pay.',
    ),
    LegalSection(
      title: 'Prices and currency',
      body:
          'All prices are in Egyptian pounds. Prices can change, and the price '
          'that applies is the one your order is charged at.\n\n'
          'The shop may refuse or stop an order, for example if an item ran out or '
          'the address is a problem. If a paid order is refused, the money goes '
          'back to the card.',
    ),
    LegalSection(
      title: 'Delivery',
      body:
          'We deliver to the areas shown to you while ordering. If your area is '
          'not listed, it is not available at the moment.\n\n'
          'The time you see is an estimate. Traffic, weather and preparation affect '
          'it, and it is not a guaranteed time.\n\n'
          'While the shop is closed you cannot place an order, and none will be '
          'accepted.',
    ),
    LegalSection(
      title: 'Out-of-stock items',
      body:
          'If an item runs out after you order, the shop offers a substitute in '
          'the same category, with its price shown to you. You decide: accept the '
          'substitute or refuse it.\n\n'
          'If you refuse, the item is removed from the order and the total drops; '
          'the difference goes back to the card if you paid by card. If every item '
          'is removed, the order is cancelled.',
    ),
    LegalSection(
      title: 'Cancellation and refunds',
      body:
          'You can cancel an order from the order page before it is delivered.\n\n'
          'If you paid by card, the money goes back to the same card. The refund '
          'is made through PayMob, and it can take more than a day to appear in '
          'your account, depending on your bank and on PayMob processing it.\n\n'
          'After delivery you cannot cancel from the app. If something is wrong '
          'with the order you received, contact us and we will look into it.',
    ),
    LegalSection(
      title: 'Complaints',
      body:
          'If something goes wrong with an order, write to us from the order page, '
          'through «اسأل عثمان» in the app, or on our Facebook page.\n\n'
          'We open your complaint, answer as soon as we can, and tell you what we did.',
    ),
    LegalSection(
      title: 'Your data',
      body:
          'We keep your name, phone number, address and orders so we can fulfil '
          'the order and reach you.\n\n'
          'The card details themselves are not with us. The payment gateway holds '
          'them.\n\n'
          'If you want your account deleted, contact us and we will delete the data '
          'we are not required to keep.',
    ),
    LegalSection(
      title: 'Changes to these terms',
      body:
          'If these terms change in a way that affects your money or your orders, '
          'we tell you in the app before the change applies to you.',
    ),
  ],
);

const LegalDoc termsFr = LegalDoc(
  title: 'Conditions générales',
  subtitle: 'Dernière mise à jour : décembre 2026 · Version $kTermsVersion',
  sections: [
    LegalSection(
      title: 'Qui nous sommes',
      facts: true,
      body: 'Osman Market est l\'épicerie qui vous vend les produits. Cette '
          'application sert à commander et à suivre la commande ; le vendeur est la '
          'boutique, qui prépare la commande et encaisse l\'argent en cas de paiement '
          'à la livraison.\n\n'
          'Vous pouvez nous joindre sur notre page Facebook, depuis la page de la '
          'commande, ou via «اسأل عثمان» (Demandez à Othman) dans l\'application.',
    ),
    LegalSection(
      title: 'Alerte à la fraude',
      warn: true,
      body: 'Personne d\'Osman Market ne vous appellera pour vous demander les '
          'données de votre Visa ou de votre carte, pour mettre à jour vos '
          'données, ni pour quoi que ce soit de ce genre. Nous ne demandons '
          'jamais un numéro de carte par téléphone.\n\n'
          'Toute personne qui vous appelle pour cela n\'est pas de la boutique, '
          'c\'est une arnaque. Raccrochez et contactez-nous depuis l\'application.',
    ),
    LegalSection(
      title: 'Compte et connexion',
      body:
          'L\'inscription se fait avec votre numéro de mobile, avec un compte '
          'Google ou avec un compte Facebook. Quelle que soit la façon que vous '
          'choisissez, elle est sécurisée et conforme aux normes et conditions '
          'applicables, sans aucune violation de comptes ni rien de ce genre.\n\n'
          'Personne d\'Osman Market ne vous demandera jamais votre mot de passe, '
          'ni par téléphone ni par message. Un employé peut au plus vous demander '
          'votre nom d\'utilisateur dans la boutique, et rien de plus.',
    ),
    LegalSection(
      title: 'Commande et paiement',
      body:
          'Le montant total de la commande est débité de la carte au moment où '
          'vous validez la commande, et non à la livraison.\n\n'
          'Si vous choisissez le paiement à la livraison, aucun montant n\'est '
          'débité de la carte, même si une carte est enregistrée. Le choix se fait '
          'pour chaque commande, ce n\'est pas un réglage.\n\n'
          'Nous ne conservons pas votre carte. Les données de la carte sont détenues '
          'par le prestataire de paiement ; nous ne gardons que les quatre derniers '
          'chiffres, le réseau et la date d\'expiration, pour que vous puissiez '
          'distinguer vos cartes.',
    ),
    LegalSection(
      title: 'Poids et prix',
      body:
          'Les produits frais, les produits en vrac, la viande et tout ce qui se '
          'vend au poids sont pesés à la boutique après votre commande, pas au '
          'moment de la commande.\n\n'
          'Si le poids réel augmente le prix, la différence est débitée de la même '
          'carte que celle utilisée pour le paiement. S\'il le réduit, la différence '
          'est remboursée sur la même carte.\n\n'
          'Nous vous informons de la différence dans les deux cas dans '
          'l\'application, et vous la retrouvez sur la page de la commande et dans '
          'vos mouvements dans Osman Pay.',
    ),
    LegalSection(
      title: 'Prix et devise',
      body:
          'Tous les prix sont en livres égyptiennes. Les prix peuvent changer, et '
          'le prix appliqué est celui auquel la commande est débitée.\n\n'
          'La boutique peut refuser ou arrêter une commande, par exemple si un '
          'article est épuisé ou si l\'adresse pose problème. Si une commande déjà '
          'payée est refusée, l\'argent retourne sur la carte.',
    ),
    LegalSection(
      title: 'Livraison',
      body:
          'Nous livrons dans les zones qui vous sont proposées au moment de la '
          'commande. Si votre zone n\'apparaît pas, elle n\'est pas disponible pour '
          'le moment.\n\n'
          'Le délai affiché est une estimation. La circulation, la météo et la '
          'préparation l\'influencent ; ce n\'est pas un horaire garanti.\n\n'
          'Lorsque la boutique est fermée, vous ne pouvez pas passer de commande et '
          'aucune n\'est acceptée.',
    ),
    LegalSection(
      title: 'Articles épuisés',
      body:
          'Si un article est épuisé après votre commande, la boutique propose un '
          'remplacement de la même catégorie, avec son prix affiché. C\'est vous qui '
          'décidez : accepter ou refuser.\n\n'
          'Si vous refusez, l\'article est retiré de la commande et le total baisse ; '
          'la différence retourne sur la carte si vous avez payé par carte. Si tous '
          'les articles sont retirés, la commande est annulée.',
    ),
    LegalSection(
      title: 'Annulation et remboursements',
      body:
          'Vous pouvez annuler une commande depuis sa page avant la livraison.\n\n'
          'Si vous avez payé par carte, l\'argent retourne sur la même carte. Le '
          'remboursement est effectué via PayMob et peut prendre plus d\'un jour '
          'avant d\'apparaître sur votre compte, selon votre banque et le délai de '
          'traitement de PayMob.\n\n'
          'Après la livraison, l\'annulation n\'est plus possible depuis '
          'l\'application. Si quelque chose ne va pas avec la commande reçue, '
          'contactez-nous et nous examinerons le problème.',
    ),
    LegalSection(
      title: 'Réclamations',
      body:
          'En cas de problème avec une commande, écrivez-nous depuis la page de la '
          'commande, via «اسأل عثمان» dans l\'application, ou sur notre page '
          'Facebook.\n\n'
          'Nous ouvrons votre réclamation, répondons dès que possible et vous '
          'indiquons ce que nous avons fait.',
    ),
    LegalSection(
      title: 'Vos données',
      body:
          'Nous conservons votre nom, votre numéro de téléphone, votre adresse et '
          'vos commandes pour exécuter la commande et vous joindre.\n\n'
          'Les données de la carte ne sont pas chez nous : c\'est le prestataire de '
          'paiement qui les détient.\n\n'
          'Si vous souhaitez supprimer votre compte, contactez-nous et nous '
          'supprimerons les données que nous ne sommes pas tenus de conserver.',
    ),
    LegalSection(
      title: 'Modification des conditions',
      body:
          'Si ces conditions changent d\'une manière qui concerne votre argent ou '
          'vos commandes, nous vous prévenons dans l\'application avant que le '
          'changement ne s\'applique.',
    ),
  ],
);

/// The privacy policy, kept in the same place and the same shape.
const LegalDoc privacyAr = LegalDoc(
  title: 'سياسة الخصوصية',
  subtitle: 'آخر تحديث: ديسمبر ٢٠٢٦ · الإصدار $kTermsVersion',
  sections: [
    LegalSection(
      title: 'اللي بنجمعه',
      body: 'اسمك ورقم تليفونك وعنوان التوصيل، وطلباتك وتفاصيلها، والجهاز اللي '
          'بتستخدمه عشان نبعت إشعارات الطلب.',
    ),
    LegalSection(
      title: 'اللي مش بنجمعه',
      body:
          'رقم الكارت ولا الرقم السري ولا أي بيانات كارت. دي بتتحفظ عند بوابة '
          'الدفع، وإحنا بنشوف آخر أربع أرقام بس.',
    ),
    LegalSection(
      title: 'بنستخدم بياناتك في إيه',
      body:
          'تنفيذ الطلب والتوصيل، والتواصل معاك في الطلب، والإشعارات، والدعم لو '
          'حصلت مشكلة. مش بنبيع بياناتك ولا بنشاركها مع حد غير اللي بيوصّل الطلب.',
    ),
    LegalSection(
      title: 'حقوقك',
      body: 'تقدر تطلب مننا تشوف بياناتك أو تصححها أو تمسحها. كلمنا من '
          '«اسأل عثمان» أو من صفحتنا على فيسبوك.',
    ),
  ],
);

const LegalDoc privacyEn = LegalDoc(
  title: 'Privacy Policy',
  subtitle: 'Last updated: December 2026 · Version $kTermsVersion',
  sections: [
    LegalSection(
      title: 'What we collect',
      body:
          'Your name, phone number and delivery address, your orders and their '
          'details, and the device you use so we can send you order notifications.',
    ),
    LegalSection(
      title: 'What we do not collect',
      body:
          'Card numbers, PINs or any card data. Those are held by the payment '
          'gateway; we only see the last four digits.',
    ),
    LegalSection(
      title: 'What we use it for',
      body: 'Fulfilling and delivering the order, contacting you about it, '
          'notifications, and support if something goes wrong. We do not sell your '
          'data and do not share it beyond the people delivering your order.',
    ),
    LegalSection(
      title: 'Your rights',
      body: 'You can ask to see your data, correct it or delete it. Contact us '
          'through «اسأل عثمان» or on our Facebook page.',
    ),
  ],
);

const LegalDoc privacyFr = LegalDoc(
  title: 'Politique de confidentialité',
  subtitle: 'Dernière mise à jour : décembre 2026 · Version $kTermsVersion',
  sections: [
    LegalSection(
      title: 'Ce que nous collectons',
      body:
          'Votre nom, votre numéro de téléphone et votre adresse de livraison, vos '
          'commandes et leur détail, et l\'appareil utilisé pour vous envoyer les '
          'notifications de commande.',
    ),
    LegalSection(
      title: 'Ce que nous ne collectons pas',
      body:
          'Les numéros de carte, les codes confidentiels ou toute donnée de carte. '
          'Ils sont détenus par le prestataire de paiement ; nous ne voyons que les '
          'quatre derniers chiffres.',
    ),
    LegalSection(
      title: 'Ce à quoi elles servent',
      body:
          'Exécuter et livrer la commande, vous contacter à son sujet, envoyer les '
          'notifications et assurer le support en cas de problème. Nous ne vendons '
          'pas vos données et ne les partageons pas au-delà des personnes qui '
          'livrent votre commande.',
    ),
    LegalSection(
      title: 'Vos droits',
      body:
          'Vous pouvez demander à consulter, corriger ou supprimer vos données. '
          'Contactez-nous via «اسأل عثمان» ou sur notre page Facebook.',
    ),
  ],
);

LegalDoc termsFor(LegalLang lang) => switch (lang) {
      LegalLang.ar => termsAr,
      LegalLang.en => termsEn,
      LegalLang.fr => termsFr,
    };

LegalDoc privacyFor(LegalLang lang) => switch (lang) {
      LegalLang.ar => privacyAr,
      LegalLang.en => privacyEn,
      LegalLang.fr => privacyFr,
    };
