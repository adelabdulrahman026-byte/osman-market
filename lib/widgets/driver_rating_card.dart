import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../services/storage_service.dart';
import 'ui.dart';

class DriverRatingCard extends StatefulWidget {
  const DriverRatingCard(
      {super.key,
      required this.orderId,
      required this.driverName,
      this.onSaved});
  final String orderId, driverName;
  final VoidCallback? onSaved;
  @override
  State<DriverRatingCard> createState() => _DriverRatingState();
}

class _DriverRatingState extends State<DriverRatingCard> {
  int _stars = 0;
  bool _busy = false, _loading = true, _saved = false;
  String? _error;
  final _comment = TextEditingController();
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (AppConfig.isDemo) {
      final value =
          int.tryParse(StorageService.read('rating.${widget.orderId}') ?? '');
      if (mounted)
        setState(() {
          _stars = value ?? 0;
          _saved = value != null;
          _loading = false;
        });
      return;
    }
    try {
      final row = await SupabaseService.instance.client!
          .from('driver_ratings')
          .select('stars,comment')
          .eq('order_id', widget.orderId)
          .maybeSingle()
          .timeout(const Duration(seconds: 15));
      if (mounted)
        setState(() {
          _stars = (row?['stars'] as num?)?.toInt() ?? 0;
          _saved = row != null;
          _loading = false;
          _error = null;
        });
      if (row != null && mounted) widget.onSaved?.call();
    } catch (_) {
      if (mounted)
        setState(() {
          _loading = false;
          _error = 'مقدرناش نحمّل التقييم. جرّب تفتح الطلب تاني';
        });
    }
  }

  Future<void> _save() async {
    if (_stars < 1 || _busy || _saved) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (AppConfig.isDemo) {
        await StorageService.write('rating.${widget.orderId}', '$_stars');
      } else {
        await SupabaseService.instance.client!
            .rpc('rate_delivered_driver', params: {
          'p_order_id': widget.orderId,
          'p_stars': _stars,
          'p_comment': _comment.text.trim()
        }).timeout(const Duration(seconds: 15));
      }
      if (mounted) {
        await _load();
        // Live _load confirms and closes; demo has no server lookup.
        if (_saved && AppConfig.isDemo) widget.onSaved?.call();
      }
    } catch (_) {
      if (mounted)
        setState(() => _error =
            'التقييم متحفظش. لازم الطلب يكون متسلّم ومتسجل عليه كابتن');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_saved ? 'شكرًا على تقييمك' : 'قيّم تجربة التوصيل',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold, color: kInk)),
            if (widget.driverName.isNotEmpty)
              Text(widget.driverName,
                  style: const TextStyle(fontSize: 12, color: kMuted)),
            if (_loading)
              const LinearProgressIndicator()
            else ...[
              Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          IconButton(
                              tooltip: '$i من 5',
                              onPressed: _saved || _busy
                                  ? null
                                  : () => setState(() => _stars = i),
                              icon: Icon(
                                  i <= _stars
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: kAmber,
                                  size: 34))
                      ])),
              if (!_saved) ...[
                TextField(
                    controller: _comment,
                    maxLength: 500,
                    maxLines: 2,
                    decoration:
                        const InputDecoration(labelText: 'تعليق اختياري')),
                PrimaryButton(
                    label: 'إرسال التقييم', loading: _busy, onTap: _save),
              ],
              if (AppConfig.isDemo)
                const Text('تقييم تجريبي محفوظ على الجهاز فقط',
                    style: TextStyle(fontSize: 10, color: kMuted)),
              if (_error != null)
                TextButton(
                    onPressed: _busy ? null : _load,
                    child: const Text('إعادة تحميل التقييم')),
              if (_error != null)
                Text(_error!,
                    style: const TextStyle(fontSize: 11, color: kRose)),
            ],
          ]));
}
