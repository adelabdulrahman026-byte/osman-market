import 'invoice_settings.dart';
import 'merchant_invoice_log_page.dart';
import 'payment_fees_page.dart';
import 'driver_tips_page.dart';
import 'store_hours_page.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../widgets/remote_image.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'names_tab.dart';
import 'banner_action_field.dart';
import 'points_rate_card.dart';
import 'merchant_broadcast_page.dart';
import 'merchant_walking_product_page.dart';
import 'points_scan_page.dart';
import 'store_map_page.dart';
import 'merchant_art.dart';
import 'state.dart';
import 'store_shift.dart';
import 'zone_map_page.dart';
import 'driver_ratings_page.dart';
import 'create_driver_page.dart';
import 'merchant_categories_page.dart';
import 'merchant_promo_codes_page.dart';
import 'driver_pay_page.dart';
import 'split_settings_page.dart';

/// Market control center: popup offers, home banners and delivery zones,
/// all managed from the merchant app and reflected in the customer app.
class MerchantContentPage extends StatefulWidget {
  const MerchantContentPage({super.key});

  @override
  State<MerchantContentPage> createState() => _MerchantContentPageState();
}

/// محتوى التطبيق في شكل «كروت كبيرة»: كل وظيفة كارت بعرض الشاشة، اسمها
/// يمين وقيمتها الحالية شمال، متجمّعة تحت عناوين (المحل / الفلوس / المتجر /
/// العملاء). مفيش شريط تابات ثابت فوق المحتوى، وكل شاشة كانت تاب بقيت
/// صفحة بتتفتح من الكارت بتاعها — نفس الوظائف كلها، مفيش حاجة اتشالت.
class _MerchantContentPageState extends State<MerchantContentPage> {
  @override
  void initState() {
    super.initState();
    MerchantState.instance.refreshStore();
    // نظام التوزيع وبيانات الشيفت بتتقرأ مع فتح الشاشة عشان الكارت يوري
    // الوضع الحالي مش الافتراضي.
    MerchantState.instance.refreshSplitSettings();
  }

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (context, _) {
        final state = MerchantState.instance;
        final storeSet = state.store?.hasPin ?? false;
        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            leading: const Padding(
                padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
            backgroundColor: kBlueDeep,
            foregroundColor: Colors.white,
            title: const Text(
              'محتوى التطبيق',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white),
            ),
            actions: [
              IconButton(
                  tooltip: 'إنشاء حساب كابتن',
                  icon: const Icon(Icons.person_add_alt_1),
                  onPressed: () => _open(context, const CreateDriverPage())),
              IconButton(
                  tooltip: 'تقييمات الكباتن',
                  icon: const Icon(Icons.star_rounded),
                  onPressed: () => _open(context, const DriverRatingsPage()))
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
            children: [
              MerchantArtHeader(
                art: MerchantArt.content,
                title: 'المحتوى',
                body: 'كل حاجة بتظهر للعميل في التطبيق، في مكان واحد',
                stats: [
                  MerchantArtStat('المحل ${storeSet ? 'محدد' : 'مش محدد'}',
                      storeSet ? kMint : kAmber),
                ],
              ),
              const SizedBox(height: 10),
              _blockTitle('المحل'),
              _BigCard(
                title: 'مكان المحل',
                value: storeSet ? 'محدد' : 'مش محدد',
                onTap: () => _open(context, const StoreMapPage()),
              ),
              if (state.can('content.shop'))
                _BigCard(
                  title: 'مواعيد المحل والحد الأدنى',
                  onTap: () =>
                      _open(context, const MerchantStoreHoursPage()),
                ),
              if (state.can('points'))
                _BigCard(
                  title: 'سعر النقاط',
                  value:
                      '${trNum(state.pointsPerPound)} نقطة = ${trNum(1)} ج.م',
                  onTap: () => editPointsRate(context, state.pointsPerPound),
                ),
              _BigCard(
                title: 'سجل فواتير',
                value: 'كل فاتورة وشيفتها وكاشيرها',
                onTap: () => _open(context, const MerchantInvoiceLogPage()),
              ),
              if (state.can('content.shop'))
                _BigCard(
                  title: 'بيانات الفاتورة',
                  value: 'الرقم والعنوان والرسالة',
                  onTap: () => _open(context,
                      const MerchantInvoiceSettingsPage()),
                ),
              _BigCard(
                title: 'الشيفت',
                value: 'فتح وتقفيل الشيفت وورقة التقفيل',
                onTap: () => _open(context, const StoreShiftPage()),
              ),
              _BigCard(
                title: 'نظام التوزيع',
                value: state.dispatchMode == 2
                    ? 'الطلب يظهر لكل الكباتن — أول واحد يقبله ياخده'
                    : 'المحل يبعت الطلب للكابتن',
                onTap: () => _open(context, const _DispatchModePage()),
              ),
              _BigCard(
                title: 'التقسيم',
                onTap: () => _open(context, const _SplitPage()),
              ),
              _blockTitle('الفلوس'),
              if (state.can('content.money'))
                _BigCard(
                  title: 'رسوم طرق الدفع',
                  onTap: () =>
                      _open(context, const MerchantPaymentFeesPage()),
                ),
              if (state.can('content.money'))
                _BigCard(
                  title: 'إكراميات الطيارين',
                  onTap: () => _open(context, const MerchantDriverTipsPage()),
                ),
              _BigCard(
                title: 'أجور الكباتن',
                onTap: () => _open(context, const _DriverPayPage()),
              ),
              if (state.can('coupons'))
                _BigCard(
                  title: 'كوبونات الخصم',
                  onTap: () => _open(context, const MerchantPromoCodesPage()),
                ),
              _blockTitle('المتجر'),
              _BigCard(
                title: 'العروض',
                value: trNum(state.offers.length),
                onTap: () => _open(context, const _OffersPage()),
              ),
              _BigCard(
                title: 'البانرات',
                value: trNum(state.banners.length),
                onTap: () => _open(context, const _BannersPage()),
              ),
              _BigCard(
                title: 'الزونات',
                value: trNum(state.managedZones.length),
                onTap: () => _open(context, const _ZonesPage()),
              ),
              if (state.can('products.categories'))
                _BigCard(
                  title: 'الأقسام',
                  value: trNum(state.categories.length),
                  onTap: () =>
                      _open(context, const MerchantCategoriesPage()),
                ),
              if (state.can('products.categories'))
                _BigCard(
                  title: 'الماركات',
                  value: trNum(state.brands.length),
                  onTap: () => _open(context, const MerchantBrandsPage()),
                ),
              _BigCard(
                title: 'الأسماء',
                onTap: () => _open(context, const _NamesPage()),
              ),
              _blockTitle('العملاء'),
              _BigCard(
                title: 'امنح نقاط بكود العميل',
                onTap: () => _open(context, const PointsScanPage()),
              ),
              if (state.can('broadcast'))
                _BigCard(
                  title: 'ابعت إشعار للعملاء',
                  onTap: () => _open(context, const MerchantBroadcastPage()),
                ),
              _BigCard(
                title: 'المنتج اللي بيمشي',
                onTap: () =>
                    _open(context, const MerchantWalkingProductPage()),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// كارت كبير: الاسم يمين، والقيمة الحالية في بادج أزرق شمال. الكروت اللي
/// قيمتها مش محسوبة في التطبيق بتعرض سهم بدل البادج.
class _BigCard extends StatelessWidget {
  const _BigCard({required this.title, required this.onTap, this.value});

  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badge = value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
            ),
            if (badge != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: kBlue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: kBlue,
                  ),
                ),
              )
            else
              const Icon(Icons.chevron_left_rounded, size: 18, color: kMuted),
          ],
        ),
      ),
    );
  }
}

