import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/delivery/safety/safety_checkin_sheet.dart';

/// The two numbers the check-in sheet dials. Nothing asserted these before, and
/// the ambulance line was 122 for forty-five builds, which is the police.
void main() {
  test('the check-in dials the Egyptian ambulance and traffic police lines', () {
    expect(kDriverAmbulanceNumber, '123');
    expect(kDriverTrafficPoliceNumber, '128');
  });
}
