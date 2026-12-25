import '../core/format.dart';
import '../models.dart';
import '../state/app_state.dart';

/// A reply from عثمان, the in-app assistant.
class AssistantReply {
  const AssistantReply(this.text, {this.action});

  final String text;

  /// Optional follow-up the customer can tap: orders, cart, offers, support.
  final String? action;
}

/// عثمان: the in-app assistant.
///
/// He answers from what the app already knows: the customer's live orders,
/// their cart, their zone and delivery fee, the offers and the catalogue. Every
/// answer is true for this customer right now, and it works with no external
/// service and no key. When the store connects a language model later
/// (`ASSISTANT_URL` in the build config), this class is the one place to send
/// the question to it, keeping these answers as the fallback.
class AssistantService {
  AssistantService._();

  static final AssistantService instance = AssistantService._();

  static const String name = 'عثمان';

  static const List<String> suggestions = [
    'فين أوردری؟',
    'التوصيل بكام؟',
    'إيه العروض النهاردة؟',
    'عندكم طماطم؟',
    'عايز أقدم شكوى',
  ];

  /// Answers in the app's own words. Asynchronous only because a product
  /// question may need one server read now that the catalogue is not held in
  /// memory; everything else is answered from what the app already knows.
  Future<AssistantReply> answer(String question, AppState state) async {
    final q = question.trim();
    if (q.isEmpty) {
      return const AssistantReply('اسألني أي حاجة عن طلبك أو عن الماركت.');
    }
    final text = q.replaceAll('؟', ' ').replaceAll('?', ' ').toLowerCase();

    bool has(List<String> words) => words.any(text.contains);

    if (has(['السلام', 'سلام', 'أهلا', 'اهلا', 'هاي', 'هلا'])) {
      final firstName = state.profile?.name.split(' ').first ?? '';
      return AssistantReply(
        'أهلاً${firstName.isEmpty ? '' : ' يا $firstName'}. أنا عثمان، مساعدك في الماركت. '
        'أقدر أقولك فين طلبك، أو التوصيل بكام، أو أدور لك على منتج.',
      );
    }

    if (has(['فين', 'وصل', 'أوردر', 'اوردر', 'طلب', 'شحنة', 'تتبع'])) {
      final active = state.activeOrders;
      if (active.isNotEmpty) {
        final order = active.first;
        return AssistantReply(
          'طلبك ${order.code} حالته «${order.status.label}»، '
          'ومتوقع يوصلك في حدود ${order.etaMinutes} دقيقة على ${order.zoneName}. '
          'تقدر تتابعه لحظة بلحظة من شاشة الطلب.',
          action: 'orders',
        );
      }
      final past = state.pastOrders;
      if (past.isNotEmpty) {
        return AssistantReply(
          'مفيش طلبات شغالة دلوقتي. آخر طلب ليك ${past.first.code} واتسلّم. '
          'تحب تطلب نفس الأوردر تاني؟',
          action: 'orders',
        );
      }
      return const AssistantReply(
        'مفيش طلبات لسه على حسابك. أول ما تطلب حاجة هعرفك هي فين.',
        action: 'cart',
      );
    }

    // A question that names a product, or asks what one costs or whether it is
    // there, is a product question and is answered before delivery. «بكام» is
    // a price word, not a delivery word; and a weight in the question narrows
    // the match instead of breaking it, because the till writes «900 جم» where
    // the customer types «٩٠٠ جرام».
    final productQuery = _productQuery(text);
    if (productQuery.isNotEmpty) {
      final reply = await _productReply(state, productQuery, _numberIn(text));
      if (reply != null) return reply;
      if (!has(_deliveryWords)) {
        return AssistantReply(
          'مالقيتش «$productQuery» في الماركت دلوقتي. '
          'ممكن تكتب اسم تاني، أو تسأل الدعم لو محتاج حاجة مخصوصة.',
          action: 'support',
        );
      }
    }

    // Delivery is only ever about these words. «بكام» used to be here, which
    // sent every price question ("البيض بكام") down the delivery path.
    if (has(_deliveryWords)) {
      final zone = state.zone;
      if (zone == null) {
        return const AssistantReply(
          'لسه محددتش منطقتك، وعلشان كده مش عارف أحسب التوصيل. '
          'اختار منطقتك من الشريط اللي فوق وهقولك الرسوم على طول.',
        );
      }
      return AssistantReply(
        'منطقتك ${zone.name}، التوصيل عليها ${egp(zone.deliveryFee)} '
        'والوصول في حدود ${zone.etaMinutes} دقيقة.',
      );
    }

    if (has(['عرض', 'عروض', 'خصم', 'كوبون', 'تخفيض', 'أوفر', 'اوفر'])) {
      if (state.discount > 0) {
        return AssistantReply(
          'عندك خصم ${egp(state.discount)} على السلة دلوقتي، '
          'والإجمالي بعد الخصم ${egp(state.total)}.',
          action: 'cart',
        );
      }
      final freeLeft = state.freeDeliveryRemaining;
      if (freeLeft > 0) {
        return AssistantReply(
          'فاضل ${egp(freeLeft)} على التوصيل المجاني. '
          'والعروض الشغالة كلها في تبويب العروض.',
          action: 'offers',
        );
      }
      return const AssistantReply(
        'أقدر أقولك على عروض النهاردة: افتح تبويب العروض وهتلاقي كل اللي نازل دلوقتي.',
        action: 'offers',
      );
    }

    if (has(['السلة', 'سلة', 'الكارت', 'هطلب', 'أطلب', 'اطلب'])) {
      if (state.cart.isEmpty) {
        return const AssistantReply(
          'سلتك فاضية. قولّي بتدور على إيه وأنا أدور لك عليه.',
        );
      }
      return AssistantReply(
        'في سلتك ${state.cart.length} صنف بإجمالي ${egp(state.total)} '
        '(منهم توصيل ${egp(state.deliveryFee)}). كمّل الطلب من السلة وقت ما تحب.',
        action: 'cart',
      );
    }

    if (has(['شكوى', 'شكوي', 'مشكلة', 'مشكله', 'غلط', 'دعم', 'مساعد'])) {
      return const AssistantReply(
        'آسف إن حصل حاجة مش عاجبتك. تقدر تكتب الشكوى من شاشة الدعم والشكاوى، '
        'ولو الشكوى على أوردر معيّن افتح الطلب نفسه واضغط «عندي مشكلة» '
        'علشان تتبعت مع رقم الطلب.',
        action: 'support',
      );
    }

    return const AssistantReply(
      'مش متأكد إني فهمت. أقدر أساعدك في: فين طلبك، حساب التوصيل، '
      'العروض، أو أدور لك على منتج. ولو محتاج حد من الفريق، ابعت من شاشة الدعم.',
      action: 'support',
    );
  }

