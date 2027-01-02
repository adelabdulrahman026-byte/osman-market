import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'delivery_bottom_bar.dart';
import 'state.dart';
import 'delivery_documents_page.dart';
import 'delivery_invoice.dart';
import 'driver_papers_banner.dart';
import 'driver_score_card.dart';

/// Panel 10 on the approved board: the captain's own page.
///
/// The three papers carry their own countdown, because a licence that ran out
/// is the thing that stops him working, and «منتهي من 3 أيام» has to come from
/// a date rather than from someone remembering to change a label.
class DeliveryAccountPage extends StatelessWidget {
  const DeliveryAccountPage({
    super.key,
    this.name = '',
    this.phone = '',
    this.photo,
    this.vehicleName = '',
    this.plate = '',
    this.licenceExpiry,
    this.motoLicenceExpiry,
    this.insuranceExpiry,
    this.score,
    this.branchName = '',
    this.branchAddress = '',
    this.version = '',
    this.now,
    this.onCallSupport,
    this.onLogout,
    this.onTrips,
    this.onEarnings,
  });

  /// His own name and number. Both are only the preview's fallback: the page
  /// draws them from DeliveryState when it has them, because this is the one
  /// screen where the shop's name and the shop's number must never appear as
  /// if they were his.
  final String name;
  final String phone;
  final Widget? photo;
  final String vehicleName;
  final String plate;
  final DateTime? licenceExpiry;
  final DateTime? motoLicenceExpiry;
  final DateTime? insuranceExpiry;
  final DriverScore? score;
  final String branchName;
  final String branchAddress;
  final String version;
  final DateTime? now;

  final VoidCallback? onCallSupport;
  final VoidCallback? onLogout;
  final VoidCallback? onTrips;
  final VoidCallback? onEarnings;

  /// His own name, from his own profile row when the app has it, and from the
  /// parameter when it does not (a render with fixtures).
  String get _ownName {
    final mine = DeliveryState.instance.driverName.trim();
    return mine.isNotEmpty ? mine : name.trim();
  }

  /// His own number, never the shop's support line: that one has its own button
  /// further down the page, and printing it here made the merchant's number
  /// look like the captain's.
  /// The three papers, from his own profile when the page was not handed them.
  /// An unknown date stays null, which the rows draw as «مش مسجل» rather than
  /// as a valid paper.
  DateTime? get _licence =>
      licenceExpiry ?? DeliveryState.instance.licenceExpiry;

  DateTime? get _motoLicence =>
      motoLicenceExpiry ?? DeliveryState.instance.motoLicenceExpiry;

  DateTime? get _insurance =>
      insuranceExpiry ?? DeliveryState.instance.insuranceExpiry;

