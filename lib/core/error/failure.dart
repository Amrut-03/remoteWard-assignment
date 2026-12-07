import 'package:equatable/equatable.dart';

enum FailureKind {
  /// The user backed out (closed the Google sheet, dismissed the biometric prompt).
  /// UI should stay quiet for these.
  cancelled,
  network,
  unauthorized,
  biometricUnavailable,
  storage,
  database,
  unknown,
}

class Failure extends Equatable {
  const Failure(this.kind, this.message);

  const Failure.cancelled() : this(FailureKind.cancelled, 'Cancelled');

  final FailureKind kind;
  final String message;

  bool get isCancelled => kind == FailureKind.cancelled;

  @override
  List<Object?> get props => [kind, message];

  @override
  String toString() => 'Failure($kind, $message)';
}
