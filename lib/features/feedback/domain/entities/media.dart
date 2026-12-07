import 'package:equatable/equatable.dart';

enum MediaKind {
  image,
  video;

  static MediaKind parse(String raw) => raw == 'video' ? MediaKind.video : MediaKind.image;
}

/// A file picked during the flow but not saved yet. It sits in the picker's
/// cache until the report is submitted, so a reporter who gives up leaves
/// nothing in Downloads.
class StagedMedia extends Equatable {
  const StagedMedia({
    required this.id,
    required this.path,
    required this.kind,
    required this.mimeType,
    required this.sizeBytes,
    required this.originalName,
  });

  final String id;
  final String path;
  final MediaKind kind;
  final String mimeType;
  final int sizeBytes;
  final String originalName;

  String get extension {
    final dot = originalName.lastIndexOf('.');
    return dot == -1 ? (kind == MediaKind.video ? 'mp4' : 'jpg') : originalName.substring(dot + 1).toLowerCase();
  }

  @override
  List<Object?> get props => [id, path];
}

/// A file that has been saved to Downloads and recorded in the database.
class MediaAttachment extends Equatable {
  const MediaAttachment({
    required this.id,
    required this.kind,
    required this.uri,
    required this.relativePath,
    required this.displayName,
    required this.mimeType,
    required this.sizeBytes,
  });

  final String id;
  final MediaKind kind;
  final String uri;
  final String relativePath;
  final String displayName;
  final String mimeType;
  final int sizeBytes;

  @override
  List<Object?> get props => [id, uri];
}
