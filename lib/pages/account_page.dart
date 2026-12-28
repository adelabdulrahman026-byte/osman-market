import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../widgets/logout_sheet.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/config.dart';
import '../core/payment_copy.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/legal_text.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../services/biometric_service.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';
import 'notifications_page.dart';
import '../services/full_screen_intent.dart';
import 'ask_osman_page.dart';
import 'legal_page.dart';
import 'zone_page.dart';

/// Real app version from the platform package info (falls back to a const in
/// tests and previews where no platform channel exists).
final Future<String> _appVersion = PackageInfo.fromPlatform()
    .then((info) => info.version)
    .catchError((_) => '1.5.140');

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final profile = state.profile;
    final firstName = profile?.firstName ?? '';

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: AppPageHeader(
                title: tr('account.title'),
                subtitle: tr('account.subtitle'),
                showBack: false,
                actions: profile == null
                    ? const <Widget>[]
                    : [
                        CircleIconButton(
                          icon: Icons.notifications_none_rounded,
                          badgeCount: state.unreadNotifications,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const NotificationsPage(),
                            ),
                          ),
                        ),
                      ],
              ),
            ),
            // The language sits at the top, one tap from the tab itself. A
            // phone that opened in the wrong language must not need a hunt:
            // this is the first thing a customer looks for.
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: SheetActionTile(
                    icon: Icons.translate_rounded,
                    color: kBlue,
                    title: tr('lang.title'),
                    subtitle: LanguageController.instance.lang.label,
                    onTap: () => pickLanguage(context),
                  ),
                ),
              ),
            ),
            // The ringing screen needs one switch from the phone, and it is
            // off until the customer turns it on. It is shown here, honestly,
            // instead of failing silently the night the shop is waiting.
            SliverToBoxAdapter(child: _fullScreenCard(context)),
            // One state only: a signed-in customer sees the profile card, a
            // guest sees the sign-in card. Never both.
            if (state.profile == null)
              SliverToBoxAdapter(child: _guestCard(context, state))
            else
              SliverToBoxAdapter(
                  child: _profileCard(context, state, firstName)),
            if (profile != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: _quickGrid(context, state),
                ),
              ),
            if (profile != null)
              SliverToBoxAdapter(child: _biometricCard(context, state)),
            if (profile != null)
              SliverToBoxAdapter(
                child: _sectionHeader(tr('account.security'), '🔐'),
              ),
            if (profile != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        SheetActionTile(
                          icon: Icons.password_rounded,
                          color: kViolet,
                          title: tr('account.changePin'),
                          subtitle: tr('account.changePinSub'),
                          onTap: () => _changePin(context, state),
                        ),
                        const SoftDivider(),
                        SheetActionTile(
                          icon: Icons.shield_rounded,
                          color: kMint,
                          title: tr('account.twoStepTitle'),
                          subtitle: PaymentCopy.accountRow,
                          onTap: () => _paymentProtection(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _sectionHeader(tr('account.help'), '🎧')),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  child: Column(
                    children: [
                      // In-app support: complaints and questions never leave
                      // the app for WhatsApp.
                      SheetActionTile(
                        icon: Icons.auto_awesome_rounded,
                        color: const Color(0xFF7A5CFF),
                        title: tr('account.askOthman'),
                        subtitle: tr('account.askOthmanSub'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AskOsmanPage(),
                          ),
                        ),
                      ),
                      const SoftDivider(),
                      SheetActionTile(
                        icon: Icons.support_agent_rounded,
                        color: kBlue,
                        title: tr('account.supportTitle'),
                        subtitle: tr('account.supportSub'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AskOsmanPage(),
                          ),
                        ),
                      ),
                      const SoftDivider(),
                      if (AppConfig.supportPhone != '01000000000') ...[
                        SheetActionTile(
                          icon: Icons.call_rounded,
                          color: kBlue,
                          title: tr('account.callUs'),
                          subtitle: AppConfig.supportPhone,
                          onTap: () {
                            Clipboard.setData(
                              const ClipboardData(
                                text: AppConfig.supportPhone,
                              ),
                            );
                            _toast(context, tr('account.phoneCopied'));
                          },
                        ),
                        const SoftDivider(),
                      ],
                      SheetActionTile(
                        icon: Icons.translate_rounded,
                        color: kBlue,
                        title: tr('lang.title'),
                        subtitle: LanguageController.instance.lang.label,
                        onTap: () {
                          Navigator.pop(context);
                          pickLanguage(context);
                        },
                      ),
                      const SoftDivider(),
                      FutureBuilder<String>(
                        future: _appVersion,
                        builder: (context, snap) => SheetActionTile(
                          icon: Icons.info_outline_rounded,
                          color: kMuted,
                          title: tr('account.about'),
                          subtitle: snap.hasData
                              ? '${tr('account.version', vars: {
                                      'version': trNum(snap.data!)
                                    })} • ${tr('shop.name')}'
                              : tr('shop.name'),
                          onTap: () => showAboutSheet(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (profile != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: SoftButton(
                    label: tr('account.logout'),
                    icon: Icons.logout_rounded,
                    color: kRose,
                    expand: true,
                    height: 50,
                    onTap: () => _logout(context, state),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(height: shellBottomRoom(context)),
            ),
          ],
        ),
      ),
    );
  }

  /// What a guest sees where the profile card would be: the app is usable
  /// without an account, and this says what an account adds.

  /// «إذن الشاشة الكاملة»: on or off, and one button to the switch.
  Widget _fullScreenCard(BuildContext context) => const _FullScreenCard();

  Widget _guestCard(BuildContext context, AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: AppCard(
        padding: const EdgeInsets.all(18),
        gradient: kHeroGradient,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(Icons.person_outline_rounded,
                      color: Colors.white, size: 26),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('account.guest'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        tr('account.guestSub'),
                        style:
                            TextStyle(color: Color(0xCCFFFFFF), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 14),
            SoftButton(
              label: tr('account.signInOrCreate'),
              icon: Icons.login_rounded,
              color: Colors.white,
              expand: true,
              onTap: state.requireAuth,
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileCard(BuildContext context, AppState state, String firstName) {
    final profile = state.profile;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: AppCard(
        padding: const EdgeInsets.all(18),
        gradient: kHeroGradient,
        child: Column(
          children: [
            Row(
              children: [
                _ProfilePhoto(
                  name: firstName,
                  photoBase64: profile?.photoBase64,
                  photoUrl: profile?.avatarUrl,
                  onTap: () => _pickProfilePhoto(context, state),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              profile?.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            color: kSky,
                            size: 16,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        profile == null ? '' : maskPhone(profile.phone),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .75),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: .5,
                        ),
                      ),
                      if (profile?.whatsappVerified == true) ...[
                        SizedBox(height: 6),
                        TagChip(
                          label: tr('account.verifiedWhatsapp'),
                          icon: Icons.chat_rounded,
                          bg: Colors.white.withValues(alpha: .16),
                          fg: Colors.white,
                          fontSize: 8.5,
                        ),
                      ],
                    ],
                  ),
                ),
                SoftButton(
                  label: tr('account.edit'),
                  icon: Icons.edit_rounded,
                  color: kSky,
                  height: 34,
                  onTap: () => _editProfile(context, state),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: .16),
            ),
            SizedBox(height: 14),
            Row(
              children: [
                _ProfileStat(
                  value: trNum(state.orders.length),
                  label: tr('account.ordersWord'),
                ),
                _StatDivider(),
                _ProfileStat(
                  value: !AppConfig.isDemo && !state.serverPointsVerified
                      ? '—'
                      : trNum(profile?.points ?? 0),
                  label: tr('account.pointsWord'),
                ),
                _StatDivider(),
                _ProfileStat(
                  value: money(state.totalSaved),
                  label: tr('account.savedWord'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickGrid(BuildContext context, AppState state) {
    final favorites = state.products
        .where((product) => state.favorites.contains(product.id))
        .toList();
    return Column(children: [
      _memberCard(context, state),
      const SizedBox(height: 10),
      _quickRow(context, state, favorites),
    ]);
  }

  Widget _memberCard(BuildContext context, AppState state) {
    final profile = state.profile;
    final phone = profile?.phone ?? '';
    final data = 'OTHMAN-MEMBER:$phone';
    return GestureDetector(
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(tr('account.membershipShort'),
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: kBlueDeep)),
              SizedBox(height: 14),
              QrImageView(data: data, size: 230, backgroundColor: Colors.white),
              SizedBox(height: 10),
              Text(profile?.name ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text(tr('account.membershipHint'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: kInkSoft)),
            ]),
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF1F5EFF), Color(0xFF0B2F9E)]),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: QrImageView(data: data, size: 76, padding: EdgeInsets.zero),
          ),
          SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('account.membershipCard'),
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900)),
              SizedBox(height: 4),
              Text(
                  tr('account.points',
                      vars: {'points': trNum(profile?.points ?? 0)}),
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _quickRow(
      BuildContext context, AppState state, List<Product> favorites) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            emoji: '📍',
            title: tr('account.addresses'),
            subtitle: '${state.address.label} • ${state.zoneName}',
            colors: const [Color(0xFF6FD4FF), Color(0xFF1F5EFF)],
            onTap: () => _editAddress(context, state),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _QuickAction(
            emoji: '❤️',
            title: tr('account.favourites'),
            subtitle: favorites.isEmpty
                ? tr('account.noFavourites')
                : tr('account.productsCount',
                    vars: {'count': trNum(favorites.length)}),
            colors: const [Color(0xFFFF9CAE), Color(0xFFFF4D6D)],
            onTap: () => _favorites(context, state, favorites),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _QuickAction(
            emoji: '🗺️',
            title: tr('account.myZone'),
            subtitle: state.zoneName,
            colors: const [Color(0xFF63E6BE), Color(0xFF0FAF77)],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ZonePage()),
            ),
          ),
        ),
      ],
    );
  }

  /// The biometric card: one clear block instead of a settings row, so the
  /// customer can see at a glance whether the app is locked and flip it.
  Widget _biometricCard(BuildContext context, AppState state) {
    final on = state.profile?.biometricsEnabled == true;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF0A2168), Color(0xFF1F5EFF)],
          ),
          boxShadow: kShadowBlue,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .22),
                    ),
                  ),
                  child: Icon(
                    on ? Icons.fingerprint_rounded : Icons.fingerprint_outlined,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('account.fingerprintLock'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        on
                            ? tr('account.fingerprintOn')
                            : tr('account.fingerprintOff'),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .78),
                          fontSize: 11.5,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        on ? Icons.lock_rounded : Icons.lock_open_rounded,
                        color: on
                            ? const Color(0xFF7BF3C8)
                            : Colors.white.withValues(alpha: .85),
                        size: 15,
                      ),
                      SizedBox(width: 6),
                      Text(
                        on
                            ? tr('account.biometricsOn')
                            : tr('account.biometricsOff'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _toggleBiometrics(context, state, !on),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        on
                            ? tr('account.biometricsLock')
                            : tr('account.biometricsEnable'),
                        style: const TextStyle(
                          color: Color(0xFF0A2168),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String emoji) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────  Small widgets  ─────────────────────────────

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: .68),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      color: Colors.white.withValues(alpha: .18),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.onTap,
  });

  final String emoji;
  final String title;

  /// Drawn with the app icon font instead of an emoji character, so it renders
  /// the same on every phone.
  static IconData _iconFor(String emoji) {
    switch (emoji) {
      case '\u{1F4CD}':
        return Icons.location_on_rounded;
      case '\u2764\uFE0F':
        return Icons.favorite_rounded;
      case '\u{1F5FA}\uFE0F':
        return Icons.map_rounded;
      default:
        return Icons.circle_rounded;
    }
  }

  final String subtitle;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine),
          boxShadow: kShadowSoft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(_iconFor(emoji), color: Colors.white, size: 19),
            ),
            const SizedBox(height: 9),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: kInk,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 8.5, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────  Actions  ─────────────────────────────

