import 'dart:convert';

import 'package:characters/characters.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/server_catalog.dart' show packSizeFromName;
import '../models.dart';
import 'product_image_source.dart';
import 'remote_image.dart';

// ─────────────────────────────  Interactions  ─────────────────────────────

class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = .97,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final HitTestBehavior behavior;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (!mounted || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: widget.onTap == null ? null : (_) => _set(false),
      onTapCancel: widget.onTap == null ? null : () => _set(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ─────────────────────────────  Surfaces  ─────────────────────────────

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = 24,
    this.gradient,
    this.color = kCard,
    this.border,
    this.shadow = kShadowSoft,
    this.onTap,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Gradient? gradient;
  final Color color;
  final Border? border;
  final List<BoxShadow>? shadow;
  final VoidCallback? onTap;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: gradient == null ? shadow : null,
      ),
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      child: child,
    );
    if (onTap == null) return content;
    return PressableScale(onTap: onTap, child: content);
  }
}

class SoftDivider extends StatelessWidget {
  const SoftDivider({super.key, this.height = 1, this.color = kLine});
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(height: height, color: color);
}

// ─────────────────────────────  3D icons & art  ─────────────────────────────

class GradientIcon extends StatelessWidget {
  const GradientIcon({
    super.key,
    required this.emoji,
    required this.colors,
    this.size = 56,
    this.radius,
    this.fontSize,
    this.glow = true,
    this.badge,
  });

  final String emoji;
  final List<Color> colors;
  final double size;
  final double? radius;
  final double? fontSize;
  final bool glow;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? size * .3;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(r),
              boxShadow: glow
                  ? [
                      BoxShadow(
                        color: colors.last.withValues(alpha: .34),
                        blurRadius: size * .34,
                        offset: Offset(0, size * .16),
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(r),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(colors.first, Colors.white, .28)!,
                          colors.last,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: -size * .28,
                    left: -size * .18,
                    child: Container(
                      width: size * .92,
                      height: size * .92,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withValues(alpha: .5),
                            Colors.white.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -size * .2,
                    right: -size * .12,
                    child: Container(
                      width: size * .52,
                      height: size * .52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .1),
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      emoji,
                      style: TextStyle(
                        fontSize: fontSize ?? size * .46,
                        height: 1,
                        shadows: [
                          Shadow(
                            color: colors.last.withValues(alpha: .32),
                            blurRadius: size * .12,
                            offset: Offset(0, size * .05),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .5),
                        width: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: -2,
              left: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: kRose,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  badge!,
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
    );
  }
}

class ProductArt extends StatelessWidget {
  const ProductArt({
    super.key,
    required this.product,
    this.size,
    this.radius = 20,
    this.padding = 6,
    this.art,
  });

  final Product product;
  final double? size;
  final double radius;
  final double padding;

  /// The illustration this card was given by the grid it sits in, so two
  /// cards side by side never show the same drawing.
  final String? art;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            size ?? (constraints.hasBoundedWidth ? constraints.maxWidth : 120);
        final height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : (size ?? width);
        final shortest = math.min(width, height);
        final base = product.tint;
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(base, Colors.white, .55)!,
                base,
                Color.lerp(base, kInk, .04)!,
              ],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: -shortest * .3,
                  right: -shortest * .25,
                  child: Container(
                    width: shortest * 1.05,
                    height: shortest * 1.05,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: .75),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: shortest * .1,
                  left: shortest * .12,
                  child: Container(
                    width: shortest * .8,
                    height: shortest * .12,
                    decoration: BoxDecoration(
                      color: kInk.withValues(alpha: .06),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: ProductImage(
                    product: product,
                    emojiFontSize: shortest * .48,
                    padding: padding,
                    art: art,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .55),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────  Buttons  ─────────────────────────────

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.loading = false,
    this.trailing,
    this.height = 54,
    this.gradient = kBlueGradient,
    this.expand = true,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool loading;
  final Widget? trailing;
  final double height;
  final Gradient gradient;
  final bool expand;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !loading && onTap != null;
    final button = PressableScale(
      onTap: active ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : .5,
        duration: const Duration(milliseconds: 180),
        child: Container(
          height: height,
          width: expand ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            gradient: active
                ? gradient
                : const LinearGradient(
                    colors: [Color(0xFFB9C6E4), Color(0xFF9FB0D4)],
                  ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: active ? kShadowBlue : null,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (loading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  else if (icon != null)
                    Icon(
                      // In an RTL layout forward is to the left, so a forward
                      // arrow has to follow the text direction.
                      icon == Icons.arrow_forward_rounded ||
                              icon == Icons.arrow_back_rounded
                          ? (Directionality.of(context) == TextDirection.rtl
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded)
                          : icon,
                      color: Colors.white,
                      size: 20,
                    ),
                  if (loading || icon != null) const SizedBox(width: 9),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 10),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return button;
  }
}

class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.color = kBlue,
    this.expand = false,
    this.height = 46,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final bool expand;
  final double height;

  /// Solid fill with white text, for the one primary action in a group.
  /// The default is the soft tinted button every other screen uses.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: height,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: filled ? color : color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: filled ? color : color.withValues(alpha: .16),
          ),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: filled ? Colors.white : color, size: 18),
              const SizedBox(width: 7),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: filled ? Colors.white : color,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 42,
    this.background = Colors.white,
    this.foreground = kInk,
    this.shadow = true,
    this.badgeCount = 0,
    this.border,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color background;
  final Color foreground;
  final bool shadow;
  final int badgeCount;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
              border: border,
              boxShadow: shadow
                  ? [
                      BoxShadow(
                        color: kInk.withValues(alpha: .1),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Icon(icon, color: foreground, size: size * .46),
          ),
          if (badgeCount > 0)
            Positioned(
              top: -3,
              right: -3,
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: kRose,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.6),
                ),
                child: Center(
                  child: Text(
                    badgeCount > 9 ? '9+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────  Chips  ─────────────────────────────

class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.label,
    this.icon,
    this.emoji,
    this.bg = const Color(0xFFEAF1FF),
    this.fg = kBlue,
    this.fontSize = 10.5,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    this.border,
  });

  final String label;
  final IconData? icon;
  final String? emoji;
  final Color bg;
  final Color fg;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final Border? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji != null) ...[
            Text(emoji!, style: TextStyle(fontSize: fontSize + 2, height: 1)),
            const SizedBox(width: 4),
          ],
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RatingPill extends StatelessWidget {
  const RatingPill({
    super.key,
    required this.rating,
    this.reviews,
    this.compact = false,
  });

  final double rating;
  final int? reviews;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: kAmber, size: 15),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: kInk,
          ),
        ),
        if (reviews != null && !compact) ...[
          Text(
            ' ($reviews)',
            style: const TextStyle(fontSize: 10, color: kMuted),
          ),
        ],
      ],
    );
  }
}