  /// Words that ask what something costs. They are stripped before a product
  /// is looked up, and they must never route a question to delivery.
  static const List<String> _priceWords = [
    'بكام',
    'بكم',
    'كام',
    'سعر',
    'أسعار',
    'اسعار',
    'ثمن',
  ];

  /// Delivery is only ever about these words.
  static const List<String> _deliveryWords = [
    'التوصيل',
    'توصيل',
    'الشحن',
    'شحن',
    'الزون',
    'زون',
    'منطقة',
    'منطقه',
    'رسوم',
  ];

  /// Units and pack words. They describe how much, never which product, so
  /// they are taken out of the search words and the number is kept as a hint.
  static const List<String> _unitWords = [
    'جرام',
    'جرامات',
    'غرام',
    'جم',
    'كيلو',
    'كيلوجرام',
    'كجم',
    'لتر',
    'مللي',
    'ملل',
    'مل',
    'علبة',
    'علبه',
    'قطعة',
    'قطعه',
    'باكت',
    'كرتونة',
    'كرتونه',
    'شكارة',
    'شكاره',
  ];

  static const String _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

  /// Arabic-Indic digits to ASCII, so «٩٠٠» and «900» are the same number.
  String _foldDigits(String text) {
    var out = text;
    for (var i = 0; i < _arabicDigits.length; i++) {
      out = out.replaceAll(_arabicDigits[i], '$i');
    }
    return out;
  }

