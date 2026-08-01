import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/app/config/app_config.dart';
import 'package:green_warrior_app/app/config/app_environment.dart';

void main() {
  group('AppConfig', () {
    test('uses the requested default environment when APP_ENV is absent', () {
      final config = AppConfig.fromEnvironment(
        defaultEnvironment: AppEnvironment.staging,
      );

      expect(config.environment, AppEnvironment.staging);
      expect(config.apiBaseUrl.toString(), 'https://api.staging.example.com');
    });

    test('uses Android emulator local backend for development by default', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final config = AppConfig.fromEnvironment();

      expect(config.environment, AppEnvironment.development);
      expect(config.apiBaseUrl.toString(), 'http://10.0.2.2:8080');
    });

    test('supports Android USB local backend target', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final baseUrl = AppConfig.localDevelopmentBaseUrl(
        localBackendTarget: 'usb',
      );

      expect(baseUrl, 'http://127.0.0.1:8080');
    });

    test('supports Android physical device local backend target', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final baseUrl = AppConfig.localDevelopmentBaseUrl(
        localBackendTarget: 'physical',
        physicalDeviceApiBaseUrl: 'http://192.168.1.20:8080',
      );

      expect(baseUrl, 'http://192.168.1.20:8080');
    });

    test('requires physical device URL for Android physical target', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      expect(
        () => AppConfig.localDevelopmentBaseUrl(localBackendTarget: 'physical'),
        throwsStateError,
      );
    });

    test('requires an explicit API base URL for production builds', () {
      expect(
        () => AppConfig.fromEnvironment(
          defaultEnvironment: AppEnvironment.production,
        ),
        throwsStateError,
      );
    });

    test('exposes environment info for feature display', () {
      final config = AppConfig.fromEnvironment();

      expect(config.environmentInfo.name, AppEnvironment.development.value);
    });

    test('rejects invalid API base URLs', () {
      final config = AppConfig(
        environment: AppEnvironment.development,
        apiBaseUrl: Uri(path: 'relative'),
        enableNetworkLogs: false,
      );

      expect(config.validate, throwsStateError);
    });
  });
}
