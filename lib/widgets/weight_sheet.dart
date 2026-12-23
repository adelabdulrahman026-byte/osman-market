import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/weight.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';

/// Choosing how much of a weighed product to buy.
///
/// The customer either picks a weight - ربع، نص، كيلو، or types any weight -
/// or says how much they want to spend and the weight is worked out from the
/// price of a kilo. The line they read before adding says the final weight can
/// move a little, because the market weighs it on a real scale.
Future<void> showWeightSheet(
  BuildContext context,
  Product product, {
  double pricePerKilo = 0,
}) {
  final price = pricePerKilo > 0 ? pricePerKilo : product.price;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _WeightSheet(product: product, pricePerKilo: price),
  );
}

class _WeightSheet extends StatefulWidget {
  const _WeightSheet({required this.product, required this.pricePerKilo});

  final Product product;
  final double pricePerKilo;

  @override
  State<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends State<_WeightSheet> {
  final TextEditingController _amount = TextEditingController();
  double _weightKilos = 1;
  bool _byAmount = false;
  bool _chosen = false;
  double? _typedAmount;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// The smallest and largest amount the shop takes for a weighed line.
  static const double _kMinAmount = 10;
  static const double _kMaxAmount = 5000;

  void _pickWeight(double kilos) {
    setState(() {
      _byAmount = false;
      _chosen = true;
      _typedAmount = null;
      _weightKilos = roundWeight(kilos);
      _amount.clear();
    });
  }

  /// A quarter of a kilo at a time, up and down, from whatever weight was
  /// picked. It never goes past what the shelf holds, and never below the
  /// smallest weight the shop sells.
  void _step(double delta) {
    final next = roundWeight(_weightKilos + delta);
    final stock = widget.product.stock;
    setState(() {
      _byAmount = false;
      _typedAmount = null;
      _amount.clear();
      if (next < kQuickWeights.first) return;
      _weightKilos = stock > 0 && next > stock ? roundWeight(stock) : next;
    });
  }

  /// «عايز بـ٣٠ جنيه»: two decimals at most, and inside the shop's limits.
  void _onAmountTyped(String text) {
    final cleaned = normalizeDigits(text).replaceAll(',', '.');
    final parsed = double.tryParse(cleaned);
    final amount = parsed == null ? 0.0 : roundMoney(parsed);
    final kilos = weightForAmount(amount, widget.pricePerKilo);
    setState(() {
      _byAmount = cleaned.trim().isNotEmpty;
      _typedAmount = amount > 0 ? amount : null;
      _weightKilos = kilos;
    });
  }

  // Two tidy rows: the fractions of a kilo on top, the heavy weights below.
  static const List<List<double>> _chipRows = <List<double>>[
    <double>[0.125, 0.25, 0.5, 1],
    <double>[2, 3, 5, 10],
  ];

  Widget _chip(double kilos) {
    final selected = !_byAmount && _weightKilos == kilos;
    return GestureDetector(
      onTap: () => _pickWeight(kilos),
      child: Container(
        height: 44,
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: selected ? kBlue : const Color(0xFFF2F5FC),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            weightLabel(kilos),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : kBlueDeep,
            ),
          ),
        ),
      ),
    );
  }

  /// The fine control that sits under the weight buttons: the buttons pick a
  /// starting weight, this walks it up and down by a quarter kilo.
  Widget _stepper() {
    final stock = widget.product.stock;
    final canUp =
        stock <= 0 || roundWeight(_weightKilos + kWeightStep) <= stock;
    final canDown =
        roundWeight(_weightKilos - kWeightStep) >= kQuickWeights.first;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FD),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            enabled: canDown,
            onTap: () => _step(-kWeightStep),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  weightLabel(_weightKilos),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                Text(
                  tr('weight.quarter'),
                  style: const TextStyle(fontSize: 9.5, color: kMuted),
                ),
              ],
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            enabled: canUp,
            onTap: () => _step(kWeightStep),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context, listen: false);
    // Ordering by amount: the line costs exactly what they typed, so the
    // preview shows that amount and not the catalogue price times a rounded
    // weight.
    final byAmountTotal = _byAmount ? _typedAmount : null;
    final total =
        byAmountTotal ?? amountForWeight(_weightKilos, widget.pricePerKilo);
    String? amountError;
    if (_byAmount) {
      final typed = _typedAmount;
      if (typed == null || typed <= 0) {
        amountError = tr('weight.between',
            vars: {'min': money(_kMinAmount), 'max': money(_kMaxAmount)});
      } else if (typed < _kMinAmount) {
        amountError = tr('weight.min', vars: {'min': money(_kMinAmount)});
      } else if (typed > _kMaxAmount) {
        amountError = tr('weight.max', vars: {'max': money(_kMaxAmount)});
      }
    }
    final canAdd = _weightKilos > 0 &&
        _weightKilos <= widget.product.stock &&
        amountError == null;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3E8F4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.product.displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr('weight.perKilo',
                    vars: {'price': money(widget.pricePerKilo)}),
                style: const TextStyle(fontSize: 12, color: kMuted),
              ),
              const SizedBox(height: 16),
              // Two rows: the quarters on top, a kilo and more underneath, so
              // nothing is crowded and nothing is hidden in a custom field.
              for (final row in _chipRows) ...[
                Row(
                  children: [
                    for (final kilos in row) ...[
                      Expanded(child: _chip(kilos)),
                    ],
                    for (var i = row.length; i < 3; i++) const Spacer(),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: const [
                  Icon(Icons.inventory_2_outlined, size: 14, color: kMuted),
                  SizedBox(width: 6),
                  Text(
                    kWeightIncludesPackaging,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: kMuted,
                    ),
                  ),
                ],
              ),
              if (_chosen && !_byAmount) ...[
                const SizedBox(height: 2),
                _stepper(),
              ],
              const SizedBox(height: 14),
              _Field(
                label: tr('weight.orAmount'),
                controller: _amount,
                onChanged: _onAmountTyped,
                suffix: tr('weight.currency'),
                hint: trNum(30),
              ),
              if (amountError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    amountError,
                    style: const TextStyle(fontSize: 10, color: kRose),
                  ),
                ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F8FD),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        byAmountTotal != null
                            ? tr('weight.forAmount', vars: {
                                'weight': weightLabel(_weightKilos),
                                'amount': money(byAmountTotal),
                              })
                            : tr('weight.times', vars: {
                                'weight': weightLabel(_weightKilos),
                                'price': money(widget.pricePerKilo),
                              }),
                        style: const TextStyle(fontSize: 12, color: kMuted),
                      ),
                    ),
                    Text(
                      money(total),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kBlueDeep,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      size: 15, color: kMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      kWeightNotice,
                      style: const TextStyle(
                        fontSize: 10.5,
                        height: 1.5,
                        color: kMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: !canAdd
                    ? null
                    : () {
                        state.addToCart(
                          widget.product,
                          quantity: _weightKilos,
                          requested: _weightKilos,
                          amount: _byAmount ? _typedAmount : null,
                        );
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(
                            content: Text(tr('weight.added', vars: {
                              'weight': weightLabel(_weightKilos),
                              'name': widget.product.displayName,
                            })),
                            duration: const Duration(milliseconds: 1600),
                            action: SnackBarAction(
                              label: tr('nav.cart'),
                              textColor: kSky,
                              onPressed: () {
                                state.selectTab(2);
                                Navigator.of(context).popUntil(
                                  (route) => route.isFirst,
                                );
                              },
                            ),
                          ));
                      },
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: canAdd ? kBlue : const Color(0xFFE3E8F4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      canAdd
                          ? tr('weight.addToCart', vars: {
                              'weight': weightLabel(_weightKilos),
                              'total': money(total),
                            })
                          : (amountError ?? tr('weight.tooMuch')),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: canAdd ? Colors.white : kMuted,
                      ),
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
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.suffix,
    this.hint,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String suffix;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FD),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9.5, color: kMuted)),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,٫]')),
                  ],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle:
                        const TextStyle(fontSize: 13, color: Color(0xFFB6C0D8)),
                  ),
                ),
              ),
              Text(suffix,
                  style: const TextStyle(fontSize: 10.5, color: kMuted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFE7EEFF) : const Color(0xFFF2F5FC),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon,
            size: 22, color: enabled ? kBlue : const Color(0xFFB6C0D8)),
      ),
    );
  }
}
