import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/core/logging/app_logger.dart';
import 'package:green_warrior_app/core/network/network_failure_mapper.dart';

final class ApiClient {
  ApiClient({
    required Uri baseUrl,
    required bool enableNetworkLogs,
    required String? Function() getAccessToken,
    AppLogger logger = const ConsoleAppLogger(),
  }) : dio = Dio(
         BaseOptions(
           baseUrl: _backendOrigin(baseUrl).toString(),
           connectTimeout: const Duration(seconds: 15),
           receiveTimeout: const Duration(seconds: 20),
           sendTimeout: const Duration(seconds: 20),
         ),
       ) {
    dio.interceptors.add(_AuthInterceptor(getAccessToken));
    if (enableNetworkLogs) {
      dio.interceptors.add(_SafeLogInterceptor(logger));
    }
  }

  final Dio dio;

  Never mapAndThrow(DioException exception) {
    throw NetworkFailureMapper.fromDioException(exception);
  }

  static Uri _backendOrigin(Uri baseUrl) {
    return Uri(
      scheme: baseUrl.scheme,
      userInfo: baseUrl.userInfo,
      host: baseUrl.host,
      port: baseUrl.hasPort ? baseUrl.port : null,
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  throw StateError('ApiClient must be overridden by the app shell.');
});

final class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._getAccessToken);

  final String? Function() _getAccessToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

final class _SafeLogInterceptor extends Interceptor {
  _SafeLogInterceptor(this.logger);

  final AppLogger logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    logger.debug(
      'HTTP request',
      context: <String, Object?>{
        'method': options.method,
        'path': options.path,
      },
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    logger.debug(
      'HTTP response',
      context: <String, Object?>{
        'statusCode': response.statusCode,
        'path': response.requestOptions.path,
      },
    );
    handler.next(response);
  }
}
