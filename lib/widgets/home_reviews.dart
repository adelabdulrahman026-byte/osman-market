import 'dart:async';

import 'package:flutter/material.dart';

import '../core/l10n.dart';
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
              Text(
                tr('review.shopTitle'),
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
            // The owner picked this shape: one full card with the next one
            // showing at the edge, drifting slowly on its own.
            height: 118,
            itemWidth: 258,
            itemCount: _reviews.length,
            itemBuilder: (context, index) =>
                ReviewCard(review: _reviews[index]),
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
                child: Icon(Icons.star_rounded, color: kAmber, size: 22),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('review.tellUsShop'),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      tr('review.shopBody'),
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
          SizedBox(height: 14),
          PrimaryButton(
            label: tr('review.write'),
            icon: Icons.edit_outlined,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}

/// One review in the strip. Public so a render harness can draw the real card
/// with real rows instead of a copy of it.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

  final ProductReview review;

  static String _when(DateTime at) {
    final days = DateTime.now().difference(at).inDays;
    if (days <= 0) return tr('review.today');
    if (days == 1) return tr('review.yesterday');
    if (days < 30) return tr('review.daysAgo', vars: {'count': trNum(days)});
    final months = (days / 30).floor();
    if (months < 12) {
      return tr('review.monthsAgo', vars: {'count': trNum(months)});
    }
    return tr('review.yearsAgo', vars: {'count': trNum((months / 12).floor())});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 258,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // His own picture, the same one the account screen shows.
                CustomerAvatar(avatarId: review.avatarId, size: 56),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              review.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: kInk,
                              ),
                            ),
                          ),
                          if (review.mine) ...[
                            const SizedBox(width: 5),
                            Text(
                              tr('review.yours'),
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: kBlue,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _when(review.at),
                        style: const TextStyle(fontSize: 9.5, color: kMuted),
                      ),
                      const SizedBox(height: 4),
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
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                review.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: kInkSoft,
                  height: 1.5,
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
                  SizedBox(height: 6),
                  Text(
                    tr('review.yoursShown'),
                    style: TextStyle(fontSize: 12, color: kInkSoft),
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
                    tr('review.rateExperience'),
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
                  SizedBox(height: 8),
                  TextField(
                    controller: text,
                    minLines: 3,
                    maxLines: 4,
                    style: const TextStyle(fontSize: 13, color: kInk),
                    decoration: InputDecoration(
                      hintText: tr('review.shopHint'),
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
                  SizedBox(height: 14),
                  PrimaryButton(
                    label: tr('review.publish'),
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
                        avatarId: state.profile?.avatarId ?? 1,
                      );
                      if (!sheetContext.mounted) return;
                      setSheet(() {
                        sending = false;
                        done = saved.saved;
                        if (!saved.saved) {
                          reviewError = saved.error ?? tr('review.notSaved');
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
