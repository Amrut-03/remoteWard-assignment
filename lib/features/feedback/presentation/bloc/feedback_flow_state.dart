part of 'feedback_flow_bloc.dart';

enum FlowStep { details, issue, media, done }

enum SubmissionStatus { idle, submitting, success, failure }

/// A one-off message for a toast. Cleared with [FlowNoticeConsumed] once shown.
class FlowNotice extends Equatable {
  const FlowNotice(this.message, {this.isError = false});
  final String message;
  final bool isError;
  @override
  List<Object?> get props => [message, isError];
}

final class FeedbackFlowState extends Equatable {
  const FeedbackFlowState({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.title = '',
    this.category,
    this.severity = Severity.medium,
    this.description = '',
    this.media = const [],
    this.detailsAttempted = false,
    this.issueAttempted = false,
    this.isPickingMedia = false,
    this.submission = SubmissionStatus.idle,
    this.lastSubmitted,
    this.notice,
    this.navigation,
    this.navigationId = 0,
  });

  final String name;
  final String email;
  final String phone;
  final String title;
  final IssueCategory? category;
  final Severity severity;
  final String description;
  final List<StagedMedia> media;

  /// Errors only show after the user first tries to continue. Nobody wants red
  /// text before they've typed anything.
  final bool detailsAttempted;
  final bool issueAttempted;
  final bool isPickingMedia;
  final SubmissionStatus submission;
  final FeedbackEntry? lastSubmitted;
  final FlowNotice? notice;

  /// Where the UI should go next. [navigationId] changes on every request, so
  /// asking for the same step twice still fires the listener.
  final FlowStep? navigation;
  final int navigationId;

  // ---- validation, derived so it can never drift from the values

  String? get nameError => detailsAttempted ? Validators.name(name) : null;
  String? get emailError => detailsAttempted ? Validators.email(email) : null;
  String? get phoneError => detailsAttempted ? Validators.phone(phone) : null;
  bool get detailsValid =>
      Validators.name(name) == null && Validators.email(email) == null && Validators.phone(phone) == null;

  String? get titleError => issueAttempted ? Validators.title(title) : null;
  String? get descriptionError => issueAttempted ? Validators.description(description) : null;
  String? get categoryError => issueAttempted && category == null ? 'Pick what kind of issue this is' : null;
  bool get issueValid =>
      Validators.title(title) == null && Validators.description(description) == null && category != null;

  bool get isSubmitting => submission == SubmissionStatus.submitting;
  bool get canAddMore => media.length < FeedbackFlowBloc.maxAttachments;
  int get totalMediaBytes => media.fold(0, (sum, m) => sum + m.sizeBytes);

  FeedbackSubmission toSubmission() => FeedbackSubmission(
    reporter: Reporter(name: name, email: email, phone: phone),
    title: title,
    category: category ?? IssueCategory.other,
    severity: severity,
    description: description,
    media: media,
  );

  FeedbackFlowState navigateTo(FlowStep step) => copyWith(navigation: step, navigationId: navigationId + 1);

  FeedbackFlowState copyWith({
    String? name,
    String? email,
    String? phone,
    String? title,
    IssueCategory? category,
    Severity? severity,
    String? description,
    List<StagedMedia>? media,
    bool? detailsAttempted,
    bool? issueAttempted,
    bool? isPickingMedia,
    SubmissionStatus? submission,
    FeedbackEntry? lastSubmitted,
    FlowNotice? notice,
    bool clearNotice = false,
    FlowStep? navigation,
    int? navigationId,
  }) {
    return FeedbackFlowState(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      title: title ?? this.title,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      description: description ?? this.description,
      media: media ?? this.media,
      detailsAttempted: detailsAttempted ?? this.detailsAttempted,
      issueAttempted: issueAttempted ?? this.issueAttempted,
      isPickingMedia: isPickingMedia ?? this.isPickingMedia,
      submission: submission ?? this.submission,
      lastSubmitted: lastSubmitted ?? this.lastSubmitted,
      notice: clearNotice ? null : (notice ?? this.notice),
      navigation: navigation ?? this.navigation,
      navigationId: navigationId ?? this.navigationId,
    );
  }

  @override
  List<Object?> get props => [
    name,
    email,
    phone,
    title,
    category,
    severity,
    description,
    media,
    detailsAttempted,
    issueAttempted,
    isPickingMedia,
    submission,
    lastSubmitted,
    notice,
    navigation,
    navigationId,
  ];
}
