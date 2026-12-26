import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import 'ui.dart';

/// Top-of-home strip: where the customer is, whether that is inside a
/// delivery zone, and a vote button when it is not.
class ZoneStatusStrip extends StatefulWidget {
  const ZoneStatusStrip({super.key});

  @override
  State<ZoneStatusStrip> createState() => _ZoneStatusStripState();
}

class _ZoneStatusStripState extends State<ZoneStatusStrip> {
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    if (AppConfig.isDemo) return;
    final state = AppScope.of(context, listen: false);
    if (state.currentPoint != null || state.locating) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) state.detectZone(silent: true);
    });
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Outside the delivery zone: the customer votes for his own area, not for
  /// some other zone we happen to be near. The name he votes under is his own
  /// place label, which is the same string the strip shows him, so what he
  /// reads is what gets recorded.
  Future<void> _vote(AppState state) async {
    if (state.currentPoint == null) {
      _snack(tr('zone.needLocationFirst'));
      return;
    }
    if (!SupabaseService.instance.hasSession) {
      _snack(tr('zone.signInToVote'));
      return;
    }
    final area = (state.placeLabel ?? '').trim();
    if (area.length < 3) {
      _snack(tr('zone.cannotName'));
      return;
    }
    final result = await state.requestZone(name: area, landmark: area);
    _snack(result.message);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final place = state.placeLabel;
    final inside = state.zone != null;
    final outside = state.currentPoint != null && state.zone == null;

    String line;
    Color accent;
    IconData icon;
    if (state.locating) {
      line = tr('zone.locating');
      accent = kBlue;
      icon = Icons.location_searching_rounded;
    } else if (state.currentPoint == null) {
      line = tr('zone.enableLocation');
      accent = kBlue;
      icon = Icons.location_on_rounded;
    } else if (place != null && place.trim().isNotEmpty) {
      // Only the customer's own address, nothing about zones or ETAs.
      line = place.trim();
      accent = inside ? kMint : kAmber;
      icon = inside ? Icons.location_on_rounded : Icons.wrong_location_rounded;
    } else if (inside) {
      line = tr('zone.availableIn',
          vars: {'minutes': trNum(state.zone!.etaMinutes)});
      accent = kMint;
      icon = Icons.location_on_rounded;
    } else {
      line = tr('zone.outOfRange');
      accent = kAmber;
      icon = Icons.wrong_location_rounded;
    }

    // One line and one button. Nothing wraps and nothing is clipped: the line
    // takes the room and the button keeps its own width.
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shadow: kShadowSoft,
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: accent, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  line,
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (state.locating)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (outside)
              SoftButton(
                label: tr('zone.voteButton'),
                icon: Icons.how_to_vote_rounded,
                onTap: () => _vote(state),
              )
            else if (state.currentPoint == null)
              SoftButton(
                label: tr('zone.locate'),
                icon: Icons.gps_fixed_rounded,
                onTap: state.locating
                    ? null
                    : () => state.detectZone(silent: false),
              ),
          ],
        ),
      ),
    );
  }
}
