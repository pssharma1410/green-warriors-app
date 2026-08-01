import 'dart:developer' as developer;

abstract interface class AppLogger {
  void debug(String message, {Map<String, Object?> context = const {}});

  void error(String message, Object error, StackTrace? stackTrace);
}

final class ConsoleAppLogger implements AppLogger {
  const ConsoleAppLogger();

  @override
  void debug(String message, {Map<String, Object?> context = const {}}) {
    developer.log(message, name: 'green_warrior_app', error: context);
  }

  @override
  void error(String message, Object error, StackTrace? stackTrace) {
    developer.log(
      message,
      name: 'green_warrior_app',
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }
}
