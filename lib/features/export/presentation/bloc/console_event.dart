part of 'console_bloc.dart';

sealed class ConsoleEvent extends Equatable {
  const ConsoleEvent();
  @override
  List<Object?> get props => const [];
}

final class ConsoleStarted extends ConsoleEvent {
  const ConsoleStarted();
}

final class _ConsoleRefreshed extends ConsoleEvent {
  const _ConsoleRefreshed();
}

final class ExportPressed extends ConsoleEvent {
  const ExportPressed();
}

final class ExportOpenPressed extends ConsoleEvent {
  const ExportOpenPressed();
}

final class ExportDismissed extends ConsoleEvent {
  const ExportDismissed();
}
