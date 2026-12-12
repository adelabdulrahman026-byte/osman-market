import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import 'driver_vehicles_page.dart';

class CreateDriverPage extends StatefulWidget {
  const CreateDriverPage({super.key});
  @override
  State<CreateDriverPage> createState() => _CreateDriverState();
}

class _CreateDriverState extends State<CreateDriverPage> {
  final _name = TextEditingController(),
      _phone = TextEditingController(),
      _password = TextEditingController();
  String _vehicle = 'motorcycle';
  final _model = TextEditingController(),
      _plate = TextEditingController(),
      _chassis = TextEditingController();
  bool _busy = false, _hidden = true;
  String? _error, _success;
  @override
  void dispose() {
    _model.dispose();
    _plate.dispose();
    _chassis.dispose();
    _name.dispose();
    _phone.dispose();
    _password.clear();
    _password.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_busy) return;
    if (AppConfig.isDemo) {
      setState(() => _error =
          'إنشاء حساب حقيقي محتاج ربط Supabase. مش بنعمل حسابات وهمية في وضع التجربة');
      return;
    }
    if (_name.text.trim().length < 3 || _password.text.length < 12) {
      setState(() => _error = 'اكتب الاسم وكلمة مرور ١٢ حرف على الأقل');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _success = null;
    });
    final result =
        await SupabaseService.instance.invoke('merchant/create-driver', {
      'name': _name.text.trim(),
      'phone': _phone.text.trim(),
      'password': _password.text,
      'vehicle_type': _vehicle,
      'vehicle_model': _vehicle == 'motorcycle' ? _model.text.trim() : '',
      'plate_number': _vehicle == 'motorcycle' ? _plate.text.trim() : '',
      'chassis_number': _vehicle == 'motorcycle' ? _chassis.text.trim() : ''
    });
    _password.clear();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result?['ok'] == true) {
        _success =
            'حساب الكابتن اتعمل. يقدر يدخل برقم ${result!['phone']}. سلّمه كلمة المرور بشكل خاص.';
        _name.clear();
        _phone.clear();
        _model.clear();
        _plate.clear();
        _chassis.clear();
      } else {
        _error = result?['error']?.toString() ??
            'إنشاء الحساب فشل. راجع الاتصال وصلاحية التاجر';
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('إنشاء حساب كابتن'), actions: [
        IconButton(
            tooltip: 'الكباتن والمركبات',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const DriverVehiclesPage())),
            icon: const Icon(Icons.badge_outlined))
      ]),
      body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('حساب دليفري جديد فقط',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
                'الحساب ده ليه صلاحية كابتن، مش تاجر. الرقم لازم يكون للكابتن وبإذنه. الحسابات الموجودة مش بيتغير دورها من هنا.',
                style: TextStyle(fontSize: 12, color: kMuted)),
            const SizedBox(height: 20),
            TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'اسم الكابتن'),
                maxLength: 100),
            const SizedBox(height: 12),
            TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration:
                    const InputDecoration(labelText: 'رقم موبايل الكابتن')),
            const SizedBox(height: 12),
            TextField(
                controller: _password,
                obscureText: _hidden,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                    labelText: 'كلمة المرور، ١٢ حرف على الأقل',
                    suffixIcon: IconButton(
                        onPressed: () => setState(() => _hidden = !_hidden),
                        icon: Icon(_hidden
                            ? Icons.visibility
                            : Icons.visibility_off)))),
            const SizedBox(height: 12),
            const Text(
                'سلّم كلمة المرور للكابتن بشكل خاص، مش في جروب. بنمسحها من الشاشة بعد محاولة الإنشاء ومش بتظهر في قائمة الحسابات.',
                style: TextStyle(fontSize: 11, color: kMuted)),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
                initialValue: _vehicle,
                decoration: const InputDecoration(labelText: 'وسيلة التوصيل'),
                items: const [
                  DropdownMenuItem(
                      value: 'motorcycle', child: Text('موتوسيكل')),
                  DropdownMenuItem(value: 'bicycle', child: Text('عجلة')),
                  DropdownMenuItem(value: 'foot', child: Text('مشاة'))
                ],
                onChanged: (v) => setState(() => _vehicle = v!)),
            if (_vehicle == 'motorcycle') ...[
              const SizedBox(height: 12),
              TextField(
                  controller: _model,
                  decoration:
                      const InputDecoration(labelText: 'موديل الموتوسيكل')),
              const SizedBox(height: 12),
              TextField(
                  controller: _plate,
                  decoration: const InputDecoration(
                      labelText: 'رقم اللوحة (للعميل والمتجر)')),
              const SizedBox(height: 12),
              TextField(
                  controller: _chassis,
                  decoration: const InputDecoration(
                      labelText: 'رقم الشاسيه (للإدارة فقط)')),
            ],
            const SizedBox(height: 20),
            PrimaryButton(
                label: 'إنشاء حساب الكابتن', loading: _busy, onTap: _create),
            if (_error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(_error!, style: const TextStyle(color: kRose))),
            if (_success != null)
              Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(_success!, style: const TextStyle(color: kMint))),
          ])));
}
