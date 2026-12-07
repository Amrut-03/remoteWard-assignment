import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceBinding {
  const DeviceBinding(this.uid, this.email);
  final String uid;
  final String email;

  /// `amrut@gmail.com` -> `am•••@gmail.com`, so the login screen can say which
  /// account owns the device without showing the full address to whoever is
  /// holding the phone.
  String get maskedEmail {
    final at = email.indexOf('@');
    if (at <= 2) return email;
    return '${email.substring(0, 2)}•••${email.substring(at)}';
  }
}

/// Remembers which Google account first claimed this install.
///
/// "Only the device owner can use the app" has to survive sign-out. Firebase alone
/// would let any Google account in after a sign-out, so the owner's uid is pinned
/// here, in secure storage, on first sign-in.
class DeviceBindingStore {
  DeviceBindingStore(this._storage);

  final FlutterSecureStorage _storage;

  static const _uidKey = 'fieldnote.owner.uid';
  static const _emailKey = 'fieldnote.owner.email';

  Future<DeviceBinding?> read() async {
    final values = await _storage.readAll();
    final uid = values[_uidKey];
    final email = values[_emailKey];
    if (uid == null || email == null) return null;
    return DeviceBinding(uid, email);
  }

  Future<void> bind(String uid, String email) async {
    await _storage.write(key: _uidKey, value: uid);
    await _storage.write(key: _emailKey, value: email);
  }
}
