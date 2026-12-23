import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/legal_text.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'assistant_page.dart';
import 'legal_page.dart';

/// حول التطبيق — what the app is, which version is on the phone, the two
/// documents that say what we do with the customer's money and data, and the
/// way to reach the shop.
///
/// Nothing here is written twice: the terms and the privacy policy come from
/// lib/core/legal_text.dart, the support number from the same file, and the
/// version from the app itself.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<String> _version() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version} (${info.buildNumber})';
    } catch (_) {
      return '';
    }
  }

  Future<void> _call(BuildContext context) async {
    final uri = Uri.parse('tel:$kSupportPhone');
    final done = await launchUrl(uri);
    if (!done && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(
            'مقدرناش نفتح الاتصال. الرقم: $kSupportPhone',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: kBlueDeep,
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(
              child: AppPageHeader(
                title: 'حول التطبيق',
                subtitle: 'مين إحنا، وإيه اللي بنشتغل بيه',
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: kLine),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/demo/logo.png',
                        height: 62,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        kShopName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: kBlueDeep,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FutureBuilder<String>(
                        future: _version(),
                        builder: (context, snapshot) {
                          final version = snapshot.data ?? '';
                          if (version.isEmpty) return const SizedBox.shrink();
                          return Text(
                            'الإصدار $version',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: kMuted,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Column(
                  children: [
                    _row(
                      context,
                      icon: Icons.description_outlined,
                      title: 'الشروط والأحكام',
                      subtitle: 'الدفع، الوزن، التوصيل، الإلغاء والشكاوى',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LegalPage(doc: termsFor(LegalLang.ar)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _row(
                      context,
                      icon: Icons.lock_outline_rounded,
                      title: 'سياسة الخصوصية',
                      subtitle: 'اللي بنجمعه واللي مش بنجمعه',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              LegalPage(doc: privacyFor(LegalLang.ar)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _row(
                      context,
                      icon: Icons.support_agent_rounded,
                      title: 'اسأل عثمان',
                      subtitle: 'أي سؤال عن طلبك أو عن التطبيق',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AssistantPage()),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _row(
                      context,
                      icon: Icons.call_outlined,
                      title: 'كلمنا',
                      subtitle: kSupportPhone,
                      onTap: () => _call(context),
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: kBlue.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: kBlue, size: 19),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: kBlueDeep,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: kMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: kMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