Future<void> _toggleBiometrics(
  BuildContext context,
  AppState state,
  bool value,
) async {
  if (!value) {
    state.setBiometricsEnabled(false);
    _toast(context, tr('account.fingerprintLockedToast'));
    return;
  }
  final available = await BiometricService.instance.isAvailable();
  if (!context.mounted) return;
  if (!available) {
    _toast(context, tr('account.fingerprintUnavailable'));
    return;
  }
  final result = await BiometricService.instance.authenticate(
    reason: tr('account.fingerprintReason'),
  );
  if (!context.mounted) return;
  if (result == BiometricOutcome.success) {
    state.setBiometricsEnabled(true);
    _toast(context, tr('account.fingerprintOnToast'));
  } else {
    _toast(context, tr('account.fingerprintFailed'));
  }
}

Future<void> _changePin(BuildContext context, AppState state) async {
  final result = await showAppSheet<bool>(
    context,
    (ctx) => const _ChangePinSheet(),
  );
  if (result == true && context.mounted) {
    _toast(context, tr('account.pinChanged'));
  }
}

Future<void> _editProfile(BuildContext context, AppState state) async {
  final controller = TextEditingController(
    text: state.profile?.name ?? '',
  );
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(tr('account.editName')),
      content: TextField(
        controller: controller,
        autofocus: true,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          hintText: tr('account.yourName'),
          prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(tr('account.cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
          child: Text(tr('account.save')),
        ),
      ],
    ),
  );
  controller.dispose();
  if (result == null || result.length < 3) return;
  state.updateProfile(name: result);
  if (context.mounted) _toast(context, tr('account.nameUpdated'));
}

