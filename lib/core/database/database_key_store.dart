import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Owns the SQLCipher passphrase.
///
/// The key is 256 bits from a CSPRNG, made on first launch and never shown or logged.
/// flutter_secure_storage keeps it encrypted with a Keystore-backed key on Android
/// and in the Keychain on iOS, so the `.db` file on disk is useless on its own.
class DatabaseKeyStore {
  DatabaseKeyStore(this._storage, {Random? random}) : _random = random ?? Random.secure();

  final FlutterSecureStorage _storage;
  final Random _random;

  static const storageKey = 'fieldnote.database.key.v1';

  Future<String>? _pending;

  /// Returns the existing key or makes a new one. Concurrent callers share one
  /// future, so two keys can never race each other on first launch.
  Future<String> obtainKey() => _pending ??= _readOrCreate();

  Future<bool> hasKey() async => (await _storage.read(key: storageKey)) != null;

  Future<String> _readOrCreate() async {
    final existing = await _storage.read(key: storageKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    final key = base64UrlEncode(bytes);
    await _storage.write(key: storageKey, value: key);
    return key;
  }

  /// Used only when the database has to be rebuilt.
  Future<void> rotate() async {
    _pending = null;
    await _storage.delete(key: storageKey);
  }
}
