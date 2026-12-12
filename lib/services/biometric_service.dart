import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricOutcome { success, canceled, failed, unavailable, lockedOut }

/// Fingerprint / Face ID / device PIN gate.
///
/// The same UI is shown before every online payment, and the user can also
/// protect opening the app. On platforms without a local-auth implementation
/// (web preview, widget tests) it reports [BiometricOutcome.unavailable] and the
/// UI falls back to the app PIN.
class BiometricService {
  BiometricService._();

  static final BiometricService instance = BiometricService._();

  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    if (kIsWeb) return false;
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<List<BiometricType>> availableTypes() async {
    if (kIsWeb) return const [];
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return const [];
    }
  }

  Future<BiometricOutcome> authenticate({
    String reason = 'أكد العملية ببصمة الإصبع أو Face ID',
    bool biometricOnly = false,
  }) async {
    if (kIsWeb) return BiometricOutcome.unavailable;
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
        sensitiveTransaction: true,
      );
      return ok ? BiometricOutcome.success : BiometricOutcome.failed;
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout =>
          BiometricOutcome.canceled,
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
        LocalAuthExceptionCode.uiUnavailable =>
          BiometricOutcome.unavailable,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout =>
          BiometricOutcome.lockedOut,
        _ => BiometricOutcome.failed,
      };
    } catch (_) {
      return BiometricOutcome.unavailable;
    }
  }
}
