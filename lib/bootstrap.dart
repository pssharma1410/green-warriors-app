import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/app.dart';
import 'package:green_warrior_app/app/config/app_config.dart';
import 'package:green_warrior_app/app/dependency_overrides.dart';
import 'package:green_warrior_app/core/logging/app_logger.dart';

Future<void> bootstrap(AppConfig config) async {
  const logger = ConsoleAppLogger();

  final guardedRun = runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      config.validate();

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        logger.error(
          'Flutter framework error',
          details.exception,
          details.stack,
        );
      };

      PlatformDispatcher.instance.onError =
          (Object error, StackTrace stackTrace) {
            logger.error('Uncaught platform error', error, stackTrace);
            return true;
          };

      runApp(
        ProviderScope(
          overrides: appDependencyOverrides(config),
          child: const App(),
        ),
      );
    },
    (Object error, StackTrace stackTrace) {
      logger.error('Uncaught zone error', error, stackTrace);
    },
  );

  if (guardedRun != null) {
    await guardedRun;
  }
}
