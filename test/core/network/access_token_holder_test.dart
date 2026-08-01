import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/network/access_token_holder.dart';
import 'package:green_warrior_app/core/network/api_client.dart';

void main() {
  test('AccessTokenHolder starts empty and reflects updates', () {
    final holder = AccessTokenHolder();

    expect(holder.accessToken, isNull);

    holder.update('token-123');
    expect(holder.accessToken, 'token-123');

    holder.update(null);
    expect(holder.accessToken, isNull);
  });

  test(
    'ApiClient attaches Authorization header only when a token is present',
    () async {
      String? currentToken;
      final client = ApiClient(
        baseUrl: Uri.parse('https://example.com'),
        enableNetworkLogs: false,
        getAccessToken: () => currentToken,
      );

      RequestOptions? capturedNoToken;
      client.dio.httpClientAdapter = _CapturingAdapter((options) {
        capturedNoToken = options;
      });
      await client.dio.get<void>('/ping');
      expect(capturedNoToken?.headers['Authorization'], isNull);

      currentToken = 'abc123';
      RequestOptions? capturedWithToken;
      client.dio.httpClientAdapter = _CapturingAdapter((options) {
        capturedWithToken = options;
      });
      await client.dio.get<void>('/ping');
      expect(capturedWithToken?.headers['Authorization'], 'Bearer abc123');
    },
  );

  test('ApiClient normalizes API_BASE_URL to the backend origin', () async {
    final client = ApiClient(
      baseUrl: Uri.parse('http://127.0.0.1:8080/api/v1/auth'),
      enableNetworkLogs: false,
      getAccessToken: () => null,
    );

    RequestOptions? captured;
    client.dio.httpClientAdapter = _CapturingAdapter((options) {
      captured = options;
    });

    await client.dio.get<void>('/api/v1/admin/account-requests/nurseries');

    expect(captured?.uri.toString(), contains('/api/v1/admin/'));
    expect(captured?.uri.toString(), isNot(contains('/api/v1/auth/api/v1')));
  });
}

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this.onRequest);

  final void Function(RequestOptions options) onRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    onRequest(options);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
