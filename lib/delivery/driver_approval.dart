import '../services/supabase_service.dart';

const driverPendingApprovalMessage =
    'حسابك مستني اعتماد التاجر. تقدر تكمّل ورقك، لكن مش هتقدر تفتح الشغل أو تستلم طلب لحد ما يتعتمد.';

/// The visible reason to hold a work action. Null means the server currently
/// allows it; the server still rechecks at the point of the actual write.
Future<String?> driverWorkApprovalMessage() async {
  final client = SupabaseService.instance.client;
  if (client == null) return 'مش قادرين نتأكد من اعتماد حسابك دلوقتي.';
  try {
    final raw = await client
        .rpc('driver_work_status')
        .timeout(const Duration(seconds: 8));
    if (raw is! Map) return 'مش قادرين نتأكد من اعتماد حسابك دلوقتي.';
    return approvalMessageFor(raw);
  } catch (_) {
    return 'مش قادرين نتأكد من اعتماد حسابك دلوقتي.';
  }
}

String? approvalMessageFor(Map<dynamic, dynamic> raw) {
  if (raw['can_take_work'] == true) return null;
  if (raw['suspended'] == true) return 'التاجر موقف حسابك عن الشغل دلوقتي.';
  if (raw['status'] == 'rejected') {
    final reason = raw['reason']?.toString().trim() ?? '';
    return reason.isEmpty
        ? 'التاجر رفض اعتماد حسابك. راجع بياناتك وورقك.'
        : 'التاجر رفض اعتماد حسابك: $reason';
  }
  if (raw['status'] == 'pending') return driverPendingApprovalMessage;
  return 'مش قادرين نتأكد إن الحساب متاح للشغل دلوقتي.';
}
