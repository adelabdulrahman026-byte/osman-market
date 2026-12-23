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

    if (has(['التوصيل', 'الشحن', 'الزون', 'منطقة', 'منطقه', 'بكام', 'رسوم'])) {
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

    final productQuery = _productQuery(text);
    if (productQuery.isNotEmpty) {
      var results = state.search(productQuery);
      if (results.isEmpty) {
        // The catalogue is paged now, so a product the customer has not
        // scrolled to yet is not in memory. Ask the server before saying no.
        results = await state.searchServerOnce(productQuery);
      }
      if (results.isNotEmpty) {
        final list = results
            .take(3)
            .map((p) => '• ${p.displayName} — ${egp(p.price)} / ${p.unit}')
            .join('\n');
        return AssistantReply('لقيت لك دي في الماركت:\n$list');
      }
      // Nothing matched letter for letter. Ask the ranked search, which
      // tolerates a swapped letter or a different spelling, and offer what it
      // finds as a suggestion rather than as an answer.
      final near = await state.searchNear(productQuery);
      if (near.isNotEmpty) {
        final list = near
            .take(3)
            .map((p) => '• ${p.displayName} — ${egp(p.price)} / ${p.unit}')
            .join('\n');
        return AssistantReply(
          'مالقيتش «$productQuery» بالظبط. قصدك واحد من دول؟\n$list',
        );
      }
      return AssistantReply(
        'مالقيتش «$productQuery» في الماركت دلوقتي. '
        'ممكن تكتب اسم تاني، أو تسأل الدعم لو محتاج حاجة مخصوصة.',
        action: 'support',
      );
    }

    return const AssistantReply(
      'مش متأكد إني فهمت. أقدر أساعدك في: فين طلبك، حساب التوصيل، '
      'العروض، أو أدور لك على منتج. ولو محتاج حد من الفريق، ابعت من شاشة الدعم.',
      action: 'support',
    );
  }

  String _productQuery(String text) {
    // The words a customer puts round the product name, never the name
    // itself: «اي سنة اللي موجودة» asks about «سنة», and the question around
    // it must not be searched for as if it were part of the name.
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
    ];
    var out = text;
    for (final word in noise) {
      out = out.replaceAll(word, ' ');
    }
    out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (out.isEmpty || out.split(' ').length > 4) return '';
    return out;
  }
}
