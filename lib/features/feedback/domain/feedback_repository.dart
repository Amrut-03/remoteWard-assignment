import '../../../core/database/database_service.dart';
import '../../../core/error/result.dart';
import '../../auth/domain/device_owner.dart';
import 'entities/feedback_entry.dart';

abstract interface class FeedbackRepository {
  /// Saves media to Downloads, then writes the entry and media rows in one
  /// transaction. If the database write fails, the saved files are removed again.
  Future<Result<FeedbackEntry>> submit(FeedbackSubmission submission, DeviceOwner owner);

  Future<Result<List<FeedbackEntry>>> entriesFor(DeviceOwner owner, {int? limit});

  Future<Result<FeedbackStats>> statsFor(DeviceOwner owner);

  /// Fires after every successful write.
  Stream<void> get changes;
}
