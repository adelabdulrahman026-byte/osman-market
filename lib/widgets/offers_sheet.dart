import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/l10n.dart';
import 'remote_image.dart';

/// The market's offers, as a white sheet that slides up over the home screen.
///
/// Content is the merchant's own popup offers: the same image and title the
/// offers page shows. More than one active offer swipes sideways with the same
/// dots the categories row uses, and «اطلب الان» closes the sheet and hands the
/// customer to the offers page.
Future<void> showOffersSheet(
  BuildContext context, {
  required List<Map<String, dynamic>> offers,
  required VoidCallback onOrder,
}) {
  if (offers.isEmpty) return Future<void>.value();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: .35),
    builder: (sheetContext) => OffersSheet(
      offers: offers,
      onOrder: () {
        Navigator.of(sheetContext).pop();
        onOrder();
      },
    ),
  );
}

class OffersSheet extends StatefulWidget {
  const OffersSheet({super.key, required this.offers, required this.onOrder});

  final List<Map<String, dynamic>> offers;
  final VoidCallback onOrder;

  @override
  State<OffersSheet> createState() => _OffersSheetState();
}

class _OffersSheetState extends State<OffersSheet> {
  final PageController _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * .62;
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFE1E5EF),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 22),
                color: kInkSoft,
                tooltip: tr('common.close'),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: widget.offers.length,
              onPageChanged: (index) => setState(() => _page = index),
              itemBuilder: (context, index) =>
                  _OfferPage(offer: widget.offers[index]),
            ),
          ),
          if (widget.offers.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.offers.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: i == _page ? 16 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color:
                            i == _page ? kBlue : kBlue.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: widget.onOrder,
                style: FilledButton.styleFrom(
                  backgroundColor: kBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  tr('offers.orderNow'),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferPage extends StatelessWidget {
  const _OfferPage({required this.offer});

  final Map<String, dynamic> offer;

  @override
  Widget build(BuildContext context) {
    final title = offer['title']?.toString() ?? tr('offers.newOffer');
    final body = offer['body']?.toString() ?? '';
    final emoji = offer['emoji']?.toString() ?? '🎁';
    final eyebrow = offer['eyebrow']?.toString().trim() ?? '';
    final code = offer['promo_code']?.toString().trim() ?? '';
    final url = offer['image_url']?.toString();
    final image = (url != null && url.isNotEmpty) ? remoteImage(url) : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: image != null
                  ? Image(
                      image: ResizeImage(image, height: 900),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child:
                            Text(emoji, style: const TextStyle(fontSize: 64)),
                      ),
                    )
                  : Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 64)),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          if (eyebrow.isNotEmpty) ...[
            Text(
              eyebrow,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: .6,
                color: kBlue,
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: kBlueDeep,
            ),
          ),
          if (body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 12, color: kInkSoft, height: 1.5),
            ),
          ],
          if (code.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: kBlue.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tr('offers.code', vars: {'code': code}),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: kBlue,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