class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
    this.size = 32,
    this.light = false,
    this.label,
    this.atLimit = false,
    this.onLimitTap,
  });

  final double quantity;

  /// What the badge shows instead of the number, for a weighed line.
  final String? label;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final double size;
  final bool light;

  /// True when the line already holds every unit the shop has: the + is drawn
  /// closed, and a tap on it says how many are left instead of adding one.
  final bool atLimit;
  final VoidCallback? onLimitTap;

  @override
  Widget build(BuildContext context) {
    final bg = light
        ? Colors.white.withValues(alpha: .16)
        : kBlue.withValues(alpha: .08);
    final fg = light ? Colors.white : kBlue;
    return Container(
      height: size,
      padding: EdgeInsets.symmetric(horizontal: size * .12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * .42),
        border: Border.all(
          color: light
              ? Colors.white.withValues(alpha: .22)
              : kBlue.withValues(alpha: .14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepIcon(
            icon: Icons.remove_rounded,
            size: size,
            color: fg,
            onTap: onRemove,
          ),
          SizedBox(
            // A weight label («٢٥٠ جم») needs more room than a piece count.
            width: size * (label == null ? .9 : 2.1),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label ??
                      (quantity == quantity.roundToDouble()
                          ? quantity.toStringAsFixed(0)
                          : quantity.toStringAsFixed(2)),
                  style: TextStyle(
                    color: fg,
                    fontSize: size * .4,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          _StepIcon(
            icon: Icons.add_rounded,
            size: size,
            color: atLimit ? fg.withValues(alpha: .3) : fg,
            onTap: atLimit ? (onLimitTap ?? onAdd) : onAdd,
          ),
        ],
      ),
    );
  }
}

class _StepIcon extends StatelessWidget {
  const _StepIcon({
    required this.icon,
    required this.size,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final double size;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: size * .66,
        height: size,
        child: Icon(icon, size: size * .46, color: color),
      ),
    );
  }
}

// ─────────────────────────────  Section header  ─────────────────────────────

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 12),
    this.emoji,
    this.titleMaxLines = 1,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;
  final String? emoji;

  /// A long section name may run to a second line; every other section keeps
  /// its one line.
  final int titleMaxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (emoji != null) ...[
                      Text(emoji!, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        title,
                        maxLines: titleMaxLines,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: kBlueDeep,
                        ),
                      ),
                    ),
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ],
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: kBlue,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_left_rounded,
                    size: 16,
                    color: kBlue,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────  Search  ─────────────────────────────

