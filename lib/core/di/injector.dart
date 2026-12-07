import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';

import '../../features/auth/data/device_binding_store.dart';
import '../../features/auth/data/firebase_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/export/data/csv_export_repository.dart';
import '../../features/export/domain/export_repository.dart';
import '../../features/export/presentation/bloc/console_bloc.dart';
import '../../features/feedback/data/local_feedback_repository.dart';
import '../../features/feedback/data/media_picker.dart';
import '../../features/feedback/domain/feedback_repository.dart';
import '../../features/feedback/presentation/bloc/feedback_flow_bloc.dart';
import '../database/app_database.dart';
import '../database/database_key_store.dart';
import '../database/database_service.dart';
import '../device/device_profile.dart';
import '../security/biometric_gate.dart';
import '../storage/scoped_storage.dart';

final sl = GetIt.instance;

/// Wires the object graph. Layers only see interfaces from the layer below;
/// concrete classes are named only here.
///
/// Services and repositories are lazy singletons. BLoCs are factories, so each
/// screen that asks for one gets a fresh instance with no leftover state.
Future<void> configureDependencies() async {
  // ---- platform & third-party
  sl
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(
        aOptions: AndroidOptions(storageNamespace: 'fieldnote_secure'),
        iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
      ),
    )
    ..registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance)
    ..registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance)
    ..registerLazySingleton<LocalAuthentication>(LocalAuthentication.new)
    ..registerLazySingleton<ImagePicker>(ImagePicker.new)
    ..registerLazySingleton<DeviceInfoPlugin>(DeviceInfoPlugin.new)
    // ---- core services
    ..registerLazySingleton<DatabaseKeyStore>(() => DatabaseKeyStore(sl()))
    ..registerLazySingleton<AppDatabase>(() => AppDatabase(sl()))
    ..registerLazySingleton<DatabaseService>(() => DatabaseService(sl()), dispose: (s) => s.dispose())
    ..registerLazySingleton<ScopedStorage>(PlatformScopedStorage.new)
    ..registerLazySingleton<BiometricGate>(() => BiometricGate(sl()))
    ..registerLazySingleton<DeviceProfile>(() => DeviceProfile(sl()))
    ..registerLazySingleton<MediaPicker>(() => MediaPicker(sl()))
    ..registerLazySingleton<DeviceBindingStore>(() => DeviceBindingStore(sl()))
    // ---- repositories
    ..registerLazySingleton<AuthRepository>(
      () => FirebaseAuthRepository(firebaseAuth: sl(), googleSignIn: sl(), bindingStore: sl(), database: sl()),
    )
    ..registerLazySingleton<FeedbackRepository>(
      () => LocalFeedbackRepository(database: sl(), storage: sl(), deviceProfile: sl()),
    )
    ..registerLazySingleton<ExportRepository>(() => CsvExportRepository(feedback: sl(), storage: sl()))
    // ---- blocs
    ..registerFactory<AuthBloc>(() => AuthBloc(sl()))
    ..registerFactory<FeedbackFlowBloc>(() => FeedbackFlowBloc(repository: sl(), auth: sl(), picker: sl()))
    ..registerFactory<ConsoleBloc>(() => ConsoleBloc(feedback: sl(), export: sl(), auth: sl(), gate: sl()));

  // Open the encrypted DB and read device info while the splash is up, so the
  // first submit is instant.
  await Future.wait([sl<DatabaseService>().warmUp(), sl<DeviceProfile>().summary()]);
}
