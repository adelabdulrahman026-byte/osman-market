import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';

class DriverVehiclesPage extends StatefulWidget {
  const DriverVehiclesPage({super.key});
  @override
  State<DriverVehiclesPage> createState() => _VehiclesState();
}

class _VehiclesState extends State<DriverVehiclesPage> {
  List<Map> _drivers = [];
  bool _busy = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (AppConfig.isDemo) {
      setState(() => _busy = false);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final result =
        await SupabaseService.instance.invoke('merchant/driver-vehicles', {});
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result?['ok'] == true) {
        _drivers = (result!['drivers'] as List).whereType<Map>().toList();
      } else {
        _error = 'تحميل بيانات الكباتن فشل';
      }
    });
  }

  @override
  Widget build(BuildContext c) => Scaffold(
      appBar: AppBar(title: const Text('الكباتن والمركبات')),
      body: _busy
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
              const Text('بيانات إدارية خاصة. الشاسيه مش بيظهر للعميل.',
                  style: TextStyle(fontSize: 12, color: kMuted)),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: kRose)),
              if (_error != null)
                TextButton(onPressed: _load, child: const Text('حاول تاني')),
              if (_drivers.isEmpty && _error == null)
                const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('مفيش بيانات كباتن محمّلة',
                        textAlign: TextAlign.center)),
              for (final d in _drivers)
                Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: AppCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(d['name']?.toString() ?? '',
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold)),
                          Text(d['phone']?.toString() ?? '',
                              textDirection: TextDirection.ltr),
                          Text(
                              'وسيلة التوصيل: ${d['vehicle_type'] == 'motorcycle' ? 'موتوسيكل' : d['vehicle_type'] == 'bicycle' ? 'عجلة' : 'مشاة'}'),
                          if (d['vehicle_type'] == 'motorcycle') ...[
                            Text('الموديل: ${d['model']}'),
                            Text('اللوحة: ${d['plate_number']}'),
                            Text('الشاسيه: ${d['chassis_number']}'),
                          ],
                        ]))),
            ]));
}