class AppSearchBar extends StatelessWidget {
  AppSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onClear,
    this.onFilter,
    String? hint,
    this.autofocus = false,
    this.onTap,
    this.readOnly = false,
    this.elevated = true,
  }) : hint = hint ?? tr('ui.searchHint');

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final VoidCallback? onFilter;
  final String hint;
  final bool autofocus;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: elevated ? kShadowSoft : null,
        border: Border.all(color: Colors.white),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              autofocus: autofocus,
              readOnly: readOnly,
              onTap: onTap,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: kInk,
              ),
              decoration: InputDecoration(
                hintText: hint,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: kBlue,
                  size: 22,
                ),
                suffixIcon: controller.text.isNotEmpty && onClear != null
                    ? IconButton(
                        onPressed: onClear,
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
          if (onFilter != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: onFilter,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.tune_rounded,
                    color: kBlueDeep,
                    size: 22,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────  Product & shop cards  ─────────────────────────────

/// The pack size printed under a product name, or null when the name already
/// carries it, so «ميرو لين بودرة 400 جم» never repeats «400 جم».
String? sizeLineFor(Product product) {
  final unit = product.unit.trim();
  final candidate =
      unit.isNotEmpty ? unit : (packSizeFromName(product.displayName) ?? '');
  final text = candidate.trim();
  if (text.isEmpty) return null;
  final digits = RegExp(r'\d+(?:[.,]\d+)?').firstMatch(text)?.group(0);
  if (digits != null && product.displayName.contains(digits)) return null;
  return text;
}

/// Pounds are shown whole on a card: ٣.٥ would read as noise next to a price.
double _roundPounds(double value) => value.roundToDouble();

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.quantity,
    required this.onTap,
    required this.onAdd,
    required this.onRemove,
    required this.onFavorite,
    this.compact = false,
    this.width,
    this.art,
    this.quantityUnit2 = 0,
    this.onAddUnit2,
    this.onRemoveUnit2,
  });

  final Product product;
  final bool isFavorite;
  final double quantity;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onFavorite;
  final bool compact;
  final double? width;
  final String? art;

  /// How many cartons are in the cart. A product the till prices by the carton
  /// gets a button for it on the card, with the unit word on the button, so the
  /// customer adds either unit without opening the product.
  final double quantityUnit2;
  final VoidCallback? onAddUnit2;
  final VoidCallback? onRemoveUnit2;

  String _price(double v) => money(v).replaceAll(' \u062C.\u0645', '');

  /// One full-width button that says what it adds: the unit and the price are
  /// on the button, so nothing has to be remembered.
  Widget _unitButton({
    required String label,
    required double price,
    required Color color,
    required VoidCallback? onTap,
    int? pieces,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap ?? () {},
      child: Container(
        height: pieces != null && pieces > 1 ? 44 : 34,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: color.withValues(alpha: .25)),
        ),
        child: Row(
          children: [
            Icon(Icons.add_rounded, size: 16, color: color),
            const SizedBox(width: 3),
            // The unit word is the one stored on the product, never a word this
            // card makes up: a product with no unit word gets a button with its
            // price and nothing else.
            if (label.trim().isNotEmpty)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: color,
                      ),
                    ),
                    // How many pieces are in it, so he does not have to work
                    // it out: «كرتونة» with «فيها ٣٠ حتة» under it.
                    if (pieces != null && pieces > 1)
                      Text(
                        'فيها ${trNum(pieces)} حتة',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: color.withValues(alpha: .85),
                        ),
                      ),
                  ],
                ),
              )
            else
              const Spacer(),
            Text(
              money(price),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = product.imageUrl.isNotEmpty;
    return SizedBox(
      width: width,
      child: PressableScale(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: kShadowSoft,
            border: Border.all(color: const Color(0xFFEAF1FC)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: hasPhoto
                          ? ProductImage(product: product, padding: 0, art: art)
                          : ProductArt(product: product, art: art),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: _MiniIcon(
                        icon: isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite ? kRose : kBlueDeep,
                        background: Colors.transparent,
                        size: 34,
                        onTap: onFavorite,
                      ),
                    ),
                    if (product.discountPercent > 0)
                      // Top-left on purpose: the favourite heart owns the right
                      // corner, so the two never fight for the same thumb.
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(11, 5, 11, 7),
                          decoration: BoxDecoration(
                            color: kDiscountRed,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                tr('ui.discountWord'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                tr('ui.percentOnly', vars: {
                                  'percent': trNum(product.discountPercent)
                                }),
                                style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.05,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: Text(
                  product.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.25,
                    fontWeight: FontWeight.w900,
                    color: kBlueDeep,
                  ),
                ),
              ),
              // The size line is only worth a row when it says something the
              // buttons do not: a pack size. With the unit written on its
              // button, repeating it above would be the same word twice.
              if (sizeLineFor(product) case final sizeLine?
                  when !(product.hasUnit2 &&
                      sizeLine == product.unit.trim())) ...[
                const SizedBox(height: 3),
                Text(
                  // The till's word for the size, said in the customer's
                  // language: «قطعة» is «piece», «كبير» is «Large».
                  displayUnitWord(sizeLine),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: kInkSoft),
                ),
              ],
              const SizedBox(height: 6),
              if (!product.hasUnit2)
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // The struck price sits above the price he pays, and
                          // only when there is a real discount behind it.
                          if (product.compareAtPrice case final was?) 
                            Text(
                              _price(was),
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.1,
                                fontWeight: FontWeight.w600,
                                color: kMuted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          if (product.compareAtPrice != null)
                            const SizedBox(height: 1),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              money(product.sellingPrice),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: kInk,
                              ),
                            ),
                          ),
                          if (product.savingsAmount > 0) ...[
                            const SizedBox(height: 2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: kSavingsGreen,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                tr('ui.savedAmount', vars: {
                                  'amount': trNum(_roundPounds(
                                      product.savingsAmount)),
                                }),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 9,
                                  height: 1.15,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (!product.inStock)
                      // Nothing to add: the button says so instead of pretending.
                      // «غير متوفر» is longer than the old «خلص», so the chip is
                      // kept the same width: tighter padding and a smaller size.
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: kMuted.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          tr('ui.outOfStock'),
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            color: kMuted,
                          ),
                        ),
                      )
                    else if (quantity == 0)
                      _MiniIcon(
                        icon: Icons.add_rounded,
                        color: Colors.white,
                        background: kBlue,
                        size: 36,
                        onTap: onAdd,
                      )
                    else
                      QtyStepper(
                        quantity: quantity,
                        onAdd: onAdd,
                        onRemove: onRemove,
                        size: 30,
                      ),
                  ],
                ),
              if (product.hasUnit2) ...[
                _unitButton(
                  label: displayUnitWord(product.unit),
                  price: product.price,
                  color: kBlue,
                  onTap: onAdd,
                ),
                const SizedBox(height: 6),
                _unitButton(
                  label: displayUnitWord(product.unit2Label),
                  price: product.unit2Price ?? 0,
                  color: kMint,
                  onTap: onAddUnit2,
                  pieces: (product.unit2Factor ?? 0) > 1
                      ? (product.unit2Factor ?? 0).round()
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniIcon extends StatelessWidget {
  const _MiniIcon({
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
    this.size = 28,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          boxShadow: background == Colors.transparent
              ? null
              : [
                  BoxShadow(
                    color: kInk.withValues(alpha: .12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Icon(icon, color: color, size: size * .52),
      ),
    );
  }
}

class ShopCard extends StatelessWidget {
  const ShopCard({super.key, required this.shop, this.onTap});

  final Shop shop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(
        children: [
          ProductArt(
            product: Product(
              id: shop.id,
              name: shop.name,
              subtitle: shop.tagline,
              price: 0,
              unit: '',
              categoryId: '',
              emoji: shop.emoji,
              tint: shop.tint,
            ),
            size: 66,
            radius: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        shop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: kInk,
                        ),
                      ),
                    ),
                    if (shop.isFeatured)
                      TagChip(
                        label: tr('ui.featured'),
                        bg: Color(0xFFFFF4DC),
                        fg: Color(0xFFB87700),
                        fontSize: 9,
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  shop.tagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: kMuted),
                ),
                SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    TagChip(
                      label: tr('ui.minutes', vars: {'count': shop.minutes}),
                      icon: Icons.timer_rounded,
                      bg: const Color(0xFFEAF1FF),
                      fg: kBlue,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                    ),
                    TagChip(
                      label: tr('ui.km', vars: {'count': shop.distanceKm}),
                      icon: Icons.near_me_rounded,
                      bg: const Color(0xFFF2F5FC),
                      fg: kMuted,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                    ),
                    TagChip(
                      label: shop.promo,
                      emoji: '🎁',
                      bg: const Color(0xFFE7FBF3),
                      fg: kMint,
                      fontSize: 9,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────  Banners  ─────────────────────────────

class BannerCard extends StatelessWidget {
  const BannerCard({
    super.key,
    required this.banner,
    this.onTap,
    this.height = 168,
  });

  final PromoBanner banner;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: banner.colors,
          ),
          boxShadow: [
            BoxShadow(
              color: banner.colors.last.withValues(alpha: .34),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            children: [
              if (remoteImage(banner.imageUrl) != null) ...[
                Positioned.fill(
                    child: Image(
                        image: remoteImage(banner.imageUrl)!,
                        fit: BoxFit.cover)),
                Positioned.fill(
                    child: Container(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                      Colors.black.withValues(alpha: .55),
                      Colors.transparent
                    ])))),
              ],
              Positioned(
                top: -height * .5,
                left: -height * .2,
                child: Container(
                  width: height * 1.25,
                  height: height * 1.25,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .08),
                  ),
                ),
              ),
              Positioned(
                bottom: -height * .6,
                right: height * .1,
                child: Container(
                  width: height,
                  height: height,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .1),
                      width: 22,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TagChip(
                            label: banner.eyebrow,
                            bg: Colors.white.withValues(alpha: .16),
                            fg: Colors.white,
                            fontSize: 9.5,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            banner.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              banner.subtitle,
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .82),
                                fontSize: 10.5,
                                height: 1.45,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              if (banner.code != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .18),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: .3),
                                    ),
                                  ),
                                  child: Text(
                                    banner.code!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: .6,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  banner.cta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Colors.white70,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: height * .62,
                      height: height * .62,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: .12),
                            ),
                          ),
                          Icon(
                            Icons.redeem_rounded,
                            size: height * .3,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: .18),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────  Status  ─────────────────────────────

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.solid = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: solid ? 1 : .18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: solid ? Colors.white : color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: solid ? Colors.white : color,
            ),
          ),
        ],
      ),
    );
  }
}

