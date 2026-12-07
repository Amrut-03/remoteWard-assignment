part of 'feedback_flow_bloc.dart';

sealed class FeedbackFlowEvent extends Equatable {
  const FeedbackFlowEvent();
  @override
  List<Object?> get props => const [];
}

// ---- step 1: reporter

final class ReporterNameChanged extends FeedbackFlowEvent {
  const ReporterNameChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

final class ReporterEmailChanged extends FeedbackFlowEvent {
  const ReporterEmailChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

final class ReporterPhoneChanged extends FeedbackFlowEvent {
  const ReporterPhoneChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

final class ReporterDetailsSubmitted extends FeedbackFlowEvent {
  const ReporterDetailsSubmitted();
}

// ---- step 2: issue

final class IssueTitleChanged extends FeedbackFlowEvent {
  const IssueTitleChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

final class IssueCategorySelected extends FeedbackFlowEvent {
  const IssueCategorySelected(this.category);
  final IssueCategory category;
  @override
  List<Object?> get props => [category];
}

final class IssueSeveritySelected extends FeedbackFlowEvent {
  const IssueSeveritySelected(this.severity);
  final Severity severity;
  @override
  List<Object?> get props => [severity];
}

final class IssueDescriptionChanged extends FeedbackFlowEvent {
  const IssueDescriptionChanged(this.value);
  final String value;
  @override
  List<Object?> get props => [value];
}

final class IssueDetailsSubmitted extends FeedbackFlowEvent {
  const IssueDetailsSubmitted();
}

// ---- step 3: media

final class MediaAddRequested extends FeedbackFlowEvent {
  const MediaAddRequested(this.source);
  final MediaSource source;
  @override
  List<Object?> get props => [source];
}

final class MediaRemoved extends FeedbackFlowEvent {
  const MediaRemoved(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

final class FeedbackSubmitted extends FeedbackFlowEvent {
  const FeedbackSubmitted();
}

// ---- housekeeping

final class FlowNoticeConsumed extends FeedbackFlowEvent {
  const FlowNoticeConsumed();
}

/// Clears the draft and returns to step 1, ready for the next person.
final class FlowReset extends FeedbackFlowEvent {
  const FlowReset();
}
