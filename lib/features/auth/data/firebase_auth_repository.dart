import 'dart:async';
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/env.dart';
import '../../../core/database/database_service.dart';
import '../../../core/database/records.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/auth_repository.dart';
import '../domain/device_owner.dart';
import 'device_binding_store.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required DeviceBindingStore bindingStore,
    required DatabaseService database,
  }) : _firebase = firebaseAuth,
       _google = googleSignIn,
       _binding = bindingStore,
       _db = database;

  final FirebaseAuth _firebase;
  final GoogleSignIn _google;
  final DeviceBindingStore _binding;
  final DatabaseService _db;

  Future<void>? _googleReady;

  // google_sign_in 7 requires initialize() exactly once before any other call.
  Future<void> _ensureGoogle() => _googleReady ??= _google.initialize(
    serverClientId: Env.googleServerClientId.isEmpty ? null : Env.googleServerClientId,
  );

  @override
  DeviceOwner? get currentOwner => _toOwner(_firebase.currentUser);

  @override
  Stream<DeviceOwner?> watchOwner() => _firebase.authStateChanges().asyncMap((user) async {
    if (user == null) return null;
    // A restored Firebase session still has to match the bound owner.
    final binding = await _binding.read();
    if (binding != null && binding.uid != user.uid) {
      await signOut();
      return null;
    }
    return _toOwner(user);
  });

  @override
  Future<Result<DeviceOwner>> signInWithGoogle() async {
    try {
      await _ensureGoogle();
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        return const Err(
          Failure(FailureKind.unauthorized, 'Google did not return an ID token. Check the OAuth setup.'),
        );
      }

      // Check the binding before touching Firebase, so the wrong account never
      // signs in, not even for a moment.
      final binding = await _binding.read();
      if (binding != null && binding.email.toLowerCase() != account.email.toLowerCase()) {
        await _google.signOut();
        return Err(
          Failure(
            FailureKind.unauthorized,
            'This device belongs to ${binding.maskedEmail}. Only the owner can sign in.',
          ),
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _firebase.signInWithCredential(credential);
      final user = result.user;
      if (user == null) return const Err(Failure(FailureKind.unknown, 'Sign-in did not return a user.'));

      if (binding == null) await _binding.bind(user.uid, user.email ?? account.email);

      final now = DateTime.now();
      await _db.upsertOwner(
        OwnerRecord(
          uid: user.uid,
          email: user.email ?? account.email,
          displayName: user.displayName ?? account.displayName,
          photoUrl: user.photoURL ?? account.photoUrl,
          firstSeenAt: now,
          lastSeenAt: now,
        ),
      );

      return Ok(_toOwner(user)!);
    } on GoogleSignInException catch (e) {
      return switch (e.code) {
        GoogleSignInExceptionCode.canceled || GoogleSignInExceptionCode.interrupted => const Err(Failure.cancelled()),
        GoogleSignInExceptionCode.clientConfigurationError || GoogleSignInExceptionCode.providerConfigurationError =>
          const Err(Failure(FailureKind.unauthorized, 'Google Sign-In is not configured for this build.')),
        _ => Err(Failure(FailureKind.unknown, e.description ?? 'Google Sign-In failed.')),
      };
    } on FirebaseAuthException catch (e) {
      log('Firebase sign-in failed', name: 'Auth', error: e);
      return Err(
        e.code == 'network-request-failed'
            ? const Failure(FailureKind.network, 'No connection. Sign-in needs internet once.')
            : Failure(FailureKind.unauthorized, e.message ?? 'Sign-in was rejected.'),
      );
    } on Exception catch (e, st) {
      log('Unexpected sign-in error', name: 'Auth', error: e, stackTrace: st);
      return const Err(Failure(FailureKind.unknown, 'Something went wrong while signing in.'));
    }
  }

  @override
  Future<void> signOut() async {
    await _ensureGoogle();
    await Future.wait([_google.signOut(), _firebase.signOut()]);
  }

  DeviceOwner? _toOwner(User? user) => user == null
      ? null
      : DeviceOwner(uid: user.uid, email: user.email ?? '', displayName: user.displayName, photoUrl: user.photoURL);
}
