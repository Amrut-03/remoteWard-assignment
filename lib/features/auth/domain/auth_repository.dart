import '../../../core/error/result.dart';
import 'device_owner.dart';

abstract interface class AuthRepository {
  /// Emits the signed-in owner, or null when signed out. Emits the current value
  /// right away on listen.
  Stream<DeviceOwner?> watchOwner();

  DeviceOwner? get currentOwner;

  /// Google -> Firebase sign-in, then the device-owner check.
  Future<Result<DeviceOwner>> signInWithGoogle();

  Future<void> signOut();
}
