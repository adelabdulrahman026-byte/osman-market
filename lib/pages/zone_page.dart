import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';

class ZonePage extends StatefulWidget {
  const ZonePage({super.key});

  @override
  State<ZonePage> createState() => _ZonePageState();
}

class _ZonePageState extends State<ZonePage> {
  final TextEditingController _area = TextEditingController();
  final TextEditingController _landmark = TextEditingController();

  @override
  void dispose() {
    _area.dispose();
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _detect() async {
    final state = AppScope.of(context, listen: false);
    final error = await state.useCurrentLocation();
    if (!mounted) return;
    if (error == null) {
      _toast(
          state.zone != null ? tr('zone.savedHere') : tr('zone.savedNeedPick'));
    } else {
      _toast(error);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: kBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _hero(state, top)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _currentZone(state),
            ),
          ),
          if (state.locationError != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kAmber.withValues(alpha: .09),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kAmber.withValues(alpha: .22)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: Color(0xFFB87700),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.locationError!,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF8A5A00),
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: tr('zone.title'),
              subtitle: tr('zone.subtitle'),
              emoji: '🗺️',
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.separated(
              itemCount: state.zones.length,
              separatorBuilder: (_, __) => SizedBox(height: 9),
              itemBuilder: (context, index) {
                final zone = state.zones[index];
                return _ZoneTile(
                  zone: zone,
                  selected: state.zone?.id == zone.id,
                  voted: state.votedZoneIds.contains(zone.id),
                  onSelect: () {
                    state.selectZone(zone);
                    _toast(tr('zone.activated', vars: {'zone': zone.name}));
                  },
                  onVote: () async {
                    final result = await state.voteZone(zone);
                    _toast(result.message);
                  },
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
              child: AppCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: kVioletGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.add_location_alt_rounded,
                            color: Colors.white,
                            size: 21,
                          ),
                        ),
                        SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('zone.notThere'),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: kInk,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                tr('zone.tellUs'),
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14),
                    TextField(
                      controller: _area,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        hintText: tr('zone.areaNameHint'),
                        prefixIcon: Icon(
                          Icons.map_outlined,
                          size: 19,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                      ),
                    ),
                    SizedBox(height: 9),
                    TextField(
                      controller: _landmark,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        hintText: tr('zone.landmarkHint'),
                        prefixIcon: Icon(
                          Icons.landscape_outlined,
                          size: 19,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    PrimaryButton(
                      label: tr('zone.voteSubmit'),
                      icon: Icons.how_to_vote_rounded,
                      height: 48,
                      onTap: () async {
                        final result = await state.requestZone(
                          name: _area.text,
                          landmark: _landmark.text,
                        );
                        if (!mounted) return;
                        _toast(result.message);
                        if (result.ok) {
                          _area.clear();
                          _landmark.clear();
                        }
                      },
                    ),
                    SizedBox(height: 10),
                    Text(
                      tr('zone.voteLine'),
                      style: TextStyle(
                        fontSize: 9,
                        color: kMuted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _hero(AppState state, double top) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, top + 8, 20, 22),
      decoration: const BoxDecoration(
        gradient: kHeroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleIconButton(
                icon: backArrow(context),
                background: Colors.white.withValues(alpha: .14),
                foreground: Colors.white,
                shadow: false,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .18),
                ),
                onTap: () => Navigator.of(context).maybePop(),
              ),
              SizedBox(width: 10),
              Text(
                tr('zone.deliveryZone'),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              TagChip(
                label:
                    state.hasZone ? tr('zone.available') : tr('zone.needsPick'),
                icon: state.hasZone
                    ? Icons.check_circle_rounded
                    : Icons.warning_rounded,
                bg: Colors.white.withValues(alpha: .14),
                fg: Colors.white,
                fontSize: 9.5,
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              GradientIcon(
                emoji: state.zone?.emoji ?? '📍',
                colors: state.hasZone
                    ? const [Color(0xFF4C8DFF), Color(0xFF1F5EFF)]
                    : const [Color(0xFF8FA2C8), Color(0xFF5A6C8F)],
                size: 66,
                radius: 21,
                fontSize: 30,
              ),
              SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.hasZone
                          ? tr('zone.youAreIn', vars: {'zone': state.zoneName})
                          : tr('zone.setLocation'),
                      maxLines: 2,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      state.hasZone
                          ? tr('zone.deliveryIn', vars: {
                              'minutes': trNum(state.zone?.etaMinutes ?? 20)
                            })
                          : tr('zone.gpsAuto'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .7),
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          PrimaryButton(
            label: state.locating ? tr('zone.findingYou') : tr('zone.findMe'),
            icon: Icons.gps_fixed_rounded,
            loading: state.locating,
            onTap: _detect,
          ),
        ],
      ),
    );
  }

  Widget _currentZone(AppState state) {
    if (!state.hasZone) return const SizedBox.shrink();
    return AppCard(
      padding: const EdgeInsets.all(14),
      gradient: const LinearGradient(
        colors: [Color(0xFF0F3FB8), Color(0xFF2E6BFF)],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('zone.currentZone'),
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 9.5,
                  ),
                ),
                Text(
                  '${state.zoneName} • ${state.zone?.city ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          TagChip(
            label: tr('zone.deliveryAvailable'),
            bg: Color(0x33FFFFFF),
            fg: Colors.white,
            fontSize: 9,
          ),
        ],
      ),
    );
  }
}

