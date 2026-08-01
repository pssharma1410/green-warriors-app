import 'package:dio/dio.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';

abstract final class NetworkFailureMapper {
  static AppFailure fromDioException(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => TimeoutFailure(
        message: 'The request timed out.',
        cause: exception,
      ),
      DioExceptionType.badResponse
          when exception.response?.statusCode == 401 ||
              exception.response?.statusCode == 403 =>
        AuthenticationFailure(
          message: 'Authentication failed.',
          cause: exception,
        ),
      DioExceptionType.badResponse
          when exception.response?.statusCode != null &&
              exception.response!.statusCode! >= 400 &&
              exception.response!.statusCode! < 500 =>
        ValidationFailure(
          message: 'The request was invalid.',
          cause: exception,
        ),
      DioExceptionType.connectionError => NetworkFailure(
        message: 'Unable to reach the network.',
        cause: exception,
      ),
      _ => UnexpectedFailure(
        message: 'An unexpected network error occurred.',
        cause: exception,
      ),
    };
  }
}