  /// The first number in the question, or '' when there is none. It narrows a
  /// match to the pack size the customer asked about.
  String _numberIn(String text) {
    final match = RegExp(r'\d+').firstMatch(_foldDigits(text));
    return match?.group(0) ?? '';
  }

  List<Product> _narrowToNumber(List<Product> products, String number) {
    if (number.isEmpty) return products;
    return products
        .where((p) =>
            _foldDigits(p.name).contains(number) ||
            _foldDigits(p.displayName).contains(number))
        .toList();
  }

  AssistantReply _listReply(String lead, List<Product> products) {
    final list = products
        .take(3)
        .map((p) => '• ${p.displayName} — ${egp(p.price)} / ${p.unit}')
        .join('\n');
    return AssistantReply('$lead\n$list');
  }

  /// The product answer, or null when nothing in the catalogue comes close.
  Future<AssistantReply?> _productReply(
    AppState state,
    String query,
    String number,
  ) async {
    var results = state.search(query);
    if (results.isEmpty) {
      // The catalogue is paged, so a product the customer has not scrolled to
      // yet is not in memory. Ask the server before saying no.
      results = await state.searchServerOnce(query);
    }
    if (results.isNotEmpty) {
      final narrowed = _narrowToNumber(results, number);
      return _listReply(
        'لقيت لك دي في الماركت:',
        narrowed.isEmpty ? results : narrowed,
      );
    }
    // Nothing matched letter for letter. Ask the ranked search, which tolerates
    // a swapped letter or a different spelling, and offer what it finds as a
    // suggestion rather than as an answer.
    final near = await state.searchNear(query) ?? const <Product>[];
    if (near.isNotEmpty) {
      return _listReply('مالقيتش «$query» بالظبط. قصدك واحد من دول؟', near);
    }
    return null;
  }

  String _productQuery(String text) {
    // The words a customer puts round the product name, never the name
    // itself: «اي سنة اللي موجودة» asks about «سنة», and the question around
    // it must not be searched for as if it were part of the name.
    //
    // The stop words are matched whole, never as fragments: «كيلو» holds «لو»,
    // and cutting «لو» out of it left «كي» and lost the product.
    const noise = [
      'عندكم',
      'عندك',
      'فيه',
      'في',
      'منتج',
      'منتجات',
      'بتبيعوا',
      'بتعملوا',
      'عايز',
      'عاوز',
      'عايزة',
      'ممكن',
      'دور',
      'أشتري',
      'اشتري',
      'اي',
      'ايه',
      'اى',
      'اللي',
      'اللى',
      'موجود',
      'موجودة',
      'موجودين',
      'هل',
      'لو',
      'سمحت',
      'محتاج',
      'محتاجة',
      'و',
      'يا',
    ];
    final stop = <String>{
      ...noise,
      ..._priceWords,
      ..._unitWords,
      ..._deliveryWords,
    };
    // A word is normalised before it is judged: «والتوصيل» is «توصيل» with a
    // conjunction and the article on the front, and «البيض» is «بيض», which is
    // how the till writes it.
    String bare(String word) {
      var out = word;
      if (out.length > 3 && out.startsWith('و')) out = out.substring(1);
      if (out.length > 3 && out.startsWith('ال')) out = out.substring(2);
      return out;
    }

    final words = _foldDigits(text)
        .replaceAll(RegExp(r'[^\p{L}\p{N} ]', unicode: true), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map(bare)
        .where((word) => word.isNotEmpty && !stop.contains(word))
        // A bare number is the pack size, kept as a hint by _numberIn, never a
        // search word on its own.
        .where((word) => !RegExp(r'^\d+$').hasMatch(word))
        .toList();
    if (words.isEmpty || words.length > 4) return '';
    return words.join(' ');
  }
}
