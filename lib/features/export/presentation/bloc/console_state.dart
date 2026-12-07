part of 'console_bloc.dart';

enum ExportStatus { idle, verifying, exporting, success, failure }

final class ConsoleState extends Equatable {
  const ConsoleState({
    this.loading = true,
    this.entries = const [],
    this.stats = const FeedbackStats(total: 0, today: 0, withMedia: 0),
    this.export = ExportStatus.idle,
    this.lastExport,
    this.message,
  });

  final bool loading;
  final List<FeedbackEntry> entries;
  final FeedbackStats stats;
  final ExportStatus export;
  final ExportResult? lastExport;
  final String? message;

  bool get isExportBusy => export == ExportStatus.verifying || export == ExportStatus.exporting;

  ConsoleState copyWith({
    bool? loading,
    List<FeedbackEntry>? entries,
    FeedbackStats? stats,
    ExportStatus? export,
    ExportResult? lastExport,
    String? message,
    bool clearMessage = false,
  }) => ConsoleState(
    loading: loading ?? this.loading,
    entries: entries ?? this.entries,
    stats: stats ?? this.stats,
    export: export ?? this.export,
    lastExport: lastExport ?? this.lastExport,
    message: clearMessage ? null : (message ?? this.message),
  );

  @override
  List<Object?> get props => [loading, entries, stats.total, stats.today, stats.withMedia, export, lastExport, message];
}
