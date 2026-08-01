import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

final authStatusProvider = NotifierProvider<AuthStatusNotifier, AuthStatus>(
  AuthStatusNotifier.new,
);

/// The single shared source of truth for "is someone signed in," read by the
/// router's redirect logic and written to by auth bootstrap/login/logout.
class AuthStatusNotifier extends Notifier<AuthStatus> {
  @override
  AuthStatus build() => AuthStatus.unknown;

  void markAuthenticated() => state = AuthStatus.authenticated;

  void markUnauthenticated() => state = AuthStatus.unauthenticated;
}
