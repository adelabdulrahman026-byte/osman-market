import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'merchant_account_page.dart';
import 'data_export.dart';
import 'merchant_art.dart';
import 'state.dart';

/// Staff accounts: the owner adds a team member by the phone number they signed
/// up with, picks what they may do, and can suspend or remove them later.
/// The server (merchant/staff-upsert) is the only writer; this screen just
/// shows what it returns.
class MerchantStaffPage extends StatefulWidget {
  const MerchantStaffPage({super.key});

  @override
  State<MerchantStaffPage> createState() => _MerchantStaffPageState();
}

class _StaffMember {
  _StaffMember(Map<String, dynamic> row)
      : userId = (row['user_id'] ?? '').toString(),
        name = (row['name'] ?? '').toString(),
        phone = (row['phone'] ?? '').toString(),
        role = (row['staff_role'] ?? 'cashier').toString(),
        active = row['active'] != false,
        permissions = <String, bool>{
          for (final entry
              in ((row['permissions'] as Map?) ?? const <String, dynamic>{})
                  .entries)
            entry.key.toString(): entry.value == true,
        };

  final String userId;
  final String name;
  final String phone;
  final String role;
  final bool active;
  final Map<String, bool> permissions;
}

const staffRoles = <(String, String)>[
  ('cashier', 'كاشير'),
  ('order_manager', 'مسؤول طلبات'),
  ('catalog_manager', 'مسؤول منتجات'),
];

/// Every area of the merchant app a staff account can be given. The key is
/// what `MerchantState.can()` reads; the owner has no row in merchant_staff and
/// so passes every one of them.
const staffPermissions = <(String, String)>[
  ('orders', 'الطلبات'),
  ('orders.live', '• الطلبات الشغّالة'),
  ('orders.scheduled', '• الطلبات المجدولة'),
  ('inbox', 'الرسائل'),
  ('inbox.customers', '• محادثات العملاء'),
  ('inbox.ask', '• اسأل عثمان'),
  ('inbox.complaints', '• الشكاوى'),
  ('products', 'المنتجات'),
  ('products.catalog', '• الكتالوج والأسعار'),
  ('products.categories', '• الأقسام والماركات'),
  ('products.coupons', '• الخصومات والكوبونات'),
  ('products.stock', '• المخزون'),
  ('content', 'المحتوى'),
  ('content.shop', '• مكان المحل ومواعيده'),
  ('content.money', '• الرسوم والإكراميات وسعر النقاط'),
  ('content.offers', '• العروض والإشعارات'),
  ('reports', 'الإحصائيات'),
  ('reports.sales', '• المبيعات'),
  ('reports.zones', '• المناطق'),
  ('reports.products', '• أفضل المنتجات'),
  ('customers', 'العملاء والتقييمات'),
  ('customers.reviews', '• تقييمات الطلبات'),
  ('customers.drivers', '• تقييمات الكباتن'),
  ('drivers', 'الطيارين'),
  ('drivers.scores', '• الدرجات'),
  ('drivers.bonus', '• البونص'),
  ('drivers.shifts', '• الشيفتات'),
  ('drivers.money', '• الحسابات وتسليم الكاش'),
  ('points', 'النقاط'),
  ('broadcast', 'الإشعارات والبث'),
  ('settings', 'إعدادات المحل'),
  ('stock', 'المخزون (شاشة النقص)'),
  ('coupons', 'الكوبونات والخصومات'),
  ('staff', 'الموظفين'),
  ('view_phone', 'يشوف أرقام العملاء'),
];