class _ZoneTile extends StatelessWidget {
  const _ZoneTile({
    required this.zone,
    required this.selected,
    required this.voted,
    required this.onSelect,
    required this.onVote,
  });

  final Zone zone;
  final bool selected;
  final bool voted;
  final VoidCallback onSelect;
  final VoidCallback onVote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? kBlue.withValues(alpha: .4) : kLine,
          width: selected ? 1.4 : 1,
        ),
        boxShadow: kShadowSoft,
      ),
      child: Row(
        children: [
          GradientIcon(
            emoji: zone.emoji,
            colors: zone.isActive
                ? const [Color(0xFF4C8DFF), Color(0xFF1F5EFF)]
                : const [Color(0xFFA8B4CC), Color(0xFF7484A3)],
            size: 50,
            radius: 16,
            fontSize: 23,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        zone.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: kInk,
                        ),
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.verified_rounded,
                        color: kBlue,
                        size: 15,
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 2),
                Text(
                  tr('zone.votes', vars: {
                    'city': zone.city,
                    'count': toArabicDigits(compactNumber(zone.votes)),
                  }),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 9.5, color: kMuted),
                ),
                SizedBox(height: 6),
                if (zone.isActive)
                  TagChip(
                    label: tr('zone.deliveryMinutes',
                        vars: {'minutes': trNum(zone.etaMinutes)}),
                    icon: Icons.timer_rounded,
                    bg: const Color(0xFFEAF1FF),
                    fg: kBlue,
                    fontSize: 8.5,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                  )
                else
                  TagChip(
                    label: tr('zone.soon'),
                    icon: Icons.hourglass_top_rounded,
                    bg: Color(0xFFFFF4DC),
                    fg: Color(0xFFB87700),
                    fontSize: 8.5,
                    padding: EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8),
          if (zone.isActive)
            selected
                ? TagChip(
                    label: tr('zone.yourZone'),
                    bg: Color(0xFFE7FBF3),
                    fg: kMint,
                    fontSize: 9,
                  )
                : SoftButton(
                    label: tr('zone.pick'),
                    height: 38,
                    onTap: onSelect,
                  )
          else
            voted
                ? TagChip(
                    label: tr('zone.voted'),
                    icon: Icons.check_circle_rounded,
                    bg: Color(0xFFE7FBF3),
                    fg: kMint,
                    fontSize: 8.5,
                  )
                : SoftButton(
                    label: tr('zone.vote'),
                    icon: Icons.thumb_up_alt_rounded,
                    height: 38,
                    onTap: onVote,
                  ),
        ],
      ),
    );
  }
}