/// صفحة داخلية للمحتوى: نفس الهيدر بتاع باقي شاشات التاجر.
class _ContentPage extends StatelessWidget {
  const _ContentPage({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
      ),
      body: child,
    );
  }
}

class _OffersPage extends StatelessWidget {
  const _OffersPage();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (context, _) => _ContentPage(
        title: 'العروض',
        child: _ContentList(
          rows: MerchantState.instance.offers,
          table: 'offers',
          imageKey: 'image_url',
          titleOf: (r) => r['title']?.toString() ?? '',
          subtitleOf: (r) =>
              '${r['emoji'] ?? '🎁'} ${r['promo_code'] ?? ''}'.trim(),
          emptyLabel: 'مفيش عروض — أضف أول عرض بوب-أب للعملاء',
          fields: const [
            ('title', 'عنوان العرض', true),
            ('body', 'نص العرض', false),
            ('eyebrow', 'الكلمة الصغيرة فوق العنوان', false),
            ('emoji', 'إيموجي', false),
            ('promo_code', 'كود الخصم (اختياري)', false),
            ('cta', 'نص الزر', false),
            ('gradient_from', 'لون البداية (#RRGGBB)', false),
            ('gradient_to', 'لون النهاية (#RRGGBB)', false),
          ],
        ),
      ),
    );
  }
}