class _MerchantStaffPageState extends State<MerchantStaffPage> {
  List<_StaffMember> staff = const [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _export() async {
    try {
      final path = await exportStaffToFile([
        for (final member in staff)
          {
            'name': member.name,
            'phone': member.phone,
            'staff_role': member.role,
            'active': member.active,
            'permissions': member.permissions,
          }
      ]);
    if (!mounted) return;
    if (path == null) return; // cancelled
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(path.isEmpty ? 'مفيش موظفين' : 'تم التصدير لإكسيل — $path')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('مقدرناش نصدّر: $error')));
    }
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    final data =
        await SupabaseService.instance.invoke('merchant/staff-list', {});
    if (!mounted) return;
    setState(() {
      loading = false;
      if (data == null || data['ok'] != true) {
        error = (data?['error'] ?? 'مقدرناش نحمّل الموظفين').toString();
        return;
      }
      staff = [
        for (final row in (data['staff'] as List? ?? const []))
          _StaffMember(Map<String, dynamic>.from(row as Map)),
      ];
    });
  }

  Future<void> _upsert(Map<String, dynamic> body, String done) async {
    final data =
        await SupabaseService.instance.invoke('merchant/staff-upsert', body);
    if (!mounted) return;
    final ok = data?['ok'] == true;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(
            ok ? done : (data?['error'] ?? 'مقدرناش ننفّذ الطلب').toString()),
      ));
    if (ok) {
      // كل تغيير في الموظفين بيتكتب في سجل الحركة باسم اللي عمله: إضافة،
      // تعديل صلاحيات، أو إيقاف حساب.
      final action = body['action']?.toString() ?? '';
      final phone = body['phone']?.toString() ?? '';
      final perms = body['permissions'];
      final granted = perms is Map
          ? [
              for (final e in perms.entries)
                if (e.value == true) e.key.toString()
            ].join('، ')
          : '';
      await MerchantState.instance.logActivity(
        action: 'staff.permission',
        entity: 'staff',
        entityLabel: phone,
        details: switch (action) {
          'add' => 'أضاف موظف بصلاحيات: $granted',
          'edit' => 'غيّر صلاحيات الموظف لـ: $granted',
          'disable' => 'وقّف حساب الموظف',
          'enable' => 'شغّل حساب الموظف',
          _ => 'تعديل على الموظف',
        },
      );
      await _load();
    }
  }

  Future<void> _addStaff() async {
    final phone = TextEditingController();
    final picked = <String>{'orders'};
    var role = 'cashier';
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('إضافة موظف',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: kInk)),
                  const SizedBox(height: 4),
                  const Text(
                    'الموظف يعمل حساب في التطبيق الأول بنفس الرقم، وبعدها تضيفه هنا.',
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم الموبايل',
                      hintText: '01xxxxxxxxx',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(
                      labelText: 'الوظيفة',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final r in staffRoles)
                        DropdownMenuItem(value: r.$1, child: Text(r.$2)),
                    ],
                    onChanged: (v) => setSheet(() => role = v ?? 'cashier'),
                  ),
                  const SizedBox(height: 12),
                  const Text('الصلاحيات',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: kInk)),
                  for (final perm in staffPermissions)
                    CheckboxListTile(
                      value: picked.contains(perm.$1),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title:
                          Text(perm.$2, style: const TextStyle(fontSize: 12)),
                      onChanged: (v) => setSheet(() {
                        if (v == true) {
                          picked.add(perm.$1);
                        } else {
                          picked.remove(perm.$1);
                        }
                      }),
                    ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: 'أضف الموظف',
                    height: 44,
                    onTap: () => Navigator.of(sheetContext).pop(true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (result != true || !mounted) return;
    await _upsert({
      'action': 'add',
      'phone': phone.text.trim(),
      'staff_role': role,
      'permissions': {
        for (final perm in staffPermissions) perm.$1: picked.contains(perm.$1),
      },
    }, 'الموظف اتضاف');
  }

  Future<void> _edit(_StaffMember member) async {
    final picked = {...member.permissions};
    var role = member.role;
    final save = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name.isEmpty ? member.phone : member.name,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w900, color: kInk),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(
                    labelText: 'الوظيفة',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final r in staffRoles)
                      DropdownMenuItem(value: r.$1, child: Text(r.$2)),
                  ],
                  onChanged: (v) => setSheet(() => role = v ?? role),
                ),
                const SizedBox(height: 12),
                const Text('الصلاحيات',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: kInk)),
                for (final perm in staffPermissions)
                  CheckboxListTile(
                    value: picked[perm.$1] == true,
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(perm.$2, style: const TextStyle(fontSize: 12)),
                    onChanged: (v) => setSheet(() {
                      picked[perm.$1] = v == true;
                    }),
                  ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'احفظ التعديل',
                  height: 44,
                  onTap: () => Navigator.of(sheetContext).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (save != true || !mounted) return;
    await _upsert({
      'action': 'update',
      'user_id': member.userId,
      'staff_role': role,
      'permissions': {
        for (final perm in staffPermissions) perm.$1: picked[perm.$1] == true,
      },
    }, 'التعديل اتحفظ');
  }

  Future<void> _toggle(_StaffMember member) async {
    await _upsert({
      'action': 'update',
      'user_id': member.userId,
      'active': !member.active,
    }, member.active ? 'الموظف اتوقف' : 'الموظف اشتغل تاني');
  }

  Future<void> _remove(_StaffMember member) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تشيل الموظف؟'),
        content: Text(
            'هيخرج من الفريق ومش هيقدر يفتح شاشات المتجر. الحساب نفسه بيفضل موجود.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('رجوع')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('شيله')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _upsert(
        {'action': 'remove', 'user_id': member.userId}, 'الموظف اتشال');
  }

  @override
  Widget build(BuildContext context) {
    final owner = MerchantState.instance.isOwner;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('الموظفين',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
        actions: [
          IconButton(
            tooltip: 'تصدير لإكسيل',
            icon: const Icon(Icons.table_view_rounded),
            onPressed: staff.isEmpty ? null : _export,
          ),
          if (owner)
            IconButton(
              tooltip: 'إضافة موظف',
              onPressed: _addStaff,
              icon: const Icon(Icons.person_add_alt_1_rounded),
            ),
          IconButton(
            tooltip: 'تحديث',
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: !owner
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'الشاشة دي لصاحب المتجر بس.',
                  style: TextStyle(fontSize: 13, color: kMuted),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      const MerchantArtHeader(
                        art: MerchantArt.staff,
                        title: 'الموظفين',
                        body: 'مين معاك في المحل، وداخل بأي صلاحية',
                        height: 84,
                      ),
                      const SizedBox(height: 10),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(error!,
                              style:
                                  const TextStyle(fontSize: 12, color: kRose)),
                        ),
                      if (staff.isEmpty && error == null)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 30),
                          child: Text(
                            'مفيش موظفين لسه. اضغط + فوق وضيف أول واحد برقمه.',
                            style: TextStyle(fontSize: 12, color: kMuted),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      for (final member in staff)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: kLine),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        member.name.isEmpty
                                            ? member.phone
                                            : member.name,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: kInk),
                                      ),
                                      Text(
                                        '${member.phone} • ${staffRoles.firstWhere((r) => r.$1 == member.role, orElse: () => (
                                              '',
                                              member.role
                                            )).$2}',
                                        style: const TextStyle(
                                            fontSize: 10, color: kMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: member.active,
                                  onChanged: (_) => _toggle(member),
                                ),
                              ]),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final perm in staffPermissions)
                                    if (member.permissions[perm.$1] == true)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: kMint.withValues(alpha: .12),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(perm.$2,
                                            style: const TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.w700)),
                                      ),
                                  if (member.permissions.values
                                      .every((v) => v != true))
                                    const Text('مفيش صلاحيات',
                                        style: TextStyle(
                                            fontSize: 9, color: kMuted)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(children: [
                                TextButton(
                                  onPressed: () => _edit(member),
                                  child: const Text('تعديل الصلاحيات'),
                                ),
                                const Spacer(),
                                // «شيله» بيشيله من الفريق والحساب بيفضل،
                                // و«امسح حسابه» بيقفل حسابه خالص — ده اللي
                                // متاجر جوجل وآبل بتطلبه.
                                TextButton(
                                  onPressed: () => _remove(member),
                                  child: const Text('شيله',
                                      style: TextStyle(color: kRose)),
                                ),
                                TextButton(
                                  onPressed: () => confirmDeleteAccount(
                                    context,
                                    staffUserId: member.userId,
                                    staffName: member.name.trim().isEmpty
                                        ? member.phone
                                        : member.name.trim(),
                                  ),
                                  child: const Text('امسح حسابه',
                                      style: TextStyle(
                                          color: kRose,
                                          fontWeight: FontWeight.w800)),
                                ),
                              ]),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
