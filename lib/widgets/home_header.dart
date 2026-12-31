import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import 'ui.dart';

/// The top of the home screen, as the owner drew it: three white pills on the
/// left, عم عثمان leaning on the location card with his hands resting on its
/// top edge, and the dark blue band under the card carrying the search bar,
/// torn along its bottom edge like a sheet of paper.
class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchTap,
    required this.onSearchClear,
    required this.onFilter,
    required this.onAsk,
    required this.onNotifications,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchTap;
  final VoidCallback onSearchClear;
  final VoidCallback onFilter;
  final VoidCallback onAsk;
  final VoidCallback onNotifications;

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

// Every height the header is built from, so the band can be drawn behind the
// widgets at the exact place the card overlaps it.
const double _kTopGap = 20;
const double _kPillSize = 42;
const double _kPillsToCard = 84;
const double _kCardHeight = 52;
const double _kCardOverlap = 26;
const double _kCardToSearch = 22;
const double _kSearchHeight = 56;
const double _kSearchToTear = 18;
const double _kTearDepth = 14;

class _HomeHeaderState extends State<HomeHeader> {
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

  /// Outside the delivery zone the customer votes for his own area, under the
  /// same place label the card shows him.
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
    final width = MediaQuery.sizeOf(context).width;
    final topInset = MediaQuery.paddingOf(context).top;

    final pillsTop = topInset + _kTopGap;
    final cardTop = pillsTop + _kPillSize + _kPillsToCard;
    final cardBottom = cardTop + _kCardHeight;
    final bandTop = cardBottom - _kCardOverlap;
    final searchTop = cardBottom + _kCardToSearch;
    final tearBase = searchTop + _kSearchHeight + _kSearchToTear;
    final height = tearBase + _kTearDepth;

    // عم عثمان: as tall as the space between the pills and the card, his hands
    // resting on the card's top edge.
    final charHeight = (cardTop - pillsTop - _kPillSize + 68).clamp(120.0, 190.0);
    final charWidth = charHeight * (1294 / 943);