/// The red mark on a zero-amount row: a single hand-drawn stroke struck
/// through the label and the amount at text height, slightly angled and with
/// rounded ends, so it reads as a pen crossing the line out. One painter, so
/// every zero row matches at any width.
class PenStrokePainter extends CustomPainter {
  const PenStrokePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 4) return;
    final stroke = Paint()
      ..color = kZeroAmountRed.withValues(alpha: .78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Through the middle of the text, a touch higher on the right, with a
    // shallow wobble so it never looks ruled.
    final path = Path()
      ..moveTo(2, h * .54)
      ..cubicTo(w * .3, h * .50, w * .62, h * .47, w - 2, h * .49);
    canvas.drawPath(path, stroke);
    // A lighter second pass so the pen has a taper at its start.
    final tail = Paint()
      ..color = kZeroAmountRed.withValues(alpha: .85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(3, h * .55)
        ..quadraticBezierTo(w * .1, h * .55, w * .18, h * .53),
      tail,
    );
  }

  @override
  bool shouldRepaint(covariant PenStrokePainter oldDelegate) => false;
}

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = kInk,
    this.valueStyle,
    this.zeroLine = false,
    this.bold = false,
    this.icon,
  });

  final String label;
  final String value;
  final Color valueColor;

  /// Applied over the row's own value style, for a treatment that is not a
  /// plain colour.
  final TextStyle? valueStyle;

  /// The amount on this row is zero: the whole row gets a red line under it,
  /// label and amount together. See kZeroAmountRed.
  final bool zeroLine;
  final bool bold;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    // A zero row gets a short pen stroke over the label and another over the
    // amount, each as long as its own words - nothing across the empty middle
    // between them. The stroke is painted over the text's own box, so its
    // thickness never moves anything.
    Widget struck(Widget text, AlignmentGeometry alignment) => zeroLine
        ? Align(
            alignment: alignment,
            child: Stack(
              children: [
                text,
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: const PenStrokePainter()),
                  ),
                ),
              ],
            ),
          )
        : text;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: kMuted),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: struck(
              Text(
                label,
                style: TextStyle(
                  fontSize: bold ? 13 : 12,
                  color: bold ? kInk : kMuted,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
              AlignmentDirectional.centerStart,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: struck(
              Text(
                value,
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: bold ? 15 : 12,
                  color: valueColor,
                  fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
                ).merge(valueStyle),
              ),
              AlignmentDirectional.centerEnd,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────  Misc  ─────────────────────────────

/// The customer's own picture: one of the six that ship with the app, drawn in
/// a circle. There is no upload any more, so this never needs a network, a
/// permission or a file on the phone.
class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({
    super.key,
    required this.avatarId,
    this.size = 56,
    this.selected = false,
  });

  /// 1 to 6, as saved on the account. Anything outside that lands on the first
  /// picture instead of an empty circle.
  final int avatarId;
  final double size;

  /// Draws the blue ring the picker uses to show which one is his.
  final bool selected;

  static const List<String> assets = [
    'assets/avatars/a1.png',
    'assets/avatars/a2.png',
    'assets/avatars/a3.png',
    'assets/avatars/a4.png',
    'assets/avatars/a5.png',
    'assets/avatars/a6.png',
  ];

  static String assetFor(int id) => assets[(id - 1).clamp(0, assets.length - 1)];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: selected ? Border.all(color: kBlue, width: 2.5) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        assetFor(avatarId),
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

class AvatarCircle extends StatelessWidget {
  const AvatarCircle({
    super.key,
    required this.name,
    this.size = 44,
    this.emoji = '👨🏻‍💼',
    this.photoBase64,
    this.photoUrl,
  });

  final String name;
  final double size;
  final String emoji;

  /// A picture the customer set for himself, as base64 JPEG bytes. When it is
  /// missing or cannot be decoded, the initials take over instead of an empty
  /// circle.
  final String? photoBase64;

  /// The same picture as it lives on his account, used when this phone has no
  /// local copy yet, which is what happens after a reinstall.
  final String? photoUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6FE7FF), Color(0xFF2E6BFF)],
        ),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: kBlue.withValues(alpha: .25),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipOval(child: _picture()),
    );
  }

  /// The local copy first, because it works with no network, then the copy on
  /// the account, then his initials. Never an empty circle.
  Widget _picture() {
    final local = photoBase64;
    if (local != null && local.isNotEmpty) {
      return Image.memory(
        base64Decode(local),
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => _initialsView(),
      );
    }
    final remote = photoUrl;
    if (remote != null && remote.isNotEmpty) {
      return Image.network(
        remote,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => _initialsView(),
      );
    }
    return _initialsView();
  }

  Widget _initialsView() => Center(
        child: Text(
          _initials(name),
          style: TextStyle(
            fontSize: size * .36,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      );

  /// The customer's initials. Drawn from the app font, so it can never come
  /// out as an empty box on a device that has no emoji for it.
  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    final letters = parts
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.characters.first)
        .join();
    return letters.isEmpty ? tr('common.initial') : letters;
  }
}

