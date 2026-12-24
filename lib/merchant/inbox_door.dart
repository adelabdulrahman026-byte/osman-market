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
/// In the stacked layout the pane is thin and the two filter chips shrink; this
/// one is given their width, so the row reads as three chips of one size
/// instead of two thin ones and a wide one.
class InboxDoorChip extends StatelessWidget {
  const InboxDoorChip({
    super.key,
    required this.unread,
    this.compact = false,
    this.width,
  });

  final int unread;

  /// True in the stacked (split-pane) layout, where the chips use the small
  /// type scale.
  final bool compact;

  /// The width the filter chips take in this layout, when it is known.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final has = unread > 0;
    final fontSize = compact ? 10.0 : 14.0;
    return Material(
      color: has ? kBlue : Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const MerchantInboxPage()),
        ),
        child: Container(
          width: width,
          // The same height as the ChoiceChips beside it, so the three sit on
          // one baseline instead of the door reading as a smaller control.
          constraints: BoxConstraints(minHeight: compact ? 33 : 40),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
              horizontal: compact ? 4 : 11, vertical: compact ? 4 : 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: has ? kBlue : kLine),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.forum_rounded,
                size: compact ? 13 : 16,
                color: has ? Colors.white : kBlueDeep,
              ),
              SizedBox(width: compact ? 4 : 6),
              // The label never wraps: if the count grew the row would have to
              // give, and the count is the part that has to stay readable.
              Flexible(
                child: Text(
                  'الرسائل',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    color: has ? Colors.white : kInk,
                  ),
                ),
              ),
              if (has) ...[
                SizedBox(width: compact ? 4 : 6),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: compact ? 4 : 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    unread > 99 ? '${trNum(99)}+' : trNum(unread),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: compact ? 9.5 : 11,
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
