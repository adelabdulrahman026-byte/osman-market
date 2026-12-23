import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'driver_pay.dart';
import 'split_plan.dart';
import 'split_settings_page.dart';
import 'state.dart';

/// The split of one order as it stands, with a way into the editor. Sits on
/// the order details screen so the merchant sees the loads without opening
/// anything.
class OrderSplitCard extends StatefulWidget {
  const OrderSplitCard({
    super.key,
    required this.orderId,
    required this.code,
    required this.deliveryFee,
    required this.status,
  });

  final String orderId;
  final String code;
  final double deliveryFee;
  final String status;

  @override
  State<OrderSplitCard> createState() => _OrderSplitCardState();
}

class _OrderSplitCardState extends State<OrderSplitCard> {
  bool _loading = true;
  List<SplitLoad> _loads = const [];
  int _totalGrams = 0;
  bool _planFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = MerchantState.instance;
    await state.refreshSplitSettings();
    final lines = await state.loadSplitLines(widget.orderId);
    final byId = {for (final line in lines) line.id: line};
    final raw = await state.planOrderSplit(
      widget.orderId,
      vehicle: state.splitSettings.defaultVehicle,
    );
    final plan = splitFromPlan(raw, byId);
    if (!mounted) return;
    final persisted = loadsFromRows(lines);
    setState(() {
      _loads = persisted.isNotEmpty ? persisted : (plan?.loads ?? const []);
      _totalGrams = plan?.totalGrams ??
          _loads.fold<int>(0, (sum, load) => sum + load.grams);
      _planFailed = plan == null || !plan.ok;
      _loading = false;
    });
  }

  Future<void> _open() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderSplitPage(
          orderId: widget.orderId,
          code: widget.code,
          deliveryFee: widget.deliveryFee,
          status: widget.status,
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _loading = true);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final settings = MerchantState.instance.splitSettings;
    final drivers = MerchantState.instance.splitDrivers;
    String driverName(String? id) {
      if (id == null || id.isEmpty) return 'من غير كابتن';
      for (final driver in drivers) {
        if (driver['id']?.toString() == id) {
          final name = (driver['name'] ?? '').toString();
          return name.isEmpty ? 'كابتن' : name;
        }
      }
      return 'كابتن';
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.call_split_rounded, size: 18, color: kBlue),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'تقسيم الطلب على الكباتن',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
              if (!_loading)
                TagChip(
                  label: '${_loads.length} لود',
                  bg: const Color(0xFFEAF1FF),
                  fg: kBlue,
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'بنجهّز التقسيم...',
                style: TextStyle(fontSize: 11.5, color: kInk),
              ),
            )
          else ...[
            if (_planFailed)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'السيرفر مرجّعش خطة للطلب ده، التقسيم المحفوظ هو اللي ظاهر.',
                  style: TextStyle(fontSize: 11, color: kInk),
                ),
              ),
            for (final load in _loads)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    TagChip(
                      label: 'لود ${load.slot}',
                      bg: const Color(0xFFF1F3F9),
                      fg: kInk,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        driverName(load.driverId),
                        style: const TextStyle(fontSize: 12, color: kInk),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${load.itemCount} صنف • ${_kg(load.grams)}',
                      style: const TextStyle(fontSize: 11, color: kInk),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text(
              'إجمالي ${_kg(_totalGrams)} • حمولة ${splitVehicleLabel(settings.defaultVehicle)} '
              '${_kg(settings.capacityFor(settings.defaultVehicle))}',
              style: const TextStyle(fontSize: 11, color: kInk),
            ),
          ],
          const SizedBox(height: 10),
          SoftButton(
            label: 'تعديل التقسيم',
            icon: Icons.tune_rounded,
            expand: true,
            onTap: _open,
          ),
        ],
      ),
    );
  }
}

/// What this load pays its driver, straight from the merchant's rate card, so
/// the split is priced before it is handed out. Null when the rate card is off
/// or the load has no priced items.
String? _payLine(SplitLoad load) {
  final rule = MerchantState.instance.driverPay;
  if (!rule.enabled) return null;
  final value = load.valueEgp;
  if (value <= 0) return null;
  final pay = rule.amountFor(value);
  final amount = '${_egpValue(pay)} ج.م (قيمة اللود ${_egpValue(value)} ج.م)';
  // No driver on the load yet: this is what it pays whoever takes it, not a
  // promise to a named captain.
  return load.driverId == null
      ? 'لو خدها كابتن: $amount'
      : 'أجر الكابتن $amount';
}

