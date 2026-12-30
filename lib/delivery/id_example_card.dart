import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../core/theme.dart';

/// The explainer the store is having made: his blank ID card, dummy data, the
/// mascot's photo and a moving highlight over each field. Null until the file
/// is in the tree; the card drawn over his own blank image stands in until
/// then, and the slot does not move.
const String? kIdExampleAnimation = null;

/// The blank card the store sent, used as the example's own background.
const String _blank = 'assets/id_example_blank.jpg';

/// One field of the card, as fractions of the card's own box, with the words
/// that belong in it. The five parts of the name are the first two lines.
class _Field {
  const _Field(this.left, this.top, this.width, this.height, this.value,
      this.label, this.align);
  final double left, top, width, height;
  final String value;
  final String label;
  final TextAlign align;
}

const List<_Field> _fields = [
  // «الإسم الأول» and «باقي الإسم» are the two name lines on the card; the
  // invented values sit under the printed labels, in the card's own places.
  _Field(.74, .372, .20, .050, 'أحمد', 'اسمك', TextAlign.right),
  _Field(.56, .467, .38, .050, 'محمد محمود السيد', 'اسم الأب والجد واللقب',
      TextAlign.right),
  _Field(.56, .562, .38, .050, 'الإسكندرية — العجمي', 'محل الإقامة',
      TextAlign.right),
  _Field(.64, .855, .30, .050, '29802040101234', 'الرقم القومي',
      TextAlign.right),
  _Field(.12, .808, .28, .050, '١٩٩٨/٠٢/٠٤', 'تاريخ الميلاد', TextAlign.left),
];

/// The example card: his blank ID, filled with invented data, with a highlight
/// that walks the fields one by one and stops on the name split.
class IdExampleCard extends StatefulWidget {
  const IdExampleCard({super.key, this.animate = true});

  final bool animate;

  @override
  State<IdExampleCard> createState() => _IdExampleCardState();

  /// The five parts of the name, as the card splits them.
  static Widget legend() => Wrap(
        spacing: 6,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: [
          for (final (word, label, color) in const [
            ('أحمد', 'اسمك', Color(0xFF11307C)),
            ('محمد', 'اسم الأب', Color(0xFF1F4FA8)),
            ('محمود', 'اسم الجد', Color(0xFF2E6FCB)),
            ('السيد', 'اسم العيلة', Color(0xFF3E8FDB)),
          ])
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('$label = $word',
                  style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: color)),
            ),
        ],
      );

  /// The example as it sits on the step: running by itself, looping, and
  /// tapped only if he wants it bigger.
  static Widget inline(BuildContext context) => InkWell(
        onTap: () => showIdExample(context),
        borderRadius: BorderRadius.circular(12),
        child: Column(children: [
          if (kIdExampleAnimation case final asset?)
            SizedBox(
              width: 360,
              height: 204,
              child: Lottie.asset(asset,
                  fit: BoxFit.contain, repeat: true, animate: true),
            )
          else
            const IdExampleCard(),
          const SizedBox(height: 8),
          legend(),
        ]),
      );

  /// The row that opens the example, with his card as its thumbnail.
  static Widget slot(BuildContext context) => InkWell(
        onTap: () => showIdExample(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F6FC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDCE3F0)),
          ),
          child: Row(children: [
            SizedBox(
              width: 58,
              height: 33,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.asset(_blank, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('شوف مثال من البطاقة',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: kInk)),
            ),
            const Icon(Icons.play_circle_outline_rounded,
                size: 22, color: Color(0xFF11307C)),
          ]),
        ),
      );

  static Future<void> showIdExample(BuildContext context) => showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('إزاي اسمك مكتوب في البطاقة',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0B2A5B))),
                  const SizedBox(height: 4),
                  const Text('الأرقام والأسماء هنا وهمية للتوضيح بس',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 11.5, color: Color(0xFF7C879B))),
                  const SizedBox(height: 12),
                  if (kIdExampleAnimation case final asset?)
                    SizedBox(
                      width: 340,
                      height: 210,
                      child: Lottie.asset(asset, fit: BoxFit.contain),
                    )
                  else ...[
                    const IdExampleCard(),
                    const SizedBox(height: 10),
                    legend(),
                  ],
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('فهمت'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

}

class _IdExampleCardState extends State<IdExampleCard> {
  int _step = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _timer = Timer.periodic(const Duration(milliseconds: 1700), (_) {
        if (mounted) setState(() => _step = (_step + 1) % _fields.length);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
        aspectRatio: 1080 / 612,
        child: LayoutBuilder(builder: (context, size) {
          final w = size.maxWidth, h = size.maxHeight;
          final active = _fields[_step];
          return Stack(children: [
            // The card itself: his own image, at its own proportions.
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(_blank, fit: BoxFit.fill),
              ),
            ),
            // The mascot in the photo box.
            Positioned(
              left: w * .095,
              top: h * .16,
              width: w * .185,
              height: h * .40,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset('assets/dept3d/all_mascot.png', fit: BoxFit.cover),
              ),
            ),
            // The invented data, in the card's own places.
            for (final f in _fields)
              Positioned(
                left: w * f.left,
                top: h * f.top,
                width: w * f.width,
                height: h * f.height,
                child: Align(
                  alignment: f.align == TextAlign.right
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF6E6).withValues(alpha: .88),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(f.value,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1B2A3D))),
                    ),
                  ),
                ),
              ),
            // The moving highlight, with the field's own label on it.
            AnimatedPositioned(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              left: w * active.left - w * .012,
              top: h * active.top - h * .012,
              width: w * active.width + w * .024,
              height: h * active.height + h * .024,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: const Color(0xFF11307C), width: 2.2),
                    color: const Color(0xFF11307C).withValues(alpha: .10),
                  ),
                ),
              ),
            ),
          ]);
        }),
          ),
          const SizedBox(height: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              '${_fields[_step].label}: ${_fields[_step].value}',
              key: ValueKey(_step),
              style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF11307C)),
            ),
          ),
        ],
      );

}
