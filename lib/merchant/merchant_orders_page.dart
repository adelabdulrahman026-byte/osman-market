import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../chat/chat_page.dart';
import '../core/format.dart';
import '../models.dart';
import '../services/push_service.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'merchant_notifications_page.dart';
import 'store_hours_page.dart';
import 'merchant_order_detail_page.dart';
import 'orders_export.dart';
import 'merchant_stock_shortage_page.dart';
import 'safety_feed.dart';
import 'scan_page.dart';
import 'inbox_door.dart';
import 'merchant_inbox_page.dart';
import 'closing_soon_card.dart';
import 'merchant_account_page.dart';
import 'merchant_activity_page.dart';
import 'merchant_art.dart';
import 'state.dart';
import '../core/l10n.dart';

/// Dial a customer from an order card. Same cleaning the detail pane does:
/// keep digits and a leading plus, drop everything else.
///
/// A desktop build has no dialer, so a failed launch must not be silent: with
/// a context the number is shown so it can be copied, and WhatsApp is offered
/// when a number can be turned into a wa.me link. Android and iOS simply place
/// the call and never reach the fallback.
Future<void> dialPhone(String phone, {BuildContext? context}) async {
  final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.isEmpty) return;
  var launched = false;
  try {
    launched = await launchUrl(Uri.parse('tel:$digits'));
  } catch (_) {
    launched = false;
  }
  if (launched) return;
  if (context == null || !context.mounted) return;
  await _showNumber(context, phone.trim(), digits);
}

/// The number, and the two things that work without a dialer: copy it, or open
/// it in WhatsApp. Egypt first, because that is where the shop is: a leading
/// zero becomes the country code.
Future<void> _showNumber(
    BuildContext context, String shown, String digits) async {
  final wa = _whatsappNumber(digits);
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('رقم العميل', style: TextStyle(fontSize: 15)),
      content: SelectableText(
        shown,
        style: const TextStyle(
            fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: shown));
            if (dialogContext.mounted) Navigator.of(dialogContext).pop();
          },
          child: const Text('انسخ الرقم'),
        ),
        if (wa != null)
          TextButton(
            onPressed: () async {
              await launchUrl(Uri.parse('https://wa.me/$wa'),
                  mode: LaunchMode.externalApplication);
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: const Text('واتساب'),
          ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('قفل'),
        ),
      ],
    ),
  );
}

/// An international number for wa.me, or null when it cannot be one.
String? _whatsappNumber(String digits) {
  var d = digits.replaceAll('+', '');
  if (d.startsWith('00')) d = d.substring(2);
  if (d.startsWith('0')) d = '20${d.substring(1)}';
  return d.length >= 10 ? d : null;
}

/// The merchant's orders filter, kept for the whole session: the choice
/// survives leaving the screen. Live orders only until they say otherwise.
class OrdersListFilter {
  static bool onlyActive = true;

  /// Only the orders waiting for the shop to open.
  static bool onlyScheduled = false;
}

/// Orders screen.
///
/// Wide screens get the split view the merchant asked for: the orders list
/// with each order's customer details on the right, and the tapped order's
/// details on the left. On a phone the list opens the full order page instead.
class MerchantOrdersPage extends StatefulWidget {
  const MerchantOrdersPage({super.key});

  @override
  State<MerchantOrdersPage> createState() => _MerchantOrdersPageState();
}

