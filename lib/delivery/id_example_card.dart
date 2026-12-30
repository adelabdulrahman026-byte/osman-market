import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The card example on the name step, drawn by the app itself.
///
/// His own card is the base. A highlight box walks the four names on it one at
/// a time, then the birth date and the national number, and the line under the
/// card says which field of this form that part goes into. It ends on the name
/// split across the five fields, then starts again, for as long as the step is
/// open. No video, no sound, no button to press, and no legend row: the
/// explanation belongs to the walk itself.
class IdExampleCard extends StatefulWidget {
  const IdExampleCard({super.key, this.width = 200});

  final double width;

  /// One stop of the walk: where the box sits on the card, and what the line
  /// under the card says about it.
  static const List<(double, double, double, double, String, String)> stops = [
    (
      .700,
      .300,
      .230,
      .095,
      'عثمان',
      'ده «اسمك». بيتكتب في خانة اسمك، أول خانة في الشاشة دي.'
    ),
    (.700, .415, .230, .095, 'احمد', 'ده «اسم الأب». بيتكتب في خانة اسم الأب.'),
    (.700, .530, .230, .095, 'محمد', 'ده «اسم الجد». بيتكتب في خانة اسم الجد.'),
    (
      .700,
      .645,
      .230,
      .095,
      'عثمان',
      'ده «اسم العيلة». بيتكتب في خانة اسم العيلة.'
    ),
    (
      .070,
      .790,
      .260,
      .090,
      'تاريخ الميلاد',
      'تاريخ الميلاد بنقراه من البطاقة، مش بنطلبه منك.'
    ),
    (
      .640,
      .790,
      .300,
      .090,
      'الرقم القومي',
      'الرقم القومي بتكتبه في خطوة البطاقة، وبنطابقه باللي على الكارت.'
    ),
  ];

  /// The row that opens the example bigger, for anyone who wants it.
  static Widget slot(BuildContext context) => InkWell(
        onTap: () => showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.all(18),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('إزاي اسمك مكتوب في البطاقة',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0B2A5B))),
                const SizedBox(height: 12),
                const IdExampleCard(width: 320),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('فهمت'),
                ),
              ]),
            ),
          ),
        ),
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
              width: 52,
              height: 35,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.asset('assets/id_example_card.jpg',
                    fit: BoxFit.cover),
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
            const Icon(Icons.open_in_full_rounded,
                size: 16, color: Color(0xFF7C879B)),
          ]),
        ),
      );

  @override
  State<IdExampleCard> createState() => _IdExampleCardState();
}

class _IdExampleCardState extends State<IdExampleCard> {
  int _step = 0;
  Timer? _timer;

  /// The walk plus the closing shot.
  int get _total => IdExampleCard.stops.length + 1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2400), (_) {
      if (mounted) setState(() => _step = (_step + 1) % _total);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final closing = _step == IdExampleCard.stops.length;
    final stop = IdExampleCard.stops[closing ? 0 : _step];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.width,
          child: AspectRatio(
            aspectRatio: 1536 / 1024,
            child: LayoutBuilder(builder: (context, size) {
              final w = size.maxWidth, h = size.maxHeight;
              return Stack(children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset('assets/id_example_card.jpg',
                        fit: BoxFit.fill),
                  ),
                ),
                if (!closing)
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    left: w * stop.$1,
                    top: h * stop.$2,
                    width: w * stop.$3,
                    height: h * stop.$4,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                              color: const Color(0xFF11307C), width: 2),
                          color: const Color(0xFF11307C).withValues(alpha: .12),
                        ),
                      ),
                    ),
                  ),
              ]);
            }),
          ),
        ),
        const SizedBox(height: 8),
        // Fixed height so the fields under the card never move between stops.
        SizedBox(
          height: 56,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: closing
                  ? const Text(
                      'الاسم بيتقسم على خانات التطبيق: اسمك، اسم الأب، اسم الجد، '
                      'اسم الجد التاني، اسم العيلة',
                      key: ValueKey('closing'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 11.5,
                          height: 1.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF11307C)),
                    )
                  : Column(
                      key: ValueKey(_step),
                      children: [
                        Text(stop.$5,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0B2A5B))),
                        const SizedBox(height: 2),
                        Text(stop.$6,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 11,
                                height: 1.45,
                                color: Color(0xFF5D6B82))),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
