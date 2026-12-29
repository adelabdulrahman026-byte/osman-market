import 'package:flutter/material.dart';
import '../widgets/staff_login_page.dart';
import 'rider_signup_page.dart';
import 'state.dart';

class DeliveryAuthPage extends StatelessWidget {
  const DeliveryAuthPage({super.key});
  @override
  Widget build(BuildContext context) => StaffLoginPage(
        driver: true,
        onSignedIn: () => DeliveryState.instance.completeLogin(),
        onDemo: () => DeliveryState.instance.quickDemoLogin(),
        // Riders apply themselves; the store approves the account before it
        // can take work.
        onSignUp: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const RiderSignupPage())),
      );
}
