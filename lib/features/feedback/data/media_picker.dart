import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../domain/entities/media.dart';

enum MediaSource { gallery, cameraPhoto, cameraVideo }

class MediaPickResult {
  const MediaPickResult(this.picked, {this.skippedTooLarge = 0});
  final List<StagedMedia> picked;

  /// Files dropped because they were over the size limit. The UI says so
  /// instead of silently ignoring them.
  final int skippedTooLarge;
}

/// Wraps image_picker and turns its XFiles into [StagedMedia] with sizes and
/// mime types filled in.
class MediaPicker {
  MediaPicker(this._picker, {Uuid uuid = const Uuid()}) : _uuid = uuid;

  final ImagePicker _picker;
  final Uuid _uuid;

  /// 50 MB per file. Large enough for a minute of 1080p video, small enough
  /// that a copy into Downloads doesn't feel stuck.
  static const maxBytes = 50 * 1024 * 1024;
  static const maxVideoDuration = Duration(seconds: 60);

  Future<MediaPickResult> pick(MediaSource source, {required int remainingSlots}) async {
    if (remainingSlots <= 0) return const MediaPickResult([]);

    final files = switch (source) {
      MediaSource.gallery => await _picker.pickMultipleMedia(
        imageQuality: 85,
        maxWidth: 2400,
        limit: remainingSlots > 1 ? remainingSlots : null,
      ),
      MediaSource.cameraPhoto => [
        ?await _picker.pickImage(source: ImageSource.camera, imageQuality: 85, maxWidth: 2400),
      ],
      MediaSource.cameraVideo => [?await _picker.pickVideo(source: ImageSource.camera, maxDuration: maxVideoDuration)],
    };

    final staged = <StagedMedia>[];
    var tooLarge = 0;
    for (final file in files.take(remainingSlots)) {
      final size = await file.length();
      if (size > maxBytes) {
        tooLarge++;
        continue;
      }
      final mime = file.mimeType ?? _mimeFromName(file.name);
      staged.add(
        StagedMedia(
          id: _uuid.v4(),
          path: file.path,
          kind: mime.startsWith('video/') || source == MediaSource.cameraVideo ? MediaKind.video : MediaKind.image,
          mimeType: mime,
          sizeBytes: size,
          originalName: file.name,
        ),
      );
    }
    return MediaPickResult(staged, skippedTooLarge: tooLarge);
  }

  /// image_picker on Android doesn't always set mimeType, so fall back to the extension.
  static String _mimeFromName(String name) => switch (p.extension(name).toLowerCase()) {
    '.png' => 'image/png',
    '.webp' => 'image/webp',
    '.gif' => 'image/gif',
    '.heic' || '.heif' => 'image/heic',
    '.mp4' || '.m4v' => 'video/mp4',
    '.mov' => 'video/quicktime',
    '.3gp' => 'video/3gpp',
    '.webm' => 'video/webm',
    '.mkv' => 'video/x-matroska',
    _ => 'image/jpeg',
  };
}
