import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/database_service.dart';
import '../../../../core/error/result.dart';
import '../../../../core/security/biometric_gate.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../feedback/domain/entities/feedback_entry.dart';
import '../../../feedback/domain/feedback_repository.dart';
import '../../domain/export_repository.dart';

part 'console_event.dart';
part 'console_state.dart';

/// The owner console: live stats, recent reports, and the biometric-gated export.
class ConsoleBloc extends Bloc<ConsoleEvent, ConsoleState> {
  ConsoleBloc({
    required FeedbackRepository feedback,
    required ExportRepository export,
    required AuthRepository auth,
    required BiometricGate gate,
  }) : _feedback = feedback,
       _export = export,
       _auth = auth,
       _gate = gate,
       super(const ConsoleState()) {
    on<ConsoleStarted>(_onStarted, transformer: restartable());
    on<_ConsoleRefreshed>(_onRefresh, transformer: restartable());
    on<ExportPressed>(_onExport, transformer: droppable());
    on<ExportOpenPressed>(_onOpen);
    on<ExportDismissed>((_, emit) => emit(state.copyWith(export: ExportStatus.idle, clearMessage: true)));
  }

  final FeedbackRepository _feedback;
  final ExportRepository _export;
  final AuthRepository _auth;
  final BiometricGate _gate;

  static const recentLimit = 50;

  Future<void> _onStarted(ConsoleStarted event, Emitter<ConsoleState> emit) async {
    add(const _ConsoleRefreshed());
    // A report saved while the console is open shows up without a pull-to-refresh.
    await emit.onEach<void>(_feedback.changes, onData: (_) => add(const _ConsoleRefreshed()));
  }

  Future<void> _onRefresh(_ConsoleRefreshed event, Emitter<ConsoleState> emit) async {
    final owner = _auth.currentOwner;
    if (owner == null) return;

    final (entries, stats) = await (_feedback.entriesFor(owner, limit: recentLimit), _feedback.statsFor(owner)).wait;

    emit(
      state.copyWith(
        loading: false,
        entries: entries.fold((_) => state.entries, (v) => v),
        stats: stats.fold((_) => state.stats, (v) => v),
        message: entries.fold((f) => f.message, (_) => null),
      ),
    );
  }

  Future<void> _onExport(ExportPressed event, Emitter<ConsoleState> emit) async {
    final owner = _auth.currentOwner;
    if (owner == null) return;

    emit(state.copyWith(export: ExportStatus.verifying, clearMessage: true));

    if (!await _gate.isAvailable()) {
      emit(
        state.copyWith(
          export: ExportStatus.failure,
          message: 'Set a screen lock (PIN, pattern or fingerprint) to export. Exports always need owner verification.',
        ),
      );
      return;
    }

    final outcome = await _gate.verify('Confirm it’s you to export all feedback');
    switch (outcome) {
      case GateOutcome.granted:
        break;
      case GateOutcome.cancelled:
        emit(state.copyWith(export: ExportStatus.idle));
        return;
      case GateOutcome.notConfigured:
        emit(
          state.copyWith(export: ExportStatus.failure, message: 'No screen lock or fingerprint set up on this device.'),
        );
        return;
      case GateOutcome.lockedOut:
        emit(state.copyWith(export: ExportStatus.failure, message: 'Too many attempts. Try again in a moment.'));
        return;
      case GateOutcome.error:
        emit(state.copyWith(export: ExportStatus.failure, message: 'Verification failed. Please try again.'));
        return;
    }

    emit(state.copyWith(export: ExportStatus.exporting));
    final result = await _export.exportAll(owner);
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(export: ExportStatus.success, lastExport: value));
      case Err(:final failure):
        emit(state.copyWith(export: ExportStatus.failure, message: failure.message));
    }
  }

  Future<void> _onOpen(ExportOpenPressed event, Emitter<ConsoleState> emit) async {
    final last = state.lastExport;
    if (last == null) return;
    final opened = await _export.open(last);
    if (!opened) {
      emit(state.copyWith(message: 'No app found to open CSV files. Find it in ${last.relativePath}.'));
    }
  }
}
