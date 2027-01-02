import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// حسابي: بيانات الحساب اللي داخل بيه، والخروج، ومسح الحساب.
///
/// مسح الحساب مطلوب لمتاجر جوجل وآبل، فالمسار هنا بيمسح الحساب فعلًا على
/// السيرفر (دالة merchant-delete-account) مش بيخفي الزرار بس.
class MerchantAccountPage extends StatelessWidget {
  const MerchantAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    final user = SupabaseService.instance.client?.auth.currentUser;
    final name = (user?.userMetadata?['name'] ?? user?.email ?? '').toString();
    final phone = (user?.phone ?? user?.userMetadata?['phone'] ?? '').toString();
    final role = state.isOwner
        ? 'المالك'
        : (state.staffRole.isEmpty ? 'موظف' : state.staffRole);
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text(
          'حسابي',
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                      color: Color(0xFFEDF3FF), shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(
                    name.trim().isEmpty ? '؟' : name.trim().characters.first,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kBlue),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name.trim().isEmpty ? 'حساب التاجر' : name.trim(),
                          style: const TextStyle(
                              fontSize: 12.5, fontWeight: FontWeight.w900)),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          phone.trim().isEmpty ? role : '$role · $phone',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontSize: 10.5, color: kMuted),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            onTap: () async {
              await MerchantState.instance.logout();
              if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Row(
              children: [
                Icon(Icons.logout_rounded, size: 18, color: kInk),
                SizedBox(width: 8),
                Text('تسجيل الخروج',
                    style: TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text('خطر',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: kMuted)),
          ),
          const SizedBox(height: 7),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            border: Border.all(color: kRose.withValues(alpha: .35)),
            onTap: () => confirmDeleteAccount(context),
            child: const Row(
              children: [
                Icon(Icons.person_off_rounded, size: 18, color: kRose),
                SizedBox(width: 8),
                Text('مسح حسابي نهائيًا',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: kRose)),
                Spacer(),
                Icon(Icons.chevron_left_rounded, size: 18, color: kRose),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(6, 8, 6, 0),
            child: Text(
              'ده بيمسح حساب التاجر وكل حاجة عليه. الحساب بيتقفل فورًا ومفيش رجوع. '
              'الطلبات والفلوس بتفضل في السجل، وسجل الحركة بيفضل فيه اسم الحساب '
              'على اللي عمله.',
              style: TextStyle(fontSize: 10.5, color: kMuted, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

/// شيت التأكيد: بيكتب اسم الحساب بنفسه، وبعدها الزرار الأحمر بيشتغل.
/// نفس الشيت بيستخدمه المالك لحسابه ولحساب أي موظف.
Future<void> confirmDeleteAccount(
  BuildContext context, {
  String? staffUserId,
  String staffName = '',
}) async {
  final isStaff = staffUserId != null && staffUserId.isNotEmpty;
  final expected = isStaff
      ? (staffName.trim().isEmpty ? 'امسح' : staffName.trim())
      : 'امسح';
  final controller = TextEditingController();
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
            16, 14, 16, MediaQuery.of(sheetContext).viewInsets.bottom + 18),
        child: StatefulBuilder(
          builder: (context, setSheet) {
            final match =
                controller.text.trim() == expected;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                        color: kLine, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isStaff ? 'مسح حساب «$staffName»؟' : 'مسح حسابي نهائيًا؟',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: kRose),
                ),
                const SizedBox(height: 8),
                Text(
                  isStaff
                      ? 'هيتشال وصوله للتطبيق فورًا ومش هيقدر يدخل تاني، وكل الحركات اللي عملها تفضل في سجل الحركة باسمه. اكتب اسم الحساب للتأكيد.'
                      : 'حسابك هيتقفل فورًا ومش هتقدر تدخل تاني، وبياناتك الشخصية بتتشال. الطلبات والفلوس بتفضل. اكتب «امسح» للتأكيد.',
                  style: const TextStyle(
                      fontSize: 11, color: kInk, height: 1.7),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: controller,
                  onChanged: (_) => setSheet(() {}),
                  decoration: InputDecoration(
                    hintText: expected,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                        child: const Text('رجوع'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: match ? kRose : kRose.withValues(alpha: .35),
                        ),
                        onPressed: match
                            ? () => Navigator.of(sheetContext).pop(true)
                            : null,
                        child: const Text('امسح الحساب'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );
    },
  );
  if (confirmed != true || !context.mounted) return;
  final error = await MerchantState.instance
      .deleteMerchantAccount(staffUserId: staffUserId);
  if (!context.mounted) return;
  if (error != null) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error)));
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
        content: Text(isStaff ? 'حساب الموظف اتمسح' : 'حسابك اتمسح')));
  if (!isStaff && context.mounted) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