class _BannersPage extends StatelessWidget {
  const _BannersPage();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (context, _) => _ContentPage(
        title: 'البانرات',
        child: _ContentList(
          rows: MerchantState.instance.banners,
          table: 'banners',
          imageKey: 'image_url',
          titleOf: (r) => r['title']?.toString() ?? '',
          subtitleOf: (r) => r['subtitle']?.toString() ?? '',
          emptyLabel: 'مفيش بانرات — أضف بانر للصفحة الرئيسية',
          fields: const [
            ('title', 'عنوان البانر', true),
            ('subtitle', 'النص الفرعي', false),
            ('eyebrow', 'الكلمة الصغيرة فوق العنوان', false),
            ('code', 'كود الخصم اللي يتطبق بالدوس', false),
            ('emoji', 'إيموجي', false),
            ('cta', 'نص الزر', false),
            ('slot', 'المكان (top/middle/bottom)', false),
            ('sort', 'الترتيب (رقم)', false),
            ('gradient_from', 'لون البداية (#RRGGBB)', false),
            ('gradient_to', 'لون النهاية (#RRGGBB)', false),
          ],
        ),
      ),
    );
  }
}

class _ZonesPage extends StatelessWidget {
  const _ZonesPage();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (context, _) => _ContentPage(
        title: 'الزونات',
        child: Column(children: [
          Padding(
              padding: const EdgeInsets.all(12),
              child: SoftButton(
                  label: 'ارسم زون على الخريطة',
                  icon: Icons.map_outlined,
                  color: kBlue,
                  expand: true,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ZoneMapPage())))),
          Expanded(
              child: _ContentList(
            rows: MerchantState.instance.managedZones,
            table: 'zones',
            titleOf: (r) => r['name']?.toString() ?? '',
            subtitleOf: (r) =>
                'ETA ${r['eta_minutes'] ?? 30} دقيقة • نطاق ${r['radius_km'] ?? 3} كم',
            emptyLabel: 'مفيش زونات — أضف منطقة توصيل',
            fields: const [
              ('name', 'اسم الزون', true),
              ('lat', 'خط العرض (رقم)', true),
              ('lng', 'خط الطول (رقم)', true),
              ('radius_km', 'نطاق التغطية بالكم (رقم)', false),
              ('eta_minutes', 'وقت التوصيل بالدقائق (رقم)', false),
              ('delivery_fee', 'سعر التوصيل بالجنيه', false),
            ],
          ))
        ]),
      ),
    );
  }
}

class _NamesPage extends StatelessWidget {
  const _NamesPage();

  @override
  Widget build(BuildContext context) =>
      const _ContentPage(title: 'الأسماء', child: NamesTab());
}

class _SplitPage extends StatelessWidget {
  const _SplitPage();

