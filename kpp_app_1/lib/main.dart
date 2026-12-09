import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/job_board_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Помилки фреймворку Flutter та необроблені асинхронні помилки
  // надсилаються до Firebase Crashlytics.
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(JobTrackerApp(
    authRepository: FirebaseAuthRepository(),
    profileRepository: ProfileRepository(),
    jobBoardRepository: LocalJobBoardRepository(),
  ));
}