class _MerchantOrdersPageState extends State<MerchantOrdersPage>
    with WidgetsBindingObserver {
  String? _selectedId;

  /// Live orders only is the default: finished ones are noise on a phone at
  /// the counter. The merchant's choice is remembered for the session, so
  /// leaving the screen and coming back keeps it.
  bool get _onlyActive => OrdersListFilter.onlyActive;
  bool get _onlyScheduled => OrdersListFilter.onlyScheduled;

  /// True while the Excel export is running, so a double tap cannot start two.
  bool _exporting = false;

  /// On a phone: list on top, the tapped order underneath, instead of
  /// sending the merchant to a second screen.
  bool _splitPhone = true;

  /// Rebuilds once a second so the prep clocks on the cards stay live.
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = MerchantState.instance;
    // After the first frame: the live refresh notifies listeners, and that is
    // not allowed while this page is still being built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      state.startLiveOrders();
      unawaited(state.refreshOrders());
      // Safety reports refresh themselves too, so the bell count is
      // never stale while the market is open.
      unawaited(MerchantSafetyFeed.instance.start());
      // The shortage count behind the same bell, kept fresh the same way.
      unawaited(MerchantLowStockFeed.instance.refresh());
      // The unread count on the inbox door in the chips row.
      unawaited(MerchantInboxFeed.instance.start());
    });
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    // This page owns the inbox door, so it owns the tap a customer-message
    // push comes through. A tap that arrived before this page existed is
    // taken here, once.
    PushService.onOpen = _openFromPush;
    final pending = PushService.takePendingOpen();
    if (pending != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openFromPush(pending);
      });
    }
  }

  /// A customer wrote: the push opens the inbox, which is the same door the
  /// chips row has. Any other type is not this page's to open.
  void _openFromPush(Map<String, dynamic> data) {
    final type = (data['type'] ?? '').toString().toLowerCase();
    if (type != 'customer_message') return;
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const MerchantInboxPage()),
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    if (identical(PushService.onOpen, _openFromPush)) PushService.onOpen = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.resumed) {
      // Opening the app is the merchant answering: the loop has done its job.
      unawaited(MerchantState.instance.stopAlertSound());
      MerchantState.instance.startLiveOrders();
      unawaited(MerchantState.instance.refreshOrders());
    }
  }

  /// Live means the merchant still has something to do: waiting on him, being
  /// prepared, or on its way. Delivered and cancelled are finished.
  static bool isLive(Order order) =>
      order.status == OrderStatus.awaitingMerchant ||
      order.status == OrderStatus.confirmed ||
      order.status == OrderStatus.preparing ||
      order.status == OrderStatus.onTheWay;

  List<Order> _visibleOrders(MerchantState state) {
    final list = state.orders.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    // A scheduled order is its own list: it is live money, but nothing to do
    // yet, so it never mixes with the orders waiting for the shop now.
    if (_onlyScheduled) return list.where((o) => o.isScheduled).toList();
    if (!_onlyActive) return list;
    return list.where((o) => isLive(o) && !o.isScheduled).toList();
  }

  void _select(Order order, bool twoPane) {
    // Touching the order the alert is about means it was heard.
    unawaited(MerchantState.instance.stopAlertSound(orderId: order.id));
    if (twoPane) {
      setState(() => _selectedId = order.id);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MerchantOrderDetailPage(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (_, __) {
        final width = MediaQuery.of(context).size.width;
        final wide = width >= 900;
        // The merchant wants the split on his phone, so a second pane exists
        // at every width. On a narrow screen the list is kept thin and the
        // order card stacks, so the details pane still has room for the
        // Arabic name instead of wrapping it one letter per line.
        final phoneSplit = !wide && _splitPhone;
        final twoPane = wide || phoneSplit;
        final orders = _visibleOrders(state);
        Order? selected;
        if (_selectedId != null) {
          for (final order in orders) {
            if (order.id == _selectedId) {
              selected = order;
              break;
            }
          }
        }
        if (twoPane && selected == null && orders.isNotEmpty) {
          // First order opens on its own so the details pane is never dead space.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() => _selectedId = orders.first.id);
          });
        }

        return Scaffold(
          appBar: AppBar(
            leading: const Padding(
                padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
            title: const Text('الطلبات', overflow: TextOverflow.ellipsis),
            centerTitle: true,
            actions: [
              // قايمة واحدة فيها حسابي وسجل الحركة: الهيدر كان بيزنق
              // الأيقونات على الشاشات الضيقة، والقايمة بتخلي الأيقونات
              // الأساسية (الإشعارات) واضحة.
              PopupMenuButton<String>(
                tooltip: 'المزيد',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) {
                  if (value == 'account') {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MerchantAccountPage()));
                  } else if (value == 'activity') {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MerchantActivityPage()));
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                      value: 'account', child: Text('حسابي')),
                  if (MerchantState.instance.isOwner)
                    const PopupMenuItem(
                        value: 'activity', child: Text('سجل الحركة')),
                ],
              ),
              // Driver safety reports for the market, with the count of
              // ones this phone has not opened yet.
              AnimatedBuilder(
                animation: Listenable.merge([
                  MerchantSafetyFeed.instance,
                  MerchantLowStockFeed.instance,
                ]),
                builder: (_, __) {
                  final unread = MerchantSafetyFeed.instance.unreadCount;
                  final shortage = MerchantLowStockFeed.instance.total;
                  final count = unread + shortage;
                  final label = [
                    if (unread > 0) 'إشعارات السلامة — $unread',
                    if (shortage > 0) 'نواقص المخزون — $shortage',
                  ].join(' • ');
                  return IconButton(
                    tooltip: label.isEmpty ? 'الإشعارات' : label,
                    // A handful of items gets a number; a standing shortage of
                    // thousands gets a plain dot, so the bell stays a signal
                    // instead of a permanent alarm.
                    icon: count == 0
                        ? const Icon(Icons.notifications_rounded)
                        : count <= 9
                            ? Badge(
                                label: Text('$count'),
                                child: const Icon(Icons.notifications_rounded),
                              )
                            : const Badge(
                                child: Icon(Icons.notifications_rounded),
                              ),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const MerchantNotificationsPage())),
                  );
                },
              ),
              IconButton(
                tooltip: 'وقت التجهيز (${state.prepMinutes} دقيقة)',
                icon: const Icon(Icons.timer_outlined),
                onPressed: () => _editPrepMinutes(state),
              ),
              _StorePill(open: state.storeOpenNow, onTap: _toggleStore),
              if (!wide)
                IconButton(
                  tooltip: _splitPhone ? 'شاشة كاملة' : 'شاشة مقسومة',
                  icon: Icon(_splitPhone
                      ? Icons.view_agenda_rounded
                      : Icons.vertical_split_rounded),
                  onPressed: () => setState(() => _splitPhone = !_splitPhone),
                ),
              _LiveBadge(live: state.liveOrdersOn),
              // On a phone the bar is too crowded for every control, and the
              // list refreshes itself anyway; the manual refresh stays on the
              // wider screens where there is room for it.
              IconButton(
                tooltip: 'تصدير الطلبات لإكسيل',
                icon: const Icon(Icons.table_view_rounded),
                onPressed: _exporting ? null : () => unawaited(_exportOrders()),
              ),
              if (width >= 520)
                IconButton(
                  tooltip: 'تحديث',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () =>
                      unawaited(state.refreshOrders(reportError: true)),
                ),
            ],
          ),
          body: Column(
            children: [
              const ClosingSoonCard(),
              // الرسمة فوق كل التخطيطات، سواء الشاشة مقسومة أو كاملة، وفوق
              // البيانات كمان مش في الحالة الفاضية بس.
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: MerchantArtHeader(
                  art: MerchantArt.orders,
                  title: 'الطلبات',
                  body: 'كل طلب داخل وخارج، ومين مسكه ووصل لفين',
                  height: wide ? 84 : 62,
                  stats: [
                    MerchantArtStat(
                        'مستني تأكيد ${trNum(state.orders.where((o) => o.status == OrderStatus.awaitingMerchant).length)}',
                        kAmber),
                    MerchantArtStat(
                        'شغال ${trNum(state.orders.where((o) => isLive(o) && !o.isScheduled).length)}',
                        kBlue),
                  ],
                ),
              ),
              if (state.loadError != null) _errorBar(state),
              if (!state.storeOpenNow) _closedBar(state),
              if (state.alertRinging) _soundBar(state),
              Expanded(
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 400,
                            child: _listPane(state, orders, wide: true),
                          ),
                          const VerticalDivider(width: 1, color: kLine),
                          Expanded(
                            child: selected == null
                                ? const EmptyState(
                                    emoji: '👈',
                                    title: 'اختار طلب',
                                    body:
                                        'دوس على أي طلب من اليمين وهتلاقي تفاصيله هنا.',
                                  )
                                : _OrderDetailsPane(
                                    key: ValueKey(selected.id),
                                    orderId: selected.id,
                                  ),
                          ),
                        ],
                      )
                    : phoneSplit
                        ? LayoutBuilder(builder: (context, constraints) {
                            // Orders on one side and the tapped order on the
                            // other. The list stays thin so the details pane
                            // keeps the room the Arabic text needs.
                            if (orders.isEmpty) {
                              return _listPane(state, orders, wide: false);
                            }
                            final listWidth = (constraints.maxWidth * .34)
                                .clamp(120.0, 300.0);
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  width: listWidth,
                                  child: _listPane(state, orders,
                                      wide: false, split: true),
                                ),
                                const VerticalDivider(width: 1, color: kLine),
                                Expanded(
                                  child: selected == null
                                      ? const _PickOrderHint()
                                      : _OrderDetailsPane(
                                          key: ValueKey(selected.id),
                                          orderId: selected.id,
                                          embedded: true,
                                        ),
                                ),
                              ],
                            );
                          })
                        : _listPane(state, orders, wide: false),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _errorBar(MerchantState state) => Container(
        width: double.infinity,
        color: kAmber.withValues(alpha: .15),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded, size: 16, color: kAmber),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.loadError!,
                style: const TextStyle(fontSize: 11.5, color: kInk),
              ),
            ),
            TextButton(
              onPressed: () => unawaited(state.refresh()),
              child: const Text('إعادة المحاولة',
                  style: TextStyle(fontSize: 11.5)),
            ),
          ],
        ),
      );

  /// Close or open the shop. The customer app reads the same flag before it
  /// lets anyone check out.
  Future<void> _toggleStore() async {
    final state = MerchantState.instance;
    final open = state.storeOpen;
    final go = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(open ? 'تقفل المتجر؟' : 'تفتح المتجر؟'),
        content: Text(open
            ? 'المتجر هيوقف استقبال الطلبات الجديدة لحد ما تفتحه تاني. الطلبات اللي عندك مش هتتأثر.'
            : 'المتجر هيستقبل طلبات جديدة تاني من العملا.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('رجوع')),
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(open ? 'اقفل المتجر' : 'افتح المتجر')),
        ],
      ),
    );
    if (go != true || !mounted) return;
    final error = await state.setStoreOpen(!open);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(error ??
              (!open ? 'المتجر اتقفل — مفيش طلبات جديدة' : 'المتجر اتفتح ✅'))));
  }

  /// Orders to Excel: the merchant picks a period, and the rows come from
  /// the database at that moment, not from the list on screen.
  Future<void> _exportOrders() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final path = await exportOrdersToFile(context);
      if (!mounted) return;
      if (path == null) return; // cancelled
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(path.isEmpty
                ? 'مفيش طلبات في المدة دي'
                : 'تم تصدير الطلبات لإكسيل — $path')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
            SnackBar(content: Text('مقدرناش نصدّر الطلبات: $error')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  /// Prep time: one number for the shop, kept on the server so every staff
  /// phone counts down the same.
  Future<void> _editPrepMinutes(MerchantState state) async {
    var value = state.prepMinutes;
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setLocal) => AlertDialog(
          icon: const Icon(Icons.timer_outlined, color: kBlue, size: 30),
          title: const Text('وقت تجهيز الطلب'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'كام دقيقة بتاخد تجهز الطلب؟ العداد في كل طلب بيبدأ من وقت الطلب، '
                'ولو الوقت عدّى بيكمل عدّ تصاعدي كتأخير لحد ما تقفله.',
                style: TextStyle(fontSize: 12, color: kInkSoft, height: 1.6),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  IconButton(
                    tooltip: 'أقل',
                    onPressed:
                        value > 5 ? () => setLocal(() => value -= 5) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Expanded(
                    child: Center(
                      child: Text('$value دقيقة',
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: kInk)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'أكتر',
                    onPressed:
                        value < 120 ? () => setLocal(() => value += 5) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              Slider(
                value: value.toDouble(),
                min: 5,
                max: 120,
                divisions: 23,
                label: '$value',
                onChanged: (v) => setLocal(() => value = (v / 5).round() * 5),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('رجوع')),
            FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(value),
                child: const Text('حفظ')),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;
    final error = await state.setPrepMinutes(result);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          SnackBar(content: Text(error ?? 'وقت التجهيز بقى $result دقيقة')));
  }

  /// The shop is shut. Two ways it gets there, and they need different
  /// buttons: the merchant turned the switch off, or the working hours have
  /// the shop closed while the switch is still on.
  Widget _closedBar(MerchantState state) {
    final byHours = state.storeOpen;
    return Container(
      width: double.infinity,
      color: kRose.withValues(alpha: .12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Row(
        children: [
          const Icon(Icons.storefront_rounded, size: 16, color: kRose),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              byHours
                  ? 'المتجر مقفول دلوقتي — بره مواعيد العمل.'
                  : 'المتجر مقفول — العملا مش هيقدروا يطلبوا دلوقتي.',
              style: const TextStyle(fontSize: 11.5, color: kInk),
            ),
          ),
          TextButton(
            onPressed: byHours
                ? () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MerchantStoreHoursPage()),
                    )
                : _toggleStore,
            child: Text(byHours ? 'المواعيد' : 'افتح المتجر',
                style: const TextStyle(fontSize: 11.5)),
          ),
        ],
      ),
    );
  }

  /// The looping new-order sound is still going: say so, and give one tap to
  /// stop it. The order card keeps its own highlight; this is only the sound.
  Widget _soundBar(MerchantState state) => Container(
        width: double.infinity,
        color: kRose.withValues(alpha: .14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        child: Row(
          children: [
            const Icon(Icons.notifications_active_rounded,
                size: 17, color: kRose),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                state.ringingCount > 1
                    ? 'صوت تنبيه ${state.ringingCount} طلبات شغال'
                    : 'صوت تنبيه طلب جديد شغال',
                style: const TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w800, color: kInk),
              ),
            ),
            TextButton.icon(
              onPressed: () => unawaited(state.stopAlertSound()),
              icon: const Icon(Icons.volume_off_rounded, size: 16),
              label:
                  const Text('إيقاف الصوت', style: TextStyle(fontSize: 11.5)),
              style: TextButton.styleFrom(foregroundColor: kRose),
            ),
          ],
        ),
      );

  /// How wide a ChoiceChip is for [label] at this layout's type scale.
  ///
  /// The inbox door is not a ChoiceChip, so it cannot inherit that width: it is
  /// told it, so it lines up with the two filters above it in the stacked
  /// layout instead of sticking out as the widest chip on the pane.
  double _chipWidth(BuildContext context, List<String> labels, bool compact) {
    final style = TextStyle(
      fontSize: compact ? 10 : 14,
      fontFamily: Theme.of(context).textTheme.bodyMedium?.fontFamily,
    );
    var widest = 0.0;
    for (final label in labels) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: TextDirection.rtl,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (painter.width > widest) widest = painter.width;
    }
    // Chip chrome: its own padding plus the label padding, both sides, plus
    // the outline. Taken from the rendered chip, not guessed: at the small
    // scale the two filters come out 96.7 and 99.3 wide.
    return widest + (compact ? 38 : 42);
  }

  Widget _listPane(MerchantState state, List<Order> orders,
      {required bool wide, bool split = false}) {
    final awaiting = state.orders
        .where((o) => o.status == OrderStatus.awaitingMerchant)
        .length;
    // الشغال always says how many live orders there are, whichever chip is on.
    final live = state.orders.where((o) => isLive(o) && !o.isScheduled).length;
    final scheduled = state.orders.where((o) => o.isScheduled).length;
    return Column(
      children: [
        // The chips stay on every layout, including the phone split, where
        // the list pane is thin: they shrink instead of disappearing.
        Padding(
          padding: EdgeInsets.fromLTRB(
              split ? 6 : 16, split ? 8 : 12, split ? 6 : 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: split ? 4 : 8,
                  runSpacing: split ? 4 : 6,
                  children: [
                    ChoiceChip(
                      label: Text('كل الطلبات (${state.orders.length})'),
                      labelStyle: TextStyle(fontSize: split ? 10 : 14),
                      visualDensity: split
                          ? VisualDensity.compact
                          : VisualDensity.standard,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      selected: !_onlyActive && !_onlyScheduled,
                      onSelected: (_) => setState(() {
                        OrdersListFilter.onlyActive = false;
                        OrdersListFilter.onlyScheduled = false;
                      }),
                    ),
                    if (state.can('orders.live'))
                      ChoiceChip(
                        label: Text('الشغال ($live)'),
                        labelStyle: TextStyle(fontSize: split ? 10 : 14),
                        visualDensity: split
                            ? VisualDensity.compact
                            : VisualDensity.standard,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        selected: _onlyActive && !_onlyScheduled,
                        onSelected: (_) => setState(() {
                          OrdersListFilter.onlyActive = true;
                          OrdersListFilter.onlyScheduled = false;
                        }),
                      ),
                    // Scheduled orders sit beside the live ones, in the open,
                    // because a paid order nobody can see is a paid order
                    // nobody prepares.
                    if (state.can('orders.scheduled'))
                      ChoiceChip(
                        label: Text('مجدول ($scheduled)'),
                        labelStyle: TextStyle(fontSize: split ? 10 : 14),
                        visualDensity: split
                            ? VisualDensity.compact
                            : VisualDensity.standard,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        selected: _onlyScheduled,
                        onSelected: (_) => setState(() {
                          OrdersListFilter.onlyScheduled = true;
                          OrdersListFilter.onlyActive = false;
                        }),
                      ),
                    // The inbox door rides with the chips, not the toolbar:
                    // nothing in the top bar moves and the count has room.
                    AnimatedBuilder(
                      animation: MerchantInboxFeed.instance,
                      builder: (_, __) => InboxDoorChip(
                        unread: MerchantInboxFeed.instance.unread,
                        compact: split,
                        width: _chipWidth(
                            context,
                            [
                              'كل الطلبات (${state.orders.length})',
                              'الشغال ($live)',
                            ],
                            split),
                      ),
                    ),
                  ],
                ),
              ),
              if (awaiting > 0 && !split)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: kRose.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$awaiting جديد',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: kRose),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: state.isLoading && state.orders.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : orders.isEmpty
                  ? Center(
                      child: EmptyState(
                        // An icon, not an emoji: the emoji drew as a tiny box
                        // on the web build, which left the screen looking empty.
                        emoji: '',
                        art: Container(
                          width: 92,
                          height: 92,
                          decoration: const BoxDecoration(
                            color: Color(0xFFDCE8FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.inbox_rounded,
                              size: 46, color: kBlue),
                        ),
                        title: 'مفيش طلبات لسه',
                        body: 'أول ما يجي طلب هيظهر هنا لوحده على طول.',
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final order = orders[i];
                        return split
                            ? _SplitTile(
                                order: order,
                                selected: order.id == _selectedId,
                                onTap: () => _select(order, true),
                              )
                            : _OrderCard(
                                order: order,
                                selected:
                                    (wide || split) && order.id == _selectedId,
                                onTap: () => _select(order, wide || split),
                              );
                      },
                    ),
        ),
      ],
    );
  }
}