  @override
  Widget build(BuildContext context) =>
      const _ContentPage(title: 'التقسيم', child: SplitSettingsView());
}

/// نظام التوزيع: اختيار واحد من اتنين، والتغيير بيتحفظ في السيرفر فوراً
/// فالكباتن بيشوفوا الفرق من غير تحديث.
class _DispatchModePage extends StatefulWidget {
  const _DispatchModePage();

  @override
  State<_DispatchModePage> createState() => _DispatchModePageState();
}

class _DispatchModePageState extends State<_DispatchModePage> {
  bool _busy = false;

  Future<void> _pick(int mode) async {
    if (_busy) return;
    setState(() => _busy = true);
    final error = await MerchantState.instance.saveDispatchMode(mode);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error ??
            (mode == 2
                ? 'تم — الطلب هيظهر لكل الكباتن وأول واحد يقبله ياخده'
                : 'تم — المحل هو اللي هيبعت الطلب للكابتن'))));
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return _ContentPage(
      title: 'نظام التوزيع',
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final mode = state.dispatchMode;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _modeCard(
                selected: mode == 1,
                title: '١) المحل يبعت للكابتن',
                body: 'الطلب بيفضل عند المحل لحد ما يخلص تجهيز، وبعدها المحل '
                    'هو اللي بيبعته للتوصيل، وساعتها بيظهر لكل الكباتن.',
                onTap: () => _pick(1),
              ),
              const SizedBox(height: 12),
              _modeCard(
                selected: mode == 2,
                title: '٢) الطلب يظهر لكل الكباتن على طول',
                body: 'أول ما الطلب يتعمل، بيظهر لكل الكباتن. أول واحد يقبله '
                    'بياخده، والمحل والعميل بيشوفوا الكابتن لحظة ما يقبل.',
                onTap: () => _pick(2),
              ),
              const SizedBox(height: 16),
              Text(
                'التغيير بيتحفظ على السيرفر وبيمشي على كل الأجهزة. '
                'ترتيب تأكيد وتجهيز الطلب في المحل زي ما هو في الحالتين.',
                style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: kMuted),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _modeCard({
    required bool selected,
    required String title,
    required String body,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _busy ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selected ? kBlue : const Color(0xFFE3E6EE),
              width: selected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: selected ? kBlue : kMuted, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w900)),
              ),
            ]),
            const SizedBox(height: 8),
            Text(body,
                style: const TextStyle(
                    fontSize: 12.5, height: 1.7, color: Color(0xFF4B5563))),
          ],
        ),
      ),
    );
  }
}

class _DriverPayPage extends StatelessWidget {
  const _DriverPayPage();

  @override
  Widget build(BuildContext context) =>
      const _ContentPage(title: 'الأجور', child: DriverPayView());
}

class _ContentList extends StatelessWidget {
  const _ContentList({
    required this.rows,
    required this.table,
    required this.titleOf,
    required this.subtitleOf,
    required this.emptyLabel,
    required this.fields,
    this.imageKey = '',
    this.showToggle = true,
  });

  final List<Map<String, dynamic>> rows;
  final String table;
  final String Function(Map<String, dynamic>) titleOf;
  final String Function(Map<String, dynamic>) subtitleOf;
  final String emptyLabel;

  /// Column that holds the card's picture, when the table has one.
  final String imageKey;

  /// Tables without an `active` column hide the on/off switch.
  final bool showToggle;