String _egpValue(num value) {
  final rounded = value.roundToDouble();
  return value == rounded
      ? rounded.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}

String _kg(int grams) {
  final kg = grams / 1000;
  return '${kg == kg.roundToDouble() ? kg.round().toString() : kg.toStringAsFixed(1)} كجم';
}

/// The split editor: which driver carries which items, moving items between
/// drivers, merging two loads, removing a load or adding one. Writes
/// order_lines.driver_id and split_slot when the merchant saves.
class OrderSplitPage extends StatefulWidget {
  const OrderSplitPage({
    super.key,
    required this.orderId,
    required this.code,
    required this.deliveryFee,
    required this.status,
    this.debugLoads,
    this.debugChargedLoads,
  });

  final String orderId;
  final String code;
  final double deliveryFee;
  final String status;

  /// Test-only: render this split instead of loading it from the server, so
  /// the screen can be screenshotted without a live session.
  @visibleForTesting
  final List<SplitLoad>? debugLoads;

  /// Test-only: how many loads the customer was charged for, so the refund
  /// line can be photographed without a live order.
  @visibleForTesting
  final int? debugChargedLoads;

  @override
  State<OrderSplitPage> createState() => _OrderSplitPageState();
}

class _OrderSplitPageState extends State<OrderSplitPage> {
  bool _loading = true;
  bool _saving = false;
  List<SplitLoad> _loads = [];
  List<SplitLine> _unassigned = [];
  String _vehicle = '';
  int _chargedLoads = 0;
  int _uncertainGrams = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// The merchant can rearrange loads until the order is dispatched to a
  /// driver; after that the split is what the customer paid for.
  bool get _locked =>
      widget.status == 'onTheWay' ||
      widget.status == 'delivered' ||
      widget.status == 'cancelled';

  Future<void> _load() async {
    final seeded = widget.debugLoads;
    if (seeded != null) {
      if (!mounted) return;
      setState(() {
        _loads = seeded;
        _unassigned = const [];
        _chargedLoads = widget.debugChargedLoads ?? seeded.length;
        _vehicle = MerchantState.instance.splitSettings.defaultVehicle;
        _uncertainGrams = seeded.fold<int>(
          0,
          (sum, load) =>
              sum +
              load.lines
                  .where((line) => line.weightIsEstimate)
                  .fold<int>(0, (inner, line) => inner + line.grams),
        );
        _loading = false;
      });
      return;
    }
    final state = MerchantState.instance;
    await state.refreshSplitSettings();
    if (state.splitDrivers.isEmpty) await state.refreshSplitDrivers();
    final vehicle =
        _vehicle.isEmpty ? state.splitSettings.defaultVehicle : _vehicle;
    final lines = await state.loadSplitLines(widget.orderId);
    final byId = {for (final line in lines) line.id: line};
    final raw = await state.planOrderSplit(widget.orderId, vehicle: vehicle);
    final plan = splitFromPlan(raw, byId);
    if (!mounted) return;
    // The server decides which weights are guesses; the local calculation is
    // only the fallback for a deployment that does not send that field yet.
    final judged = applyServerUncertainty(lines, plan);
    final judgedById = {for (final line in judged) line.id: line};
    final judgedPlan = plan == null
        ? null
        : OrderSplit(
            loads: [
              for (final load in plan.loads)
                SplitLoad(
                  slot: load.slot,
                  driverId: load.driverId,
                  lines: [
                    for (final line in load.lines) judgedById[line.id] ?? line,
                  ],
                ),
            ],
            totalGrams: plan.totalGrams,
            capacityGrams: plan.capacityGrams,
            driversNeeded: plan.driversNeeded,
            enabled: plan.enabled,
            vehicle: plan.vehicle,
            error: plan.error,
            uncertainLineIds: plan.uncertainLineIds,
            uncertainGrams: plan.uncertainGrams,
            hasUncertaintyField: plan.hasUncertaintyField,
          );
    final persisted = loadsFromRows(judged);
    final loads = persisted.isNotEmpty
        ? persisted
        : (judgedPlan?.loads ?? const <SplitLoad>[]);
    final inLoads = <String>{
      for (final load in loads)
        for (final line in load.lines) line.id,
    };
    setState(() {
      _loads = loads;
      _unassigned = [
        for (final line in unassignedLines(lines))
          if (!inLoads.contains(line.id)) line,
      ];
      _vehicle = vehicle;
      _chargedLoads = loads.isEmpty ? 1 : loads.length;
      // The server's number when it sends one; otherwise the local
      // calculation, which is what an older deployment leaves us with.
      _uncertainGrams = plan != null && plan.hasUncertaintyField
          ? plan.uncertainGrams
          : loads.fold<int>(
              0,
              (sum, load) =>
                  sum +
                  load.lines
                      .where((line) => line.weightIsEstimate)
                      .fold<int>(0, (inner, line) => inner + line.grams),
            );
      _loading = false;
    });
  }

