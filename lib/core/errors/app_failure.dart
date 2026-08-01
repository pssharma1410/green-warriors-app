sealed class AppFailure {
  const AppFailure({required this.message, this.cause});

  final String message;
  final Object? cause;
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({required super.message, super.cause});
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure({required super.message, super.cause});
}

final class AuthenticationFailure extends AppFailure {
  const AuthenticationFailure({required super.message, super.cause});
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({required super.message, super.cause});
}

final class StorageFailure extends AppFailure {
  const StorageFailure({required super.message, super.cause});
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({required super.message, super.cause});
}
