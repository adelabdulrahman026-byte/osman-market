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
        // Every merchant account is opened by the store, so this screen has no
        // create-account link at all.
      );
}
