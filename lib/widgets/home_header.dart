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
/// left, عم عثمان leaning on the location card with his hands resting on it,
/// and the dark blue band under the card carrying the search bar, torn along
/// its bottom edge like a sheet of paper.
///
/// Every measure below is a fraction of the screen width, taken from the
/// approved mock, which was drawn 780px wide: the character is .633W across
/// and .462W tall with his feet at .585W, the card sits at .523W and is a full
/// pill, the band starts at .600W, the search bar at .736W, and the torn edge
/// ends the header at .938W.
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

/// The shop's delivery estimate, in minutes. One place to change it: the
/// merchant app will write this pair into the store settings later, and the
/// header will read it from there instead of these two numbers.
const int kDeliveryEstimateMin = 30;
const int kDeliveryEstimateMax = 45;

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
    final w = MediaQuery.sizeOf(context).width;
    // The header starts under the phone's status bar: the inset is added to
    // every position and to the height, never squeezed into the design.
    final top = MediaQuery.paddingOf(context).top;

    final pill = .115 * w;
    final cardTop = top + .523 * w;
    final cardH = .149 * w;
    final searchH = .151 * w;
    final badge = .100 * w;
    final tearDepth = .0333 * w;

    final line = _zoneLine(state);

    return SizedBox(
      height: top + .938 * w,
      width: w,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _HeaderBackdrop(
                bandTop: top + .600 * w,
                tearBase: top + .938 * w - tearDepth,
                tearDepth: tearDepth,
              ),
            ),
          ),
          // The card first, then عم عثمان over it so his hands rest on it, then
          // the pin badge over his fingers, the way the mock stacks them.
          Positioned(
            left: .036 * w,
            right: .036 * w,
            top: cardTop,
            height: cardH,
            child: _zoneCard(state, line, cardH, badge),
          ),
          // The pin badge sits on the card, and عم عثمان is drawn after it so
          // his fingers cover the badge, exactly as the mock stacks them.
          PositionedDirectional(
            start: .058 * w,
            top: cardTop + (cardH - badge) / 2,
            width: badge,
            height: badge,
            child: _pinBadge(badge),
          ),
          PositionedDirectional(
            start: 0,
            top: top + .123 * w,
            width: .633 * w,
            height: .462 * w,
            child: const _OthmanCharacter(),
          ),
          Positioned(
            left: .036 * w,
            right: .036 * w,
            top: top + .736 * w,
            height: searchH,
            child: _searchBar(searchH),
          ),
          PositionedDirectional(
            end: .032 * w,
            top: top + .151 * w,
            height: pill,
            child: _pills(state, pill),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────  the three pills  ───────────────────────────

  Widget _pills(AppState state, double pill) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // «اسألني» nearest the character, the bell furthest left.
        _askPill(pill),
        SizedBox(width: .020 * MediaQuery.sizeOf(context).width),
        _whiteCircle(
          pill,
          const Icon(Icons.auto_awesome_rounded, color: kBlue),
        ),
        SizedBox(width: .020 * MediaQuery.sizeOf(context).width),
        CircleIconButton(
          icon: Icons.notifications_none_rounded,
          background: Colors.white,
          foreground: kBlue,
          size: pill,
          badgeCount: state.unreadNotifications,
          onTap: widget.onNotifications,
        ),
      ],
    );
  }

  Widget _whiteCircle(double pill, Widget child) {
    return Container(
      width: pill,
      height: pill,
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
      child: IconTheme(
        data: IconThemeData(size: pill * .46),
        child: Center(child: child),
      ),
    );
  }

  Widget _askPill(double pill) {
    final w = MediaQuery.sizeOf(context).width;
    return Container(
      height: pill,
      width: .160 * w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(pill / 2),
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
          borderRadius: BorderRadius.circular(pill / 2),
          onTap: widget.onAsk,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                tr('home.askMe'),
                style: TextStyle(
                  fontSize: pill * .34,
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

  _ZoneLine _zoneLine(AppState state) {
    final place = state.placeLabel;
    final inside = state.zone != null;
    final outside = state.currentPoint != null && state.zone == null;
    if (state.locating) {
      return _ZoneLine(
        tr('zone.locating'),
        kBlue,
        Icons.location_searching_rounded,
        state.locating,
        false,
      );
    }
    if (state.currentPoint == null) {
      return _ZoneLine(
        tr('zone.enableLocation'),
        kBlue,
        Icons.location_on_rounded,
        false,
        false,
      );
    }
    if (place != null && place.trim().isNotEmpty) {
      return _ZoneLine(
        place.trim(),
        inside ? kMint : kAmber,
        inside ? Icons.location_on_rounded : Icons.wrong_location_rounded,
        false,
        outside,
        showEta: true,
      );
    }
    if (inside) {
      return _ZoneLine(
        tr('zone.availableIn', vars: {'minutes': trNum(state.zone!.etaMinutes)}),
        kMint,
        Icons.location_on_rounded,
        false,
        false,
        showEta: true,
      );
    }
    return _ZoneLine(
      tr('zone.outOfRange'),
      kAmber,
      Icons.wrong_location_rounded,
      false,
      true,
    );
  }

  Widget _zoneCard(AppState state, _ZoneLine line, double cardH, double badge) {
    final w = MediaQuery.sizeOf(context).width;
    final pillH = .087 * w;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        // A full pill: the radius is exactly half the height.
        borderRadius: BorderRadius.circular(cardH / 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x400B2A6B),
            blurRadius: 22,
            offset: Offset(0, 12),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: .017 * w),
      // The card mirrors with the header: the pin and the address at the
      // leading edge where عم عثمان leans, the button at the trailing one.
      child: Row(
        children: [
          // Room for the pin badge, which is drawn above the character.
          SizedBox(width: badge + .010 * w),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    line.text,
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: .050 * w,
                      fontWeight: FontWeight.w800,
                      color: kBlueDeep,
                      height: 1.05,
                    ),
                  ),
                ),
                // The delivery estimate rides under the address, inside the
                // same pill, so the card keeps its height and the search bar
                // never moves. It is the shop's own number, one place to
                // change it: kDeliveryEstimateMin/Max below.
                if (line.showEta)
                  Padding(
                    padding: EdgeInsets.only(top: .004 * w),
                    child: Text(
                      tr('home.deliveryEta', vars: {
                        'range':
                            '${trNum(kDeliveryEstimateMin)}–${trNum(kDeliveryEstimateMax)}',
                      }),
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontSize: .030 * w,
                        fontWeight: FontWeight.w700,
                        color: kMuted,
                        height: 1.1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: .010 * w),
          if (line.busy)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: .035 * w),
              child: SizedBox(
                width: .045 * w,
                height: .045 * w,
                child: const CircularProgressIndicator(strokeWidth: 2.2),
              ),
            )
          else if (line.vote)
            _cardPill(tr('zone.voteButton'), pillH, () => _vote(state))
          else if (state.currentPoint == null)
            _cardPill(tr('zone.locate'), pillH,
                () => state.detectZone(silent: false)),
        ],
      ),
    );
  }

  /// The card's pin, in the mock's own colours: a pale mint circle with a
  /// green pin and a white dot in its head.
  Widget _pinBadge(double badge) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFD8F0E9),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.location_on_rounded,
            color: const Color(0xFF0DA67C),
            size: badge * .58,
          ),
          Align(
            alignment: const Alignment(0, -0.30),
            child: Container(
              width: badge * .13,
              height: badge * .13,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardPill(String label, double height, VoidCallback onTap) {
    final w = MediaQuery.sizeOf(context).width;
    return Material(
      color: kBlue,
      borderRadius: BorderRadius.circular(height / 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(height / 2),
        onTap: onTap,
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(horizontal: .038 * w),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: .040 * w,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // ────────────────────────────  the search bar  ────────────────────────────

  Widget _searchBar(double height) {
    final w = MediaQuery.sizeOf(context).width;
    final circle = .105 * w;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(.042 * w),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330B2A6B),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: .017 * w),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: widget.searchController,
              onChanged: widget.onSearchChanged,
              onTap: widget.onSearchTap,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontSize: .040 * w,
                fontWeight: FontWeight.w700,
                color: kInk,
              ),
              decoration: InputDecoration(
                hintText: tr('home.searchHint'),
                hintStyle: TextStyle(
                  fontSize: .040 * w,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF8A96AE),
                ),
                filled: false,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: .050 * w),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: kBlue,
                  size: .070 * w,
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
          SizedBox(width: .008 * w),
          // The filter keeps its own pale blue circle at the left.
          GestureDetector(
            onTap: widget.onFilter,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: circle,
              height: circle,
              decoration: const BoxDecoration(
                color: Color(0xFFE9F0FE),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.tune_rounded, color: kBlue, size: circle * .48),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the location card says, and what it offers.
class _ZoneLine {
  const _ZoneLine(
    this.text,
    this.accent,
    this.icon,
    this.busy,
    this.vote, {
    this.showEta = false,
  });

  final String text;
  final Color accent;
  final IconData icon;
  final bool busy;
  final bool vote;

  /// The estimate is shown once we know where the customer is: an address, or
  /// a zone he is inside. Not while locating, and not before he shares his
  /// location.
  final bool showEta;
}

/// The light sky above the band, then the dark blue band itself with a torn
/// bottom edge: a couple of low frequency waves with fine noise on top, drawn
/// as a smooth curve, so the bites stay shallow and rounded like torn paper.
class _HeaderBackdrop extends CustomPainter {
  _HeaderBackdrop({
    required this.bandTop,
    required this.tearBase,
    required this.tearDepth,
  });

  final double bandTop;
  final double tearBase;
  final double tearDepth;

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFCBE0FF), Color(0xFFEFF5FE)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, bandTop));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, bandTop + 1), sky);

    final random = Random(20261231);
    final phases = [
      random.nextDouble() * pi * 2,
      random.nextDouble() * pi * 2,
      random.nextDouble() * pi * 2,
    ];
    const waves = [1.6, 3.7, 7.3];
    const weights = [0.42, 0.34, 0.24];
    final minDepth = tearDepth * .46;
    final maxDepth = tearDepth;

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
    final step = max(3.0, size.width / 120);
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
      ).createShader(
          Rect.fromLTWH(0, bandTop, size.width, size.height - bandTop));
    canvas.drawPath(path, band);
  }

  @override
  bool shouldRepaint(_HeaderBackdrop old) =>
      old.bandTop != bandTop ||
      old.tearBase != tearBase ||
      old.tearDepth != tearDepth;
}

/// عم عثمان, the owner's own artwork, with a soft shadow under him.
///
/// The header mirrors in a left-to-right language, so the artwork has its own
/// slot for that direction: the owner's mirrored copy drops in as
/// `othman_header_ltr.png` and is used in English and French only. Until that
/// file exists the same artwork is used in both, through the error builder.
class _OthmanCharacter extends StatelessWidget {
  const _OthmanCharacter();

  static const _assetRtl = 'assets/demo/othman_header.png';
  static const _assetLtr = 'assets/demo/othman_header_ltr.png';

  @override
  Widget build(BuildContext context) {
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final asset = ltr ? _assetLtr : _assetRtl;
    Widget art() => Image.asset(
          asset,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              Image.asset(_assetRtl, fit: BoxFit.contain),
        );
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
              child: art(),
            ),
          ),
        ),
        art(),
      ],
    );
  }
}
