import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the current access token in memory for the lifetime of the app
/// process. Populated by the auth repository after login/refresh, read by
/// [ApiClient]'s auth interceptor on every outgoing request. Never persisted
/// here — durable storage of the refresh token is [SecureStorage]'s job.
final class AccessTokenHolder {
  String? _accessToken;

  String? get accessToken => _accessToken;

  void update(String? token) {
    _accessToken = token;
  }
}

final accessTokenHolderProvider = Provider<AccessTokenHolder>((ref) {
  return AccessTokenHolder();
});
