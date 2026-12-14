import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import '../services/route_service.dart';
import 'ui.dart';

/// Arabic address search for the delivery address screen.
///
/// Returns the point the customer picked, or null if they backed out. The
/// district is shown on every row because street names repeat across
/// Alexandria, and picking the wrong one is how a pin ends up in the sea.
class AddressSearchSheet extends StatefulWidget {
  const AddressSearchSheet({super.key, this.near});

  /// Bias results towards where the customer is now, when we know it.
  final GeoPoint? near;

  @override
  State<AddressSearchSheet> createState() => _AddressSearchState();
}

class _AddressSearchState extends State<AddressSearchSheet> {
  final _controller = TextEditingController();
  Timer? _debounce;
  bool _busy = false;
  String? _error;
  List<PlaceResult> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 3) {
      setState(() {
        _results = const [];
        _error = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () => _run(value));
  }

  Future<void> _run(String value) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final results =
        await RouteService.instance.search(value, near: widget.near);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _results = results;
      if (results.isEmpty) _error = 'مفيش نتايج. جرّب تكتب اسم الشارع أو المنطقة.';
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFD7DCE5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: _onChanged,
                onSubmitted: _run,
                decoration: InputDecoration(
                  hintText: 'اكتب اسم الشارع أو المنطقة',
                  prefixIcon: const Icon(Icons.search, color: kMuted),
                  suffixIcon: _busy
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF3F5F9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_error!,
                      style: const TextStyle(fontSize: 12, color: kMuted)),
                ),
              if (_results.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final r = _results[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.place_outlined, color: kBlue),
                        title: Text(
                          r.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          r.district.isEmpty
                              ? r.formatted
                              : '${r.district} • ${r.formatted}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: kMuted),
                        ),
                        onTap: () => Navigator.pop(context, r.point),
                      );
                    },
                  ),
                ),
            ]),
          ),
        ),
      );
}

/// Warn, never block. A plot on a street the map has not caught up with, a
/// new building or a compound with no mapped roads are all normal here, and
/// refusing to save would cost a real order. The customer confirms once and
/// the address is saved as they placed it.
Future<bool> confirmUnmappedPin(
    BuildContext context, PlaceCheck? check, GeoPoint point) async {
  if (check == null || !check.needsConfirmation) return true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('تأكيد مكان البيت'),
      content: Text(
        check.formatted.isEmpty
            ? 'النقطة دي بعيدة عن أي شارع معروف. لو ده مكان البيت فعلًا كمّل، '
                'وإلا ارجع وحرّك الدبوس.'
            : 'أقرب عنوان معروف على بعد ${check.distanceM.round()} متر '
                '(${check.formatted}). لو ده مكان البيت فعلًا كمّل.',
        style: const TextStyle(fontSize: 13, height: 1.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('هرجع أظبط الدبوس'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('أيوه، ده مكان البيت'),
        ),
      ],
    ),
  );
  return ok ?? false;
}
