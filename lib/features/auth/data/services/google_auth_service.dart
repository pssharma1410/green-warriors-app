import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:green_warrior_app/app/config/app_config.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  throw StateError('GoogleAuthService must be overridden by the app shell.');
});

abstract interface class GoogleAuthService {
  Future<AppResult<FirebaseGoogleIdentity>> signIn();
}

class FirebaseGoogleIdentity {
  const FirebaseGoogleIdentity({
    required this.idToken,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String idToken;
  final String email;
  final String? displayName;
  final String? photoUrl;
}

final class FirebaseGoogleAuthService implements GoogleAuthService {
  FirebaseGoogleAuthService({required FirebaseClientConfig config})
    : _config = config;

  final FirebaseClientConfig _config;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  Future<void>? _initialization;

  @override
  Future<AppResult<FirebaseGoogleIdentity>> signIn() async {
    if (!_config.isAndroidConfigured) {
      return const AppFailureResult<FirebaseGoogleIdentity>(
        UnexpectedFailure(
          message:
              'Google sign-in is not configured for this build. Add the Firebase Android dart-defines.',
        ),
      );
    }

    try {
      await _ensureInitialized();
      if (!_googleSignIn.supportsAuthenticate()) {
        return const AppFailureResult<FirebaseGoogleIdentity>(
          UnexpectedFailure(
            message: 'Google sign-in is not supported on this device.',
          ),
        );
      }

      final googleUser = await _googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final googleIdToken = googleAuth.idToken;
      if (googleIdToken == null || googleIdToken.isEmpty) {
        return const AppFailureResult<FirebaseGoogleIdentity>(
          AuthenticationFailure(
            message: 'Google did not return an ID token. Please try again.',
          ),
        );
      }

      final credential = GoogleAuthProvider.credential(idToken: googleIdToken);
      final firebaseCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);
      final firebaseUser = firebaseCredential.user;
      final firebaseIdToken = await firebaseUser?.getIdToken(true);
      final email = firebaseUser?.email ?? googleUser.email;
      if (firebaseIdToken == null || firebaseIdToken.isEmpty || email.isEmpty) {
        return const AppFailureResult<FirebaseGoogleIdentity>(
          AuthenticationFailure(
            message: 'Google sign-in could not be verified. Please try again.',
          ),
        );
      }

      return AppSuccess<FirebaseGoogleIdentity>(
        FirebaseGoogleIdentity(
          idToken: firebaseIdToken,
          email: email,
          displayName: firebaseUser?.displayName ?? googleUser.displayName,
          photoUrl: firebaseUser?.photoURL ?? googleUser.photoUrl,
        ),
      );
    } on GoogleSignInException catch (exception) {
      return AppFailureResult<FirebaseGoogleIdentity>(
        AuthenticationFailure(
          message: _googleSignInFailureMessage(exception),
          cause: exception,
        ),
      );
    } on FirebaseAuthException catch (exception) {
      return AppFailureResult<FirebaseGoogleIdentity>(
        AuthenticationFailure(
          message: exception.message ?? 'Firebase authentication failed.',
          cause: exception,
        ),
      );
    } on FirebaseException catch (exception) {
      return AppFailureResult<FirebaseGoogleIdentity>(
        UnexpectedFailure(
          message: exception.message ?? 'Firebase sign-in failed.',
          cause: exception,
        ),
      );
    } on Object catch (exception) {
      return AppFailureResult<FirebaseGoogleIdentity>(
        UnexpectedFailure(
          message: 'Google sign-in failed. Please try again.',
          cause: exception,
        ),
      );
    }
  }

  Future<void> _ensureInitialized() {
    _initialization ??= _initialize();
    return _initialization!;
  }

  Future<void> _initialize() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: _config.androidApiKey,
          appId: _config.androidAppId,
          messagingSenderId: _config.messagingSenderId,
          projectId: _config.projectId,
          authDomain: _config.authDomainOrNull,
          storageBucket: _config.storageBucketOrNull,
        ),
      );
    }

    await _googleSignIn.initialize(
      serverClientId: _config.googleServerClientIdOrNull,
    );
  }

  String _googleSignInFailureMessage(GoogleSignInException exception) {
    final description = exception.description;
    final details = exception.details;
    final debugDetails =
        'code=${exception.code.name}'
        '${description == null ? '' : ' | description=$description'}'
        '${details == null ? '' : ' | details=$details'}';
    debugPrint('Google sign-in failed: $debugDetails');

    final lines = <String>['Google error: ${exception.code.name}'];
    if (description != null && description.trim().isNotEmpty) {
      lines.add('Description: ${description.trim()}');
    }
    if (details != null && details.toString().trim().isNotEmpty) {
      lines.add('Details: ${details.toString().trim()}');
    }
    return lines.join('\n');
  }
}
