import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../widgets/logout_sheet.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/config.dart';
import '../core/payment_copy.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/member_code.dart';
import '../core/legal_text.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../services/biometric_service.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';
import 'notifications_page.dart';
import 'ask_osman_page.dart';
import 'invoices_page.dart';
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

    return Scaffold(
      backgroundColor: _cBg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header(context, state)),
            // The language sits at the top, one tap from the tab itself, and
            // nowhere else: the owner asked for one place for it.
            SliverToBoxAdapter(
              child: _card(
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: _row(
                  icon: Icons.translate_rounded,
                  title: tr('lang.title'),
                  subtitle: LanguageController.instance.lang.label,
                  onTap: () => pickLanguage(context),
                ),
              ),
            ),
            if (profile == null)
              SliverToBoxAdapter(child: _guestCard(context, state))
            else ...[
              SliverToBoxAdapter(child: _accountCard(context, state)),
              SliverToBoxAdapter(child: _memberCard(context, state)),
              SliverToBoxAdapter(child: _tilesCard(context, state)),
              SliverToBoxAdapter(child: _biometricCard(context, state)),
              SliverToBoxAdapter(
                child: _sectionTitle(tr('account.security')),
              ),
              SliverToBoxAdapter(
                child: _card(
                  margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: Column(
                    children: [
                      _row(
                        icon: Icons.lock_rounded,
                        title: tr('account.changePin'),
                        subtitle: tr('account.changePinSub'),
                        onTap: () => _changePin(context, state),
                      ),
                      const _RowDivider(),
                      _row(
                        icon: Icons.shield_rounded,
                        title: tr('account.twoStepTitle'),
                        subtitle: PaymentCopy.accountRow,
                        onTap: () => _paymentProtection(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: _card(
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: _row(
                  icon: Icons.receipt_long_rounded,
                  title: tr('account.invoices'),
                  subtitle: tr('account.invoicesSub'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const InvoicesPage(),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _sectionTitle(tr('account.help'))),
            SliverToBoxAdapter(
              child: _card(
                margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Column(
                  children: [
                    // In-app support: complaints and questions never leave the
                    // app for WhatsApp.
                    _row(
                      icon: Icons.auto_awesome_rounded,
                      title: tr('account.askOthman'),
                      subtitle: tr('account.askOthmanSub'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AskOsmanPage(),
                        ),
                      ),
                    ),
                    const _RowDivider(),
                    _row(
                      icon: Icons.support_agent_rounded,
                      title: tr('account.supportTitle'),
                      subtitle: tr('account.supportSub'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AskOsmanPage(),
                        ),
                      ),
                    ),
                    if (AppConfig.supportPhone != '01000000000') ...[
                      const _RowDivider(),
                      _row(
                        icon: Icons.call_rounded,
                        title: tr('account.callUs'),
                        subtitle: AppConfig.supportPhone,
                        onTap: () {
                          Clipboard.setData(
                            const ClipboardData(text: AppConfig.supportPhone),
                          );
                          _toast(context, tr('account.phoneCopied'));
                        },
                      ),
                    ],
                    const _RowDivider(),
                    FutureBuilder<String>(
                      future: _appVersion,
                      builder: (context, snap) => _row(
                        icon: Icons.info_outline_rounded,
                        title: tr('account.about'),
                        // The version in Latin digits, exactly as it is
                        // written on the store listing.
                        subtitle: snap.hasData
                            ? '${tr('account.version', vars: {
                                    'version': snap.data!
                                  })} • ${tr('shop.name')}'
                            : tr('shop.name'),
                        onTap: () => showAboutSheet(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (profile != null) ...[
              SliverToBoxAdapter(child: _deleteCard(context, state)),
              SliverToBoxAdapter(child: _logoutCard(context, state)),
            ],
            SliverToBoxAdapter(
              child: SizedBox(height: shellBottomRoom(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, AppState state) {
    final profile = state.profile;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('account.title'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: _cInk,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  tr('account.subtitle'),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: _cMuted,
                  ),
                ),
              ],
            ),
          ),
          if (profile != null)
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsPage(),
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: _cCardShadow,
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      size: 19,
                      color: Color(0xFF41506E),
                    ),
                  ),
                  if (state.unreadNotifications > 0)
                    Positioned(
                      top: -3,
                      left: -3,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: _cRed,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          trNum(state.unreadNotifications),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _guestCard(BuildContext context, AppState state) {
    return _card(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _iconTile(Icons.person_outline_rounded),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('account.guest'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: _cInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr('account.guestSub'),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: _cMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _blueButton(
              label: tr('account.signInOrCreate'),
              onTap: state.requireAuth,
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountCard(BuildContext context, AppState state) {
    final profile = state.profile;
    return _card(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _pickAvatar(context, state),
                        child: CustomerAvatar(
                          avatarId: profile?.avatarId ?? 1,
                          size: 56,
                        ),
                      ),
                      const SizedBox(width: 10),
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
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w900,
                                      color: _cInk,
                                    ),
                                  ),
                                ),
                                if (profile?.whatsappVerified == true) ...[
                                  const SizedBox(width: 5),
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 15,
                                    color: _cBlue,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              profile == null ? '' : maskPhone(profile.phone),
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: _cMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _pickAvatar(context, state),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: _cBlueSoft,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.edit_rounded,
                            size: 14, color: _cBlue),
                        const SizedBox(width: 5),
                        Text(
                          tr('account.edit'),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: _cBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Container(
              height: 1,
              color: _cLine,
              margin: const EdgeInsets.only(top: 12, bottom: 4),
            ),
            Row(
              children: [
                _statCell(trNum(state.orders.length),
                    tr('account.ordersWord')),
                const _StatDivider(),
                _statCell(
                  !AppConfig.isDemo && !state.serverPointsVerified
                      ? '—'
                      : trNum(profile?.points ?? 0),
                  tr('account.pointsWord'),
                ),
                const _StatDivider(),
                _statCell(money(state.totalSaved), tr('account.savedWord')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The member code, the same widget in the card and in the enlarged dialog.
  /// عثمان sits in the middle on a white tile with rounded corners; the code is
  /// built at level H (it can lose a third of itself and still read), so the
  /// covered middle does not cost the scan.
  Widget _memberQr(String data, double size) {
    if (data.isEmpty) {
      // No usable number on the profile: a code that cannot be read is worse
      // than a tile that says the card is not ready yet.
      return SizedBox(
        width: size,
        height: size,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.18),
          ),
          child: Icon(Icons.qr_code_2_rounded,
              size: size * 0.42, color: _cMuted),
        ),
      );
    }
    // A code with nothing white around it does not read: the quiet zone is
    // part of the code. 12% of the side on every edge is the four modules a
    // scanner needs, so the white border is drawn inside the widget itself and
    // the mascot is sized against the code that is left.
    final quiet = size * 0.12;
    final code = size - quiet * 2;
    final tile = code * 0.22;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          QrImageView(
            data: data,
            size: size,
            padding: EdgeInsets.all(quiet),
            backgroundColor: Colors.white,
            errorCorrectionLevel: QrErrorCorrectLevel.H,
          ),
          Container(
            width: tile,
            height: tile,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(tile * 0.18),
            ),
            child: Image.asset(
              'assets/demo/mascot.png',
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ],
      ),
    );
  }

  Widget _memberCard(BuildContext context, AppState state) {
    // The card carries the number in the one shape every shop phone can read,
    // and carries nothing when the profile has no usable number.
    final data = memberQrPayload(state.profile?.phone);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => Dialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(tr('account.membershipShort'),
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: _cInk)),
                const SizedBox(height: 14),
                _memberQr(data, 230),
                const SizedBox(height: 10),
                Text(state.profile?.name ?? '',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: _cInk)),
                const SizedBox(height: 4),
                Text(
                    data.isEmpty
                        ? 'ضيف رقم موبايلك في حسابك، وبعدها الكارت ده يشتغل في '
                            'المحل.'
                        : tr('account.membershipHint'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: _cMuted)),
              ]),
            ),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: _cBlue,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x382F6BFF),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('account.membershipCard'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr('account.points',
                          vars: {'points': trNum(state.profile?.points ?? 0)}),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xD9FFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: _memberQr(data, 100),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tilesCard(BuildContext context, AppState state) {
    final favorites = state.products
        .where((product) => state.favorites.contains(product.id))
        .toList();
    return _card(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      // IntrinsicHeight so the two hairlines run the full height of the tallest
      // cell instead of asking for an infinite one.
      child: IntrinsicHeight(
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _tile(
            icon: Icons.location_on_outlined,
            title: tr('account.addresses'),
            subtitle: '${state.address.label} • ${state.zoneName}',
            onTap: () => _editAddress(context, state),
          ),
          const _StatDivider(stretch: true),
          _tile(
            icon: Icons.favorite_border_rounded,
            title: tr('account.favourites'),
            subtitle: favorites.isEmpty
                ? tr('account.noFavourites')
                : tr('account.productsCount',
                    vars: {'count': trNum(favorites.length)}),
            onTap: () => _favorites(context, state, favorites),
          ),
          const _StatDivider(stretch: true),
          _tile(
            icon: Icons.map_outlined,
            title: tr('account.myZone'),
            subtitle: state.zoneName,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ZonePage()),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _biometricCard(BuildContext context, AppState state) {
    final on = state.profile?.biometricsEnabled == true;
    return _card(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        child: Column(
          children: [
            Row(
              children: [
                _iconTile(Icons.fingerprint_rounded),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('account.fingerprintLock'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: _cInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        on
                            ? tr('account.fingerprintOn')
                            : tr('account.fingerprintOff'),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: _cMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: _cBlueSoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    on
                        ? tr('account.biometricsOn')
                        : tr('account.biometricsOff'),
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: _cBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            _blueButton(
              label: on
                  ? tr('account.biometricsLock')
                  : tr('account.biometricsEnable'),
              onTap: () => _toggleBiometrics(context, state, !on),
            ),
          ],
        ),
      ),
    );
  }

  Widget _deleteCard(BuildContext context, AppState state) {
    return _card(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: _row(
        icon: Icons.delete_outline_rounded,
        iconColor: _cRed,
        iconBg: _cRedSoft,
        title: tr('account.deleteAccount'),
        titleColor: _cRed,
        onTap: () => _deleteAccount(context, state),
      ),
    );
  }

  Widget _logoutCard(BuildContext context, AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: GestureDetector(
        onTap: () => _logout(context, state),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF6C9CB), width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout_rounded, size: 18, color: _cRed),
              const SizedBox(width: 8),
              Text(
                tr('account.logout'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: _cRed,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context, AppState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(tr('account.deleteAccount'),
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w900, color: _cInk)),
        content: Text(
          tr('account.deleteAccountBody'),
          style: const TextStyle(fontSize: 12.5, height: 1.7, color: _cMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr('account.cancel'),
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _cMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr('account.deleteAccountConfirm'),
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: _cRed)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final failure = await state.deleteAccount();
    if (failure != null && context.mounted) _toast(context, failure);
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: _cSection,
        ),
      ),
    );
  }
}

// ─────────────────────────────  Pieces of the screen  ─────────────────────────

const Color _cBg = Color(0xFFF4F7FD);
const Color _cBlue = Color(0xFF2F6BFF);
const Color _cBlueSoft = Color(0xFFEAF1FF);
const Color _cInk = Color(0xFF10203F);
const Color _cMuted = Color(0xFF8A97B2);
const Color _cRed = Color(0xFFE5484D);
const Color _cRedSoft = Color(0xFFFEECEC);
const Color _cLine = Color(0xFFEEF2FA);
const Color _cChevron = Color(0xFFC3CBDD);
const Color _cSection = Color(0xFF5A6B8C);
const List<BoxShadow> _cCardShadow = [
  BoxShadow(color: Color(0x0F10203F), blurRadius: 18, offset: Offset(0, 6)),
];

/// One white card: radius 20, the same soft shadow, nothing else.
Widget _card({
  required Widget child,
  EdgeInsetsGeometry margin = EdgeInsets.zero,
}) =>
    Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _cCardShadow,
      ),
      child: child,
    );

Widget _iconTile(IconData icon, {Color color = _cBlue, Color bg = _cBlueSoft}) =>
    Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: color),
    );

/// The chevron on the left of every row, exactly the one in the mock-up.
Widget _chevron() =>
    const Icon(Icons.chevron_left_rounded, size: 19, color: _cChevron);

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        color: _cLine,
        margin: const EdgeInsets.symmetric(horizontal: 16),
      );
}

Widget _row({
  required IconData icon,
  required String title,
  String? subtitle,
  VoidCallback? onTap,
  Color? iconColor,
  Color? iconBg,
  Color? titleColor,
}) =>
    GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            _iconTile(icon,
                color: iconColor ?? _cBlue, bg: iconBg ?? _cBlueSoft),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: titleColor ?? _cInk,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: _cMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _chevron(),
          ],
        ),
      ),
    );

