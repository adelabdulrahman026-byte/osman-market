import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import 'merchant_inbox_page.dart';

/// How many customer messages and complaints the store has not opened yet.
///
/// One number, read from `merchant_inbox_unread`, so the door in the orders
/// header and the list behind it can never disagree. It is refreshed when the
/// orders screen refreshes and on a slow timer, not on every frame: this is a
/// badge, and a badge that asks the server constantly is worse than a badge a
/// minute old.
class MerchantInboxFeed extends ChangeNotifier {
  MerchantInboxFeed._();

  static final MerchantInboxFeed instance = MerchantInboxFeed._();

  static const Duration pollEvery = Duration(seconds: 60);

  int unread = 0;
  bool _loading = false;
  bool _started = false;
  Timer? _timer;

  /// Loads once and keeps the number fresh while a session is open. Safe to
  /// call twice; with no session it does nothing and leaves no timer behind.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await refresh();
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || supabase.client?.auth.currentUser == null) {
      _started = false;
      return;
    }
    _timer ??= Timer.periodic(pollEvery, (_) => unawaited(refresh()));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _started = false;
  }

  Future<void> refresh() async {
    if (_loading) return;
    _loading = true;
    try {
      // The function answers with a bare number, so this goes through the
      // client rather than the row helpers. A failed call leaves the badge as
      // it was rather than inventing a zero.
      final raw = await SupabaseService.instance.client
          ?.rpc('merchant_inbox_unread');
      final value = raw is int ? raw : int.tryParse(raw?.toString() ?? '');
      if (value != null && value != unread) {
        unread = value;
        notifyListeners();
      }
    } catch (error) {
      debugPrint('merchant_inbox_unread failed: $error');
    } finally {
      _loading = false;
    }
  }

  /// The count the store has cleared: called when the inbox is closed, so the
  /// badge does not wait a minute to catch up with what was just read.
  Future<void> cleared() async {
    if (unread == 0) return;
    unread = 0;
    notifyListeners();
  }

  @visibleForTesting
  void setUnreadForTests(int value) {
    unread = value;
    notifyListeners();
  }
}

/// The door: one entry in the orders header that opens the inbox, carrying the
/// unread count when there is one.
///
/// It sits with the chips rather than in the top bar, so nothing in the toolbar
/// moves and the count has room to grow to two digits without pushing anything.
class InboxDoorChip extends StatelessWidget {
  const InboxDoorChip({super.key, required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    final has = unread > 0;
    return Material(
      color: has ? kBlue : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MerchantInboxPage()),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: has ? kBlue : kLine),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.forum_rounded,
                size: 16,
                color: has ? Colors.white : kBlueDeep,
              ),
              const SizedBox(width: 6),
              Text(
                'الرسائل',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: has ? Colors.white : kInk,
                ),
              ),
              if (has) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    unread > 99 ? '${trNum(99)}+' : trNum(unread),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: kBlueDeep,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
