import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/l10n.dart';

/// Clean confirm card for signing out, shared by all three apps.
Future<bool> confirmLogout(BuildContext context,
    {required String title, required String body}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheet) => Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                  color: const Color(0xFFD5DCEB),
                  borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 18),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
                color: kRose.withValues(alpha: .12), shape: BoxShape.circle),
            child: const Icon(Icons.logout_rounded, color: kRose, size: 30),
          ),
          const SizedBox(height: 14),
          Text(title,
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w900, color: kInk)),
          const SizedBox(height: 8),
          Text(body,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 13, color: kInkSoft, height: 1.6)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      side: const BorderSide(color: Color(0xFFD5DCEB))),
                  onPressed: () => Navigator.pop(sheet, false),
                  child: Text(tr('common.back'),
                      style:
                          TextStyle(color: kInk, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: kRose,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16))),
                  onPressed: () => Navigator.pop(sheet, true),
                  child: Text(tr('account.logout'),
                      style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ),
          ]),
        ]),
      ),
    ),
  );
  return ok == true;
}