class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onClose,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onClose;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 42,
          height: 4,
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: kLine,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        Row(
          children: [
            if (icon != null)
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Icon(icon, color: kBlue, size: 22),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: const TextStyle(fontSize: 11.5, color: kMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (onClose != null)
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, color: kMuted),
              ),
          ],
        ),
      ],
    );
  }
}

Future<T?> showAppSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool scrollControlled = true,
  bool dismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: scrollControlled,
    useSafeArea: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    backgroundColor: Colors.white,
    barrierColor: kInk.withValues(alpha: .45),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: builder(ctx),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.colors = const [Color(0xFFDCE8FF), Color(0xFF7CA8FF)],
    this.art,
  });

  final String emoji;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final List<Color> colors;

  /// Optional animated art shown instead of the emoji tile.
  final Widget? art;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            art ??
                GradientIcon(
                    emoji: emoji, colors: colors, size: 92, glow: true),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: kInk,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: kMuted,
                height: 1.6,
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 22),
              PrimaryButton(
                label: actionLabel!,
                onTap: onAction,
                expand: false,
                height: 48,
                icon: Icons.arrow_back_rounded,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LinearProgressBar extends StatelessWidget {
  const LinearProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.colors = const [Color(0xFF4C8DFF), Color(0xFF1F5EFF)],
    this.background = const Color(0xFFE6EDFB),
  });

  final double value;
  final double height;
  final List<Color> colors;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Stack(
        children: [
          Container(height: height, color: background),
          FractionallySizedBox(
            widthFactor: value.clamp(0, 1),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SheetActionTile extends StatelessWidget {
  const SheetActionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color = kBlue,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(fontSize: 10.5, color: kMuted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                const Icon(
                  Icons.chevron_left_rounded,
                  color: kMuted,
                  size: 22,
                ),
          ],
        ),
      ),
    );
  }
}

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack = true,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 12),
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (showBack) ...[
            CircleIconButton(
              icon: Icons.arrow_forward_rounded,
              size: 40,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10.5, color: kMuted),
                  ),
                ],
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

// ─────────────────────────────  Product photo  ─────────────────────────────

/// Renders the product's photo (network URL from Supabase Storage, or a local
/// file path in demo mode) with the emoji art as loading/error fallback.

/// The picture shown for a product that has no real photo.
///
/// It is deliberately plain: a neutral panel with the product's own name on
/// it. No borrowed artwork and no stock icon, because a picture that is not
/// the product is worse than no picture. Department and category tiles are a
/// separate widget and keep their illustrations.
class GeneratedProductTile extends StatelessWidget {
  const GeneratedProductTile({
    super.key,
    required this.product,
    this.radius = 14,
    this.iconScale = .34,
    this.letterScale = .30,
    this.art,
  });

  final Product product;
  final double radius;
  final double iconScale;
  final double letterScale;

  /// Set by the grid so neighbouring cards cannot share one drawing.
  final String? art;

  @override
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.hasBoundedWidth ? constraints.maxWidth : 120.0;
        final h = constraints.hasBoundedHeight ? constraints.maxHeight : w;
        final shortest = math.min(w, h);
        return Container(
          padding: EdgeInsets.all(shortest * .12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9FD),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: kLine),
          ),
          child: Text(
            product.displayName.trim().isEmpty
                ? tr('ui.productWord')
                : product.displayName.trim(),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: (shortest * .13).clamp(9.0, 15.0),
              height: 1.35,
              fontWeight: FontWeight.w700,
              color: kInkSoft,
            ),
          ),
        );
      },
    );
  }
}

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.emojiFontSize = 40,
    this.padding = 6,
    this.art,
  });

  final Product product;
  final double emojiFontSize;
  final double padding;
  final String? art;

  Widget _fallback() =>
      GeneratedProductTile(product: product, radius: 14, art: art);

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.white,
        padding: EdgeInsets.all(padding),
        child: _raw(),
      );

  Widget _raw() {
    final url = product.imageUrl;
    if (url.isEmpty) return _fallback();
    if (url.startsWith('asset:')) {
      return Image.asset(url.substring(6),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _fallback());
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (context, _) => _fallback(),
        errorWidget: (context, _, __) => _fallback(),
      );
    }
    if (url.startsWith('blob:') || url.startsWith('data:')) {
      return Image.network(
        url,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _fallback(),
        errorBuilder: (context, error, stackTrace) => _fallback(),
      );
    }
    return fileProductImage(url, fallback: _fallback);
  }
}

/// A category tile for the home row: one big icon on a soft tinted body with
/// a drop shadow, so it reads as a physical object at that size. The icon and
/// colour come from the category name, so every tile looks deliberate instead
/// of showing a random catalog photo.
/// Department art: Microsoft's Fluent Emoji 3D set (MIT), bundled as PNG so
/// every tile in the row is the same style. A department with no art of its
/// own falls back to the tinted app icon, never to a product photo.
const _dept3d = 'assets/dept3d/';

