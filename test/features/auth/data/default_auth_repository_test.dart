import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/biometrics/biometric_auth.dart';
import 'package:green_warrior_app/core/network/access_token_holder.dart';
import 'package:green_warrior_app/core/network/api_client.dart';
import 'package:green_warrior_app/core/result/app_result.dart';
import 'package:green_warrior_app/core/storage/secure_storage.dart';
import 'package:green_warrior_app/features/auth/data/repositories/default_auth_repository.dart';
import 'package:green_warrior_app/features/auth/data/services/google_auth_service.dart';

void main() {
  test(
    'login posts to the full auth route when base URL is an origin',
    () async {
      final apiClient = ApiClient(
        baseUrl: Uri.parse('http://127.0.0.1:8080'),
        enableNetworkLogs: false,
        getAccessToken: () => null,
      );
      RequestOptions? captured;
      apiClient.dio.httpClientAdapter = _JsonAdapter((options) {
        captured = options;
        return '''
{
  "accessToken": "access-token",
  "refreshToken": "refresh-token",
  "tokenType": "Bearer",
  "expiresIn": 900,
  "user": {
    "id": "cad77bab-c256-4bf1-a701-f6ca6ffead5a",
    "email": "admin@gwd",
    "role": "ADMIN",
    "status": "ACTIVE",
    "preferredLanguage": "en",
    "nurseryName": null
  }
}
''';
      });

      final repository = DefaultAuthRepository(
        apiClient: apiClient,
        secureStorage: _MemorySecureStorage(),
        biometricAuth: _FakeBiometricAuth(),
        accessTokenHolder: AccessTokenHolder(),
        googleAuthService: _FakeGoogleAuthService(),
      );

      final result = await repository.login(
        email: 'admin@gwd',
        password: 'piyush123',
      );

      expect(result.isSuccess, isTrue);
      expect(captured?.method, 'POST');
      expect(
        captured?.uri.toString(),
        'http://127.0.0.1:8080/api/v1/auth/login',
      );
    },
  );
}

final class _FakeGoogleAuthService implements GoogleAuthService {
  @override
  Future<AppResult<FirebaseGoogleIdentity>> signIn() async {
    return const AppSuccess<FirebaseGoogleIdentity>(
      FirebaseGoogleIdentity(
        idToken: 'firebase-id-token',
        email: 'nursery@example.com',
      ),
    );
  }
}

final class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this.responseFor);

  final String Function(RequestOptions options) responseFor;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      responseFor(options),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _MemorySecureStorage implements SecureStorage {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<AppResult<String?>> read(String key) async {
    return AppSuccess<String?>(_values[key]);
  }

  @override
  Future<AppResult<void>> write(String key, String value) async {
    _values[key] = value;
    return const AppSuccess<void>(null);
  }

  @override
  Future<AppResult<void>> delete(String key) async {
    _values.remove(key);
    return const AppSuccess<void>(null);
  }
}

final class _FakeBiometricAuth implements BiometricAuth {
  @override
  Future<AppResult<bool>> authenticate({required String reason}) async {
    return const AppSuccess<bool>(true);
  }

  @override
  Future<AppResult<bool>> isAvailable() async {
    return const AppSuccess<bool>(false);
  }
}
