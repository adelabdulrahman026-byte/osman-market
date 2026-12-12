import 'package:flutter/material.dart';
import '../widgets/staff_login_page.dart';
import 'state.dart';

class MerchantAuthPage extends StatelessWidget {
  const MerchantAuthPage({super.key});
  @override
  Widget build(BuildContext context) => StaffLoginPage(
        driver: false,
        onSignedIn: () => MerchantState.instance.completeLogin(),
        onDemo: () => MerchantState.instance.quickDemoLogin(),
      );
}
