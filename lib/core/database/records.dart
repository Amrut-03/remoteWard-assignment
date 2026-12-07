// Row-level DTOs. They mirror the tables one to one and know nothing about the UI.
// Repositories map them to domain entities.

class OwnerRecord {
  const OwnerRecord({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.photoUrl,
    required this.firstSeenAt,
    required this.lastSeenAt,
  });

  factory OwnerRecord.fromRow(Map<String, Object?> row) => OwnerRecord(
    uid: row['uid']! as String,
    email: row['email']! as String,
    displayName: row['display_name'] as String?,
    photoUrl: row['photo_url'] as String?,
    firstSeenAt: DateTime.fromMillisecondsSinceEpoch(row['first_seen_at']! as int),
    lastSeenAt: DateTime.fromMillisecondsSinceEpoch(row['last_seen_at']! as int),
  );

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime firstSeenAt;
  final DateTime lastSeenAt;

  Map<String, Object?> toRow() => {
    'uid': uid,
    'email': email,
    'display_name': displayName,
    'photo_url': photoUrl,
    'first_seen_at': firstSeenAt.millisecondsSinceEpoch,
    'last_seen_at': lastSeenAt.millisecondsSinceEpoch,
  };
}

class FeedbackRecord {
  const FeedbackRecord({
    required this.id,
    required this.reference,
    required this.ownerUid,
    required this.reporterName,
    required this.reporterEmail,
    required this.reporterPhone,
    required this.title,
    required this.category,
    required this.severity,
    required this.description,
    required this.deviceSummary,
    required this.createdAt,
  });

  factory FeedbackRecord.fromRow(Map<String, Object?> row) => FeedbackRecord(
    id: row['id']! as String,
    reference: row['reference']! as String,
    ownerUid: row['owner_uid']! as String,
    reporterName: row['reporter_name']! as String,
    reporterEmail: row['reporter_email']! as String,
    reporterPhone: row['reporter_phone']! as String,
    title: row['title']! as String,
    category: row['category']! as String,
    severity: row['severity']! as String,
    description: row['description']! as String,
    deviceSummary: row['device_summary']! as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
  );

  final String id;
  final String reference;
  final String ownerUid;
  final String reporterName;
  final String reporterEmail;
  final String reporterPhone;
  final String title;
  final String category;
  final String severity;
  final String description;
  final String deviceSummary;
  final DateTime createdAt;

  Map<String, Object?> toRow() => {
    'id': id,
    'reference': reference,
    'owner_uid': ownerUid,
    'reporter_name': reporterName,
    'reporter_email': reporterEmail,
    'reporter_phone': reporterPhone,
    'title': title,
    'category': category,
    'severity': severity,
    'description': description,
    'device_summary': deviceSummary,
    'created_at': createdAt.millisecondsSinceEpoch,
  };
}

class MediaRecord {
  const MediaRecord({
    required this.id,
    required this.feedbackId,
    required this.kind,
    required this.uri,
    required this.relativePath,
    required this.displayName,
    required this.mimeType,
    required this.sizeBytes,
    required this.position,
  });

  factory MediaRecord.fromRow(Map<String, Object?> row) => MediaRecord(
    id: row['id']! as String,
    feedbackId: row['feedback_id']! as String,
    kind: row['kind']! as String,
    uri: row['uri']! as String,
    relativePath: row['relative_path']! as String,
    displayName: row['display_name']! as String,
    mimeType: row['mime_type']! as String,
    sizeBytes: row['size_bytes']! as int,
    position: row['position']! as int,
  );

  final String id;
  final String feedbackId;
  final String kind;
  final String uri;
  final String relativePath;
  final String displayName;
  final String mimeType;
  final int sizeBytes;
  final int position;

  Map<String, Object?> toRow() => {
    'id': id,
    'feedback_id': feedbackId,
    'kind': kind,
    'uri': uri,
    'relative_path': relativePath,
    'display_name': displayName,
    'mime_type': mimeType,
    'size_bytes': sizeBytes,
    'position': position,
  };
}

class FeedbackWithMedia {
  const FeedbackWithMedia(this.feedback, this.media);
  final FeedbackRecord feedback;
  final List<MediaRecord> media;
}