/// Lets the customer set his own picture. The picture is scaled down on the
/// way in, kept with his profile, and shown wherever the avatar is drawn.
Future<void> _pickProfilePhoto(BuildContext context, AppState state) async {
  final picker = ImagePicker();
  final XFile? picked;
  try {
    picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 480,
      maxHeight: 480,
      imageQuality: 72,
    );
  } catch (error) {
    if (context.mounted) {
      _toast(context, tr('account.photosFailed'));
    }
    return;
  }
  if (picked == null) return;
  final bytes = await picked.readAsBytes();
  if (bytes.isEmpty) return;
  state.updateProfile(photoBase64: base64Encode(bytes));
  // Put it on the account as well, so it is still there after a reinstall.
  await state.uploadProfilePhoto(bytes);
  if (context.mounted) _toast(context, tr('account.photoUpdated'));
}

Future<void> _editAddress(BuildContext context, AppState state) async {
  final result = await showAppSheet<Address>(
    context,
    (ctx) => _AddressSheet(
      address: state.address,
      zoneName: state.zoneName,
      // Real values from the customer's own account, never a constant.
      defaultReceiver: state.profile?.name ?? '',
      defaultPhone: state.profile?.phone ?? '',
    ),
  );
  if (result != null) {
    state.updateAddress(result);
    if (context.mounted) _toast(context, tr('account.addressUpdated'));
  }
}

