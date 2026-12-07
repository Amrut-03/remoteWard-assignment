import 'dart:convert';
import 'dart:typed_data';

import 'package:intl/intl.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/storage/scoped_storage.dart';
import '../../auth/domain/device_owner.dart';
import '../../feedback/domain/entities/feedback_entry.dart';
import '../../feedback/domain/feedback_repository.dart';
import '../domain/csv_builder.dart';
import '../domain/export_repository.dart';

class CsvExportRepository implements ExportRepository {
  CsvExportRepository({
    required FeedbackRepository feedback,
    required ScopedStorage storage,
    DateTime Function()? clock,
  }) : _feedback = feedback,
       _storage = storage,
       _now = clock ?? DateTime.now;

  final FeedbackRepository _feedback;
  final ScopedStorage _storage;
  final DateTime Function() _now;

  static const mimeType = 'text/csv';

  @override
  Future<Result<ExportResult>> exportAll(DeviceOwner owner) async {
    final loaded = await _feedback.entriesFor(owner);
    final List<FeedbackEntry> entries;
    switch (loaded) {
      case Ok(:final value):
        entries = value;
      case Err(:final failure):
        return Err(failure);
    }
    if (entries.isEmpty) {
      return const Err(Failure(FailureKind.storage, 'Nothing to export yet. Collect a report first.'));
    }

    // Oldest first in the file: it reads like a log.
    final csv = CsvBuilder.build(entries.reversed.toList());
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(_now());

    try {
      final saved = await _storage.saveBytes(
        bytes: Uint8List.fromList(utf8.encode(csv)),
        displayName: 'fieldnote_feedback_$stamp.csv',
        mimeType: mimeType,
        subDir: 'Exports',
      );
      return Ok(
        ExportResult(
          uri: saved.uri,
          relativePath: saved.relativePath,
          fileName: saved.displayName,
          entryCount: entries.length,
        ),
      );
    } on StorageException catch (e) {
      return Err(Failure(FailureKind.storage, "Couldn't write the CSV to Downloads (${e.code})."));
    }
  }

  @override
  Future<bool> open(ExportResult result) => _storage.open(result.uri, mimeType);
}