/// Placeholder for the bottom half of the phone split before anything is
/// tapped. Kept scrollable so a very short pane never overflows.
class _PickOrderHint extends StatelessWidget {
  const _PickOrderHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('👆', style: TextStyle(fontSize: 26)),
            SizedBox(height: 8),
            Text(
              'دوس على أي طلب من فوق وهتلاقي تفاصيله هنا.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }
}

/// A narrow order row for the phone split, where the list gets roughly half
/// the width and a full card would not fit.
class _SplitTile extends StatelessWidget {
  const _SplitTile({
    required this.order,
    required this.onTap,
    this.selected = false,
  });

  final Order order;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isNew = order.status == OrderStatus.awaitingMerchant;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? kBlue : kLine, width: selected ? 1.6 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.code,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w900, color: kInk),
            ),
            const SizedBox(height: 3),
            Text(
              order.customerDisplayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: kInkSoft),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    egp(order.total),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: kBlue),
                  ),
                ),
                if (isNew)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: kRose),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              order.status.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9.5, color: kMuted),
            ),
            // The prep countdown gets its own full-width band under the card,
            // not a chip squeezed into a row: on a narrow phone this is the
            // only place it can be read at a glance, and it must clearly
            // belong to this order.
            if (_PrepClockChip.countsDown(order.status))
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: _PrepClockBand(
                    order: order,
                    prepMinutes: MerchantState.instance.prepMinutes),
              ),
            if (order.offerNeedsCall(DateTime.now()) &&
                order.customerPhoneDialable)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: 30,
                  height: 28,
                  child: IconButton(
                    tooltip: 'اتصل بالعميل — البديل مستني',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon:
                        const Icon(Icons.call_rounded, size: 17, color: kRose),
                    onPressed: () =>
                        dialPhone(order.customerDisplayPhone, context: context),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Store open/closed switch: the merchant's side of the shop status.
class _StorePill extends StatelessWidget {
  const _StorePill({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = open ? kMint : kRose;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: .35)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.storefront_rounded, size: 13, color: color),
              const SizedBox(width: 4),
              Text(
                open ? 'مفتوح' : 'مقفول',
                style: TextStyle(
                    fontSize: 10.5, fontWeight: FontWeight.w900, color: color),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.live});

  final bool live;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: live ? kMint : kMuted,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            live ? 'لحظي' : 'يدوي',
            style: const TextStyle(fontSize: 10.5, color: kMuted),
          ),
        ],
      ),
    );
  }
}

