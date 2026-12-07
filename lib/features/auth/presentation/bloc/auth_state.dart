part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

final class AuthState extends Equatable {
  const AuthState._({required this.status, this.owner, this.isSigningIn = false, this.failure});

  const AuthState.unknown() : this._(status: AuthStatus.unknown);

  const AuthState.authenticated(DeviceOwner owner) : this._(status: AuthStatus.authenticated, owner: owner);

  const AuthState.unauthenticated({Failure? failure}) : this._(status: AuthStatus.unauthenticated, failure: failure);

  final AuthStatus status;
  final DeviceOwner? owner;
  final bool isSigningIn;
  final Failure? failure;

  AuthState copyWith({bool? isSigningIn, Failure? failure, bool clearFailure = false}) => AuthState._(
    status: status,
    owner: owner,
    isSigningIn: isSigningIn ?? this.isSigningIn,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [status, owner, isSigningIn, failure];
}
