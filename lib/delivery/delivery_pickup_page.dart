import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'state.dart';

/// What he takes from the branch before he rides.
///
/// One screen, one job: the shop he is standing in, every item that should be
/// in the bag, the cash he is about to carry, and one button that says he has
/// counted it. Nothing here changes an order's status: the exit is the photos
/// and the dispatch, and those stay where they are until that screen exists.
class DeliveryPickupPage extends StatefulWidget {
  const DeliveryPickupPage({super.key, required this.jobId});

  final String jobId;

  @override
  State<DeliveryPickupPage> createState() => _DeliveryPickupPageState();
}

class _DeliveryPickupPageState extends State<DeliveryPickupPage> {
  final Set<String> _checked = {};

  DeliveryJob? _job(DeliveryState s) {
    for (final j in s.mine) {
      if (j.id == widget.jobId) return j;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DeliveryState.instance,
      builder: (context, _) {
        final job = _job(DeliveryState.instance);
        if (job == null) {
          return Scaffold(
            backgroundColor: kBg,
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: kInk,
              elevation: 0,
              title: const Text('استلام الطلب',
                  style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: kInk)),
            ),
            body: const Center(
                child: Text('التوصيلة دي مش موجودة في قائمتك',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13,
                        color: kMuted))),
          );
        }
        final lines = job.lines;
        final allChecked = lines.isNotEmpty && _checked.length == lines.length;
        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: kInk,
            elevation: 0,
            centerTitle: true,
            title: const Text('استلام الطلب',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: kInk)),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            children: [
              _branchCard(job),
              const SizedBox(height: 12),
              _itemsCard(lines),
              if (job.cashToCollect > 0) ...[
                const SizedBox(height: 12),
                _cashCard(job),
              ],
              const SizedBox(height: 12),
              _missingBar(),
              const SizedBox(height: 18),
              SizedBox(
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: allChecked ? kMint : const Color(0xFFCFE7DF),
                    disabledBackgroundColor: const Color(0xFFCFE7DF),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: allChecked ? () => Navigator.of(context).pop() : null,
                  child: Text(
                    lines.isEmpty
                        ? 'مفيش أصناف في التوصيلة'
                        : 'أكّد الاستلام — ${lines.length} صنف',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: allChecked ? Colors.white : const Color(0xFF8FB3A6)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text('بعد كده صور الطلب، وساعتها يبدأ عداد التوصيلة للعميل.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: kMuted)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _branchCard(DeliveryJob job) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                      job.storeName.isEmpty ? 'الفرع' : 'فرع ${job.storeName}',
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: kInk)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE4F8F0),
                      borderRadius: BorderRadius.circular(20)),
                  child: const Text('جاهز للاستلام',
                      style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF08795A))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: kLine),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(job.code,
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kMuted)),
                const Spacer(),
                Text('التوصيلة لـ ${job.zone}',
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kMuted)),
              ],
            ),
          ],
        ),
      );

  Widget _itemsCard(List<DeliveryLine> lines) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('اللي هتشيله من الفرع',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kInk)),
                const Spacer(),
                Text('${lines.length} صنف',
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kMuted)),
              ],
            ),
            const SizedBox(height: 6),
            for (final line in lines) _lineRow(line),
          ],
        ),
      );

  Widget _lineRow(DeliveryLine line) {
    final done = _checked.contains(line.id);
    return InkWell(
      onTap: () => setState(() {
        if (done) {
          _checked.remove(line.id);
        } else {
          _checked.add(line.id);
        }
      }),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: done ? kMint : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: done ? kMint : const Color(0xFFCBD5E6), width: 1.5),
              ),
              child: done
                  ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: kInk)),
                  Text('${line.quantity} × ${line.unit}',
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: kMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cashCard(DeliveryJob job) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: const Color(0xFFE8EFFF),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.payments_rounded, color: kBlue, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('تحصيل من العميل',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: kMuted)),
                Text('كاش عند التسليم',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: kInk)),
              ],
            ),
            const Spacer(),
            Text('${job.cashToCollect.toStringAsFixed(0)} ج.م',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: kInk)),
          ],
        ),
      );

  Widget _missingBar() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
            color: const Color(0xFFEAF1FF),
            borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: const [
            Text('فيه حاجة ناقصة؟',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: kInkSoft)),
            Spacer(),
            Text('بلّغ الفرع قبل ما تمشي',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: kBlue)),
          ],
        ),
      );
}
