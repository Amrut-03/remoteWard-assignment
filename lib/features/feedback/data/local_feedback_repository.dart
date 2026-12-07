import 'dart:developer';
import 'dart:math' show Random;

import 'package:sqflite_sqlcipher/sqflite.dart' show DatabaseException;
import 'package:uuid/uuid.dart';

import '../../../core/database/database_service.dart';
import '../../../core/database/records.dart';
import '../../../core/device/device_profile.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/storage/scoped_storage.dart';
import '../../auth/domain/device_owner.dart';
import '../domain/entities/feedback_entry.dart';
import '../domain/entities/issue.dart';
import '../domain/entities/media.dart';
import '../domain/feedback_repository.dart';
import '../domain/validators.dart';

class LocalFeedbackRepository implements FeedbackRepository {
  LocalFeedbackRepository({
    required DatabaseService database,
    required ScopedStorage storage,
    required DeviceProfile deviceProfile,
    Uuid uuid = const Uuid(),
    Random? random,
    DateTime Function()? clock,
  }) : _db = database,
       _storage = storage,
       _device = deviceProfile,
       _uuid = uuid,
       _random = random ?? Random.secure(),
       _now = clock ?? DateTime.now;

  final DatabaseService _db;
  final ScopedStorage _storage;
  final DeviceProfile _device;
  final Uuid _uuid;
  final Random _random;
  final DateTime Function() _now;

  @override
  Stream<void> get changes => _db.changes;

  @override
  Future<Result<FeedbackEntry>> submit(FeedbackSubmission s, DeviceOwner owner) async {
    final id = _uuid.v4();
    final reference = _newReference();
    final createdAt = _now();
    final saved = <SavedFile>[];

    try {
      // 1. Copy media into Download/Fieldnote/Media/<reference>/ in order.
      final mediaRecords = <MediaRecord>[];
      for (final (i, m) in s.media.indexed) {
        final file = await _storage.saveFile(
          sourcePath: m.path,
          displayName: '${reference}_${(i + 1).toString().padLeft(2, '0')}.${m.extension}',
          mimeType: m.mimeType,
          subDir: 'Media/$reference',
        );
        saved.add(file);
        mediaRecords.add(
          MediaRecord(
            id: _uuid.v4(),
            feedbackId: id,
            kind: m.kind.name,
            uri: file.uri,
            relativePath: file.relativePath,
            displayName: file.displayName,
            mimeType: m.mimeType,
            sizeBytes: file.sizeBytes,
            position: i,
          ),
        );
      }

      // 2. Write the entry and its media rows in one transaction.
      final record = FeedbackRecord(
        id: id,
        reference: reference,
        ownerUid: owner.uid,
        reporterName: s.reporter.name.trim(),
        reporterEmail: s.reporter.email.trim().toLowerCase(),
        reporterPhone: Validators.normalisePhone(s.reporter.phone),
        title: s.title.trim(),
        category: s.category.name,
        severity: s.severity.name,
        description: s.description.trim(),
        deviceSummary: await _device.summary(),
        createdAt: createdAt,
      );
      await _db.insertFeedback(
        record,
        mediaRecords,
        owner: OwnerRecord(
          uid: owner.uid,
          email: owner.email,
          displayName: owner.displayName,
          photoUrl: owner.photoUrl,
          firstSeenAt: createdAt,
          lastSeenAt: createdAt,
        ),
      );

      return Ok(_toEntry(record, mediaRecords, owner));
    } on StorageException catch (e) {
      log('Media save failed', name: 'Feedback', error: e);
      await _rollback(saved);
      return Err(Failure(FailureKind.storage, "Couldn't save attachments to Downloads (${e.code})."));
    } on DatabaseException catch (e) {
      log('Insert failed', name: 'Feedback', error: e);
      await _rollback(saved);
      return const Err(Failure(FailureKind.database, "Couldn't save the report. Please try again."));
    }
  }

  @override
  Future<Result<List<FeedbackEntry>>> entriesFor(DeviceOwner owner, {int? limit}) async {
    try {
      final rows = await _db.feedbackForOwner(owner.uid, limit: limit);
      return Ok([for (final r in rows) _toEntry(r.feedback, r.media, owner)]);
    } on DatabaseException catch (e) {
      log('Read failed', name: 'Feedback', error: e);
      return const Err(Failure(FailureKind.database, "Couldn't load saved reports."));
    }
  }

  @override
  Future<Result<FeedbackStats>> statsFor(DeviceOwner owner) async {
    try {
      return Ok(await _db.statsForOwner(owner.uid, now: _now()));
    } on DatabaseException {
      return const Err(Failure(FailureKind.database, "Couldn't load stats."));
    }
  }

  /// Undo step: delete anything already copied, so a failed submit leaves
  /// no orphan files in Downloads.
  Future<void> _rollback(List<SavedFile> files) async {
    for (final f in files) {
      await _storage.delete(f.uri);
    }
  }

  /// FN- plus 6 characters of Crockford base32 (no I, L, O, U), so it is easy
  /// to read aloud over the phone. ~1 billion combinations, and the UNIQUE
  /// constraint guards against the rare collision.
  String _newReference() {
    const alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
    final code = List.generate(6, (_) => alphabet[_random.nextInt(alphabet.length)]).join();
    return 'FN-$code';
  }

  FeedbackEntry _toEntry(FeedbackRecord r, List<MediaRecord> media, DeviceOwner owner) => FeedbackEntry(
    id: r.id,
    reference: r.reference,
    ownerUid: r.ownerUid,
    ownerEmail: owner.email,
    ownerName: owner.name,
    reporter: Reporter(name: r.reporterName, email: r.reporterEmail, phone: r.reporterPhone),
    title: r.title,
    category: IssueCategory.parse(r.category),
    severity: Severity.parse(r.severity),
    description: r.description,
    deviceSummary: r.deviceSummary,
    createdAt: r.createdAt,
    media: [
      for (final m in media)
        MediaAttachment(
          id: m.id,
          kind: MediaKind.parse(m.kind),
          uri: m.uri,
          relativePath: m.relativePath,
          displayName: m.displayName,
          mimeType: m.mimeType,
          sizeBytes: m.sizeBytes,
        ),
    ],
  );
}