/// Illustrations that fit a name or a department, most specific first. A
/// family carries several pictures so two products that share one keyword do
/// not have to share one drawing.
List<String> productArtFamily(String name, String id) {
  final text = '$name $id';
  bool has(List<String> words) => words.any(text.contains);
  List<String> family(List<String> files) =>
      [for (final file in files) '$_dept3d$file'];
  if (has(['مجمد', 'فروز', 'ايس كريم', 'آيس كريم'])) {
    return family(['ice.webp', 'soft_ice_cream.webp', 'cup_with_straw.webp']);
  }
  if (has(['خضار', 'فاكه', 'خضر'])) {
    return family([
      'leafy_green.webp',
      'carrot.webp',
      'green_apple.webp',
      'broccoli.webp'
    ]);
  }
  if (has(['ألبان', 'لبن', 'حليب', 'بودرة'])) {
    return family(['glass_of_milk.webp', 'milk_carton.webp']);
  }
  if (has(['جبن', 'زبادي', 'زبادى', 'دهون', 'زبدة', 'قشطة'])) {
    return family(
        ['cheese_wedge.webp', 'milk_carton.webp', 'glass_of_milk.webp']);
  }
  if (has(['مخبوز', 'خبز', 'توست'])) {
    return family(['bread.webp', 'croissant.webp']);
  }
  if (has(['لحوم', 'لحم', 'فراخ', 'دواجن', 'دجاج', 'فرخة', 'سمك', 'جمبرى'])) {
    return family(['cut_of_meat.webp', 'poultry_leg.webp']);
  }
  if (has(['معلب', 'كانز', 'كونسيرف', 'بقول', 'عدس', 'فول', 'لوبيا'])) {
    return family(['canned_food.webp', 'bread.webp']);
  }
  if (has(['مشروب', 'عصير', 'مياه', 'بيبسي', 'غازي'])) {
    return family(['bottle_with_popping_cork.webp', 'cup_with_straw.webp']);
  }
  if (has(['منظف', 'تنظيف', 'غسيل', 'صابون', 'مطهر', 'كلور'])) {
    return family(['soap.webp', 'broom.webp']);
  }
  if (has(['عناية', 'شامبو', 'كريم', 'غسول', 'معجون', 'مزيل', 'لوشن'])) {
    return family(['soap.webp', 'broom.webp']);
  }
  if (has(['أطفال', 'طفل', 'بامبرز', 'حفاض'])) {
    return family(['baby_bottle.webp', 'soap.webp']);
  }
  // Sweets, biscuits and snacks each get the closest picture in the same 3D
  // family, never the ice cream that used to stand in for all of them: a
  // dessert for sweets, a pastry for biscuits, a packaged snack for snacks.
  if (has(['حلويات', 'حلو', 'بونبون', 'كاندي', 'مربى'])) {
    return family(['soft_ice_cream.webp', 'croissant.webp']);
  }
  // Nothing in the set looks like a chocolate bar, so it keeps the icon that
  // matches its name rather than borrowing another department's picture.
  if (has(['شوكولات', 'شيكولات'])) {
    return const [];
  }
  if (has(['بسكويت', 'بسكوت', 'كوكيز', 'ويفر', 'كيك', 'اولكر', 'أولكر'])) {
    return family(['croissant.webp', 'bread.webp']);
  }
  // No chips bag, no nuts and no dates in the set either. A can of tomatoes
  // would be as wrong as the ice cream, so these keep the icon for their name.
  if (has(['سناكس', 'مقرمش', 'شيبس', 'تمر', 'لب سوداني', 'مكسرات', 'بذور'])) {
    return const [];
  }
  if (has(['فطار', 'حبوب', 'كورن', 'مكرون', 'مكرونة', 'نودلز', 'شعري'])) {
    return family(['croissant.webp', 'bread.webp', 'canned_food.webp']);
  }
  if (has(['شاي', 'قهوة', 'نسكافيه', 'كابتشينو'])) {
    return family(['cup_with_straw.webp', 'bottle_with_popping_cork.webp']);
  }
  if (has(['زيت', 'خل', 'صوص', 'دريسينج', 'طحينة', 'عسل', 'سمنة'])) {
    return family(['bottle_with_popping_cork.webp', 'canned_food.webp']);
  }
  if (has(['أرز', 'ارز', 'سكر', 'دقيق', 'شوفان'])) {
    return family(['canned_food.webp', 'bread.webp', 'croissant.webp']);
  }
  if (has(['بهار', 'توابل', 'عطارة', 'ياميش', 'مكسرات'])) {
    return family(['leafy_green.webp', 'carrot.webp', 'broccoli.webp']);
  }
  if (has(['شامبو', 'كريم', 'غسول', 'معجون', 'فرشة', 'مزيل', 'لوشن'])) {
    return family(['soap.webp', 'baby_bottle.webp']);
  }
  if (has(['ورق', 'بلاستيك', 'فويل', 'اكياس', 'أكياس', 'بطاريات'])) {
    return family(['broom.webp', 'soap.webp']);
  }
  if (has(['فراولة', 'موز', 'تفاح', 'عنب', 'مانجو', 'برتقال', 'ليمون'])) {
    return family(['green_apple.webp', 'banana.webp', 'carrot.webp']);
  }
  if (has(['خيار', 'طماطم', 'بطاطس', 'جزر', 'بصل', 'فلفل'])) {
    return family(['carrot.webp', 'broccoli.webp', 'leafy_green.webp']);
  }
  return const [];
}

/// One illustration for a name on its own, when there is no grid to look at.
String? categoryArtFor(String name, String id) {
  final family = productArtFamily(name, id);
  return family.isEmpty ? null : family.first;
}

/// Food-first generic illustrations, used only when nothing in the name or the
/// department resolves, so a grocery card never shows soap.
const _genericArtPool = <String>[
  'canned_food.webp',
  'leafy_green.webp',
  'bread.webp',
  'cup_with_straw.webp',
  'banana.webp',
  'croissant.webp',
  'carrot.webp',
  'green_apple.webp',
  'broccoli.webp',
  'bottle_with_popping_cork.webp',
  'soft_ice_cream.webp',
  // Last resort only: a food card reaches this only when every food drawing
  // before it is already taken by the cards around it.
  'soap.webp',
];