  /// (field key, field label, required)
  final List<(String, String, bool)> fields;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: rows.isEmpty
          // الشاشة دي بتقعد تحت أزرار المحتوى في Column ثابت، فلو المحتوى
          // طويل (موبايل صغير) الـEmptyState بيتضغط ويعمل overflow. اللف
          // في سكرول بيخليه يتمدد بدل ما يتقص.
          ? SingleChildScrollView(
              child: EmptyState(emoji: '🧩', title: emptyLabel, body: ''))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: rows.length,
              itemBuilder: (context, i) {
                final row = rows[i];
                final active = row['active'] != false;
                final imageUrl =
                    imageKey.isEmpty ? '' : (row[imageKey]?.toString() ?? '');
                final picture = remoteImage(imageUrl);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        if (picture != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 46,
                              height: 46,
                              child: Image(image: picture, fit: BoxFit.cover),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titleOf(row),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: kInk,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitleOf(row),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (showToggle)
                          Switch(
                            value: active,
                            activeColor: kMint,
                            onChanged: (value) => _toggle(context, row, value),
                          ),
                        IconButton(
                          icon: const Icon(
                            Icons.edit_rounded,
                            color: kBlue,
                            size: 20,
                          ),
                          onPressed: () => _edit(context, row),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: kRose,
                            size: 20,
                          ),
                          onPressed: () => _delete(context, row),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kBlue,
        onPressed: () => _edit(context, null),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    Map<String, dynamic> row,
    bool active,
  ) async {
    final id = row['id']?.toString() ?? '';
    if (id.isEmpty) return;
    final error = await MerchantState.instance
        .updateContentRow(table, id, {'active': active});
    if (error != null && context.mounted) _showError(context, error);
  }

  Future<void> _delete(BuildContext context, Map<String, dynamic> row) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مسح نهائي؟'),
        content: Text('«${titleOf(row)}» هيترمسح من التطبيق.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('رجوع'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('امسح'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final error = await MerchantState.instance
        .deleteContentRow(table, row['id']?.toString() ?? '');
    if (error != null && context.mounted) _showError(context, error);
  }

  Future<void> _edit(BuildContext context, Map<String, dynamic>? row) async {
    if (table == 'zones') {
      await Navigator.push(
          context, MaterialPageRoute(builder: (_) => ZoneMapPage(zone: row)));
      return;
    }

    final controllers = {
      for (final (key, _, __) in fields)
        key: TextEditingController(text: row?[key]?.toString() ?? ''),
    };
    var image = imageKey.isEmpty ? '' : (row?[imageKey]?.toString() ?? '');
    // Banners carry what their button does; the picker owns those two columns.
    var bannerAction =
        table == 'banners' ? (row?['action']?.toString() ?? '') : '';
    var bannerActionValue =
        table == 'banners' ? (row?['action_value']?.toString() ?? '') : '';
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  row == null ? 'إضافة جديد' : 'تعديل',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                if (imageKey.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _ImageField(
                    label: 'صورة الكارت اللي تظهر للعميل',
                    initial: image,
                    onChanged: (url) => image = url,
                  ),
                ],
                const SizedBox(height: 14),
                for (final (key, label, _) in fields)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: controllers[key],
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        labelText: label,
                        isDense: true,
                      ),
                    ),
                  ),
                if (table == 'banners') ...[
                  const SizedBox(height: 12),
                  BannerActionField(
                    action: bannerAction,
                    value: bannerActionValue,
                    onChanged: (action, value) {
                      bannerAction = action;
                      bannerActionValue = value;
                    },
                  ),
                ],
                const SizedBox(height: 6),
                PrimaryButton(
                  label: 'احفظ',
                  height: 44,
                  onTap: () async {
                    final payload = <String, dynamic>{
                      if (row?['id'] != null) 'id': row!['id'],
                      if (imageKey.isNotEmpty && image.isNotEmpty)
                        imageKey: image,
                      if (table == 'banners') 'action': bannerAction,
                      if (table == 'banners') 'action_value': bannerActionValue,
                    };
                    var invalid = false;
                    for (final (key, _, required) in fields) {
                      final value = controllers[key]!.text.trim();
                      if (required && value.isEmpty) {
                        invalid = true;
                        break;
                      }
                      if (value.isNotEmpty) payload[key] = value;
                    }
                    if (invalid) {
                      ScaffoldMessenger.of(sheetContext)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('كمل الحقول المطلوبة الأول'),
                          ),
                        );
                      return;
                    }
                    // Numeric columns: parse or drop invalid input.
                    for (final key in ['sort', 'eta_minutes']) {
                      if (payload[key] is String) {
                        final parsed = int.tryParse(payload[key] as String);
                        if (parsed != null) {
                          payload[key] = parsed;
                        } else {
                          payload.remove(key);
                        }
                      }
                    }
                    for (final key in [
                      'lat',
                      'lng',
                      'radius_km',
                      'delivery_fee'
                    ]) {
                      if (payload[key] is String) {
                        final parsed = double.tryParse(payload[key] as String);
                        if (parsed != null) {
                          payload[key] = parsed;
                        } else {
                          payload.remove(key);
                        }
                      }
                    }
                    final error = await MerchantState.instance
                        .saveContentRow(table, payload);
                    if (!sheetContext.mounted) return;
                    if (error != null) {
                      ScaffoldMessenger.of(sheetContext)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(error)));
                      return;
                    }
                    Navigator.of(sheetContext).pop(true);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    for (final controller in controllers.values) {
      controller.dispose();
    }
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('اتحفظ ✅')));
    }
  }

  void _showError(BuildContext context, String error) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error)));
  }
}

