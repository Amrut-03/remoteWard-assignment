import 'package:fieldnote/core/database/app_database.dart';
import 'package:fieldnote/core/database/database_key_store.dart';
import 'package:fieldnote/core/database/database_service.dart';
import 'package:fieldnote/core/database/records.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

/// Runs the real schema and SQL against desktop SQLite through ffi. SQLCipher
/// itself can't run in a unit test, so encryption is covered on device; this
/// covers the queries, migrations, cascade and transaction behaviour.
void main() {
  sqfliteFfiInit();

  late DatabaseService service;
  late _MockSecureStorage storage;

  Future<Database> ffiOpener(
    String path, {
    required String password,
    required OnDatabaseConfigureFn onConfigure,
    required OnDatabaseCreateFn onCreate,
    required OnDatabaseVersionChangeFn onUpgrade,
    required int version,
  }) => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: version,
      onConfigure: onConfigure,
      onCreate: onCreate,
      onUpgrade: onUpgrade,
      singleInstance: false,
    ),
  );

  final t0 = DateTime(2026, 12, 7, 10);

  OwnerRecord ownerRecord(String uid) => OwnerRecord(
    uid: uid,
    email: '$uid@example.com',
    displayName: 'Owner $uid',
    photoUrl: null,
    firstSeenAt: t0,
    lastSeenAt: t0,
  );

  FeedbackRecord feedback(String id, {String owner = 'o1', DateTime? at}) => FeedbackRecord(
    id: id,
    reference: 'FN-$id',
    ownerUid: owner,
    reporterName: 'Priya',
    reporterEmail: 'p@example.com',
    reporterPhone: '+919876543210',
    title: 'Title $id',
    category: 'crash',
    severity: 'high',
    description: 'Something broke in a reproducible way',
    deviceSummary: 'Pixel 7',
    createdAt: at ?? t0,
  );

  MediaRecord media(String id, String feedbackId, int position) => MediaRecord(
    id: id,
    feedbackId: feedbackId,
    kind: 'image',
    uri: 'content://x/$id',
    relativePath: 'Download/Fieldnote/Media/$id.jpg',
    displayName: '$id.jpg',
    mimeType: 'image/jpeg',
    sizeBytes: 100,
    position: position,
  );

  setUp(() async {
    storage = _MockSecureStorage();
    when(() => storage.read(key: any(named: 'key'))).thenAnswer((_) async => null);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});

    final db = AppDatabase(DatabaseKeyStore(storage), opener: ffiOpener, resolvePath: () async => inMemoryDatabasePath);
    service = DatabaseService(db);
    await service.upsertOwner(ownerRecord('o1'));
    await service.upsertOwner(ownerRecord('o2'));
  });

  tearDown(() => service.dispose());

  test('generates and stores a key the first time the db opens', () async {
    await service.warmUp();
    verify(
      () => storage.write(
        key: DatabaseKeyStore.storageKey,
        value: any(named: 'value'),
      ),
    ).called(1);
  });

  test('upsertOwner updates in place rather than duplicating', () async {
    final later = t0.add(const Duration(days: 1));
    await service.upsertOwner(
      OwnerRecord(
        uid: 'o1',
        email: 'new@example.com',
        displayName: 'Renamed',
        photoUrl: null,
        firstSeenAt: later,
        lastSeenAt: later,
      ),
    );
    final o = await service.ownerByUid('o1');
    expect(o!.email, 'new@example.com');
    // first_seen_at is history and must not move.
    expect(o.firstSeenAt, t0);
    expect(o.lastSeenAt, later);
  });

  test('returns entries newest first, scoped to the owner, with media in order', () async {
    await service.insertFeedback(feedback('a', at: t0), [
      media('m2', 'a', 1),
      media('m1', 'a', 0),
    ], owner: ownerRecord('o1'));
    await service.insertFeedback(feedback('b', at: t0.add(const Duration(hours: 1))), [], owner: ownerRecord('o1'));
    await service.insertFeedback(feedback('c', owner: 'o2'), [], owner: ownerRecord('o2'));

    final rows = await service.feedbackForOwner('o1');
    expect(rows.map((r) => r.feedback.id), ['b', 'a']);
    expect(rows[1].media.map((m) => m.id), ['m1', 'm2']);
    expect(rows[0].media, isEmpty);
  });

  test('entry and media are atomic: a bad media row rolls back the entry', () async {
    await expectLater(
      service.insertFeedback(feedback('a'), [media('dup', 'a', 0), media('dup', 'a', 1)], owner: ownerRecord('o1')),
      throwsA(isA<DatabaseException>()),
    );
    expect(await service.feedbackForOwner('o1'), isEmpty);
  });

  test('stats count today and with-media correctly', () async {
    final now = DateTime(2026, 12, 7, 18);
    await service.insertFeedback(feedback('a', at: DateTime(2026, 12, 6, 23)), [
      media('m1', 'a', 0),
    ], owner: ownerRecord('o1'));
    await service.insertFeedback(feedback('b', at: DateTime(2026, 12, 7, 9)), [], owner: ownerRecord('o1'));
    await service.insertFeedback(feedback('c', at: DateTime(2026, 12, 7, 17)), [
      media('m2', 'c', 0),
    ], owner: ownerRecord('o1'));

    final stats = await service.statsForOwner('o1', now: now);
    expect(stats.total, 3);
    expect(stats.today, 2);
    expect(stats.withMedia, 2);
  });

  test('creates a missing owner row instead of failing the foreign key', () async {
    await service.insertFeedback(feedback('a', owner: 'o3'), [], owner: ownerRecord('o3'));
    expect(await service.ownerByUid('o3'), isNotNull);
    expect(await service.feedbackForOwner('o3'), hasLength(1));
  });

  test('emits on changes after a write', () async {
    final emitted = expectLater(service.changes, emits(anything));
    await service.insertFeedback(feedback('a'), [], owner: ownerRecord('o1'));
    await emitted;
  });
}
