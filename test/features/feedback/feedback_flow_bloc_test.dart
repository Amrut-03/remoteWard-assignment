import 'package:bloc_test/bloc_test.dart';
import 'package:fieldnote/core/error/failure.dart';
import 'package:fieldnote/core/error/result.dart';
import 'package:fieldnote/features/auth/domain/auth_repository.dart';
import 'package:fieldnote/features/feedback/data/media_picker.dart';
import 'package:fieldnote/features/feedback/domain/entities/feedback_entry.dart';
import 'package:fieldnote/features/feedback/domain/entities/issue.dart';
import 'package:fieldnote/features/feedback/domain/entities/media.dart';
import 'package:fieldnote/features/feedback/domain/feedback_repository.dart';
import 'package:fieldnote/features/feedback/presentation/bloc/feedback_flow_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockRepo extends Mock implements FeedbackRepository {}

class _MockAuth extends Mock implements AuthRepository {}

class _MockPicker extends Mock implements MediaPicker {}

class _FakeSubmission extends Fake implements FeedbackSubmission {}

void main() {
  late _MockRepo repo;
  late _MockAuth auth;
  late _MockPicker picker;

  setUpAll(() {
    registerFallbackValue(_FakeSubmission());
    registerFallbackValue(owner);
    registerFallbackValue(MediaSource.gallery);
  });

  setUp(() {
    repo = _MockRepo();
    auth = _MockAuth();
    picker = _MockPicker();
    when(() => auth.currentOwner).thenReturn(owner);
  });

  FeedbackFlowBloc build() => FeedbackFlowBloc(repository: repo, auth: auth, picker: picker);

  const filled = FeedbackFlowState(
    name: 'Priya Sharma',
    email: 'priya@example.com',
    phone: '+91 98765 43210',
    title: 'Payment screen freezes',
    category: IssueCategory.crash,
    description: 'Tapping Pay after OTP shows a spinner forever.',
  );

  StagedMedia staged(String id) => StagedMedia(
    id: id,
    path: '/cache/$id.jpg',
    kind: MediaKind.image,
    mimeType: 'image/jpeg',
    sizeBytes: 1000,
    originalName: '$id.jpg',
  );

  group('step 1', () {
    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'shows errors and stays put when details are invalid',
      build: build,
      act: (b) => b.add(const ReporterDetailsSubmitted()),
      expect: () => [
        isA<FeedbackFlowState>()
            .having((s) => s.nameError, 'nameError', isNotNull)
            .having((s) => s.navigation, 'navigation', isNull),
      ],
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'no errors before the first attempt, even with bad input',
      build: build,
      act: (b) => b.add(const ReporterEmailChanged('nope')),
      verify: (b) => expect(b.state.emailError, isNull),
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'moves to the issue step when valid',
      build: build,
      seed: () => filled,
      act: (b) => b.add(const ReporterDetailsSubmitted()),
      expect: () => [
        isA<FeedbackFlowState>()
            .having((s) => s.navigation, 'navigation', FlowStep.issue)
            .having((s) => s.navigationId, 'navigationId', 1),
      ],
    );
  });

  group('step 2', () {
    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'needs a category',
      build: build,
      seed: () => const FeedbackFlowState(
        title: 'Payment screen freezes',
        description: 'Tapping Pay after OTP shows a spinner forever.',
      ),
      act: (b) => b.add(const IssueDetailsSubmitted()),
      verify: (b) {
        expect(b.state.categoryError, isNotNull);
        expect(b.state.navigation, isNull);
      },
    );
  });

  group('media', () {
    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'appends picked files and reports oversized ones',
      build: () {
        when(() => picker.pick(any(), remainingSlots: any(named: 'remainingSlots')))
            .thenAnswer((_) async => MediaPickResult([staged('a')], skippedTooLarge: 2));
        return build();
      },
      act: (b) => b.add(const MediaAddRequested(MediaSource.gallery)),
      verify: (b) {
        expect(b.state.media.map((m) => m.id), ['a']);
        expect(b.state.notice?.message, contains('2 files were over 50 MB'));
        expect(b.state.isPickingMedia, isFalse);
      },
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'only asks the picker for the slots that are left',
      build: () {
        when(() => picker.pick(any(), remainingSlots: any(named: 'remainingSlots')))
            .thenAnswer((_) async => const MediaPickResult([]));
        return build();
      },
      seed: () => FeedbackFlowState(media: [staged('1'), staged('2'), staged('3'), staged('4')]),
      act: (b) => b.add(const MediaAddRequested(MediaSource.gallery)),
      verify: (_) => verify(() => picker.pick(MediaSource.gallery, remainingSlots: 2)).called(1),
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'refuses to open the picker when full',
      build: build,
      seed: () => FeedbackFlowState(media: List.generate(6, (i) => staged('$i'))),
      act: (b) => b.add(const MediaAddRequested(MediaSource.gallery)),
      verify: (b) {
        verifyNever(() => picker.pick(any(), remainingSlots: any(named: 'remainingSlots')));
        expect(b.state.notice, isNotNull);
      },
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'removes by id',
      build: build,
      seed: () => FeedbackFlowState(media: [staged('a'), staged('b')]),
      act: (b) => b.add(const MediaRemoved('a')),
      verify: (b) => expect(b.state.media.map((m) => m.id), ['b']),
    );
  });

  group('submit', () {
    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'goes to done with the saved entry on success',
      build: () {
        when(() => repo.submit(any(), any())).thenAnswer((_) async => Ok(entry()));
        return build();
      },
      seed: () => filled,
      act: (b) => b.add(const FeedbackSubmitted()),
      expect: () => [
        isA<FeedbackFlowState>().having((s) => s.isSubmitting, 'submitting', isTrue),
        isA<FeedbackFlowState>()
            .having((s) => s.submission, 'submission', SubmissionStatus.success)
            .having((s) => s.lastSubmitted?.reference, 'reference', 'FN-7Q2K9C')
            .having((s) => s.navigation, 'navigation', FlowStep.done),
      ],
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'keeps the draft and shows the error on failure',
      build: () {
        when(() => repo.submit(any(), any()))
            .thenAnswer((_) async => const Err(Failure(FailureKind.storage, 'Disk full')));
        return build();
      },
      seed: () => filled,
      act: (b) => b.add(const FeedbackSubmitted()),
      verify: (b) {
        expect(b.state.submission, SubmissionStatus.failure);
        expect(b.state.notice?.message, 'Disk full');
        expect(b.state.name, 'Priya Sharma');
        expect(b.state.navigation, isNull);
      },
    );

    blocTest<FeedbackFlowBloc, FeedbackFlowState>(
      'ignores a double tap while a submit is running',
      build: () {
        when(() => repo.submit(any(), any())).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          return Ok(entry());
        });
        return build();
      },
      seed: () => filled,
      act: (b) => b
        ..add(const FeedbackSubmitted())
        ..add(const FeedbackSubmitted()),
      wait: const Duration(milliseconds: 120),
      verify: (_) => verify(() => repo.submit(any(), any())).called(1),
    );
  });

  blocTest<FeedbackFlowBloc, FeedbackFlowState>(
    'reset clears the draft and returns to step 1',
    build: build,
    seed: () => filled.copyWith(media: [staged('a')], detailsAttempted: true, navigationId: 4),
    act: (b) => b.add(const FlowReset()),
    verify: (b) {
      expect(b.state.name, isEmpty);
      expect(b.state.media, isEmpty);
      expect(b.state.detailsAttempted, isFalse);
      expect(b.state.navigation, FlowStep.details);
      expect(b.state.navigationId, 5);
    },
  );
}
