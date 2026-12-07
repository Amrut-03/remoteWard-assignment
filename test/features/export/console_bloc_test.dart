import 'package:bloc_test/bloc_test.dart';
import 'package:fieldnote/core/error/result.dart';
import 'package:fieldnote/core/security/biometric_gate.dart';
import 'package:fieldnote/features/auth/domain/auth_repository.dart';
import 'package:fieldnote/features/export/domain/export_repository.dart';
import 'package:fieldnote/features/export/presentation/bloc/console_bloc.dart';
import 'package:fieldnote/features/feedback/domain/feedback_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockFeedback extends Mock implements FeedbackRepository {}

class _MockExport extends Mock implements ExportRepository {}

class _MockAuth extends Mock implements AuthRepository {}

class _MockGate extends Mock implements BiometricGate {}

void main() {
  late _MockFeedback feedback;
  late _MockExport export;
  late _MockAuth auth;
  late _MockGate gate;

  const result = ExportResult(
    uri: 'content://downloads/1',
    relativePath: 'Download/Fieldnote/Exports/fieldnote_feedback_20261207_153000.csv',
    fileName: 'fieldnote_feedback_20261207_153000.csv',
    entryCount: 3,
  );

  setUpAll(() => registerFallbackValue(owner));

  setUp(() {
    feedback = _MockFeedback();
    export = _MockExport();
    auth = _MockAuth();
    gate = _MockGate();
    when(() => auth.currentOwner).thenReturn(owner);
    when(() => gate.isAvailable()).thenAnswer((_) async => true);
    when(() => export.exportAll(any())).thenAnswer((_) async => const Ok(result));
  });

  ConsoleBloc build() => ConsoleBloc(feedback: feedback, export: export, auth: auth, gate: gate);

  blocTest<ConsoleBloc, ConsoleState>(
    'never exports without a successful verification',
    build: () {
      when(() => gate.verify(any())).thenAnswer((_) async => GateOutcome.cancelled);
      return build();
    },
    act: (b) => b.add(const ExportPressed()),
    expect: () => [
      isA<ConsoleState>().having((s) => s.export, 'export', ExportStatus.verifying),
      isA<ConsoleState>().having((s) => s.export, 'export', ExportStatus.idle),
    ],
    verify: (_) => verifyNever(() => export.exportAll(any())),
  );

  blocTest<ConsoleBloc, ConsoleState>(
    'exports after verification succeeds',
    build: () {
      when(() => gate.verify(any())).thenAnswer((_) async => GateOutcome.granted);
      return build();
    },
    act: (b) => b.add(const ExportPressed()),
    expect: () => [
      isA<ConsoleState>().having((s) => s.export, 'export', ExportStatus.verifying),
      isA<ConsoleState>().having((s) => s.export, 'export', ExportStatus.exporting),
      isA<ConsoleState>()
          .having((s) => s.export, 'export', ExportStatus.success)
          .having((s) => s.lastExport?.entryCount, 'count', 3),
    ],
  );

  blocTest<ConsoleBloc, ConsoleState>(
    'blocks export on a device with no screen lock',
    build: () {
      when(() => gate.isAvailable()).thenAnswer((_) async => false);
      return build();
    },
    act: (b) => b.add(const ExportPressed()),
    verify: (b) {
      expect(b.state.export, ExportStatus.failure);
      expect(b.state.message, contains('screen lock'));
      verifyNever(() => gate.verify(any()));
    },
  );

  blocTest<ConsoleBloc, ConsoleState>(
    'explains a lockout',
    build: () {
      when(() => gate.verify(any())).thenAnswer((_) async => GateOutcome.lockedOut);
      return build();
    },
    act: (b) => b.add(const ExportPressed()),
    verify: (b) => expect(b.state.message, contains('Too many attempts')),
  );
}
