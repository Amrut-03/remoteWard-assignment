import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class SavedFile {
  const SavedFile({required this.uri, required this.relativePath, required this.displayName, required this.sizeBytes});

  /// `content://` URI on Android, `file://` on iOS. Lets the file be opened later.
  final String uri;

  /// Path a person can find in a file manager, e.g. `Download/Fieldnote/Media/FN-4K2Q/1.jpg`.
  final String relativePath;
  final String displayName;
  final int sizeBytes;
}

class StorageException implements Exception {
  const StorageException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'StorageException($code): $message';
}

/// Public, user-visible storage for media and exports.
abstract interface class ScopedStorage {
  Future<SavedFile> saveFile({
    required String sourcePath,
    required String displayName,
    required String mimeType,
    required String subDir,
  });

  Future<SavedFile> saveBytes({
    required Uint8List bytes,
    required String displayName,
    required String mimeType,
    required String subDir,
  });

  /// Opens the file in whatever app handles its type. Returns false if none can.
  Future<bool> open(String uri, String mimeType);

  /// Best-effort delete, used to roll back a failed submit. Never throws.
  Future<void> delete(String uri);
}

/// Android: MediaStore.Downloads through a platform channel (see ScopedStorageChannel.kt),
/// so files land in Download/Fieldnote/ with no storage permission.
///
/// iOS has no shared Downloads folder. Files go to the app's Documents/Fieldnote,
/// which shows in the Files app because UIFileSharingEnabled is set.
class PlatformScopedStorage implements ScopedStorage {
  PlatformScopedStorage({MethodChannel? channel, bool? isAndroid})
    : _channel = channel ?? const MethodChannel('com.amrutkhochikar.fieldnote/scoped_storage'),
      _isAndroid = isAndroid ?? Platform.isAndroid;

  final MethodChannel _channel;
  final bool _isAndroid;

  static const rootDir = 'Fieldnote';

  @override
  Future<SavedFile> saveFile({
    required String sourcePath,
    required String displayName,
    required String mimeType,
    required String subDir,
  }) {
    if (!_isAndroid) {
      return _saveToDocuments(subDir, displayName, (target) => File(sourcePath).copy(target.path));
    }
    return _invoke('saveFile', {
      'sourcePath': sourcePath,
      'displayName': displayName,
      'mimeType': mimeType,
      'subDir': subDir,
    });
  }

  @override
  Future<SavedFile> saveBytes({
    required Uint8List bytes,
    required String displayName,
    required String mimeType,
    required String subDir,
  }) {
    if (!_isAndroid) {
      return _saveToDocuments(subDir, displayName, (target) => target.writeAsBytes(bytes, flush: true));
    }
    return _invoke('saveBytes', {'bytes': bytes, 'displayName': displayName, 'mimeType': mimeType, 'subDir': subDir});
  }

  @override
  Future<bool> open(String uri, String mimeType) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('openFile', {'uri': uri, 'mimeType': mimeType}) ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> delete(String uri) async {
    try {
      if (_isAndroid) {
        await _channel.invokeMethod<void>('deleteFile', {'uri': uri});
      } else {
        final file = File.fromUri(Uri.parse(uri));
        if (await file.exists()) await file.delete();
      }
    } on Exception {
      // Rollback is best-effort; the worst case is a stray file in Downloads.
    }
  }

  Future<SavedFile> _invoke(String method, Map<String, Object> args) async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>(method, args);
      if (result == null) throw const StorageException('EMPTY', 'Storage returned no result');
      return SavedFile(
        uri: result['uri']! as String,
        relativePath: result['relativePath']! as String,
        displayName: result['displayName']! as String,
        sizeBytes: (result['sizeBytes']! as num).toInt(),
      );
    } on PlatformException catch (e) {
      throw StorageException(e.code, e.message ?? 'Could not write to Downloads');
    }
  }

  Future<SavedFile> _saveToDocuments(
    String subDir,
    String displayName,
    Future<File> Function(File target) write,
  ) async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, rootDir, subDir));
      await dir.create(recursive: true);
      final target = await _uniqueFile(dir, displayName);
      final written = await write(target);
      return SavedFile(
        uri: written.uri.toString(),
        relativePath: p.join('On My iPhone', 'Fieldnote', rootDir, subDir, p.basename(written.path)),
        displayName: p.basename(written.path),
        sizeBytes: await written.length(),
      );
    } on FileSystemException catch (e) {
      throw StorageException('IO_ERROR', e.message);
    }
  }

  /// Same collision rule as MediaStore: `name.ext` -> `name (1).ext`.
  Future<File> _uniqueFile(Directory dir, String name) async {
    final base = p.basenameWithoutExtension(name);
    final ext = p.extension(name);
    var candidate = File(p.join(dir.path, name));
    var i = 1;
    while (await candidate.exists()) {
      candidate = File(p.join(dir.path, '$base ($i)$ext'));
      i++;
    }
    return candidate;
  }
}
