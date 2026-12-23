import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/review_service.dart';
import '../state/app_scope.dart';
import 'motion_extra.dart';
import 'ui.dart';

/// Customer reviews for one product, plus the in-app review form.
///
/// The rules this widget keeps: a star row and a number only when customers
/// really wrote reviews, the average taken from those reviews only, and when
/// there are none, the composer sits exactly where the rating would be.
class ReviewCarousel extends StatefulWidget {
  const ReviewCarousel({
    super.key,
    required this.productId,
    required this.productName,
  });

  final String productId;
  final String productName;

  @override
  State<ReviewCarousel> createState() => _ReviewCarouselState();
}

class _ReviewCarouselState extends State<ReviewCarousel> {
  List<ProductReview> _reviews = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ReviewCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) {
      setState(() {
        _reviews = const [];
        _loaded = false;
      });
      _load();
    }
  }

  Future<void> _load() async {
    final list = await ReviewService.instance.forProduct(widget.productId);
    if (!mounted) return;
    setState(() {
      _reviews = list;
      _loaded = true;
    });
  }

  double get _average => _reviews.isEmpty
      ? 0
      : _reviews.map((r) => r.stars).reduce((a, b) => a + b) / _reviews.length;

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox(height: 8);
    final has = _reviews.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(
                tr('review.productTitle'),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const Spacer(),
              if (has)
                TextButton.icon(
                  onPressed: () => _openComposer(context),
                  icon: Icon(Icons.rate_review_outlined, size: 16),
                  label: Text(
                    tr('review.write'),
                    style:
                        TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
        ),
        if (has)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
            child: Row(
              children: [
                ...List.generate(5, (i) {
                  final value = _average - i;
                  return Icon(
                    value >= .75
                        ? Icons.star_rounded
                        : value >= .25
                            ? Icons.star_half_rounded
                            : Icons.star_outline_rounded,
                    size: 14,
                    color: kAmber,
                  );
                }),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    tr('review.summary', vars: {
                      'average': _average.toStringAsFixed(1),
                      'count': trNum(_reviews.length)
                    }),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: kMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        if (!has)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: _ComposerCard(
              productId: widget.productId,
              productName: widget.productName,
              onPosted: _load,
            ),
          )
        else
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _reviews.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) =>
                  _ReviewCard(review: _reviews[index]),
            ),
          ),
      ],
    );
  }

  Future<void> _openComposer(BuildContext context) async {
    await showReviewSheet(
      context,
      productId: widget.productId,
      productName: widget.productName,
    );
    await _load();
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ProductReview review;

  static String _when(DateTime at) {
    final now = DateTime.now();
    final days = now.difference(at).inDays;
    if (days <= 0) return tr('review.today');
    if (days == 1) return tr('review.yesterday');
    if (days < 30) return tr('review.daysAgo', vars: {'count': trNum(days)});
    final months = (days / 30).floor();
    if (months < 12)
      return tr('review.monthsAgo', vars: {'count': trNum(months)});
    return tr('review.yearsAgo', vars: {'count': trNum((months / 12).floor())});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 268,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AvatarCircle(name: review.name, size: 30),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                        ),
                      ),
                      Text(
                        _when(review.at),
                        style: const TextStyle(fontSize: 9, color: kMuted),
                      ),
                    ],
                  ),
                ),
                if (review.mine)
                  Text(
                    tr('review.yours'),
                    style: TextStyle(
                      fontSize: 9.5,
                      color: kBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < review.stars
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 13,
                  color: kAmber,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                review.text,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: kInkSoft,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card that sits where the rating would be while a product has no
/// reviews: the prompt, a star row the customer can tap, and a short field.
/// Posting puts the review in the list and turns the average real.
class _ComposerCard extends StatefulWidget {
  const _ComposerCard({
    required this.productId,
    required this.productName,
    required this.onPosted,
  });

  final String productId;
  final String productName;
  final Future<void> Function() onPosted;

  @override
  State<_ComposerCard> createState() => _ComposerCardState();
}

class _ComposerCardState extends State<_ComposerCard> {
  final TextEditingController _text = TextEditingController();
  int _stars = 0;
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final body = _text.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    final state = AppScope.of(context, listen: false);
    final saved = await ReviewService.instance.addReview(
      productId: widget.productId,
      name: state.profile?.name ?? '',
      stars: _stars,
      text: body,
      phone: state.profile?.phone ?? '',
      orderId: state.lastDeliveredOrderIdFor(widget.productId),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    if (!saved.saved) {
      // Nothing is cleared: his words stay in the box so he can send them again.
      ThanksToast.show(
        context,
        saved.error ?? tr('review.notSaved'),
      );
      return;
    }
    setState(() => _text.clear());
    ThanksToast.show(context, tr('review.thanksShown'));
    await widget.onPosted();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: kAmber.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(Icons.star_rounded, color: kAmber, size: 19),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr('review.none'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              5,
              (i) => GestureDetector(
                onTap: () => setState(() => _stars = i + 1),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: Icon(
                    i < _stars
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 28,
                    color: kAmber,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          TextField(
            controller: _text,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            style: const TextStyle(fontSize: 12.5, color: kInk),
            decoration: InputDecoration(
              hintText: tr('review.tellUs', vars: {'name': widget.productName}),
              hintStyle: const TextStyle(fontSize: 12, color: kMuted),
              isDense: true,
            ),
          ),
          SizedBox(height: 12),
          PrimaryButton(
            label: tr('review.publish'),
            loading: _sending,
            onTap: _post,
          ),
        ],
      ),
    );
  }
}

/// The in-app review form: stars and a short text.
Future<void> showReviewSheet(
  BuildContext context, {
  required String productId,
  required String productName,
}) async {
  final state = AppScope.of(context, listen: false);
  final text = TextEditingController();
  var stars = 5;
  var sending = false;
  var done = false;
  String? error;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (sheetContext, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          20 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: done
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // A small thank-you motion: the mark springs in.
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: .5, end: 1),
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: Icon(Icons.favorite_rounded,
                        color: Color(0xFF12A150), size: 44),
                  ),
                  SizedBox(height: 10),
                  Text(
                    tr('review.thanks'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  SizedBox(height: 14),
                  PrimaryButton(
                    label: tr('review.ok'),
                    onTap: () => Navigator.pop(sheetContext),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('review.rate', vars: {'name': productName}),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(
                      5,
                      (i) => IconButton(
                        onPressed: () => setSheet(() => stars = i + 1),
                        icon: Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 30,
                          color: kAmber,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: text,
                    minLines: 3,
                    maxLines: 4,
                    style: const TextStyle(fontSize: 13, color: kInk),
                    decoration: InputDecoration(
                      hintText: tr('review.tellUsProduct'),
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      error!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD14343),
                      ),
                    ),
                  ],
                  SizedBox(height: 14),
                  PrimaryButton(
                    label: tr('review.publish'),
                    icon: Icons.send_rounded,
                    loading: sending,
                    onTap: () async {
                      setSheet(() => sending = true);
                      final saved = await ReviewService.instance.addReview(
                        productId: productId,
                        name: state.profile?.name ?? '',
                        stars: stars,
                        text: text.text,
                        phone: state.profile?.phone ?? '',
                        orderId: state.lastDeliveredOrderIdFor(productId),
                      );
                      if (!sheetContext.mounted) return;
                      setSheet(() {
                        sending = false;
                        done = saved.saved;
                        if (!saved.saved) {
                          error = saved.error ?? tr('review.notSaved');
                        }
                      });
                    },
                  ),
                ],
              ),
      ),
    ),
  );
  text.dispose();
}
