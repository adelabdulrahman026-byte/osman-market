import 'dart:async';

import 'package:flutter/material.dart';

import '../chat/chat_page.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../delivery/safety/order_safety_card.dart';
import '../core/weight.dart';
import '../models.dart';
import 'invoice_doc.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import '../widgets/order_tracking_map.dart';
import 'merchant_orders_page.dart';
import 'scan_page.dart';
import 'order_split_page.dart';
import 'merchant_activity_page.dart';
import 'state.dart';
import '../core/l10n.dart';

class MerchantOrderDetailPage extends StatefulWidget {
  const MerchantOrderDetailPage({super.key, required this.order});

  final Order order;

  @override
  State<MerchantOrderDetailPage> createState() => _OrderDetailState();
}

class _OrderDetailState extends State<MerchantOrderDetailPage> {
  final Set<String> _verified = {};

  /// خانة واحدة بتستقبل الباركود من مسدس USB/بلوتوث على ويندوز، أو من
  /// الكيبورد. المسدس بيكتب الأرقام وبيبعتها بـ Enter، فالخانة دي بتستقبلها
  /// وتعلّم الصنف المطابق على طول.
  final TextEditingController _gunController = TextEditingController();
  final FocusNode _gunFocus = FocusNode();

  /// One store step is in flight: both buttons go dead so a double tap cannot
  /// send preparing and ready at once.
  bool _busyStep = false;

  String _codeOf(CartLine line) => line.product.id;

  /// The code a scanned barcode must match for this line.
  String _expectedCode(CartLine line) => line.product.barcode.isNotEmpty
      ? line.product.barcode
      : (line.product.subtitle.isNotEmpty
          ? line.product.subtitle
          : line.product.id);

  @override
  void dispose() {
    _gunController.dispose();
    _gunFocus.dispose();
    super.dispose();
  }

  bool get isNew =>
      (MerchantState.instance.orderOrNull(widget.order.id) ?? widget.order)
          .status ==
      OrderStatus.awaitingMerchant;

  bool get allVerified => widget.order.lines
      .where((line) => line.lineStatus != 'removed')
      .every((line) => _verified.contains(_codeOf(line)));

