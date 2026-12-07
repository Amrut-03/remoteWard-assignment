import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/bloc/app_bloc_observer.dart';
import 'core/di/injector.dart';

Future<void> bootstrap(Widget Function() builder) async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (details) {
      log(details.exceptionAsString(), name: 'FlutterError', stackTrace: details.stack);
      FlutterError.presentError(details);
    };

    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(systemNavigationBarColor: Colors.transparent, statusBarColor: Colors.transparent),
    );

    Bloc.observer = const AppBlocObserver();

    // On Android, options come from google-services.json through the gms plugin.
    await Firebase.initializeApp();
    await configureDependencies();

    runApp(builder());
  }, (error, stack) => log('Uncaught zone error', name: 'Zone', error: error, stackTrace: stack));
}
