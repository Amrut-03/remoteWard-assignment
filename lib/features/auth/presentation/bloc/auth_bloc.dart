import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../domain/auth_repository.dart';
import '../../domain/device_owner.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState.unknown()) {
    on<AuthSubscriptionRequested>(_onSubscription);
    on<AuthGoogleSignInPressed>(_onSignIn);
    on<AuthSignOutPressed>(_onSignOut);
    on<AuthFailureShown>((_, emit) => emit(state.copyWith(clearFailure: true)));
  }

  final AuthRepository _repository;

  Future<void> _onSubscription(AuthSubscriptionRequested event, Emitter<AuthState> emit) {
    return emit.forEach<DeviceOwner?>(
      _repository.watchOwner(),
      onData: (owner) =>
          owner == null ? AuthState.unauthenticated(failure: state.failure) : AuthState.authenticated(owner),
      onError: (_, _) => const AuthState.unauthenticated(),
    );
  }

  Future<void> _onSignIn(AuthGoogleSignInPressed event, Emitter<AuthState> emit) async {
    if (state.isSigningIn) return;
    emit(state.copyWith(isSigningIn: true, clearFailure: true));

    final result = await _repository.signInWithGoogle();
    switch (result) {
      case Ok():
        // The authStateChanges subscription moves us to authenticated; just
        // clear the busy flag here.
        emit(state.copyWith(isSigningIn: false));
      case Err(:final failure):
        emit(state.copyWith(isSigningIn: false, failure: failure.isCancelled ? null : failure));
    }
  }

  Future<void> _onSignOut(AuthSignOutPressed event, Emitter<AuthState> emit) => _repository.signOut();
}
