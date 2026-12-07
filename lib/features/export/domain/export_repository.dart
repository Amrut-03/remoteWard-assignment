import '../../../core/error/result.dart';
import '../../auth/domain/device_owner.dart';

class ExportResult {
  const ExportResult({required this.uri, required this.relativePath, required this.fileName, required this.entryCount});

  final String uri;
  final String relativePath;
  final String fileName;
  final int entryCount;
}

abstract interface class ExportRepository {
  Future<Result<ExportResult>> exportAll(DeviceOwner owner);

  Future<bool> open(ExportResult result);
}