Widget _statCell(String value, String label) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: _cInk,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: _cMuted,
              ),
            ),
          ],
        ),
      ),
    );

class _StatDivider extends StatelessWidget {
  const _StatDivider({this.stretch = false});

  final bool stretch;

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: stretch ? null : 34,
        color: _cLine,
      );
}

Widget _tile({
  required IconData icon,
  required String title,
  required String subtitle,
  required VoidCallback onTap,
}) =>
    Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            children: [
              _iconTile(icon),
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: _cInk,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: _cMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );

Widget _blueButton({required String label, required VoidCallback onTap}) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _cBlue,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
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

/// The customer picks one of the six ready pictures. The pick is saved the
/// moment it is tapped and the sheet closes itself: there is nothing to
/// confirm and nothing to upload.
Future<void> _pickAvatar(BuildContext context, AppState state) async {
  await showAppSheet<void>(
    context,
    (ctx) => _AvatarSheet(
      selected: state.profile?.avatarId ?? 1,
      onPick: (id) {
        Navigator.pop(ctx);
        state.setAvatarId(id);
      },
      onEditName: () {
        Navigator.pop(ctx);
        _editProfile(context, state);
      },
    ),
  );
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
                      ? tr('account.version', vars: {'version': snap.data!})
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


/// The six ready pictures in one small sheet. Tapping one saves it and closes
/// the sheet; the name is one tap away underneath, because «تعديل» now opens
/// this sheet instead of the name dialog.
class _AvatarSheet extends StatelessWidget {
  const _AvatarSheet({
    required this.selected,
    required this.onPick,
    required this.onEditName,
  });

  final int selected;
  final ValueChanged<int> onPick;
  final VoidCallback onEditName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE3E9F4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            tr('account.avatarTitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: _cInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tr('account.avatarHint'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: _cMuted),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var id = 1; id <= CustomerAvatar.assets.length; id++)
                GestureDetector(
                  onTap: () => onPick(id),
                  child: CustomerAvatar(
                    avatarId: id,
                    size: 42,
                    selected: id == selected,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: onEditName,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: _cBlueSoft,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.edit_rounded, size: 15, color: _cBlue),
                  const SizedBox(width: 6),
                  Text(
                    tr('account.editName'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: _cBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