  String get _ownPhone {
    final mine = DeliveryState.instance.driverPhone.trim();
    return mine.isNotEmpty ? mine : phone.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 18),
            children: [
              _header(context),
              Transform.translate(
                offset: const Offset(0, -26),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(children: [
                    _vehicleCard(),
                    const SizedBox(height: 12),
                    // Live state, not the value captured when the tab was
                    // tapped: a score the server has since changed must show
                    // without a restart.
                    ListenableBuilder(
                      listenable: DeliveryState.instance,
                      builder: (context, _) {
                        final live = DeliveryState.instance.score ?? score;
                        return Column(children: [
                          DriverScoreCard(
                              score: live,
                              unavailableReason:
                                  DeliveryState.instance.scoreError),
                          const SizedBox(height: 12),
                          BatchBonusCard(score: live),
                          const SizedBox(height: 12),
                        ]);
                      },
                    ),
                    DriverPapersBanner(
                      licenceExpiry: _licence,
                      motoLicenceExpiry: _motoLicence,
                      insuranceExpiry: _insurance,
                      now: now,
                      onCall: onCallSupport,
                    ),
                    _papersCard(),
                    const SizedBox(height: 12),
                    _documentsCard(context),
                    _invoicesCard(context),
                    const SizedBox(height: 12),
                    _branchCard(),
                    const SizedBox(height: 12),
                    _logoutCard(context),
                    const SizedBox(height: 14),
                    if (version.isNotEmpty)
                      Text('اوثمان ماركت • نسخة $version',
                          style: const TextStyle(
                              color: kMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                  ]),
                ),
              ),
            ],
          ),
        ),
        _bottomBar(context),
      ]),
    );
  }

  Widget _header(BuildContext context) => SizedBox(
        height: 236,
        child: Stack(fit: StackFit.expand, children: [
          photo ??
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFF1B2A4A), Color(0xFF0B1220)],
                  ),
                ),
              ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0B1220).withValues(alpha: .55),
                  const Color(0xFF0B1220).withValues(alpha: .15),
                  const Color(0xFF0B1220).withValues(alpha: .75),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 46),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('حسابي',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Text(_ownName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800)),
                  if (_ownPhone.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(_ownPhone,
                          style: const TextStyle(
                              color: Color(0xFFC7D0E0),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: .5)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ]),
      );

  Widget _card(List<Widget> children) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0F101828), blurRadius: 18, offset: Offset(0, 8))
          ],
        ),
        child: Column(children: children),
      );

  /// His bike. Every part of it can be missing, and a missing part says so
  /// rather than drawing an empty box where the plate should be.
  Widget _vehicleCard() {
    final hasPlate = plate.trim().isNotEmpty;
    final hasModel = vehicleName.trim().isNotEmpty;
    return _card([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Row(children: [
          if (hasPlate)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                  border: Border.all(color: kLine, width: 1.4),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(plate,
                  style: const TextStyle(
                      color: kInk,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1)),
            ),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('الموتوسيكل',
                style: TextStyle(
                    color: kInk, fontSize: 15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(
                hasModel
                    ? vehicleName
                    : (hasPlate
                        ? 'مفيش موديل متسجل للوحة دي لسه'
                        : 'مفيش موتوسيكل متسجل على حسابك لسه'),
                style: const TextStyle(
                    color: kMuted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600)),
          ]),
        ]),
      ),
    ]);
  }

  Widget _papersCard() => _card([
        _paperRow('رخصة القيادة', _licence),
        const Divider(height: 1, color: kLine, indent: 16, endIndent: 16),
        _paperRow('رخصة الموتوسيكل', _motoLicence),
        const Divider(height: 1, color: kLine, indent: 16, endIndent: 16),
        _paperRow('التأمين', _insurance),
      ]);

  Widget _paperRow(String label, DateTime? expiry) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(children: [
          _expiryChip(expiry),
          const Spacer(),
          Text(label,
              style: const TextStyle(
                  color: kInk, fontSize: 14.5, fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _expiryChip(DateTime? expiry) {
    if (expiry == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
            color: const Color(0xFFF1F4FA),
            borderRadius: BorderRadius.circular(20)),
        child: const Text('مش مسجل',
            style: TextStyle(
                color: kMuted, fontSize: 12, fontWeight: FontWeight.w700)),
      );
    }
    final today = now ?? DateTime.now();
    final days = DateTime(expiry.year, expiry.month, expiry.day)
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    late Color bg;
    late Color fg;
    late String text;
    if (days < 0) {
      bg = const Color(0xFFFCE3E1);
      fg = const Color(0xFFB3352B);
      text = days == -1 ? 'منتهي من يوم' : 'منتهي من ${-days} أيام';
    } else if (days == 0) {
      bg = const Color(0xFFFCE3E1);
      fg = const Color(0xFFB3352B);
      text = 'بينتهي النهاردة';
    } else if (days <= 30) {
      bg = const Color(0xFFFCF0DA);
      fg = const Color(0xFF8A5A12);
      text = days == 1
          ? 'فاضل يوم'
          : days == 2
              ? 'فاضل يومين'
              : 'فاضل $days يوم';
    } else {
      bg = const Color(0xFFDDF4E8);
      fg = const Color(0xFF0B6B4F);
      final months = (days / 30).floor();
      text = months <= 1 ? 'فاضل شهر' : 'فاضل $months شهور';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(text,
          style:
              TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }

  Widget _branchCard() => _card([
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(children: [
            const SizedBox(width: 44),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('الفرع اللي بتشتغل منه',
                  style: TextStyle(
                      color: kInk,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                  branchName.trim().isNotEmpty
                      ? branchName
                      : 'مفيش فرع متسجل عليك لسه',
                  style: const TextStyle(
                      color: kMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600)),
              if (branchAddress.isNotEmpty)
                Text(branchAddress,
                    style: const TextStyle(
                        color: kMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
            ]),
          ]),
        ),
        // No number, no button: a support button that dials nothing is worse
        // than no support button at all.
        if (onCallSupport != null) ...[
          const Divider(height: 1, color: kLine, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(children: [
              Material(
                color: const Color(0xFFEAF1FF),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onCallSupport,
                  child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(Icons.call_outlined, color: kBlue, size: 21)),
                ),
              ),
              const Spacer(),
              const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('لو حصلت مشكلة',
                        style: TextStyle(
                            color: kInk,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 2),
                    Text('كلم الدعم، متاح 24 ساعة',
                        style: TextStyle(
                            color: kMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600)),
                  ]),
            ]),
          ),
        ],
      ]);

  /// The way in to the papers themselves. Always drawn: even with nothing
  /// uploaded, that screen is where he uploads, so it always has something to
  /// do rather than being a row that opens an empty page.
  Widget _documentsCard(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DeliveryDocumentsPage())),
        child: _card([
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(children: [
              const Icon(Icons.folder_open_rounded, color: kBlue, size: 20),
              const Spacer(),
              const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('مستنداتي',
                        style: TextStyle(
                            color: kInk,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 2),
                    Text('صورتك ورخصك والتأمين',
                        style: TextStyle(
                            color: kMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ]),
            ]),
          ),
        ]),
      );

  /// فواتير التوصيلات اللي خلّصها — نسخة احتياطية في إيده دايماً.
  Widget _invoicesCard(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DeliveryInvoicesPage())),
        child: _card([
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(children: [
              const Icon(Icons.receipt_long_rounded, color: kBlue, size: 20),
              const Spacer(),
              const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('سجل فواتير',
                        style: TextStyle(
                            color: kInk,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                    SizedBox(height: 2),
                    Text('فاتورة كل توصيلة خلّصتها',
                        style: TextStyle(
                            color: kMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ]),
            ]),
          ),
        ]),
      );

  Widget _logoutCard(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(20),
        // Logging out is the page's own job when nobody hands it a handler: a
        // destination that silently does nothing is the bug this build is
        // fixing, and logout is a destination too.
        onTap: onLogout ??
            () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              DeliveryState.instance.logout();
            },
        child: _card([
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Row(children: [
              const Icon(Icons.logout_rounded,
                  color: Color(0xFFD64545), size: 20),
              const Spacer(),
              const Text('تسجيل الخروج',
                  style: TextStyle(
                      color: Color(0xFFD64545),
                      fontSize: 15,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
      );

  Widget _bottomBar(BuildContext context) =>
      const DeliveryBottomBar(current: DeliveryTab.account);

  Widget _tab(String label, IconData icon, bool active, VoidCallback? onTap) =>
      Expanded(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 22, color: active ? kBlue : kMuted),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      color: active ? kBlue : kMuted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      );
}
