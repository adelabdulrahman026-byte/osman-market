import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../core/theme.dart';

/// The explainer the store is having made: his blank ID card, dummy data, the
/// mascot's photo and a moving highlight over each field. Null until the file
/// is in the tree; the drawn card stands in until then.
const String? kIdExampleAnimation = null;

/// An example of the name line on an Egyptian ID card, drawn here.
///
/// The card is invented: a made-up name, no number, no photo. It exists to
/// show which word of his name goes in which field, so the five labels and the
/// five words are the same five colours in the same order, rightmost first.
class IdExampleCard extends StatelessWidget {
  const IdExampleCard({super.key, this.compact = false});

  /// Compact draws the card on its own; the full size adds the legend under it.
  final bool compact;

  static const List<(String, String, Color)> parts = [
    ('أحمد', 'اسمك', Color(0xFF11307C)),
    ('محمد', 'اسم الأب', Color(0xFF1F4FA8)),
    ('محمود', 'اسم الجد', Color(0xFF2E6FCB)),
    ('عبد الله', 'اسم الجد التاني', Color(0xFF3E8FDB)),
    ('السيد', 'اسم العيلة', Color(0xFF57AEE4)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 1.5,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFF0B2A5B), Color(0xFF1F4FA8)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFF0B2A5B).withValues(alpha: .18),
                    blurRadius: 16,
                    offset: const Offset(0, 8)),
              ],
            ),
            padding: const EdgeInsets.all(10),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAFF),
                borderRadius: BorderRadius.circular(11),
              ),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    const Expanded(
                      child: Text('مثال توضيحي — مش بطاقة حقيقية',
                          style: TextStyle(
                              fontSize: 8.5,
                              color: Color(0xFF8A94A6),
                              fontWeight: FontWeight.w700)),
                    ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3EBF9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.person_rounded,
                          color: Color(0xFF9DB0CE), size: 26),
                    ),
                  ]),
                  const Spacer(),
                  // The name line, rightmost word first.
                  Row(
                    textDirection: TextDirection.rtl,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final (word, _, color) in parts)
                        Flexible(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 1.5),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 3, vertical: 4),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                  color: color.withValues(alpha: .5),
                                  width: .8),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(word,
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w900,
                                      color: color)),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    for (var i = 0; i < 3; i++)
                      Expanded(
                        child: Container(
                          height: 6,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCE4F2),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    for (var i = 0; i < 2; i++)
                      Expanded(
                        child: Container(
                          height: 6,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE6ECF7),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ]),
                ],
              ),
            ),
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (final (word, label, color) in parts)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
          ),
        ],
      ],
    );
  }

  /// The row that opens the example, with a thumbnail of what it shows.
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
              width: 54,
              height: 36,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: 150,
                    height: 100,
                    child: Container(
                      color: const Color(0xFF0B2A5B),
                      alignment: Alignment.center,
                      child: const IdExampleCard(compact: true),
                    ),
                  ),
                ),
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

  /// A small strip that opens the example full size.
  static Widget teaser(BuildContext context, {String? caption}) => InkWell(
        onTap: () => showIdExample(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F6FC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDCE3F0)),
          ),
          child: Row(children: [
            const Icon(Icons.badge_outlined, color: Color(0xFF11307C), size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                  caption ?? 'شوف مثال: إزاي الاسم مكتوب في البطاقة',
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: kInk)),
            ),
            const Icon(Icons.open_in_full_rounded,
                size: 16, color: Color(0xFF7C879B)),
          ]),
        ),
      );

  static Future<void> showIdExample(BuildContext context) => showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(18),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('إزاي اسمك مكتوب في البطاقة',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0B2A5B))),
                const SizedBox(height: 4),
                const Text('خمس أجزاء، من اليمين للشمال. اكتبهم بنفس الترتيب.',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 11.5, color: Color(0xFF7C879B))),
                const SizedBox(height: 12),
                if (kIdExampleAnimation case final asset?)
                  SizedBox(
                    width: 320,
                    height: 200,
                    child: Lottie.asset(asset, fit: BoxFit.contain),
                  )
                else
                  const IdExampleCard(),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('فهمت'),
                ),
              ],
            ),
          ),
        ),
      );
}
