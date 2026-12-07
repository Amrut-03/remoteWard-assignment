import 'dart:async';

import 'package:sqflite_sqlcipher/sqflite.dart';

import 'app_database.dart';
import 'records.dart';
import 'schema.dart';

class FeedbackStats {
  const FeedbackStats({required this.total, required this.today, required this.withMedia});
  final int total;
  final int today;
  final int withMedia;
}

/// The only class allowed to run SQL. Repositories depend on this, never on [Database].
///
/// Also exposes [changes], so screens like the owner console refresh after a
/// write without polling.
class DatabaseService {
  DatabaseService(this._appDatabase);

  final AppDatabase _appDatabase;
  final _changes = StreamController<void>.broadcast();

  Stream<void> get changes => _changes.stream;

  Future<Database> get _db => _appDatabase.database;

  /// Warm the connection during app start so the first submit doesn't pay for
  /// SQLCipher's key derivation.
  Future<void> warmUp() async => _db;

  // ---------------------------------------------------------------- owners

  Future<void> upsertOwner(OwnerRecord owner) async {
    final db = await _db;
    await db.transaction((txn) async {
      final updated = await txn.update(
        Tables.owners,
        {
          'email': owner.email,
          'display_name': owner.displayName,
          'photo_url': owner.photoUrl,
          'last_seen_at': owner.lastSeenAt.millisecondsSinceEpoch,
        },
        where: 'uid = ?',
        whereArgs: [owner.uid],
      );
      if (updated == 0) await txn.insert(Tables.owners, owner.toRow());
    });
  }

  Future<OwnerRecord?> ownerByUid(String uid) async {
    final db = await _db;
    final rows = await db.query(Tables.owners, where: 'uid = ?', whereArgs: [uid], limit: 1);
    return rows.isEmpty ? null : OwnerRecord.fromRow(rows.first);
  }

  // -------------------------------------------------------------- feedback

  /// The entry and its media go in together or not at all.
  ///
  /// [owner] is inserted if missing. The owner row is normally written at sign-in,
  /// but Firebase can restore a session onto a freshly rebuilt local store (after
  /// a Keystore reset, say). Without this, every submit would then fail the
  /// foreign key.
  Future<void> insertFeedback(FeedbackRecord feedback, List<MediaRecord> media, {required OwnerRecord owner}) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.insert(Tables.owners, owner.toRow(), conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert(Tables.feedback, feedback.toRow(), conflictAlgorithm: ConflictAlgorithm.abort);
      final batch = txn.batch();
      for (final m in media) {
        batch.insert(Tables.media, m.toRow());
      }
      await batch.commit(noResult: true);
    });
    _changes.add(null);
  }

  /// Newest first. Two queries instead of N+1: entries, then every media row for
  /// those entries in one `IN (...)`, grouped in memory.
  Future<List<FeedbackWithMedia>> feedbackForOwner(String ownerUid, {int? limit}) async {
    final db = await _db;
    final rows = await db.query(
      Tables.feedback,
      where: 'owner_uid = ?',
      whereArgs: [ownerUid],
      orderBy: 'created_at DESC',
      limit: limit,
    );
    if (rows.isEmpty) return const [];

    final entries = rows.map(FeedbackRecord.fromRow).toList(growable: false);
    final ids = entries.map((e) => e.id).toList(growable: false);
    final placeholders = List.filled(ids.length, '?').join(',');
    final mediaRows = await db.query(
      Tables.media,
      where: 'feedback_id IN ($placeholders)',
      whereArgs: ids,
      orderBy: 'position ASC',
    );

    final byEntry = <String, List<MediaRecord>>{};
    for (final row in mediaRows) {
      final m = MediaRecord.fromRow(row);
      (byEntry[m.feedbackId] ??= []).add(m);
    }
    return [for (final e in entries) FeedbackWithMedia(e, byEntry[e.id] ?? const [])];
  }

  Future<FeedbackStats> statsForOwner(String ownerUid, {DateTime? now}) async {
    final db = await _db;
    final today = now ?? DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      '''
      SELECT
        COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN f.created_at >= ? THEN 1 ELSE 0 END), 0) AS today,
        COALESCE(SUM(CASE WHEN EXISTS (
          SELECT 1 FROM ${Tables.media} m WHERE m.feedback_id = f.id
        ) THEN 1 ELSE 0 END), 0) AS with_media
      FROM ${Tables.feedback} f
      WHERE f.owner_uid = ?
      ''',
      [startOfDay, ownerUid],
    );
    final row = result.first;
    return FeedbackStats(
      total: row['total']! as int,
      today: row['today']! as int,
      withMedia: row['with_media']! as int,
    );
  }

  Future<void> dispose() async {
    await _changes.close();
    await _appDatabase.close();
  }
}
