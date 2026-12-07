part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => const [];
}

final class AuthSubscriptionRequested extends AuthEvent {
  const AuthSubscriptionRequested();
}

final class AuthGoogleSignInPressed extends AuthEvent {
  const AuthGoogleSignInPressed();
}

final class AuthSignOutPressed extends AuthEvent {
  const AuthSignOutPressed();
}

final class AuthFailureShown extends AuthEvent {
  const AuthFailureShown();
}
