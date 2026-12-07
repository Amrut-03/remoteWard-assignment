import 'dart:developer';

import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'database_key_store.dart';
import 'schema.dart';

/// Opens a [Database] for a path + passphrase. Production uses SQLCipher;
/// tests pass an in-memory sqflite_common_ffi opener.
typedef DatabaseOpener = Future<Database> Function(
  String path, {
  required String password,
  required OnDatabaseConfigureFn onConfigure,
  required OnDatabaseCreateFn onCreate,
  required OnDatabaseVersionChangeFn onUpgrade,
  required int version,
});

Future<Database> _sqlCipherOpener(
  String path, {
  required String password,
  required OnDatabaseConfigureFn onConfigure,
  required OnDatabaseCreateFn onCreate,
  required OnDatabaseVersionChangeFn onUpgrade,
  required int version,
}) => openDatabase(
  path,
  password: password,
  version: version,
  onConfigure: onConfigure,
  onCreate: onCreate,
  onUpgrade: onUpgrade,
);

/// Owns the single encrypted connection. Opens lazily, exactly once.
class AppDatabase {
  AppDatabase(this._keyStore, {DatabaseOpener opener = _sqlCipherOpener, Future<String> Function()? resolvePath})
    : _opener = opener,
      _resolvePath = resolvePath ?? _defaultPath;

  final DatabaseKeyStore _keyStore;
  final DatabaseOpener _opener;
  final Future<String> Function() _resolvePath;

  static const fileName = 'fieldnote.db';

  Future<Database>? _connection;

  Future<Database> get database => _connection ??= _open();

  static Future<String> _defaultPath() async => p.join(await getDatabasesPath(), fileName);

  Future<Database> _open() async {
    final path = await _resolvePath();
    final key = await _keyStore.obtainKey();
    try {
      return await _openWith(path, key);
    } on DatabaseException catch (e) {
      // This only happens if the Keystore entry was wiped (app data partly cleared,
      // or secure storage reset after a key-algorithm change) while the db file stayed.
      // Without the key the file can't be decrypted, so the only way forward is a
      // fresh encrypted store. We log it instead of crashing on every launch.
      // SQLCipher reports a wrong key as SQLITE_NOTADB (26) or as a failed open.
      final wrongKey = e.isOpenFailedError() || e.toString().contains('file is not a database');
      if (!wrongKey) rethrow;
      log('Encrypted store unreadable with current key, rebuilding', name: 'AppDatabase', error: e);
      await deleteDatabase(path);
      await _keyStore.rotate();
      return _openWith(path, await _keyStore.obtainKey());
    }
  }

  Future<Database> _openWith(String path, String key) => _opener(
    path,
    password: key,
    version: Schema.version,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) => _migrate(db, 0, version),
    onUpgrade: _migrate,
  );

  static Future<void> _migrate(Database db, int from, int to) async {
    final batch = db.batch();
    for (var v = from; v < to; v++) {
      for (final statement in Schema.migrations[v]) {
        batch.execute(statement);
      }
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final pending = _connection;
    _connection = null;
    if (pending != null) await (await pending).close();
  }
}