/// One order in the list: the customer and the headline facts.
/// The prep clock on an order: how long is left before the promised time,
/// and once that passes it keeps counting up as late instead of vanishing.
class _PrepClockChip extends StatelessWidget {
  const _PrepClockChip({
    required this.order,
    required this.prepMinutes,
    this.compact = false,
    this.bare = false,
  });

  final Order order;
  final int prepMinutes;
  final bool compact;

  /// Drop the «باقي» / «متأخر» word: the thin list tile only has room for the
  /// icon and the clock, and the word would push the row over its width.
  final bool bare;

  static bool countsDown(OrderStatus status) =>
      status == OrderStatus.awaitingMerchant ||
      status == OrderStatus.confirmed ||
      status == OrderStatus.preparing ||
      status == OrderStatus.onTheWay;

  @override
  Widget build(BuildContext context) {
    final left = order.createdAt
        .add(Duration(minutes: prepMinutes))
        .difference(DateTime.now());
    final late = left.isNegative;
    final d = late ? -left : left;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final clock = h > 0 ? '$h:$m:$s' : '$m:$s';
    final text = bare ? clock : (late ? 'متأخر $clock' : 'باقي $clock');
    final urgent = !late && left.inSeconds * 4 <= prepMinutes * 60;
    final color = late ? kRose : (urgent ? kAmber : kBlue);
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 9, vertical: compact ? 3 : 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: late || urgent ? .16 : .10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      // A FittedBox keeps the clock whole in the thin list tile instead of
      // letting the icon and the digits push the row past its width.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.center,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(late ? Icons.alarm_rounded : Icons.timer_outlined,
              size: compact ? 11 : 12, color: color),
          const SizedBox(width: 4),
          Text(text,
              maxLines: 1,
              style: TextStyle(
                  fontSize: compact ? 9.5 : 10.5,
                  fontWeight: FontWeight.w900,
                  color: color)),
        ]),
      ),
    );
  }
}

