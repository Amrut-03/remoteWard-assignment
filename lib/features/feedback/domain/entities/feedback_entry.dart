import 'package:equatable/equatable.dart';

import 'issue.dart';
import 'media.dart';

class Reporter extends Equatable {
  const Reporter({required this.name, required this.email, required this.phone});

  final String name;
  final String email;
  final String phone;

  @override
  List<Object?> get props => [name, email, phone];
}

/// Everything the flow collects, ready to persist.
class FeedbackSubmission extends Equatable {
  const FeedbackSubmission({
    required this.reporter,
    required this.title,
    required this.category,
    required this.severity,
    required this.description,
    required this.media,
  });

  final Reporter reporter;
  final String title;
  final IssueCategory category;
  final Severity severity;
  final String description;
  final List<StagedMedia> media;

  @override
  List<Object?> get props => [reporter, title, category, severity, description, media];
}

/// A stored feedback entry, as read back from the database.
class FeedbackEntry extends Equatable {
  const FeedbackEntry({
    required this.id,
    required this.reference,
    required this.ownerUid,
    required this.ownerEmail,
    required this.ownerName,
    required this.reporter,
    required this.title,
    required this.category,
    required this.severity,
    required this.description,
    required this.deviceSummary,
    required this.media,
    required this.createdAt,
  });

  final String id;

  /// Short human-friendly id (FN-7Q2K9C) shown on the thank-you screen, so a
  /// reporter can quote it later.
  final String reference;
  final String ownerUid;
  final String ownerEmail;
  final String ownerName;
  final Reporter reporter;
  final String title;
  final IssueCategory category;
  final Severity severity;
  final String description;
  final String deviceSummary;
  final List<MediaAttachment> media;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, reference, media.length, createdAt];
}
