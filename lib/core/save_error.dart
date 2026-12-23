import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// One sentence the shop owner can act on, whatever the server answered.
///
/// A write can fail for a dozen reasons, and the raw answer — «Could not find
/// the 'eyebrow' column of 'offers' in the schema cache», a Postgres code, a
/// stack trace — is not something a shop owner can do anything with. The
/// technical text goes to the log, where it is useful; the screen gets a
/// sentence in the app's own language that says what happened and what to do.
///
/// [action] is the verb for the sentence: «نحفظ», «نمسح», «نغيّر الحالة».
String saveFailedText({
  Object? error,
  String? serverMessage,
  String? serverCode,
  String action = 'نحفظ',
}) {
  var message = (serverMessage ?? '').trim();
  var code = (serverCode ?? '').trim();
  if (error is PostgrestException) {
    if (message.isEmpty) message = error.message.trim();
    if (code.isEmpty) code = (error.code ?? '').trim();
  }
  final technical = error?.toString() ?? '$message $code';
  if (technical.trim().isNotEmpty) debugPrint('save failed: $technical');

  final lower = message.toLowerCase();
  if (code == 'PGRST204' ||
      lower.contains('schema cache') ||
      lower.contains('could not find the')) {
    // The app asked to write a column the table does not have yet. Retrying
    // helps only after the table catches up, so the sentence says so instead
    // of inviting a loop of taps.
    return 'البيانات فيها حقل لسه مش متسجل على السيرفر — جرب تاني بعد شوية، '
        'ولو المشكلة فضلت قولنا.';
  }
  if (code == '23502') return 'فيه حقل مطلوب فاضي — كمله وجرب تاني.';
  if (code == '23505') return 'الحاجة دي مسجلة قبل كده.';
  if (code == '23514') return 'القيم دي مش مقبولة — راجعها وجرب تاني.';
  if (code == '42501' ||
      code == 'PGRST301' ||
      lower.contains('row-level security') ||
      lower.contains('permission denied')) {
    return 'مش مسموح للحساب ده يعمل كده — راجع صلاحياته.';
  }
  if (code == '57014' || lower.contains('timeout') || lower.contains('timed out')) {
    return 'السيرفر اتأخر في الرد — جرب تاني.';
  }
  return 'مقدرناش $action، جرب تاني.';
}
