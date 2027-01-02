import 'dart:async';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'merchant_art.dart';
import 'merchant_customers_page.dart';
import 'state.dart';
import '../core/l10n.dart';

/// Customer reviews, as the merchant sees them: every review anyone left,
/// newest first, with a delete for the ones that should not be on the market.
class MerchantReviewsPage extends StatefulWidget {
  const MerchantReviewsPage({super.key});

  @override
  State<MerchantReviewsPage> createState() => _MerchantReviewsPageState();
}

class _MerchantReviewsPageState extends State<MerchantReviewsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(MerchantState.instance.refreshReviews());
    });
  }

  String _productName(String productId) {
    for (final product in MerchantState.instance.products) {
      if (product.id == productId) return product.name;
    }
    return productId.isEmpty ? 'تقييم عام' : 'منتج مش في القايمة';
  }

  Future<void> _delete(Map<String, dynamic> row) async {
    final name = (row['name'] ?? '').toString().trim();
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مسح التقييم؟'),
        content: Text(
            'هيتشال تقييم «${name.isEmpty ? 'عميل' : name}» من صفحة المنتج ومن الصفحة الرئيسية.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('رجوع')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('امسح')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final error =
        await MerchantState.instance.deleteReview(row['id']?.toString() ?? '');
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? 'اتمسح ✅')));
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (_, __) => Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          leading: const Padding(
              padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
          backgroundColor: kBlueDeep,
          foregroundColor: Colors.white,
          title: const Text(
            'تقييمات العملاء',
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          centerTitle: true,
          actions: [
            // العملاء: قايمة العملاء ومعاملاتهم في فترة — جنب التقييمات لأن
            // الاتنين بيتكلموا عن العميل نفسه.
            IconButton(
              tooltip: 'العملاء ومعاملاتهم',
              icon: const Icon(Icons.groups_2_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const MerchantCustomersPage()),
              ),
            ),
            IconButton(
              tooltip: 'تحديث',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => unawaited(state.refreshReviews()),
            ),
          ],
        ),
        body: state.reviewsLoading && state.reviews.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : state.reviews.isEmpty
                ? const MerchantArtEmpty(
                    art: MerchantArt.reviews,
                    title: 'مفيش تقييمات لسه',
                    body: 'أول ما عميل يكتب تقييم هيظهر هنا، وتقدر تمسحه.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.reviews.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      if (i == 0) {
                        return const MerchantArtHeader(
                          art: MerchantArt.reviews,
                          title: 'تقييمات العملاء',
                          body: 'كل تقييم ونجومه، وتقدر تمسح اللي مش مناسب',
                          height: 84,
                        );
                      }
                      final row = state.reviews[i - 1];
                      final stars =
                          ((row['stars'] as num?)?.toInt() ?? 5).clamp(1, 5);
                      final at = DateTime.tryParse(
                          row['created_at']?.toString() ?? '');
                      return AppCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    (row['name'] ?? '')
                                            .toString()
                                            .trim()
                                            .isEmpty
                                        ? 'عميل عثمان'
                                        : row['name'].toString().trim(),
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: kInk),
                                  ),
                                ),
                                for (var s = 0; s < 5; s++)
                                  Icon(
                                    s < stars
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 16,
                                    color: kAmber,
                                  ),
                                IconButton(
                                  tooltip: 'امسح التقييم',
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      color: kRose, size: 20),
                                  onPressed: () => _delete(row),
                                ),
                              ],
                            ),
                            Text(
                              (row['body'] ?? '').toString(),
                              style: const TextStyle(
                                  fontSize: 12.5, color: kInkSoft, height: 1.5),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.inventory_2_outlined,
                                    size: 13, color: kMuted),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    _productName(
                                        (row['product_id'] ?? '').toString()),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 10.5, color: kMuted),
                                  ),
                                ),
                                if (at != null)
                                  Text(clockText(at),
                                      style: const TextStyle(
                                          fontSize: 10.5, color: kMuted)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