/// The picture on a home card: shows what is saved, and uploads a new one the
/// merchant picks from the phone.
class _ImageField extends StatefulWidget {
  const _ImageField({
    required this.label,
    required this.initial,
    required this.onChanged,
  });

  final String label;
  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_ImageField> createState() => _ImageFieldState();
}

class _ImageFieldState extends State<_ImageField> {
  late String _url = widget.initial;
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1400, imageQuality: 85);
    if (file == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final url = await MerchantState.instance.uploadContentImage(
        await file.readAsBytes(), file.name.split('.').last);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (url == null) {
        _error = 'الصورة ما اترفعتش — جرّب تاني';
      } else {
        _url = url;
        widget.onChanged(url);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final picture = remoteImage(_url);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label,
            style: const TextStyle(fontSize: 11.5, color: kMuted)),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: kBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kLine),
              ),
              clipBehavior: Clip.antiAlias,
              child: picture == null
                  ? const Icon(Icons.image_outlined, color: kMuted)
                  : Image(image: picture, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _pick,
                    icon: _busy
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.upload_rounded, size: 18),
                    label: Text(_busy
                        ? 'بيرفع...'
                        : (_url.isEmpty ? 'ارفع صورة' : 'غيّر الصورة')),
                  ),
                  if (_url.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() => _url = '');
                        widget.onChanged('');
                      },
                      child: const Text('امسح الصورة',
                          style: TextStyle(fontSize: 11.5, color: kRose)),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_error!,
                style: const TextStyle(fontSize: 11, color: kRose)),
          ),
      ],
    );
  }
}

/// The catalog side of the content screen: categories and brands, the two
/// lists that shape how the customer app groups everything it sells.
/// One line that says what the rows under it are about. The shop's own
/// settings used to be one long stack of buttons with no shape.
Widget _blockTitle(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          text,
          style: const TextStyle(
              fontSize: 12.5, fontWeight: FontWeight.w900, color: kMuted),
        ),
      ),
    );

/// Brands: name, logo and the order they appear in, written straight to the
/// `brands` table (merchant write policy).
class MerchantBrandsPage extends StatelessWidget {
  const MerchantBrandsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (context, _) {
        final state = MerchantState.instance;
        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            leading: const Padding(
                padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
            backgroundColor: kBlueDeep,
            foregroundColor: Colors.white,
            title: const Text(
              'الماركات',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white),
            ),
          ),
          body: _ContentList(
            rows: state.brands,
            table: 'brands',
            imageKey: 'logo_url',
            showToggle: false,
            titleOf: (r) => r['name']?.toString() ?? '',
            subtitleOf: (r) => 'الترتيب: ${r['sort'] ?? '—'}',
            emptyLabel: 'مفيش ماركات — أضف أول ماركة',
            fields: const [
              ('name', 'اسم الماركة', true),
              ('sort', 'الترتيب (رقم)', false),
            ],
          ),
        );
      },
    );
  }
}