Future<void> _favorites(
  BuildContext context,
  AppState state,
  List<Product> favorites,
) async {
  await showAppSheet<void>(
    context,
    (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(
              title: tr('account.favTitle'),
              subtitle: favorites.isEmpty
                  ? tr('account.favouritesEmpty')
                  : tr('account.favouritesCount',
                      vars: {'count': trNum(favorites.length)}),
              onClose: () => Navigator.pop(ctx),
            ),
            const SizedBox(height: 10),
            if (favorites.isEmpty)
              EmptyState(
                emoji: '❤️',
                title: tr('account.favEmpty'),
                body: tr('account.favEmptyBody'),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: favorites.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final product = favorites[index];
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: kBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: kLine),
                      ),
                      child: Row(
                        children: [
                          ProductArt(
                            product: product,
                            size: 50,
                            radius: 14,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: kInk,
                                  ),
                                ),
                                Text(
                                  money(product.price),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: kBlue,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CircleIconButton(
                            icon: Icons.add_rounded,
                            size: 34,
                            background: kBlue,
                            foreground: Colors.white,
                            shadow: false,
                            onTap: () {
                              state.increment(product);
                              Navigator.pop(ctx);
                              _toast(
                                  context,
                                  tr('account.addedToCart',
                                      vars: {'name': product.displayName}));
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _paymentProtection(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          const Icon(Icons.shield_rounded, color: kMint, size: 22),
          const SizedBox(width: 8),
          Text(tr('account.payProtection')),
        ],
      ),
      content: Text(
        tr('account.payProtectionBody', vars: {
          'charge': PaymentCopy.helpChargeLine,
          'merchant': PaymentCopy.helpMerchantLine,
          'refund': PaymentCopy.helpRefundLine,
        }),
        style: TextStyle(fontSize: 12, height: 1.8, color: kInkSoft),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(tr('common.ok')),
        ),
      ],
    ),
  );
}

/// The three languages, picked once and remembered. Changing it rebuilds the
/// whole app, because the language is above MaterialApp.
Future<void> pickLanguage(BuildContext context) {
  return showAppSheet<void>(
    context,
    (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: tr('lang.title'),
              subtitle: tr('lang.subtitle'),
              onClose: () => Navigator.pop(ctx),
            ),
            const SizedBox(height: 8),
            for (final lang in AppLang.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PressableScale(
                  onTap: () async {
                    Navigator.pop(ctx);
                    await LanguageController.instance.set(lang);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: LanguageController.instance.lang == lang
                          ? kBlue.withValues(alpha: .08)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: LanguageController.instance.lang == lang
                            ? kBlue.withValues(alpha: .35)
                            : kLine,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            lang.label,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: kBlueDeep,
                            ),
                          ),
                        ),
                        if (LanguageController.instance.lang == lang)
                          const Icon(Icons.check_circle_rounded,
                              color: kBlue, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAboutSheet(BuildContext context) {
  return showAppSheet<void>(
    context,
    (ctx) => SafeArea(
      // The sheet carries the registration details and the shop's pages under
      // the two documents, so it can grow past the screen: it scrolls instead
      // of squeezing its contents.
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FutureBuilder<String>(
                future: _appVersion,
                builder: (context, snap) => SheetHeader(
                  title: tr('shop.name'),
                  subtitle: snap.hasData
                      ? tr('account.version',
                          vars: {'version': trNum(snap.data!)})
                      : '',
                  onClose: () => Navigator.pop(ctx),
                ),
              ),
              // The shop as it is registered, as the owner gave it. A row with
              // no value is left out rather than shown with a blank beside it.
              if (businessFactsFor(LanguageController.instance.lang.index)
                  .isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
                  decoration: BoxDecoration(
                    color: kBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kLine),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final row in businessFactsFor(
                          LanguageController.instance.lang.index))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.key,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: kMuted,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                row.value,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  height: 1.5,
                                  fontWeight: FontWeight.w900,
                                  color: kInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const GradientIcon(
                emoji: '🛒',
                colors: [Color(0xFF6FC8FF), Color(0xFF1F5EFF)],
                size: 76,
                radius: 24,
                fontSize: 34,
              ),
              const SizedBox(height: 12),
              Text(
                tr('account.aboutTagline'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: kMuted, height: 1.7),
              ),
              SizedBox(height: 16),
              _AboutRow(
                icon: Icons.chat_rounded,
                title: tr('account.whatsappSignup'),
                body: tr('account.whatsappOtp'),
              ),
              _AboutRow(
                icon: Icons.shield_rounded,
                title: tr('account.twoStep'),
                body: PaymentCopy.accountRow,
              ),
              _AboutRow(
                icon: Icons.my_location_rounded,
                title: tr('account.zonesGps'),
                body: tr('account.zonesGpsBody'),
              ),
              _AboutRow(
                icon: Icons.notifications_active_rounded,
                title: tr('account.pushAll'),
                body: tr('account.pushAllBody'),
              ),
              SizedBox(height: 8),
              // The two documents that say what we do with the customer's money
              // and data. Their words live in lib/core/legal_text.dart, so
              // replacing them is a text change.
              SheetActionTile(
                icon: Icons.description_outlined,
                color: kBlue,
                title: tr('account.terms'),
                subtitle: tr('account.termsSub'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LegalPage(
                        doc: termsFor(legalLang()),
                        showShopLink: true,
                      ),
                    ),
                  );
                },
              ),
              const SoftDivider(),
              SheetActionTile(
                icon: Icons.lock_outline_rounded,
                color: kMuted,
                title: tr('account.privacy'),
                subtitle: tr('account.privacySub'),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LegalPage(doc: privacyFor(legalLang())),
                    ),
                  );
                },
              ),
              // The shop's own pages. The addresses live in
              // lib/core/legal_text.dart beside the terms, so a page is added or
              // removed in one place. Nothing here is shown until the owner sends
              // his links: an empty list draws no section at all.
              if (kShopSocialPages.isNotEmpty) ...[
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('account.socialTitle'),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          tr('account.socialBody'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                for (final page in kShopSocialPages)
                  SheetActionTile(
                    icon: _socialIcon(page.id),
                    color: kBlue,
                    title: page.label,
                    onTap: () => launchUrl(
                      Uri.parse(page.url),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// The icon for one official page, by the id it is stored under.
IconData _socialIcon(String id) {
  switch (id) {
    case 'facebook':
      return Icons.facebook_rounded;
    case 'instagram':
      return Icons.camera_alt_rounded;
    case 'tiktok':
      return Icons.music_note_rounded;
    case 'youtube':
      return Icons.play_circle_rounded;
    case 'whatsapp':
      return Icons.chat_rounded;
    default:
      return Icons.public_rounded;
  }
}

Future<void> _logout(BuildContext context, AppState state) async {
  final confirmed = await confirmLogout(context,
      title: tr('account.logoutTitle'), body: tr('account.logoutBody'));
  if (confirmed) await state.logout();
}

void _toast(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

// ─────────────────────────────  Sheets  ─────────────────────────────

class _ChangePinSheet extends StatefulWidget {
  const _ChangePinSheet();

  @override
  State<_ChangePinSheet> createState() => _ChangePinSheetState();
}

class _ChangePinSheetState extends State<_ChangePinSheet> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    final state = AppScope.of(context, listen: false);
    if (!AuthService.instance.verifyPin(
      _current.text,
      state.profile?.pinHash,
    )) {
      setState(() => _error = tr('account.pinWrongCurrent'));
      return;
    }
    final validation = validatePin(_next.text);
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }
    if (_next.text != _confirm.text) {
      setState(() => _error = tr('account.pinMismatch'));
      return;
    }
    state.savePin(_next.text);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: tr('account.pinChangeTitle'),
              subtitle: tr('account.pinChangeSub'),
              icon: Icons.password_rounded,
              onClose: () => Navigator.pop(context),
            ),
            const SizedBox(height: 16),
            _PinField(controller: _current, label: tr('account.pinCurrent')),
            const SizedBox(height: 10),
            _PinField(controller: _next, label: tr('account.pinNew')),
            const SizedBox(height: 10),
            _PinField(controller: _confirm, label: tr('account.pinConfirm')),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: kRose,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 18),
            PrimaryButton(
              label: tr('account.pinSave'),
              icon: Icons.check_rounded,
              onTap: _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _PinField extends StatelessWidget {
  const _PinField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      maxLength: 4,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],
      style: const TextStyle(
        fontSize: 18,
        letterSpacing: 10,
        fontWeight: FontWeight.w900,
      ),
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
      ),
    );
  }
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet({
    required this.address,
    required this.zoneName,
    this.defaultReceiver = '',
    this.defaultPhone = '',
  });

  final Address address;
  final String zoneName;

  /// The signed-in customer's own name and phone, used to fill an address that
  /// has none instead of leaving a placeholder in the order.
  final String defaultReceiver;
  final String defaultPhone;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  late final TextEditingController _receiver;
  late final TextEditingController _phone;
  late final TextEditingController _label;
  late final TextEditingController _details;

  /// What stopped the save, shown where the customer is looking.
  String? _error;

  @override
  void initState() {
    super.initState();
    // An address with no receiver (or the old placeholder) opens filled from
    // the customer's own profile, so the correction needs no retyping.
    _receiver = TextEditingController(
        text: widget.address.receiver.trim().isEmpty
            ? widget.defaultReceiver
            : widget.address.receiver);
    _phone = TextEditingController(
        text: isUsablePhone(widget.address.phone)
            ? widget.address.phone
            : widget.defaultPhone);
    _label = TextEditingController(text: widget.address.label);
    _details = TextEditingController(text: widget.address.details);
  }

  @override
  void dispose() {
    _receiver.dispose();
    _phone.dispose();
    _label.dispose();
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              title: tr('account.addrTitle'),
              subtitle: tr('account.addrZone', vars: {'z': widget.zoneName}),
              icon: Icons.location_on_rounded,
              onClose: () => Navigator.pop(context),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _receiver,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: tr('account.addrReceiver'),
                prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(11),
              ],
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: tr('account.addrPhone'),
                prefixIcon: Icon(Icons.phone_outlined, size: 19),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: tr('account.addrLabel'),
                prefixIcon: Icon(Icons.bookmark_border_rounded, size: 19),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _details,
              maxLines: 2,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: tr('account.addrDetails'),
                prefixIcon: Icon(Icons.location_on_outlined, size: 19),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 16, color: kRose),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: kRose,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            PrimaryButton(
              label: tr('account.addrSave'),
              icon: Icons.check_rounded,
              onTap: () {
                final problem = validateReceiverPhone(
                  receiver: _receiver.text,
                  phone: _phone.text,
                );
                if (problem != null) {
                  setState(() => _error = problem);
                  return;
                }
                Navigator.pop(
                  context,
                  Address(
                    label: _label.text.trim().isEmpty
                        ? tr('account.addrHome')
                        : _label.text.trim(),
                    details: _details.text.trim(),
                    zoneName: widget.address.zoneName,
                    receiver: _receiver.text.trim(),
                    phone: _phone.text.trim(),
                    lat: widget.address.lat,
                    lng: widget.address.lng,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: kBlue.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: kBlue, size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: kMuted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The customer's avatar with a small camera badge, so it is obvious it can be
/// tapped to change the picture.
class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({
    required this.name,
    required this.photoBase64,
    this.photoUrl,
    required this.onTap,
  });

  final String name;
  final String? photoBase64;
  final String? photoUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AvatarCircle(
            name: name,
            size: 56,
            photoBase64: photoBase64,
            photoUrl: photoUrl,
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: kBlue, width: 1.4),
              ),
              child: const Icon(Icons.photo_camera_rounded,
                  size: 11, color: kBlue),
            ),
          ),
        ],
      ),
    );
  }
}

