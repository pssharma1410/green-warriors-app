import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:green_warrior_app/app/config/app_environment.dart';
import 'package:green_warrior_app/core/constants/environment_info.dart';

final appConfigProvider = Provider<AppConfig>((ref) {
  throw StateError('AppConfig must be overridden during bootstrap.');
});

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableNetworkLogs,
    this.firebaseClientConfig = const FirebaseClientConfig.empty(),
  });

  factory AppConfig.fromEnvironment({
    AppEnvironment defaultEnvironment = AppEnvironment.development,
  }) {
    final environment = AppEnvironment.parse(
      const String.fromEnvironment('APP_ENV'),
      fallback: defaultEnvironment,
    );
    const apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');
    const localBackendTarget = String.fromEnvironment(
      'LOCAL_BACKEND_TARGET',
      defaultValue: 'emulator',
    );
    const physicalDeviceApiBaseUrl = String.fromEnvironment(
      'PHYSICAL_DEVICE_API_BASE_URL',
    );

    return AppConfig(
      environment: environment,
      apiBaseUrl: Uri.parse(
        _resolveApiBaseUrl(
          environment,
          apiBaseUrlOverride,
          localBackendTarget,
          physicalDeviceApiBaseUrl,
        ),
      ),
      enableNetworkLogs: const bool.fromEnvironment(
        'ENABLE_NETWORK_LOGS',
        defaultValue: false,
      ),
      firebaseClientConfig: const FirebaseClientConfig(
        androidApiKey: String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
        androidAppId: String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
        messagingSenderId: String.fromEnvironment(
          'FIREBASE_MESSAGING_SENDER_ID',
        ),
        projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
        authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
        storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
        googleServerClientId: String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID'),
      ),
    );
  }

  final AppEnvironment environment;
  final Uri apiBaseUrl;
  final bool enableNetworkLogs;
  final FirebaseClientConfig firebaseClientConfig;

  static String _resolveApiBaseUrl(
    AppEnvironment environment,
    String apiBaseUrlOverride,
    String localBackendTarget,
    String physicalDeviceApiBaseUrl,
  ) {
    if (apiBaseUrlOverride.isNotEmpty) {
      return apiBaseUrlOverride;
    }

    if (kReleaseMode) {
      throw StateError('API_BASE_URL must be supplied for release builds.');
    }

    return switch (environment) {
      AppEnvironment.development => localDevelopmentBaseUrl(
        localBackendTarget: localBackendTarget,
        physicalDeviceApiBaseUrl: physicalDeviceApiBaseUrl,
      ),
      AppEnvironment.staging => 'https://api.staging.example.com',
      AppEnvironment.production => throw StateError(
        'API_BASE_URL must be supplied for production builds.',
      ),
    };
  }

  @visibleForTesting
  static String localDevelopmentBaseUrl({
    String localBackendTarget = 'emulator',
    String physicalDeviceApiBaseUrl = '',
  }) {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => _androidLocalDevelopmentBaseUrl(
        localBackendTarget,
        physicalDeviceApiBaseUrl,
      ),
      TargetPlatform.iOS ||
      TargetPlatform.macOS ||
      TargetPlatform.linux ||
      TargetPlatform.windows ||
      TargetPlatform.fuchsia => 'http://localhost:8080',
    };
  }

  static String _androidLocalDevelopmentBaseUrl(
    String localBackendTarget,
    String physicalDeviceApiBaseUrl,
  ) {
    return switch (localBackendTarget) {
      'emulator' => 'http://10.0.2.2:8080',
      'usb' => 'http://127.0.0.1:8080',
      'physical' =>
        physicalDeviceApiBaseUrl.isNotEmpty
            ? physicalDeviceApiBaseUrl
            : throw StateError(
                'PHYSICAL_DEVICE_API_BASE_URL must be supplied when '
                'LOCAL_BACKEND_TARGET=physical.',
              ),
      _ => throw StateError(
        'LOCAL_BACKEND_TARGET must be emulator, usb, or physical.',
      ),
    };
  }

  void validate() {
    if (!apiBaseUrl.hasScheme ||
        (apiBaseUrl.scheme != 'https' && apiBaseUrl.scheme != 'http')) {
      throw StateError('API_BASE_URL must be an absolute http or https URL.');
    }
  }

  EnvironmentInfo get environmentInfo {
    return EnvironmentInfo(name: environment.value);
  }
}

class FirebaseClientConfig {
  const FirebaseClientConfig({
    required this.androidApiKey,
    required this.androidAppId,
    required this.messagingSenderId,
    required this.projectId,
    this.authDomain = '',
    this.storageBucket = '',
    this.googleServerClientId = '',
  });

  const FirebaseClientConfig.empty()
    : androidApiKey = '',
      androidAppId = '',
      messagingSenderId = '',
      projectId = '',
      authDomain = '',
      storageBucket = '',
      googleServerClientId = '';

  final String androidApiKey;
  final String androidAppId;
  final String messagingSenderId;
  final String projectId;
  final String authDomain;
  final String storageBucket;
  final String googleServerClientId;

  bool get isAndroidConfigured {
    return androidApiKey.isNotEmpty &&
        androidAppId.isNotEmpty &&
        messagingSenderId.isNotEmpty &&
        projectId.isNotEmpty;
  }

  String? get authDomainOrNull => authDomain.isEmpty ? null : authDomain;

  String? get storageBucketOrNull {
    return storageBucket.isEmpty ? null : storageBucket;
  }

  String? get googleServerClientIdOrNull {
    return googleServerClientId.isEmpty ? null : googleServerClientId;
  }
}
