import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/legal_text.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';

/// Draws one legal document — the terms, or the privacy policy.
///
/// The words are not here: they come from lib/core/legal_text.dart, so the
/// owner can replace the text without anyone touching this screen, and the same
/// document can be shown in Arabic, English or French.
class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.doc, this.showShopLink = false});

  final LegalDoc doc;

  /// Where the shop can be reached in writing. Drawn only when the address is
  /// actually set, so the terms never point at a page that does not exist.
  final bool showShopLink;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: AppPageHeader(title: doc.title, subtitle: doc.subtitle),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              sliver: SliverList.separated(
                itemCount: doc.sections.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final section = doc.sections[index];
                  final warn = section.warn;
                  final facts = section.facts
                      ? businessFactsFor(LanguageController.instance.lang.index)
                      : const <MapEntry<String, String>>[];
                  return Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    decoration: BoxDecoration(
                      color: warn ? kRose.withValues(alpha: .07) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: warn ? kRose.withValues(alpha: .35) : kLine,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (warn)
                          Row(
                            children: [
                              const Icon(Icons.gpp_bad_rounded,
                                  size: 18, color: kRose),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  section.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: kRose,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Text(
                            section.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: kBlueDeep,
                            ),
                          ),
                        const SizedBox(height: 7),
                        Text(
                          section.body,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.85,
                            fontWeight:
                                warn ? FontWeight.w800 : FontWeight.w600,
                            color: warn ? kRose : kInk,
                          ),
                        ),
                        if (facts.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
                            decoration: BoxDecoration(
                              color: kBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: kLine),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final row in facts)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 7),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          row.key,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w800,
                                            color: kMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          row.value,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            height: 1.5,
                                            fontWeight: FontWeight.w900,
                                            color: kInk,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            if (showShopLink && kShopFacebookUrl.trim().isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: PressableScale(
                    onTap: () => launchUrl(
                      Uri.parse(kShopFacebookUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: kBlue.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: kBlue.withValues(alpha: .2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.facebook_rounded,
                              color: kBlue, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              kShopFacebookLabel,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: kBlue,
                              ),
                            ),
                          ),
                          const Icon(Icons.open_in_new_rounded,
                              color: kBlue, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}
