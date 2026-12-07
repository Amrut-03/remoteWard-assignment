import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fieldnote/core/error/failure.dart';
import 'package:fieldnote/core/error/result.dart';
import 'package:fieldnote/features/auth/domain/auth_repository.dart';
import 'package:fieldnote/features/auth/domain/device_owner.dart';
import 'package:fieldnote/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';

class _MockAuth extends Mock implements AuthRepository {}

void main() {
  late _MockAuth repo;
  late StreamController<DeviceOwner?> owners;

  setUp(() {
    repo = _MockAuth();
    owners = StreamController<DeviceOwner?>();
    when(() => repo.watchOwner()).thenAnswer((_) => owners.stream);
  });

  // Not awaited: close() on a single-subscription controller that was never
  // listened to never completes.
  tearDown(() => unawaited(owners.close()));

  blocTest<AuthBloc, AuthState>(
    'follows the auth stream',
    build: () => AuthBloc(repo),
    act: (b) async {
      b.add(const AuthSubscriptionRequested());
      owners
        ..add(null)
        ..add(owner);
    },
    expect: () => [const AuthState.unauthenticated(), const AuthState.authenticated(owner)],
  );

  blocTest<AuthBloc, AuthState>(
    'stays quiet when the user cancels the Google sheet',
    build: () {
      when(() => repo.signInWithGoogle()).thenAnswer((_) async => const Err(Failure.cancelled()));
      return AuthBloc(repo);
    },
    seed: () => const AuthState.unauthenticated(),
    act: (b) => b.add(const AuthGoogleSignInPressed()),
    expect: () => [const AuthState.unauthenticated().copyWith(isSigningIn: true), const AuthState.unauthenticated()],
  );

  blocTest<AuthBloc, AuthState>(
    'surfaces the wrong-owner failure',
    build: () {
      when(() => repo.signInWithGoogle()).thenAnswer(
        (_) async => const Err(Failure(FailureKind.unauthorized, 'This device belongs to ow•••@example.com.')),
      );
      return AuthBloc(repo);
    },
    seed: () => const AuthState.unauthenticated(),
    act: (b) => b.add(const AuthGoogleSignInPressed()),
    verify: (b) {
      expect(b.state.isSigningIn, isFalse);
      expect(b.state.failure?.kind, FailureKind.unauthorized);
    },
  );
}