/// The prep countdown as a full-width band on a narrow order tile.
///
/// Same three states and colours as the chip in the details pane, but laid out
/// to be read across the card: the label on top, the clock big underneath.
class _PrepClockBand extends StatelessWidget {
  const _PrepClockBand({required this.order, required this.prepMinutes});

  final Order order;
  final int prepMinutes;

  @override
  Widget build(BuildContext context) {
    final left = order.createdAt
        .add(Duration(minutes: prepMinutes))
        .difference(DateTime.now());
    final late = left.isNegative;
    final d = late ? -left : left;
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final clock = h > 0 ? '$h:$m:$s' : '$m:$s';
    final urgent = !late && left.inSeconds * 4 <= prepMinutes * 60;
    final color = late ? kRose : (urgent ? kAmber : kBlue);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: late || urgent ? .16 : .10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: .38)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'وقت التجهيز',
              maxLines: 1,
              style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: color.withValues(alpha: .9)),
            ),
          ),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(late ? Icons.alarm_rounded : Icons.timer_outlined,
                    size: 13, color: color),
                const SizedBox(width: 3),
                Text(
                  late ? 'متأخر $clock' : 'باقي $clock',
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w900, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onTap,
    this.selected = false,
  });

  final Order order;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isNew = order.status == OrderStatus.awaitingMerchant;
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? kBlue : kLine, width: selected ? 1.6 : 1),
          boxShadow: kShadowSoft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'طلب ${order.code}',
                    style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: kInk),
                  ),
                ),
                if (order.isScheduled) ...[
                  StatusChip(label: 'مجدول', color: kViolet),
                  const SizedBox(width: 6),
                ],
                StatusChip(
                    label: order.status.label, color: isNew ? kRose : kBlue),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline_rounded,
                    size: 15, color: kMuted),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    order.customerDisplayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: kInk),
                  ),
                ),
                Text(order.customerDisplayPhone,
                    style: const TextStyle(fontSize: 11.5, color: kInkSoft)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 15, color: kMuted),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${order.address.fullDetails} • ${order.zoneName}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: kMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('${order.itemCount} قطعة',
                    style: const TextStyle(fontSize: 11, color: kInkSoft)),
                const SizedBox(width: 10),
                Text(clockText(order.createdAt),
                    style: const TextStyle(fontSize: 11, color: kMuted)),
                const Spacer(),
                Text(egp(order.total),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: kBlue,
                        fontSize: 16)),
              ],
            ),
            if (_PrepClockChip.countsDown(order.status)) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  _PrepClockChip(
                      order: order,
                      prepMinutes: MerchantState.instance.prepMinutes),
                  const SizedBox(width: 6),
                  const Text('وقت التجهيز',
                      style: TextStyle(fontSize: 10, color: kMuted)),
                ],
              ),
            ],
            if (order.offerNeedsCall(DateTime.now()) &&
                order.customerPhoneDialable) ...[
              const SizedBox(height: 8),
              SoftButton(
                label: 'البديل مستني رد — اتصل بالعميل',
                icon: Icons.call_rounded,
                color: kRose,
                height: 38,
                onTap: () =>
                    dialPhone(order.customerDisplayPhone, context: context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The left pane: one order in full, with the actions that move it forward.
class _OrderDetailsPane extends StatefulWidget {
  const _OrderDetailsPane({
    super.key,
    required this.orderId,
    this.embedded = false,
  });

  final String orderId;

  /// True when it sits in the bottom half of a phone screen, where the
  /// surrounding chrome is tighter.
  final bool embedded;

  @override
  State<_OrderDetailsPane> createState() => _OrderDetailsPaneState();
}

class _OrderDetailsPaneState extends State<_OrderDetailsPane> {
  final Set<String> _verified = {};

  /// One store step is in flight: the two step buttons go dead so a double tap
  /// cannot send preparing and ready at once.
  bool _busyStep = false;

  Order? get _order {
    final state = MerchantState.instance;
    for (final o in state.orders) {
      if (o.id == widget.orderId) return o;
    }
    return null;
  }

  String _expectedCode(CartLine line) => line.product.barcode.isNotEmpty
      ? line.product.barcode
      : (line.product.subtitle.isNotEmpty
          ? line.product.subtitle
          : line.product.id);

  bool get _allVerified {
    final order = _order;
    if (order == null) return false;
    final lines =
        order.lines.where((line) => line.lineStatus != 'removed').toList();
    if (lines.isEmpty) return false;
    return lines.every((line) => _verified.contains(line.product.id));
  }

  Future<void> _scan(CartLine line) async {
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (scanned == null || !mounted) return;
    if (scanned == _expectedCode(line)) {
      setState(() => _verified.add(line.product.id));
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content:
                Text('الباركود ($scanned) مش مطابق لـ ${line.product.name}'),
          ),
        );
    }
  }

  Future<void> _confirm() async {
    if (!_allVerified) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            content: Text('أكد باركود كل المنتجات الأول قبل تأكيد الطلب')));
      return;
    }
    final error = await MerchantState.instance.confirmOrder(widget.orderId);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  /// «ابدأ التجهيز» — the shop has started on the order.
  Future<void> _startPreparing() async {
    if (_busyStep) return;
    setState(() => _busyStep = true);
    final error = await MerchantState.instance.startPreparing(widget.orderId);
    if (!mounted) return;
    setState(() => _busyStep = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(error ?? 'الطلب بقى قيد التجهيز 🧺'),
          backgroundColor: error == null ? kMint : kRose));
  }

  /// «تم التجهيز» — the order leaves the shop and a captain can carry it.
  /// The server captures any authorized hold before the status moves.
  Future<void> _markReady() async {
    if (_busyStep) return;
    setState(() => _busyStep = true);
    final error = await MerchantState.instance.markReady(widget.orderId);
    if (!mounted) return;
    setState(() => _busyStep = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(error ?? 'الطلب جاهز — الكابتن يقدر يستلمه 🛵'),
          backgroundColor: error == null ? kMint : kRose));
  }

  Future<void> _reject() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('رفض الطلب؟'),
        content:
            const Text('هتتلغي الأوردر ويتحرر أي مبلغ محجوز حسب حالة الدفع.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('رجوع')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('رفض الطلب')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final error = await MerchantState.instance.rejectOrder(widget.orderId);
    if (mounted && error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _openChat(Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderChatPage(
          orderId: order.id,
          title: 'محادثة طلب ${order.code}',
          myRole: 'merchant',
        ),
      ),
    );
  }

  void _openFull(Order order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MerchantOrderDetailPage(order: order),
      ),
    );
  }

  Future<void> _call(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.isEmpty) return;
    await launchUrl(Uri.parse('tel:$digits'));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (_, __) {
        final order = _order;
        if (order == null) {
          return const EmptyState(
            emoji: '🔄',
            title: 'الطلب مش موجود',
            body: 'يمكن اتشال أو اتقفل — اختار طلب تاني من اليمين.',
          );
        }
        final isNew = order.status == OrderStatus.awaitingMerchant;
        return ListView(
          padding: EdgeInsets.all(widget.embedded ? 12 : 18),
          children: [
            if (widget.embedded) ...[
              Text('طلب ${order.code}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w900, color: kInk)),
              const SizedBox(height: 6),
              Row(
                children: [
                  StatusChip(
                      label: order.status.label, color: isNew ? kRose : kBlue),
                  const SizedBox(width: 8),
                  Text(clockText(order.createdAt),
                      style: const TextStyle(fontSize: 11, color: kMuted)),
                ],
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: Text('طلب ${order.code}',
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: kInk)),
                  ),
                  StatusChip(
                      label: order.status.label, color: isNew ? kRose : kBlue),
                  const SizedBox(width: 8),
                  Text(clockText(order.createdAt),
                      style: const TextStyle(fontSize: 11, color: kMuted)),
                ],
              ),
            const SizedBox(height: 14),
            _customerCard(order),
            const SizedBox(height: 12),
            _itemsCard(order, isNew),
            const SizedBox(height: 12),
            _totalsCard(order),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SoftButton(
                  label: 'محادثة مع العميل 💬',
                  icon: Icons.chat_bubble_rounded,
                  color: kBlue,
                  onTap: () => _openChat(order),
                ),
                SoftButton(
                  label: 'فتح الطلب كامل',
                  icon: Icons.open_in_new_rounded,
                  color: kInkSoft,
                  onTap: () => _openFull(order),
                ),
                if (order.offerNeedsCall(DateTime.now()) &&
                    order.customerPhoneDialable)
                  SoftButton(
                    label: 'اتصل بالعميل — البديل مستني',
                    icon: Icons.call_rounded,
                    color: kRose,
                    onTap: () => _call(order.customerDisplayPhone),
                  ),
                if (isNew)
                  SoftButton(
                    label: 'أكد الطلب ✅',
                    icon: Icons.verified_rounded,
                    color: kMint,
                    onTap: _confirm,
                  ),
                if (isNew)
                  SoftButton(
                    label: 'رفض الطلب',
                    icon: Icons.cancel_outlined,
                    color: kRose,
                    onTap: _reject,
                  ),
                // The two steps after confirmation: without them the order sat
                // on «confirmed» for ever, because a captain only sees an order
                // once it is ready.
                if (!isNew && order.status == OrderStatus.confirmed)
                  SoftButton(
                    label: 'ابدأ التجهيز',
                    icon: Icons.shopping_basket_rounded,
                    color: kBlue,
                    onTap: _busyStep ? null : _startPreparing,
                  ),
                if (!isNew && order.status == OrderStatus.preparing)
                  SoftButton(
                    label: 'تم التجهيز — جاهز للكابتن',
                    icon: Icons.local_shipping_rounded,
                    color: kMint,
                    onTap: _busyStep ? null : _markReady,
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Widget _customerCard(Order order) {
    const style = TextStyle(fontSize: 12, color: kInkSoft, height: 1.6);
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تفاصيل العميل',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w900, color: kMuted)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.person_rounded, size: 17, color: kBlue),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.customerDisplayName,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: kInk)),
                    // Masked number (staff without view_phone): show it, but
                    // no dial button, because dialling it cannot connect.
                    if (order.customerPhoneDialable)
                      TextButton.icon(
                        onPressed: () => _call(order.customerDisplayPhone),
                        icon: const Icon(Icons.call_rounded, size: 15),
                        label: Text(order.customerDisplayPhone,
                            style: const TextStyle(fontSize: 11.5)),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 26),
                          alignment: AlignmentDirectional.centerStart,
                        ),
                      )
                    else
                      Text(order.customerDisplayPhone,
                          style:
                              const TextStyle(fontSize: 11.5, color: kMuted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('العنوان: ${order.address.fullDetails}', style: style),
          Text(
              'المنطقة: ${order.address.zoneName} • '
              'التوصيل خلال ${order.etaMinutes} دقيقة',
              style: style),
          if (order.note.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: kAmber.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('ملاحظة العميل: ${order.note}',
                    style: const TextStyle(fontSize: 11.5, color: kInk)),
              ),
            ),
          if (order.driverName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                  'الكابتن: ${order.driverName} • ${order.driverPhone} • لوحة ${order.driverPlateNumber}',
                  style: style),
            ),
        ],
      ),
    );
  }

  Widget _itemsCard(Order order, bool isNew) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('تفاصيل الطلب',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: kMuted)),
              const Spacer(),
              if (isNew)
                Flexible(
                  child: Text(
                    'اتأكد ${order.lines.where((l) => _verified.contains(l.product.id)).length} من ${order.lines.length}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: kAmber),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (final line in order.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LayoutBuilder(builder: (context, constraints) {
                // A narrow pane moves the price and the buttons under the
                // name instead of squeezing the name into a one-letter column.
                final tight = constraints.maxWidth < 330;
                final thumb = ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                      width: 40,
                      height: 40,
                      child: ProductImage(
                          product: line.product, emojiFontSize: 20)),
                );
                final name = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: kInk)),
                    Text(
                      '${line.quantity} × ${egp(line.product.price)}'
                      '${line.lineStatus == 'removed' ? ' • اتشال' : ''}',
                      style: const TextStyle(fontSize: 11, color: kMuted),
                    ),
                    if (line.substituteName.isNotEmpty)
                      Text('بديل: ${line.substituteName}',
                          style:
                              const TextStyle(fontSize: 10.5, color: kAmber)),
                  ],
                );
                final trailing = <Widget>[
                  Text(egp(line.total),
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: kInk)),
                  if (isNew) ...[
                    Checkbox(
                      value: _verified.contains(line.product.id),
                      onChanged: (_) => setState(() {
                        if (!_verified.remove(line.product.id)) {
                          _verified.add(line.product.id);
                        }
                      }),
                    ),
                    IconButton(
                      tooltip: 'امسح الباركود',
                      icon: const Icon(Icons.qr_code_scanner_rounded,
                          size: 19, color: kBlue),
                      onPressed: () => _scan(line),
                    ),
                  ],
                ];
                final head = Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    thumb,
                    const SizedBox(width: 10),
                    Expanded(child: name),
                    if (!tight) ...trailing,
                  ],
                );
                if (!tight) return head;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    head,
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                          mainAxisSize: MainAxisSize.min, children: trailing),
                    ),
                  ],
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _totalsCard(Order order) {
    Widget row(String label, String value, {bool strong = false}) => Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: strong ? 13 : 11.5,
                      fontWeight: strong ? FontWeight.w900 : FontWeight.w500,
                      color: strong ? kInk : kMuted)),
              const Spacer(),
              Text(value,
                  style: TextStyle(
                      fontSize: strong ? 15 : 11.5,
                      fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
                      color: strong ? kBlue : kInkSoft)),
            ],
          ),
        );

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          row('المجموع قبل التوصيل', egp(order.subtotal)),
          if (order.vatAdded > 0) row('ضريبة', egp(order.vatAdded)),
          row('التوصيل', egp(order.deliveryFee)),
          if (order.discount > 0) row('الخصم', '-${egp(order.discount)}'),
          const Divider(height: 14),
          row('الإجمالي', egp(order.total), strong: true),
          row('الدفع', order.paymentMethod.label),
        ],
      ),
    );
  }
}
