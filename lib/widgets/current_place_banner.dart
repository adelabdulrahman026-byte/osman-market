import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../services/location_service.dart';
import 'motion.dart';

/// "أنت في ..." strip shown at the top of the home screen. Reads the phone
/// position once, shows the place name, and offers a retry tap when location
/// is off or denied.
class CurrentPlaceBanner extends StatefulWidget {
  const CurrentPlaceBanner({super.key, this.fallbackZone});
  final String? fallbackZone;
  @override
  State<CurrentPlaceBanner> createState() => _CurrentPlaceBannerState();
}

class _CurrentPlaceBannerState extends State<CurrentPlaceBanner> {
  String? _place, _problem;
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _problem = null;
    });
    final r = await LocationService.instance.getCurrentPosition();
    String? name;
    if (r.point != null)
      name = await LocationService.instance.placeName(r.point!);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _place = name ?? (r.point != null ? widget.fallbackZone : null);
      _problem = r.point == null ? r.error : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = _loading
        ? tr('place.locating')
        : _place != null
            ? tr('place.youAreIn', vars: {'p': '$_place'})
            : tr('place.turnOn');
    return FadeSlideIn(
        offset: const Offset(0, -14),
        child: Material(
            color: const Color(0xFF0B4FD0),
            child: InkWell(
                onTap: _loading ? null : _load,
                child: Padding(
                    padding: EdgeInsets.fromLTRB(
                        18, MediaQuery.of(context).padding.top + 6, 18, 8),
                    child: Row(children: [
                      Floating(
                          amplitude: 3,
                          tilt: 0,
                          child: Icon(
                              _place != null
                                  ? Icons.location_on_rounded
                                  : Icons.location_searching_rounded,
                              color: const Color(0xFF7FE3FF),
                              size: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              child: Text(text,
                                  key: ValueKey(text),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14)))),
                      if (_loading)
                        const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                      else if (_problem != null)
                        const Icon(Icons.refresh_rounded,
                            color: Colors.white70, size: 18),
                    ])))));
  }
}
