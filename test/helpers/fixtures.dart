import 'package:fieldnote/features/auth/domain/device_owner.dart';
import 'package:fieldnote/features/feedback/domain/entities/feedback_entry.dart';
import 'package:fieldnote/features/feedback/domain/entities/issue.dart';
import 'package:fieldnote/features/feedback/domain/entities/media.dart';

const owner = DeviceOwner(uid: 'owner-1', email: 'owner@example.com', displayName: 'Asha Patil');

FeedbackEntry entry({
  String reference = 'FN-7Q2K9C',
  String reporterName = 'Priya Sharma',
  String description = 'Tapping Pay after entering the OTP shows a spinner forever.',
  List<MediaAttachment> media = const [],
  DateTime? createdAt,
}) => FeedbackEntry(
  id: 'id-$reference',
  reference: reference,
  ownerUid: owner.uid,
  ownerEmail: owner.email,
  ownerName: owner.name,
  reporter: Reporter(name: reporterName, email: 'priya@example.com', phone: '+919876543210'),
  title: 'Payment screen freezes',
  category: IssueCategory.crash,
  severity: Severity.high,
  description: description,
  deviceSummary: 'Pixel 7 · Android 14 (API 34) · Fieldnote 1.0.0 (1)',
  media: media,
  createdAt: createdAt ?? DateTime(2026, 12, 7, 15, 30),
);

const sampleMedia = MediaAttachment(
  id: 'm1',
  kind: MediaKind.image,
  uri: 'content://media/external/downloads/42',
  relativePath: 'Download/Fieldnote/Media/FN-7Q2K9C/FN-7Q2K9C_01.jpg',
  displayName: 'FN-7Q2K9C_01.jpg',
  mimeType: 'image/jpeg',
  sizeBytes: 204800,
);