    return SizedBox(
      height: height,
      width: width,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _HeaderBackdrop(
                bandTop: bandTop,
                tearBase: tearBase,
              ),
            ),
          ),
          // The character sits behind the card, so his hands stop exactly on
          // the card's top edge.
          Positioned(
            right: -width * .035,
            top: cardTop + 6 - charHeight,
            width: charWidth,
            height: charHeight,
            child: const _OthmanCharacter(),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: cardTop,
            height: _kCardHeight,
            child: _zoneCard(state),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: searchTop,
            height: _kSearchHeight,
            child: _searchBar(),
          ),
          Positioned(
            left: 18,
            top: pillsTop,
            height: _kPillSize,
            child: _pills(state),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────  the three pills  ───────────────────────────

  Widget _pills(AppState state) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // «اسألني» is nearest the character, the bell furthest left.
        _askPill(),
        const SizedBox(width: 10),
        Container(
          width: _kPillSize,
          height: _kPillSize,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x24122B6B),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.auto_awesome_rounded, size: 20, color: kBlue),
        ),
        const SizedBox(width: 10),
        CircleIconButton(
          icon: Icons.notifications_none_rounded,
          background: Colors.white,
          foreground: kBlue,
          size: _kPillSize,
          badgeCount: state.unreadNotifications,
          onTap: widget.onNotifications,
        ),
      ],
    );
  }

  Widget _askPill() {
    return Container(
      height: _kPillSize,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kPillSize / 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24122B6B),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(_kPillSize / 2),
          onTap: widget.onAsk,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Center(
              widthFactor: 1,
              child: Text(
                tr('home.askMe'),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: kBlueDeep,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────────  the location card  ──────────────────────────

  Widget _zoneCard(AppState state) {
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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kCardHeight / 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D0B2A6B),
            blurRadius: 20,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          // The pin sits at the far right, the vote button at the far left.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 7),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accent, size: 21),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                line,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: kBlueDeep,
                  height: 1.1,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (state.locating)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            )
          else if (outside)
            _cardPill(
              label: tr('zone.voteButton'),
              onTap: () => _vote(state),
            )
          else if (state.currentPoint == null)
            _cardPill(
              label: tr('zone.locate'),
              onTap: () => state.detectZone(silent: false),
            ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }

  Widget _cardPill({required String label, required VoidCallback onTap}) {
    return Material(
      color: kBlue,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // ────────────────────────────  the search bar  ────────────────────────────

  Widget _searchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kSearchHeight / 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330B2A6B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: widget.searchController,
              onChanged: widget.onSearchChanged,
              onTap: widget.onSearchTap,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: kInk,
              ),
              decoration: InputDecoration(
                hintText: tr('home.searchHint'),
                hintStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF8A96AE),
                ),
                filled: false,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: kBlue,
                  size: 24,
                ),
                suffixIcon: widget.searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: widget.onSearchClear,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: kMuted,
                        ),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: 6),
          // The filter keeps its own pale blue circle at the left.
          GestureDetector(
            onTap: widget.onFilter,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Color(0xFFE9F0FE),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.tune_rounded, color: kBlue, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

/// The light sky above the band, then the dark blue band itself with a torn
/// bottom edge.
class _HeaderBackdrop extends CustomPainter {
  _HeaderBackdrop({required this.bandTop, required this.tearBase});

  final double bandTop;
  final double tearBase;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFCBE0FF), Color(0xFFEFF5FE)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, bandTop));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, bandTop + 1), sky);

    // A torn sheet, not a straight line and not a saw blade: two low
    // frequency waves with a little fine noise on top, drawn as a smooth
    // curve so the bites stay shallow (about 6-12dp) and rounded, the way the
    // approved mock tears the paper.
    final random = Random(20261231);
    final phases = [
      random.nextDouble() * pi * 2,
      random.nextDouble() * pi * 2,
      random.nextDouble() * pi * 2,
    ];
    const waves = [1.6, 3.7, 7.3];
    const weights = [0.42, 0.34, 0.24];
    const minDepth = 5.5;
    const maxDepth = 12.0;
    double edgeAt(double x) {
      final t = x / size.width;
      var v = 0.0;
      for (var i = 0; i < waves.length; i++) {
        v += weights[i] * sin(2 * pi * waves[i] * t + phases[i]);
      }
      final norm = (v + 1) / 2; // 0..1
      return tearBase + minDepth + norm * (maxDepth - minDepth);
    }

    final points = <Offset>[];
    const step = 4.0;
    for (var x = 0.0; x <= size.width; x += step) {
      points.add(Offset(x, edgeAt(x)));
    }
    points.add(Offset(size.width, edgeAt(size.width)));

    final path = Path()
      ..moveTo(0, bandTop)
      ..lineTo(size.width, bandTop)
      ..lineTo(size.width, points.last.dy)
      ..lineTo(points.last.dx, points.last.dy);
    for (var i = points.length - 2; i >= 0; i--) {
      final current = points[i];
      final next = points[i + 1];
      final mid = Offset((current.dx + next.dx) / 2, (current.dy + next.dy) / 2);
      path.quadraticBezierTo(current.dx, current.dy, mid.dx, mid.dy);
    }
    path
      ..lineTo(0, tearBase)
      ..lineTo(0, bandTop)
      ..close();

    final band = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1257D6), Color(0xFF0E48B6)],
      ).createShader(Rect.fromLTWH(0, bandTop, size.width, size.height - bandTop));
    canvas.drawPath(path, band);
  }

  @override
  bool shouldRepaint(_HeaderBackdrop old) =>
      old.bandTop != bandTop || old.tearBase != tearBase;
}

/// عم عثمان, the owner's own artwork, with a soft shadow under him.
class _OthmanCharacter extends StatelessWidget {
  const _OthmanCharacter();

  static const _asset = 'assets/demo/othman_header.png';

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        Transform.translate(
          offset: const Offset(0, 7),
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Color(0x38071B4A),
                BlendMode.srcIn,
              ),
              child: Image.asset(_asset, fit: BoxFit.contain),
            ),
          ),
        ),
        Image.asset(_asset, fit: BoxFit.contain),
      ],
    );
  }
}
