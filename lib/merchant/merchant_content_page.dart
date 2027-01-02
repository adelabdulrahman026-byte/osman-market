import 'payment_fees_page.dart';
import 'driver_tips_page.dart';
import 'store_hours_page.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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
import 'state.dart';
import 'zone_map_page.dart';
import 'driver_ratings_page.dart';
import 'create_driver_page.dart';
import 'merchant_categories_page.dart';
import 'merchant_promo_codes_page.dart';
import 'driver_pay_page.dart';
import 'split_settings_page.dart';
import 'store_point_row.dart';

/// Market control center: popup offers, home banners and delivery zones,
/// all managed from the merchant app and reflected in the customer app.
class MerchantContentPage extends StatelessWidget {
  const MerchantContentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (context, _) {
        final state = MerchantState.instance;
        return DefaultTabController(
          length: 7,
          child: Scaffold(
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
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CreateDriverPage()))),
                IconButton(
                    tooltip: 'تقييمات الكباتن',
                    icon: const Icon(Icons.star_rounded),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const DriverRatingsPage())))
              ],
              bottom: const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                indicatorColor: kAmber,
                tabs: [
                  Tab(text: 'العروض'),
                  Tab(text: 'البانرات'),
                  Tab(text: 'الزونات'),
                  Tab(text: 'الكتالوج'),
                  Tab(text: 'الأسماء'),
                  Tab(text: 'التقسيم'),
                  Tab(text: 'الأجور'),
                ],
              ),
            ),
            body: Column(
              children: [
                _blockTitle('المحل'),
                const StorePointRow(),
                if (MerchantState.instance.can('content.shop'))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: SoftButton(
                      label: 'مواعيد المحل والحد الأدنى',
                      icon: Icons.schedule_rounded,
                      color: kBlue,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MerchantStoreHoursPage())),
                    ),
                  ),

                // رسوم طرق الدفع: مكانها هنا مع باقي إعدادات المحل، مش تاب
                // جديد في الشريط السفلي.
                _blockTitle('الفلوس'),
                if (MerchantState.instance.can('content.money'))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: SoftButton(
                      label: 'رسوم طرق الدفع',
                      icon: Icons.percent_rounded,
                      color: kBlue,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MerchantPaymentFeesPage())),
                    ),
                  ),
                if (MerchantState.instance.can('content.money'))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: SoftButton(
                      label: 'إكراميات الطيارين',
                      icon: Icons.volunteer_activism_rounded,
                      color: kMint,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MerchantDriverTipsPage())),
                    ),
                  ),
                if (MerchantState.instance.can('points'))
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: PointsRateCard(),
                  ),
                _blockTitle('العروض والإشعارات'),
                Expanded(
                  child: TabBarView(
                    children: [
                      Column(children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: SoftButton(
                            label: 'امنح نقاط بكود العميل',
                            icon: Icons.qr_code_scanner_rounded,
                            color: kMint,
                            expand: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const PointsScanPage()),
                            ),
                          ),
                        ),
                        // «عايز يبقى في أبلكيشن تاجر جزء أبعت منه الإشعارات»:
                        // the send screen lives here, next to the offers it
                        // usually talks about, so the app gains no new tab.
                        if (MerchantState.instance.can('broadcast'))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                            child: SoftButton(
                              label: 'ابعت إشعار للعملاء',
                              icon: Icons.campaign_rounded,
                              color: kBlue,
                              expand: true,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const MerchantBroadcastPage()),
                              ),
                            ),
                          ),
                        // «زي فل اعملي بقي في ابلكيشن تاجر اني اعرف اغيره
                        // واظبطه»: the walking product, next to the notifications.
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: SoftButton(
                            label: 'المنتج اللي بيمشي',
                            icon: Icons.directions_walk_rounded,
                            color: kBlue,
                            expand: true,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const MerchantWalkingProductPage()),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _ContentList(
                            rows: state.offers,
                            table: 'offers',
                            imageKey: 'image_url',
                            titleOf: (r) => r['title']?.toString() ?? '',
                            subtitleOf: (r) =>
                                '${r['emoji'] ?? '🎁'} ${r['promo_code'] ?? ''}'
                                    .trim(),
                            emptyLabel:
                                'مفيش عروض — أضف أول عرض بوب-أب للعملاء',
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
                      ]),
                      _ContentList(
                        rows: state.banners,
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
                      Column(children: [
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
                          rows: state.managedZones,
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
                            (
                              'eta_minutes',
                              'وقت التوصيل بالدقائق (رقم)',
                              false
                            ),
                            ('delivery_fee', 'سعر التوصيل بالجنيه', false),
                          ],
                        ))
                      ]),
                      _CatalogTab(),
                      const NamesTab(),
                      const SplitSettingsView(),
                      const DriverPayView(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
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
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          text,
          style: const TextStyle(
              fontSize: 12.5, fontWeight: FontWeight.w900, color: kMuted),
        ),
      ),
    );

class _CatalogTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.can('products.categories'))
          SoftButton(
            label: 'الأقسام (${state.categories.length})',
            icon: Icons.category_rounded,
            color: kBlue,
            expand: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MerchantCategoriesPage()),
            ),
          ),
        const SizedBox(height: 10),
        if (state.can('products.categories'))
          SoftButton(
            label: 'الماركات (${state.brands.length})',
            icon: Icons.sell_rounded,
            color: kMint,
            expand: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MerchantBrandsPage()),
            ),
          ),
        const SizedBox(height: 10),
        if (state.can('coupons'))
          SoftButton(
            label: 'كوبونات الخصم',
            icon: Icons.local_offer_rounded,
            color: kBlue,
            expand: true,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MerchantPromoCodesPage()),
            ),
          ),
        const SizedBox(height: 14),
        const Text(
          'الأقسام والماركات اللي تعدّلها هنا هي اللي العميل يشوفها في المتجر. '
          'الصورة اللي ترفعها للأماركة بتظهر جنب منتجاتها.',
          style: TextStyle(fontSize: 11.5, color: kMuted, height: 1.6),
        ),
      ],
    );
  }
}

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