  String _driverName(String? id) {
    if (id == null || id.isEmpty) return 'من غير كابتن';
    for (final driver in MerchantState.instance.splitDrivers) {
      if (driver['id']?.toString() == id) {
        final name = (driver['name'] ?? '').toString();
        return name.isEmpty ? 'كابتن' : name;
      }
    }
    return 'كابتن';
  }

  String _driverSubtitle(String id) {
    for (final driver in MerchantState.instance.splitDrivers) {
      if (driver['id']?.toString() == id) {
        final vehicle = (driver['vehicle_type'] ?? '').toString();
        final phone = (driver['phone'] ?? '').toString();
        return [
          if (vehicle.isNotEmpty) splitVehicleLabel(vehicle),
          if (phone.isNotEmpty) phone,
        ].join(' • ');
      }
    }
    return '';
  }

  /// The weight one piece was counted at, and whether it is the product's own
  /// number or an estimate from its category. The merchant has to see that
  /// where the doubt starts, on the line itself.
  Widget _weightBasis(SplitLine line) {
    final unit = line.unitGrams > 0
        ? line.unitGrams
        : (line.quantity > 0 ? line.grams ~/ line.quantity : line.grams);
    String note;
    if (line.weightSource == splitWeightFromProduct) {
      note = '$unit جم للقطعة، وزن المنتج';
    } else if (line.weightSource == splitWeightFromCategory) {
      note = '$unit جم للقطعة، وزن القسم (تقديري، دوس تصحّحه)';
    } else if (line.weightSource == splitWeightFromFallback) {
      note = '$unit جم للقطعة، الوزن الافتراضي العام (تقديري، دوس تصحّحه)';
    } else {
      note = '$unit جم للقطعة';
    }
    return Text(
      note,
      style: TextStyle(
        fontSize: 10.5,
        color: line.weightIsEstimate ? const Color(0xFFB26A00) : kMuted,
      ),
    );
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickDriver(int slot) async {
    final drivers = MerchantState.instance.splitDrivers;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Text(
                'مين الكابتن؟',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
            ),
            SheetActionTile(
              icon: Icons.person_off_rounded,
              title: 'من غير كابتن',
              subtitle: 'اللود تفضل موجودة لحد ما تحدد كابتن',
              onTap: () => Navigator.of(sheetContext).pop(''),
            ),
            for (final driver in drivers)
              if (driver['blocked'] != true)
                SheetActionTile(
                  icon: Icons.two_wheeler_rounded,
                  title: (driver['name'] ?? '').toString().isEmpty
                      ? 'كابتن'
                      : driver['name'].toString(),
                  subtitle: _driverSubtitle(driver['id'].toString()),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(driver['id'].toString()),
                ),
            if (drivers.isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Text(
                  'مفيش كباتن مسجلين',
                  style: TextStyle(fontSize: 12, color: kInk),
                ),
              ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    setState(() {
      _loads = assignDriver(_loads, slot, chosen.isEmpty ? null : chosen);
    });
  }

  Future<void> _pickLineTarget(SplitLine line) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Text(
                line.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (line.productId.isNotEmpty)
              SheetActionTile(
                icon: Icons.scale_rounded,
                title: 'حدّد وزن المنتج',
                subtitle: line.weightIsEstimate
                    ? 'الوزن الحالي تقديري من القسم'
                    : 'الوزن الحالي من المنتج نفسه',
                color: kAmber,
                onTap: () => Navigator.of(sheetContext).pop('weight'),
              ),
            for (final load in _loads)
              SheetActionTile(
                icon: Icons.inventory_2_rounded,
                title: 'لود ${load.slot}، ${_driverName(load.driverId)}',
                subtitle: '${load.itemCount} صنف • ${_kg(load.grams)}',
                onTap: () =>
                    Navigator.of(sheetContext).pop('load:${load.slot}'),
              ),
            SheetActionTile(
              icon: Icons.call_split_rounded,
              title: 'لوحده في لود جديد',
              subtitle: 'ينفع تسلّمه لكابتن تاني',
              onTap: () => Navigator.of(sheetContext).pop('new'),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'weight') {
      final saved = await showProductWeightDialog(
        context,
        productId: line.productId,
        productName: line.name,
      );
      if (!saved || !mounted) return;
      setState(() => _loading = true);
      await _load();
      _toast('اتحدّث وزن المنتج');
      return;
    }
    setState(() {
      if (choice == 'new') {
        _loads = splitLineToNewLoad(_loads, line.id);
        return;
      }
      final slot = int.tryParse(choice.split(':').last);
      if (slot == null) return;
      final current = _loads.where((load) => load.slot == slot).toList();
      if (current.isNotEmpty) {
        // Moving into the load it is already in is a no-op.
        final has = current.first.lines.any((l) => l.id == line.id);
        if (has) return;
      }
      _loads = moveLineToLoad(_loads, line.id, slot);
    });
  }

  Future<void> _mergeOrRemove(SplitLoad load) async {
    final others = [
      for (final other in _loads)
        if (other.slot != load.slot) other,
    ];
    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Text(
                'لود ${load.slot}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
            ),
            for (final other in others)
              SheetActionTile(
                icon: Icons.merge_rounded,
                title: 'ادمجها في لود ${other.slot}',
                subtitle:
                    '${_driverName(other.driverId)} • ${_kg(other.grams)}',
                onTap: () =>
                    Navigator.of(sheetContext).pop('merge:${other.slot}'),
              ),
            SheetActionTile(
              icon: Icons.delete_outline_rounded,
              title: 'شيل اللود دي',
              subtitle: others.isEmpty
                  ? 'الأصناف هتبقى من غير توزيع'
                  : 'الأصناف هتتنقل للود ${others.first.slot}',
              color: const Color(0xFFE5484D),
              onTap: () => Navigator.of(sheetContext).pop(
                  others.isEmpty ? 'remove' : 'remove:${others.first.slot}'),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    setState(() {
      if (choice == 'remove') {
        _loads = removeLoad(_loads, load.slot);
        return;
      }
      final parts = choice.split(':');
      final target = int.tryParse(parts.last);
      if (target == null) return;
      _loads = parts.first == 'merge'
          ? mergeLoads(_loads, load.slot, target)
          : removeLoad(_loads, load.slot, moveToSlot: target);
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_unassigned.isNotEmpty) {
      _toast('فيه ${_unassigned.length} صنف مش متوزّع على لود، وزّعهم الأول');
      return;
    }
    if (_loads.isEmpty) {
      _toast('مفيش لودز في التقسيم');
      return;
    }
    final state = MerchantState.instance;
    final settings = state.splitSettings;
    final over = loadsOverCapacity(_loads, settings, _vehicle);
    if (over.isNotEmpty) {
      final first = over.first;
      _toast('لود ${first.slot} وزنها ${_kg(first.grams)} وأكبر من حمولة '
          '${splitVehicleLabel(_vehicle)} (${_kg(settings.capacityFor(_vehicle))})');
      return;
    }
    setState(() => _saving = true);
    final error = await state.saveOrderSplit(widget.orderId, _loads);
    if (!mounted) return;
    if (error != null) {
      setState(() => _saving = false);
      _toast(error);
      return;
    }
    final loadsBefore = _chargedLoads;
    final loadsAfter = _loads.length;
    final refund = splitRefundForReduction(
      orderFee: widget.deliveryFee,
      loadsBefore: loadsBefore,
      loadsAfter: loadsAfter,
    );
    if (refund > 0) {
      final refundError = await state.refundSplitReduction(
        orderId: widget.orderId,
        amount: refund,
        loadsBefore: loadsBefore,
        loadsAfter: loadsAfter,
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _chargedLoads = loadsAfter;
      });
      _toast(refundError ?? 'اتحفظ التقسيم، ورجعنا ${egp(refund)} للعميل');
      return;
    }
    setState(() {
      _saving = false;
      _chargedLoads = loadsAfter;
    });
    _toast('اتحفظ التقسيم');
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    final settings = state.splitSettings;
    final totalGrams = _loads.fold<int>(0, (sum, load) => sum + load.grams) +
        _unassigned.fold<int>(0, (sum, line) => sum + line.grams);
    final refund = splitRefundForReduction(
      orderFee: widget.deliveryFee,
      loadsBefore: _chargedLoads,
      loadsAfter: _loads.length,
    );
    final capacity = settings.capacityFor(_vehicle);
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: Text(
          'تقسيم الطلب ${widget.code}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : AnimatedBuilder(
              animation: state,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'ملخص التقسيم',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: kInk,
                                ),
                              ),
                            ),
                            TagChip(
                              label: '${_loads.length} لود',
                              bg: const Color(0xFFEAF1FF),
                              fg: kBlue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        InfoRow(
                          label: 'إجمالي الوزن',
                          value: _kg(totalGrams),
                          icon: Icons.scale_rounded,
                        ),
                        InfoRow(
                          label: 'الحمولة للود',
                          value: capacity > 0 ? _kg(capacity) : 'مش محددة',
                          icon: Icons.two_wheeler_rounded,
                        ),
                        InfoRow(
                          label: 'التوصيل المدفوع',
                          value: egp(widget.deliveryFee),
                          icon: Icons.payments_rounded,
                        ),
                        if (_uncertainGrams > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'من الوزن ده ${_kg(_uncertainGrams)} أوزان تقديرية '
                              '(من القسم أو الافتراضي)، دوس على الصنف تصحّحه',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFFB26A00),
                                height: 1.5,
                              ),
                            ),
                          ),
                        if (refund > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              MerchantState.splitRefundsEnabled
                                  ? 'هيترجع للعميل ${egp(refund)} بعد الحفظ، '
                                      '${egp(widget.deliveryFee)} على $_chargedLoads لودز '
                                      'ناقص ${_chargedLoads - _loads.length}'
                                  : 'الفرق ${egp(refund)} مش هيترجع للعميل، رد الفرق لسه مش مفعّل',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: kInk,
                                height: 1.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_vehicle.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          const Text(
                            'نوع الحمولة:',
                            style: TextStyle(fontSize: 12, color: kInk),
                          ),
                          const SizedBox(width: 8),
                          for (final vehicle in kSplitVehicles)
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: PressableScale(
                                onTap: _locked
                                    ? null
                                    : () async {
                                        setState(() {
                                          _vehicle = vehicle;
                                          _loading = true;
                                        });
                                        await _load();
                                      },
                                child: TagChip(
                                  label: splitVehicleLabel(vehicle),
                                  bg: _vehicle == vehicle
                                      ? kBlue
                                      : const Color(0xFFF1F3F9),
                                  fg: _vehicle == vehicle ? Colors.white : kInk,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (_unassigned.isNotEmpty) ...[
                    AppCard(
                      color: const Color(0xFFFFF6E5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'أصناف مش متوزّعة',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: kInk,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'دوس على الصنف وحطه في لود قبل الحفظ.',
                            style: TextStyle(fontSize: 11.5, color: kInk),
                          ),
                          for (final line in _unassigned)
                            InkWell(
                              onTap: () => _pickLineTarget(line),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${line.name} × ${line.quantity}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: kInk,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          _kg(line.grams),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: kInk,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: _weightBasis(line),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  for (final load in _loads)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                TagChip(
                                  label: 'لود ${load.slot}',
                                  bg: kBlue,
                                  fg: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_kg(load.grams)} • ${load.itemCount} صنف',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: kInk,
                                        ),
                                      ),
                                      if (_payLine(load) != null)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 2),
                                          child: Text(
                                            _payLine(load)!,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: kMint,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'دمج أو شيل',
                                  icon: const Icon(Icons.more_horiz_rounded,
                                      size: 20),
                                  onPressed: _locked
                                      ? null
                                      : () => _mergeOrRemove(load),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap:
                                  _locked ? null : () => _pickDriver(load.slot),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_rounded,
                                        size: 16, color: kBlue),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _driverName(load.driverId),
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w800,
                                          color: kInk,
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      'تغيير',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: kBlue,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SoftDivider(),
                            for (final line in load.lines)
                              InkWell(
                                onTap: _locked
                                    ? null
                                    : () => _pickLineTarget(line),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${line.name} × ${line.quantity}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: kInk,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Text(
                                            _kg(line.grams),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: kInk,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(Icons.swap_horiz_rounded,
                                              size: 15, color: kBlue),
                                        ],
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: _weightBasis(line),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (_locked)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        'الطلب اتصرف للكابتن أو خلص، التقسيم مش قابل للتعديل.',
                        style: TextStyle(fontSize: 11.5, color: kInk),
                      ),
                    )
                  else
                    PrimaryButton(
                      label: 'حفظ التقسيم',
                      loading: _saving,
                      onTap: _save,
                    ),
                ],
              ),
            ),
    );
  }
}