int _artHash(String key) {
  var hash = 0;
  for (final unit in key.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

/// One drawing per card in a grid. Each card takes the first picture of its own
/// family that the four cards before it did not use, so two cards side by side
/// cannot land on the same illustration even when they share a department.
List<String?> assignGridArts(List<Product> products, {String? seed}) {
  final out = <String?>[];
  final recent = <String>[if (seed != null) seed];
  for (final product in products) {
    final key = product.id.isEmpty ? product.displayName : product.id;
    final family = productArtFamily(product.displayName, product.id);
    final ordered = <String>[];
    if (family.isNotEmpty) {
      final first = family[_artHash(key) % family.length];
      ordered.add(first);
      ordered.addAll(family.where((art) => art != first));
    }
    for (final generic in _genericArtPool) {
      final full = '$_dept3d$generic';
      if (!ordered.contains(full)) ordered.add(full);
    }
    final pick = ordered.firstWhere((art) => !recent.contains(art),
        orElse: () => ordered.first);
    out.add(pick);
    recent.add(pick);
    if (recent.length > 4) recent.removeAt(0);
  }
  return out;
}

/// A tile picture carried inline (a data: URL) decoded once per URL, so a
/// rebuild of the row does not decode it again and flash an empty tile.
final Map<String, ImageProvider> _inlineTilePictures =
    <String, ImageProvider>{};

ImageProvider? _inlineTilePicture(String url) {
  if (!url.startsWith('data:')) return null;
  final cached = _inlineTilePictures[url];
  if (cached != null) return cached;
  final made = remoteImage(url);
  if (made == null) return null;
  if (_inlineTilePictures.length > 60) _inlineTilePictures.clear();
  _inlineTilePictures[url] = made;
  return made;
}

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 78,
    this.selected = false,
    this.art,
    this.faceOverride,
    this.fill = false,
    this.artScale = 1,
  });

  final IconData icon;
  final Color color;
  final double size;
  final bool selected;
  final String? art;

  /// One square, the picture in it edge to edge: no white card behind it and
  /// no padding around it, so a tile never reads as a frame inside a frame.
  final bool fill;

  /// How much a bundled drawing is scaled up inside its square. A drawing
  /// carries its own margins; 1 leaves them, above 1 fills the square more.
  final double artScale;

  /// Deeper tile background for art that would wash out on the pale face.
  final Color? faceOverride;

  @override
  Widget build(BuildContext context) {
    final radius = size * .32;
    final face = selected ? color : Color.lerp(color, Colors.white, .88)!;
    final glyph = selected ? Colors.white : color;
    final picture = art;
    final deep = faceOverride;
    final top =
        deep == null ? Colors.white : Color.lerp(deep, Colors.white, .42)!;
    final bottom = deep == null ? face : deep;
    if (fill && picture == null) {
      // No picture: one coloured square with its icon, still one square.
      return SizedBox(
        width: size,
        height: size,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color.lerp(color, Colors.white, .18)!, color],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .18),
                blurRadius: size * .08,
                offset: Offset(0, size * .02),
              ),
            ],
          ),
          child: Center(
            child: Icon(icon, size: size * .44, color: Colors.white),
          ),
        ),
      );
    }
    if (picture != null && fill) {
      final inline = _inlineTilePicture(picture);
      // A catalogue picture brings its own ground; the tile behind it is the
      // same cream so nothing reads as a second square at the corners.
      final ground = deep ??
          (picture.startsWith('http') || inline != null
              ? const Color(0xFFFAF4EA)
              : Color.lerp(color, Colors.white, .92)!);
      final Widget pictureWidget = inline != null
          ? Image(image: inline, fit: BoxFit.cover)
          : picture.startsWith('http')
              ? CachedNetworkImage(
                  imageUrl: picture,
                  fit: BoxFit.cover,
                  placeholder: (context, _) =>
                      Icon(icon, size: size * .5, color: color),
                  errorWidget: (context, _, __) =>
                      Icon(icon, size: size * .5, color: color),
                )
              : Image.asset(picture, fit: BoxFit.contain);
      return SizedBox(
        width: size,
        height: size,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: ground,
            // A neutral, tight shadow only. A coloured one rings the tile and
            // makes it read as the selected one, and a deep offset one reads
            // as a second card behind it.
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .10),
                blurRadius: size * .09,
                offset: Offset(0, size * .025),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            // A catalogue picture can carry its own rounded corners, which
            // would show the ground at the tile's corners; a hair of scale
            // pushes them outside the clip so the picture reaches the edge.
            child: picture.startsWith('http') || inline != null
                ? Transform.scale(scale: 1.16, child: pictureWidget)
                // Bundled art is drawn with its own margins; artScale fills
                // the square as much as the caller asks for.
                : Transform.scale(scale: artScale, child: pictureWidget),
          ),
        ),
      );
    }
    if (picture != null) {
      return SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [top, bottom],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (deep ?? color).withValues(alpha: .26),
                      blurRadius: size * .26,
                      offset: Offset(0, size * .11),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .9),
                    width: 1.2,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.all(size * .17),
                // A category picture may come from the catalogue (a URL) as
                // well as from the bundle, so the drawn icon set can replace
                // the bundled art without an app build.
                child: picture.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: picture,
                        fit: BoxFit.contain,
                        placeholder: (context, _) =>
                            Icon(icon, size: size * .42, color: color),
                        errorWidget: (context, _, __) =>
                            Icon(icon, size: size * .42, color: color),
                      )
                    : Image.asset(picture, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, face],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: selected ? .40 : .22),
                    blurRadius: size * .26,
                    offset: Offset(0, size * .11),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withValues(alpha: .9),
                  width: 1.2,
                ),
              ),
            ),
          ),
          Center(
            child: Icon(
              icon,
              size: size * .46,
              color: glyph,
              shadows: selected
                  ? null
                  : [
                      Shadow(
                        color: color.withValues(alpha: .30),
                        blurRadius: size * .10,
                        offset: Offset(0, size * .05),
                      ),
                    ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon and colour for a category, chosen from its Arabic name.
({IconData icon, Color color}) categoryLook(String name, String id) {
  const pairs = <(List<String>, IconData, Color)>[
    (['خضرو', 'فاكه', 'فريش'], Icons.eco_rounded, Color(0xFF12A150)),
    (
      ['ألبان', 'البان', 'لبن', 'زبادي', 'حليب'],
      Icons.local_drink_rounded,
      Color(0xFF2E6BFF)
    ),
    (['جبن'], Icons.breakfast_dining_rounded, Color(0xFFE8A21B)),
    (['مخبوز', 'خبز', 'توست'], Icons.bakery_dining_rounded, Color(0xFFB4651B)),
    (['مجمد', 'ايس كريم', 'آيس'], Icons.ac_unit_rounded, Color(0xFF1FA2C4)),
    (['لحوم', 'فراخ', 'دواجن'], Icons.set_meal_rounded, Color(0xFFD14343)),
    (['حلويات', 'شوكول', 'كاندي'], Icons.cake_rounded, Color(0xFFE45C9A)),
    (['عصائر', 'مشروب', 'مياه'], Icons.local_cafe_rounded, Color(0xFFF07B1E)),
    (['زيوت'], Icons.opacity_rounded, Color(0xFFC99400)),
    (['عطارة', 'توابل', 'بهار'], Icons.grass_rounded, Color(0xFF3F8F4B)),
    (['شعر'], Icons.content_cut_rounded, Color(0xFFB25BE0)),
    (['يدين', 'غسول'], Icons.wash_rounded, Color(0xFF2E9BD6)),
    (['أسنان', 'اسنان'], Icons.brush_rounded, Color(0xFF2E9BD6)),
    (['ملابس', 'غسيل'], Icons.local_laundry_service_rounded, Color(0xFF0E9AA7)),
    (['ورقيات', 'مناديل', 'فوط'], Icons.layers_rounded, Color(0xFF7A8CA8)),
    (['عناية', 'تجميل', 'منزلية'], Icons.spa_rounded, Color(0xFFB25BE0)),
    (['نظافة', 'منزلك'], Icons.cleaning_services_rounded, Color(0xFF0E9AA7)),
    (
      ['أطفال', 'اطفال', 'حفاض'],
      Icons.child_friendly_rounded,
      Color(0xFF4F8BF5)
    ),
    (['ألعاب', 'العاب'], Icons.toys_rounded, Color(0xFF8B5CF6)),
    (['بقول', 'بقالة', 'مخللات'], Icons.grain_rounded, Color(0xFFA8761C)),
    (['سناكس', 'شيبس', 'مقرمش'], Icons.fastfood_rounded, Color(0xFFE07B1F)),
    (
      ['بسكويت', 'بسكوت', 'كوكيز', 'ويفر'],
      Icons.cookie_rounded,
      Color(0xFFB4651B)
    ),
    (['شيكولات', 'شوكولات', 'حلويات'], Icons.cake_rounded, Color(0xFFE45C9A)),
    (
      ['قهوة', 'شاي', 'نسكافيه', 'اعشاب', 'أعشاب'],
      Icons.emoji_food_beverage_rounded,
      Color(0xFF8A5A2B)
    ),
    (
      ['أرز', 'ارز', 'سكر', 'دقيق', 'شوفان'],
      Icons.rice_bowl_rounded,
      Color(0xFF9A7B4F)
    ),
    (
      ['معلب', 'دريسينج', 'مرقة', 'صلصة', 'مكرونة', 'نودلز'],
      Icons.kitchen_rounded,
      Color(0xFFB4651B)
    ),
    (
      ['بطاري', 'إلكترون'],
      Icons.battery_charging_full_rounded,
      Color(0xFF3E7B2F)
    ),
  ];
  final text = '$name $id'.toLowerCase();
  for (final (keys, icon, color) in pairs) {
    if (keys.any((k) => text.contains(k.toLowerCase()))) {
      return (icon: icon, color: color);
    }
  }
  return (icon: Icons.category_rounded, color: kBlue);
}

class CategoryImage extends StatelessWidget {
  const CategoryImage(
      {super.key,
      required this.category,
      this.size = 58,
      this.selected = false});
  final Category category;
  final double size;
  final bool selected;

  Widget _content(Widget Function() fallback) {
    final url = category.imageUrl;
    if (url.isEmpty) return fallback();
    if (url.startsWith('asset:')) {
      return Image.asset(url.substring(6),
          fit: BoxFit.contain, errorBuilder: (c, e, st) => fallback());
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        fadeInDuration: const Duration(milliseconds: 150),
        errorWidget: (context, _, __) => fallback(),
      );
    }
    if (url.startsWith('blob:') || url.startsWith('data:')) {
      return Image.network(url,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stack) => fallback());
    }
    return fileProductImage(url, fallback: fallback);
  }

  @override
  Widget build(BuildContext context) {
    Widget glyph() => Center(
          child: category.id != 'all' && category.emoji.isNotEmpty
              ? Text(category.emoji,
                  style: TextStyle(fontSize: size * .44, height: 1))
              : Icon(
                  category.id == 'all'
                      ? Icons.grid_view_rounded
                      : Icons.photo_outlined,
                  color: selected ? Colors.white : kBlue,
                  size: size * .4),
        );

    final radius = size * .34;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Raised body: gradient face plus a soft coloured shadow so the tile
          // reads as a physical object instead of a flat square.
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: selected
                      ? const [Color(0xFF6C9BFF), Color(0xFF2E6BFF)]
                      : const [Color(0xFFFFFFFF), Color(0xFFD7E4FF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (selected ? kBlue : const Color(0xFF8FAEFF))
                        .withValues(alpha: selected ? .45 : .40),
                    blurRadius: size * .30,
                    offset: Offset(0, size * .13),
                  ),
                ],
                border: Border.all(
                  color: selected ? const Color(0xFF2E6BFF) : Colors.white,
                  width: 1.2,
                ),
              ),
            ),
          ),
          // Gloss on the top edge.
          Positioned(
            left: size * .13,
            right: size * .13,
            top: size * .07,
            height: size * .32,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * .3),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: selected ? .30 : .80),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(size * .13),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(size * .24),
                child: _content(glyph),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