  /// مسح واحد بيغطي أي صنف في الطلب: المسدس أو الكاميرا أو الكيبورد، والكود
  /// اللي مش تابع للطلب بيترفض برسالة.
  void _applyGun(String raw) {
    final code = raw.trim();
    _gunController.clear();
    _gunFocus.requestFocus();
    if (code.isEmpty) return;
    final lines = widget.order.lines
        .where((line) => line.lineStatus != 'removed')
        .toList();
    final hits =
        lines.where((line) => _expectedCode(line) == code).toList();
    if (hits.isEmpty) {
      final already = lines.any((line) => _verified.contains(_codeOf(line)));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(already
              ? 'الباركود $code مش تابع لطلب ${widget.order.code}'
              : 'الباركود $code مش في الطلب — اتأكد إنك مسحت المنتج الصح'),
          backgroundColor: kRose,
        ));
      return;
    }
    setState(() => _verified.addAll(hits.map(_codeOf)));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(allVerified
            ? 'كل المنتجات اتأكدت ✅'
            : 'اتأكد: ${hits.first.product.name}'),
        backgroundColor: kMint,
      ));
  }

  /// Manual entry: marks the line verified only when the typed code matches.
  void _applyTyped(CartLine line, String typed) {
    if (typed.trim() == _expectedCode(line)) {
      setState(() => _verified.add(_codeOf(line)));
    }
  }

  /// Camera scan: verify the scanned barcode against this line's code.
  Future<void> _scanLine(CartLine line) async {
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (scanned == null || !mounted) return;
    if (scanned == _expectedCode(line)) {
      setState(() => _verified.add(_codeOf(line)));
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'الباركود ($scanned) مش مطابق لـ ${line.product.name} '
              '(المطلوب: ${_expectedCode(line)})',
            ),
          ),
        );
    }
  }

  /// The customer has not answered the offer, so the shop presses once more:
  /// the server rings their phone once per offer and refuses a repeat with the
  /// reason, which is what this shows.
  Future<void> _nudgeCustomer(Order order, CartLine line) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('بنبعت التنبيه…')));
    final error =
        await MerchantState.instance.nudgeSubstitution(order.id, line.lineId);
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(error ?? 'اتبعت التنبيه ✅ — لو موبايله متصل هيوصله زي مكالمة'),
      ));
  }

  Future<void> _withdrawOffer(CartLine line) async {
    final error = await MerchantState.instance.withdrawSubstitute(line.lineId);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
          SnackBar(content: Text(error ?? 'اتسحب العرض — الطلب رجع عادي ✅')));
  }

  /// Pick one or more catalog products as substitute offers for a line.
  /// Several can be chosen; the first goes to the customer now and the rest
  /// travel with the offer for the customer app to show as alternatives.
  Future<void> _proposeSubstitute(Order order, CartLine line) async {
    if (line.lineId.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('الطلب لسه مش متزامن مع السيرفر — جرّب بعد لحظات'),
          ),
        );
      return;
    }
    // The stock in the list is the stock on the shelf, not what the app was
    // holding when it opened: offering a customer something the store does not
    // have is the one mistake this picker must not allow. The refresh runs
    // behind the sheet rather than in front of it, so the tap opens it at once
    // and the rows correct themselves a moment later.
    unawaited(MerchantState.instance.refresh());
    final chosen = await showModalBottomSheet<List<Product>>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        // Available first, out of stock after it: he picks from what is on the
        // shelf, and the empty ones are there to be seen, not to be offered.
        final catalogue = MerchantState.instance.products;
        final products = <Product>[
          for (final p in catalogue)
            if (p.stock > 0) p,
          for (final p in catalogue)
            if (p.stock <= 0) p,
        ];
        final picked = <String>{};
        // Search box: the catalogue is long, so the merchant types the name
        // instead of scrolling. Matches on the product name.
        final search = TextEditingController();
        return StatefulBuilder(
          builder: (context, setSheet) => SafeArea(
            child: SizedBox(
              height: MediaQuery.of(sheetContext).size.height * 0.78,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Text(
                      'اختار البديل (ممكن أكتر من واحد)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      controller: search,
                      onChanged: (_) => setSheet(() {}),
                      textInputAction: TextInputAction.search,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'ابحث باسم المنتج',
                        prefixIcon: const Icon(Icons.search, size: 18),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: MerchantState.instance,
                      builder: (_, __) {
                      final needle = search.text.trim().toLowerCase();
                      final visible = needle.isEmpty
                          ? products
                          : products
                              .where(
                                  (p) => p.name.toLowerCase().contains(needle))
                              .toList(growable: false);
                      if (visible.isEmpty) {
                        return const Center(
                          child: Text(
                            'مفيش منتج بالاسم ده',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: visible.length,
                        itemBuilder: (_, i) {
                          final product = visible[i];
                          final out = product.stock <= 0;
                          final on = !out && picked.contains(product.id);
                          final unit =
                              product.unit.isEmpty ? '' : ' ${product.unit}';
                          // A whole number reads as a count, a weighed line as
                          // kilos to the gram: «14» and not «14.0».
                          final qty =
                              product.stock == product.stock.roundToDouble()
                                  ? product.stock.toStringAsFixed(0)
                                  : product.stock.toString();
                          return CheckboxListTile(
                            value: on,
                            dense: true,
                            activeColor: kViolet,
                            onChanged: out
                                ? null
                                : (v) => setSheet(() {
                                      if (v == true) {
                                        picked.add(product.id);
                                      } else {
                                        picked.remove(product.id);
                                      }
                                    }),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: out ? kMuted : kInk,
                              ),
                            ),
                            subtitle: Text(
                              out
                                  ? 'مش متوفر • الكمية $qty$unit'
                                  : '${egp(product.price)} • متوفر $qty$unit',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight:
                                    out ? FontWeight.w600 : FontWeight.w700,
                                color: out ? kRose : kMint,
                              ),
                            ),
                            secondary: Opacity(
                              opacity: out ? .35 : 1,
                              child: Text(
                                product.emoji,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                          );
                        },
                      );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: PrimaryButton(
                      label: picked.isEmpty
                          ? 'اختار منتج'
                          : 'ابعت ${picked.length} بديل للعميل',
                      height: 44,
                      onTap: () {
                        if (picked.isEmpty) return;
                        Navigator.of(sheetContext).pop([
                          for (final id in picked)
                            ...products.where((p) => p.id == id),
                        ]);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (chosen == null || chosen.isEmpty || !mounted) return;

    final error = await MerchantState.instance.proposeSubstitute(
      orderId: order.id,
      lineId: line.lineId,
      substituteProductId: chosen.first.id,
      options: [
        for (final p in chosen)
          {
            'product_id': p.id,
            'name': p.name,
            'price': p.price,
            'image_url': p.imageUrl,
          },
      ],
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(error ?? 'اتبعت عرض التبديل للعميل 🔄'),
        ),
      );
  }

  /// The branch says the captain handed over the cash for this order. The
  /// delivery app's «سلّمت الكاش للفرع» only moves the money to waiting; this
  /// is what closes it.
  Future<void> _confirmCash() async {
    setState(() => _busyStep = true);
    final reply = await SupabaseService.instance
        .rpc('merchant_confirm_cash', {'p_order': widget.order.id});
    if (!mounted) return;
    setState(() => _busyStep = false);
    final ok = reply != null && reply['ok'] == true;
    final said = reply?['error']?.toString();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(ok
            ? 'اتسجل استلام الكاش ✅'
            : (said != null && said.trim().isNotEmpty
                ? said
                : 'مقدرناش نسجل استلام الكاش. جرّب تاني.')),
        backgroundColor: ok ? kMint : kRose,
      ));
  }

  /// The order's scheduled time, in the shop's own clock.
  String _clock(DateTime at) {
    final local = at.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final suffix = local.hour < 12 ? 'ص' : 'م';
    return '${toArabicDigits('$hour:$minute')} $suffix';
  }

  Future<void> _startPreparing() async {
    if (!allVerified) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('امسح باركود كل المنتجات الأول قبل ما تبدأ التجهيز'),
          ),
        );
      return;
    }
    setState(() => _busyStep = true);
    final error =
        await MerchantState.instance.startPreparing(widget.order.id);
    if (!mounted) return;
    setState(() => _busyStep = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(error ?? 'الطلب بقى قيد التجهيز 🧺'),
          backgroundColor: error == null ? kMint : kRose));
  }

  /// «تم التجهيز»: the order leaves the shop. The server captures the hold
  /// and moves it to onTheWay, which is the moment a captain can carry it.
  Future<void> _markReady() async {
    setState(() => _busyStep = true);
    final error = await MerchantState.instance.markReady(widget.order.id);
    if (!mounted) return;
    setState(() => _busyStep = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(error ?? 'الطلب جاهز — الكابتن يقدر يستلمه 🛵'),
          backgroundColor: error == null ? kMint : kRose));
  }

  Future<void> _confirm() async {
    if (!allVerified) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('امسح/أكد باركود كل المنتجات الأول قبل تأكيد الطلب'),
          ),
        );
      return;
    }
    final error = await MerchantState.instance.confirmOrder(widget.order.id);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    // الطلب اتسجل على شيفت. لو مكنش في شيفت مفتوح، التطبيق فتح واحد بنقدية
    // صفرية — والكاشير لازم يعرف عشان يقفله في الآخر.
    if (MerchantState.instance.shiftAutoOpened) {
      MerchantState.instance.shiftAutoOpened = false;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
            duration: Duration(seconds: 6),
            content: Text(
                'مفيش شيفت كان مفتوح، ففتحناه تلقائياً بنقدية ٠ — تقفله من المحتوى > الشيفت')));
    }
  }

  @override

  /// Money landed on an order that had already been cancelled: the market has
  /// to reconcile it or refund it, so it is said at the top of the order.
  Widget _reviewBanner(Order order) => Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: kRose.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kRose.withValues(alpha: .35)),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.report_gmailerrorred_rounded, color: kRose, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'دفع بعد إلغاء الطلب — الفلوس اتخصمت والطلب ملغي. '
                'راجعه وارجّع المبلغ.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  fontWeight: FontWeight.w700,
                  color: kRose,
                ),
              ),
            ),
          ],
        ),
      );

  /// إرسال فاتورة الطلب للعميل: إشعار واحد لصاحب الطلب، والضغط عليه بيفتح
  /// الفاتورة في تطبيق العميل. الإرسال نفسه في السيرفر (merchant_send_invoice)
  /// عشان المحل أو الموظف الشغّال بس هو اللي يقدر يبعته.
  Future<void> _sendInvoiceToCustomer(Order order) async {
    final messenger = ScaffoldMessenger.of(context);
    final answer = await SupabaseService.instance
        .rpc('merchant_send_invoice', {'p_order_id': order.id});
    if (!mounted) return;
    final ok = answer?['ok'] == true;
    messenger.showSnackBar(SnackBar(
        content: Text(ok
            ? 'فاتورة ${order.code} اتبعتت للعميل — هتفتح عنده في التطبيق'
            : 'مقدرناش نبعت الفاتورة: ${answer?['error'] ?? 'حاول تاني'}')));
  }

  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (_, __) {
        final order =
            MerchantState.instance.orderOrNull(widget.order.id) ?? widget.order;
        return Scaffold(
          backgroundColor: kBg,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                  pinned: true,
                  backgroundColor: kBlueDeep,
                  foregroundColor: Colors.white,
                  title: Text('طلب ${order.code}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w800)),
                  actions: [
                    PopupMenuButton<String>(
                      tooltip: 'الفاتورة',
                      icon: const Icon(Icons.print_rounded),
                      onSelected: (choice) {
                        if (choice == 'send') {
                          _sendInvoiceToCustomer(order);
                          return;
                        }
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  InvoiceDocPage(order: order, only: choice)),
                        );
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                            value: 'delivery',
                            child: Text('طباعة فاتورة الكابتن')),
                        PopupMenuItem(
                            value: 'market', child: Text('طباعة فاتورة المحل')),
                        PopupMenuItem(
                            value: 'both', child: Text('النسختين')),
                        PopupMenuItem(
                            value: 'send',
                            child: Text('إرسال الفاتورة للعميل')),
                      ],
                    ),
                  ]),
              if (order.needsReview)
                SliverToBoxAdapter(child: _reviewBanner(order)),
              SliverToBoxAdapter(child: _metaCard(order)),
              // مين شايل الطلب: آخر حركة عليه من سجل الحركة.
              SliverToBoxAdapter(
                  child: OrderHandledByCard(orderId: order.id)),
              // The split across drivers: shown on every order so the merchant
              // sees the loads as they stand, and can edit them before
              // dispatch.
              SliverToBoxAdapter(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: OrderSplitCard(
                        orderId: order.id,
                        code: order.code,
                        deliveryFee: order.deliveryFee,
                        status: order.status.name,
                      ))),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              // Safety rows recorded on this order by the delivery side.
              // Reads order_safety_events; renders nothing when there are none.
              SliverToBoxAdapter(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: OrderSafetyCard(orderId: order.id))),
              if (order.status == OrderStatus.onTheWay)
                SliverToBoxAdapter(
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: OrderTrackingMap(
                            orderId: order.id, address: order.address))),
              SliverToBoxAdapter(child: _scanCard(order)),
              SliverToBoxAdapter(child: _actionsCard(order)),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      },
    );
  }

  Widget _metaCard(Order order) {
    final style = const TextStyle(fontSize: 11, color: kMuted);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(order.code,
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: kInk)),
              ),
              StatusChip(label: order.status.label, color: kBlue),
            ],
          ),
          const SizedBox(height: 8),
          Text('العميل: ${order.customerDisplayName}', style: style),
          if (order.driverName.isNotEmpty)
            Text(
                'الكابتن: ${order.driverName} • ${order.driverPhone} • لوحة ${order.driverPlateNumber}',
                style: style),
          Text(
              'العنوان: ${order.address.fullDetails} • ${order.address.zoneName}',
              style: style),
          Text(
              '${clockText(order.createdAt)} • ${egp(order.total)} • ${order.customerDisplayPhone}',
              style: style),
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('ملاحظة: ${order.note}', style: style)
          ],
        ],
      ),
    );
  }

  /// The scale weight for one weighed line. The price and the order total are
  /// recomputed by the server and shown here as soon as it answers.
  Future<void> _enterWeight(Order order, CartLine line) async {
    final controller = TextEditingController(
      text: weightInputValue(
          line.wasWeighed ? line.actualQuantity! : line.wantedQuantity),
    );
    final value = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(line.product.name,
            maxLines: 2, style: const TextStyle(fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الطلب: ${weightLabel(line.wantedQuantity)} · ${egp(line.product.price)} للكيلو',
              style: const TextStyle(fontSize: 11, color: kMuted),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'الوزن الفعلي بالكيلو',
                suffixText: 'كجم',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              final parsed = double.tryParse(
                  normalizeDigits(controller.text).replaceAll(',', '.'));
              Navigator.of(context).pop(parsed);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value <= 0) return;
    final state = MerchantState.instance;
    final error = await state.setLineWeight(order.id, line.product.id, value);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(error ??
            'اتسجل الوزن: ${weightLabel(value)} — الإجمالي بقى ${egp(order.total)}'),
      ));
  }

  Widget _scanCard(Order order) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تحقق المنتجات (الباركود على المنتجات)',
                style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 13, color: kInk)),
            const SizedBox(height: 6),
            const Text(
                'مش هينفع تأكد الطلب أو تبدأ التجهيز قبل ما كل صنف يتأكد بباركوده.',
                style: TextStyle(fontSize: 11, color: kMuted, height: 1.4)),
            const SizedBox(height: 10),
            // خانة واحدة للمسدس (USB/بلوتوث) أو الكيبورد على ويندوز،
            // وللكاميرا الزرار اللي جنب كل صنف.
            TextField(
              controller: _gunController,
              focusNode: _gunFocus,
              textInputAction: TextInputAction.done,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              decoration: const InputDecoration(
                hintText: 'امسح بالمسدس أو اكتب الباركود ثم Enter',
                prefixIcon: Icon(Icons.qr_code_scanner_rounded, size: 18),
              ),
              onSubmitted: _applyGun,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(allVerified ? Icons.verified_rounded : Icons.pending_rounded,
                    size: 16, color: allVerified ? kMint : kAmber),
                const SizedBox(width: 6),
                Text(
                    allVerified
                        ? 'كل الأصناف اتأكدت ✅'
                        : 'متأكد من ${order.lines.where((l) => l.lineStatus != 'removed' && _verified.contains(_codeOf(l))).length} من ${order.lines.where((l) => l.lineStatus != 'removed').length}',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: allVerified ? kMint : kAmber)),
              ],
            ),
            const SizedBox(height: 6),
            for (final line in order.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                            width: 44,
                            height: 44,
                            child: ProductImage(
                                product: line.product,
                                emojiFontSize: 22,
                                padding: 2)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(line.product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: kInk,
                                  decoration: line.lineStatus == 'removed'
                                      ? TextDecoration.lineThrough
                                      : null)),
                        ),
                        Text(
                            line.isWeighed
                                ? weightLabel(line.quantity)
                                : '×${line.quantity.toInt()}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: kMuted)),
                      ],
                    ),
                    if (line.isWeighed)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                line.wasWeighed
                                    ? 'الوزن المسجل: ${weightLabel(line.actualQuantity!)}'
                                    : 'العميل طلب ${weightLabel(line.wantedQuantity)}',
                                style: const TextStyle(
                                    fontSize: 10.5, color: kMuted),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _enterWeight(order, line),
                              icon: const Icon(Icons.scale_rounded, size: 15),
                              label: Text(
                                line.wasWeighed
                                    ? 'تعديل الوزن'
                                    : 'أدخل الوزن الفعلي',
                                style: const TextStyle(fontSize: 11),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: kBlue,
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 28),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (line.lineStatus == 'substitute_offered')
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _lineStatusChip(
                            'بانتظار رد العميل على البديل: ${line.substituteName}',
                            kAmber,
                          ),
                          Row(
                            children: [
                              // The free route he agreed to: the merchant's own
                              // phone dials the number already on the order.
                              TextButton.icon(
                                onPressed: order.customerPhoneDialable
                                    ? () => dialPhone(
                                        order.customerDisplayPhone,
                                        context: context)
                                    : null,
                                icon: const Icon(Icons.call_rounded, size: 16),
                                label: const Text('اتصل',
                                    style: TextStyle(fontSize: 11)),
                                style: TextButton.styleFrom(
                                  foregroundColor: kMint,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 28),
                                ),
                              ),
                              const SizedBox(width: 14),
                              TextButton.icon(
                                onPressed: () => _nudgeCustomer(order, line),
                                icon: const Icon(
                                    Icons.notifications_active_rounded,
                                    size: 16),
                                label: const Text('نبّه العميل تاني',
                                    style: TextStyle(fontSize: 11)),
                                style: TextButton.styleFrom(
                                  foregroundColor: kBlue,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 28),
                                ),
                              ),
                              const SizedBox(width: 14),
                              TextButton.icon(
                                onPressed: () => _withdrawOffer(line),
                                icon: const Icon(Icons.undo_rounded, size: 16),
                                label: const Text('اسحب العرض',
                                    style: TextStyle(fontSize: 11)),
                                style: TextButton.styleFrom(
                                  foregroundColor: kRose,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 28),
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    else if (line.lineStatus == 'substituted')
                      _lineStatusChip('العميل وافق على البديل', kMint)
                    else if (line.lineStatus == 'removed')
                      _lineStatusChip(
                          'العميل رفض البديل — اتشال من الطلب', kRose)
                    else if (isNew && line.lineStatus == 'ok')
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: () => _proposeSubstitute(order, line),
                          icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                          label: const Text(
                            'اقتراح بديل',
                            style: TextStyle(fontSize: 11),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: kBlue,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 28),
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text('الكود: ${_expectedCode(line)}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: kInkSoft,
                                letterSpacing: 1)),
                        const Spacer(),
                        if (line.listPrice case final was?)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: Text(
                              egp(was * line.quantity),
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: kMuted,
                                  decoration: TextDecoration.lineThrough),
                            ),
                          ),
                        Text(egp(line.product.price),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: kBlue)),
                      ],
                    ),
                    if (line.lineStatus != 'removed') ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text('مسح/ادخال:',
                              style:
                                  const TextStyle(fontSize: 11, color: kMuted)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextField(
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700),
                              decoration: const InputDecoration(
                                hintText: 'ادخل الباركود/الكود',
                                prefixIcon:
                                    Icon(Icons.dialpad_rounded, size: 18),
                              ),
                              onSubmitted: (value) => _applyTyped(line, value),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.qr_code_scanner_rounded),
                            color: kBlue,
                            tooltip: 'امسح بالكاميرا',
                            onPressed: () => _scanLine(line),
                          ),
                          const SizedBox(width: 4),
                          // الحالة للعرض بس: المنتج بيتأكد بالمسح أو بالكود،
                          // مش بضغطة علامة من غير ما تتأكد البضاعة.
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 6),
                            child: Icon(
                                _verified.contains(_codeOf(line))
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                color: _verified.contains(_codeOf(line))
                                    ? kMint
                                    : kMuted),
                          ),
                        ],
                      ),
                      // صنف مش متسجل له باركود في الكتالوج: مفيش حاجة تتمسح،
                      // فالتأكيد بيبقى ضغطة واضحة باسمها بدل ما الطلب يتقفل.
                      if (line.product.barcode.trim().isEmpty)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: _verified.contains(_codeOf(line))
                                ? null
                                : () => setState(
                                    () => _verified.add(_codeOf(line))),
                            icon: const Icon(Icons.done_all_rounded, size: 15),
                            label: const Text('تأكيد بدون باركود (الصنف ملوش باركود)',
                                style: TextStyle(fontSize: 11)),
                            style: TextButton.styleFrom(
                              foregroundColor: kAmber,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 28),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _lineStatusChip(String label, Color color) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _actionsCard(Order order) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isNew)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('خطوة المتجر',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: kMuted)),
                const SizedBox(height: 12),
                if (!allVerified)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'تم التحقق من ${widget.order.lines.where((l) => _verified.contains(_codeOf(l))).length} من ${widget.order.lines.length} منتجات',
                      style: const TextStyle(
                          fontSize: 11.5,
                          color: kAmber,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                SoftButton(
                    label: 'أكد الطلب ✅',
                    icon: Icons.verified_rounded,
                    color: kMint,
                    onTap: _confirm),
                const SizedBox(height: 8),
                SoftButton(
                    label: 'رفض الطلب',
                    icon: Icons.cancel_outlined,
                    color: kRose,
                    onTap: () async {
                      final yes = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                                  title: const Text('رفض الطلب؟'),
                                  content: const Text(
                                      'هتتلغي الأوردر ويتحرر أي مبلغ محجوز حسب حالة الدفع.'),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('رجوع')),
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('رفض الطلب'))
                                  ]));
                      if (yes != true) return;
                      final error =
                          await MerchantState.instance.rejectOrder(order.id);
                      if (mounted && error != null)
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(error)));
                    }),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.status.label,
                    style: const TextStyle(fontSize: 12.5, color: kMuted)),
                // The two steps after confirmation. Without them the order sat
                // on «confirmed» for ever: the captain only sees an order once
                // it is ready, so the shop had no way to hand it over.
                if (order.isScheduled)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 16, color: kViolet),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'مجدول للتنفيذ ${_clock(order.scheduledFor!)} — '
                            'هيبدأ لوحده مع فتح المحل',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: kViolet),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (order.status == OrderStatus.confirmed && !order.isScheduled)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SoftButton(
                      label: 'ابدأ التجهيز',
                      icon: Icons.shopping_basket_rounded,
                      color: kBlue,
                      onTap: _busyStep ? null : _startPreparing,
                    ),
                  ),
                if (order.status == OrderStatus.preparing)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SoftButton(
                      label: 'تم التجهيز — جاهز للكابتن',
                      icon: Icons.local_shipping_rounded,
                      color: kMint,
                      onTap: _busyStep ? null : _markReady,
                    ),
                  ),
                // The other end of the captain's «سلّمت الكاش للفرع»: without
                // this the cash sat on him for ever and the books never closed.
                if (order.paymentMethod == PaymentMethod.cash &&
                    order.status == OrderStatus.delivered)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SoftButton(
                      label: 'استلمت الكاش من الطيار',
                      icon: Icons.price_check_rounded,
                      color: kSavingsGreen,
                      onTap: _busyStep ? null : _confirmCash,
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 10),
          SoftButton(
            label: 'محادثة مع العميل 💬',
            icon: Icons.chat_bubble_rounded,
            color: kBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OrderChatPage(
                    orderId: widget.order.id,
                    title: 'محادثة طلب ${widget.order.code}',
                    myRole: 'merchant',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
