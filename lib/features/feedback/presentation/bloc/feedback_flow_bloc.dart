import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../data/media_picker.dart';
import '../../domain/entities/feedback_entry.dart';
import '../../domain/entities/issue.dart';
import '../../domain/entities/media.dart';
import '../../domain/feedback_repository.dart';
import '../../domain/validators.dart';

part 'feedback_flow_event.dart';
part 'feedback_flow_state.dart';

/// One BLoC for the whole report, so the draft survives moving back and forth
/// between steps. Screens never push routes themselves: the BLoC sets
/// [FeedbackFlowState.navigation], and a single listener turns that into a route.
class FeedbackFlowBloc extends Bloc<FeedbackFlowEvent, FeedbackFlowState> {
  FeedbackFlowBloc({required FeedbackRepository repository, required AuthRepository auth, required MediaPicker picker})
    : _repository = repository,
      _auth = auth,
      _picker = picker,
      super(const FeedbackFlowState()) {
    on<ReporterNameChanged>((e, emit) => emit(state.copyWith(name: e.value)));
    on<ReporterEmailChanged>((e, emit) => emit(state.copyWith(email: e.value)));
    on<ReporterPhoneChanged>((e, emit) => emit(state.copyWith(phone: e.value)));
    on<ReporterDetailsSubmitted>(_onDetailsSubmitted);

    on<IssueTitleChanged>((e, emit) => emit(state.copyWith(title: e.value)));
    on<IssueCategorySelected>((e, emit) => emit(state.copyWith(category: e.category)));
    on<IssueSeveritySelected>((e, emit) => emit(state.copyWith(severity: e.severity)));
    on<IssueDescriptionChanged>((e, emit) => emit(state.copyWith(description: e.value)));
    on<IssueDetailsSubmitted>(_onIssueSubmitted);

    // `droppable`: a second tap while the picker is open is ignored, not queued.
    on<MediaAddRequested>(_onMediaAdd, transformer: droppable());
    on<MediaRemoved>((e, emit) => emit(state.copyWith(media: [...state.media]..removeWhere((m) => m.id == e.id))));

    on<FeedbackSubmitted>(_onSubmit, transformer: droppable());
    on<FlowNoticeConsumed>((_, emit) => emit(state.copyWith(clearNotice: true)));
    on<FlowReset>(
      (_, emit) => emit(
        FeedbackFlowState(
          // Kept so the thank-you page doesn't flicker to its empty state while
          // it animates out.
          lastSubmitted: state.lastSubmitted,
          navigation: FlowStep.details,
          navigationId: state.navigationId + 1,
        ),
      ),
    );
  }

  final FeedbackRepository _repository;
  final AuthRepository _auth;
  final MediaPicker _picker;

  static const maxAttachments = 6;

  void _onDetailsSubmitted(ReporterDetailsSubmitted event, Emitter<FeedbackFlowState> emit) {
    final next = state.copyWith(detailsAttempted: true);
    emit(next.detailsValid ? next.navigateTo(FlowStep.issue) : next);
  }

  void _onIssueSubmitted(IssueDetailsSubmitted event, Emitter<FeedbackFlowState> emit) {
    final next = state.copyWith(issueAttempted: true);
    emit(next.issueValid ? next.navigateTo(FlowStep.media) : next);
  }

  Future<void> _onMediaAdd(MediaAddRequested event, Emitter<FeedbackFlowState> emit) async {
    final remaining = maxAttachments - state.media.length;
    if (remaining <= 0) {
      emit(state.copyWith(notice: const FlowNotice('You can attach up to $maxAttachments files.')));
      return;
    }
    emit(state.copyWith(isPickingMedia: true));
    try {
      final result = await _picker.pick(event.source, remainingSlots: remaining);
      emit(
        state.copyWith(
          isPickingMedia: false,
          media: [...state.media, ...result.picked],
          notice: result.skippedTooLarge > 0
              ? FlowNotice(
                  '${result.skippedTooLarge} file${result.skippedTooLarge == 1 ? ' was' : 's were'} over 50 MB and skipped.',
                )
              : null,
        ),
      );
    } on Exception {
      // Usually a denied camera permission.
      emit(
        state.copyWith(
          isPickingMedia: false,
          notice: const FlowNotice('Couldn’t open the camera or gallery. Check app permissions.', isError: true),
        ),
      );
    }
  }

  Future<void> _onSubmit(FeedbackSubmitted event, Emitter<FeedbackFlowState> emit) async {
    final owner = _auth.currentOwner;
    if (owner == null) return; // The router has already moved to login.
    if (!state.detailsValid || !state.issueValid) return;

    emit(state.copyWith(submission: SubmissionStatus.submitting));
    final result = await _repository.submit(state.toSubmission(), owner);

    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(submission: SubmissionStatus.success, lastSubmitted: value).navigateTo(FlowStep.done));
      case Err(:final failure):
        emit(state.copyWith(submission: SubmissionStatus.failure, notice: FlowNotice(failure.message, isError: true)));
    }
  }
}