/// The full-screen permission row: its own widget so it can re-read the state
/// after the customer comes back from the system settings.
class _FullScreenCard extends StatefulWidget {
  const _FullScreenCard();

  @override
  State<_FullScreenCard> createState() => _FullScreenCardState();
}

class _FullScreenCardState extends State<_FullScreenCard>
    with WidgetsBindingObserver {
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _read();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the system settings: read the switch again rather than
    // trusting what it was before.
    if (state == AppLifecycleState.resumed) _read();
  }

  Future<void> _read() async {
    final allowed = await FullScreenIntent.allowed();
    if (mounted) setState(() => _allowed = allowed);
  }

  @override
  Widget build(BuildContext context) {
    final allowed = _allowed;
    if (allowed == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(allowed ? Icons.fullscreen_rounded : Icons.fullscreen_exit_rounded,
                color: allowed ? kMint : kRose),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('إشعار الشاشة الكاملة',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(
                    allowed
                        ? 'مسموح — شاشة البديل هتظهر لوحدها'
                        : 'مش مسموح — الشاشة مش هتظهر لوحدها، بس الرنة هتشتغل',
                    style: const TextStyle(fontSize: 11, color: kInkSoft),
                  ),
                ],
              ),
            ),
            if (!allowed)
              TextButton(
                onPressed: () async {
                  await FullScreenIntent.openSettings();
                  await _read();
                },
                child: const Text('فعّلها'),
              ),
          ],
        ),
      ),
    );
  }
}

