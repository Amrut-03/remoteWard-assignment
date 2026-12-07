import 'package:local_auth/local_auth.dart';

enum GateOutcome { granted, cancelled, notConfigured, lockedOut, error }

/// Thin wrapper over local_auth that turns its exception codes into a small enum
/// the UI can show messages for.
///
/// `biometricOnly: false` on purpose: the brief says "fingerprint/password", so a
/// device PIN or pattern also counts. That also keeps phones with no fingerprint
/// sensor usable.
class BiometricGate {
  BiometricGate(this._auth);

  final LocalAuthentication _auth;

  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported();
    } on Exception {
      return false;
    }
  }

  Future<GateOutcome> verify(String reason) async {
    try {
      final ok = await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
      return ok ? GateOutcome.granted : GateOutcome.cancelled;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback => GateOutcome.cancelled,
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware => GateOutcome.notConfigured,
        LocalAuthExceptionCode.temporaryLockout || LocalAuthExceptionCode.biometricLockout => GateOutcome.lockedOut,
        _ => GateOutcome.error,
      };
    } on Exception {
      return GateOutcome.error;
    }
  }
}
