import 'package:flutter/material.dart';
import '../widgets/staff_login_page.dart';
import 'captain_signup_page.dart';
import 'state.dart';

class DeliveryAuthPage extends StatelessWidget {
  const DeliveryAuthPage({super.key});
  @override
  Widget build(BuildContext context) => StaffLoginPage(
        driver: true,
        onSignedIn: () => DeliveryState.instance.completeLogin(),
        onDemo: () => DeliveryState.instance.quickDemoLogin(),
        // He can ask for an account from here; the store still activates it.
        onSignUp: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => CaptainSignupPage(
                onDone: () => DeliveryState.instance.completeLogin()))),
      );
}
