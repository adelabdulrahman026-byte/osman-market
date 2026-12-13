import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/review_service.dart';
import '../state/app_scope.dart';
import 'auto_scroll_row.dart';
import 'ui.dart';

/// Store reviews on the home screen.
///
/// Reviews are about the store, not about one product, so this is the only
/// place they are written and the only place they are read. The section is
/// always drawn: with no reviews it is one card that invites the first one,
/// with reviews it shows the real average, the real count and the cards.
/// Nothing here is invented, and the entry point stays open for reviews that
/// did not come from a phone that used the app.
class HomeReviewsStrip extends StatefulWidget {
  const HomeReviewsStrip({super.key});

  @override
  State<HomeReviewsStrip> createState() => _HomeReviewsStripState();
}

class _HomeReviewsStripState extends State<HomeReviewsStrip> {
  List<ProductReview> _reviews = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await ReviewService.instance.recent(limit: 12);
    if (!mounted) return;
    setState(() {
      _reviews = list;
      _loaded = true;
    });
  }

  double get _average => _reviews.isEmpty
      ? 0
      : _reviews.map((r) => r.stars).reduce((a, b) => a + b) / _reviews.length;

  Future<void> _openComposer() async {
    await showStoreReviewSheet(context);
    await _load();
  }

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
              const Text(
                'آراء عملائنا',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const Spacer(),
              if (has)
                TextButton.icon(
                  onPressed: _openComposer,
                  icon: const Icon(Icons.rate_review_outlined, size: 16),
                  label: const Text(
                    'اكتب تقييمك',
                    style:
                        TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
        ),
        if (has) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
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
                    size: 15,
                    color: kAmber,
                  );
                }),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${_average.toStringAsFixed(1)} • ${_reviews.length} تقييم',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: kMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AutoScrollRow(
            height: 146,
            itemWidth: 268,
            itemCount: _reviews.length,
            itemBuilder: (context, index) =>
                _ReviewCard(review: _reviews[index]),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: _InviteCard(onTap: _openComposer),
          ),
      ],
    );
  }
}

/// The card that sits in the section while the store has no reviews yet.
class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.onTap});

  final VoidCallback onTap;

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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kAmber.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.star_rounded, color: kAmber, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'قولنا رأيك في عثمان ماركت',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'اكتب تجربتك مع الطلب والتوصيل، وتقييمك بيظهر هنا.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: kInkSoft,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'اكتب تقييمك',
            icon: Icons.edit_outlined,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ProductReview review;

  static String _when(DateTime at) {
    final days = DateTime.now().difference(at).inDays;
    if (days <= 0) return 'النهاردة';
    if (days == 1) return 'امبارح';
    if (days < 30) return 'قبل $days يوم';
    final months = (days / 30).floor();
    if (months < 12) return 'قبل $months شهر';
    return 'قبل ${(months / 12).floor()} سنة';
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
                  const Text(
                    'تقييمك',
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

/// The store review form: stars and a few words. It is not tied to a product,
/// so any customer can write one from the home screen.
Future<void> showStoreReviewSheet(BuildContext context) async {
  final state = AppScope.of(context, listen: false);
  final text = TextEditingController();
  var stars = 5;
  var sending = false;
  var done = false;
  String? reviewError;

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
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: .5, end: 1),
                    duration: const Duration(milliseconds: 520),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: const Icon(Icons.favorite_rounded,
                        color: Color(0xFF12A150), size: 44),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'شكراً على تقييمك',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'تقييمك بقى ظاهر في آراء عملائنا.',
                    style: TextStyle(fontSize: 12, color: kInkSoft),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'تمام',
                    onTap: () => Navigator.pop(sheetContext),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'قيّم تجربتك مع عثمان ماركت',
                    style: TextStyle(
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
                  const SizedBox(height: 8),
                  TextField(
                    controller: text,
                    minLines: 3,
                    maxLines: 4,
                    style: const TextStyle(fontSize: 13, color: kInk),
                    decoration: const InputDecoration(
                      hintText: 'اكتب رأيك في الخدمة والطلب والتوصيل',
                    ),
                  ),
                  if (reviewError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      reviewError!,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD14343),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'انشر التقييم',
                    icon: Icons.send_rounded,
                    loading: sending,
                    onTap: () async {
                      final body = text.text.trim();
                      if (body.isEmpty || sending) return;
                      setSheet(() => sending = true);
                      final saved = await ReviewService.instance.addReview(
                        name: state.profile?.name ?? '',
                        stars: stars,
                        text: body,
                        phone: state.profile?.phone ?? '',
                      );
                      if (!sheetContext.mounted) return;
                      setSheet(() {
                        sending = false;
                        done = saved.saved;
                        if (!saved.saved) {
                          reviewError = saved.error ??
                              'التقييم ماطلعش للسيرفر. جرّب تاني.';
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
