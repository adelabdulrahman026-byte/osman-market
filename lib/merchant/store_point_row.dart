import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/ui.dart';
import 'state.dart';
import 'store_map_page.dart';

/// The shop's own point, at the top of the content page because the map
/// features wait on it: until it is set, no delivery can be drawn from the
/// shop.
class StorePointRow extends StatefulWidget {
  const StorePointRow({super.key});

  @override
  State<StorePointRow> createState() => _StorePointRowState();
}

class _StorePointRowState extends State<StorePointRow> {
  @override
  void initState() {
    super.initState();
    MerchantState.instance.refreshStore();
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final store = state.store;
        final set = store?.hasPin ?? false;
        final subtitle = store == null
            ? 'مفيش محل مسجل على الحساب ده'
            : set
                ? 'محدد • كل التوصيل بيبدأ من هنا'
                : 'مش محدد • كل التوصيل مستني النقطة دي';
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            color: set ? kCard : const Color(0xFFFFF7E8),
            border:
                Border.all(color: set ? kLine : kAmber.withValues(alpha: 0.5)),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StoreMapPage()),
            ),
            child: Row(
              children: [
                Icon(
                  set ? Icons.place_rounded : Icons.place_outlined,
                  size: 20,
                  color: set ? kMint : kAmber,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مكان المحل',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 11, color: kInk),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, size: 20, color: kMuted),
              ],
            ),
          ),
        );
      },
    );
  }
}
