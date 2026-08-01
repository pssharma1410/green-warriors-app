import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';

final secureStorageProvider = Provider<SecureStorage>((ref) {
  throw StateError('SecureStorage must be overridden by the app shell.');
});

abstract interface class SecureStorage {
  Future<AppResult<String?>> read(String key);

  Future<AppResult<void>> write(String key, String value);

  Future<AppResult<void>> delete(String key);
}

final class FlutterSecureStorageService implements SecureStorage {
  FlutterSecureStorageService({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final FlutterSecureStorage _storage;

  @override
  Future<AppResult<String?>> read(String key) async {
    try {
      return AppSuccess<String?>(await _storage.read(key: key));
    } on Object catch (error) {
      return AppFailureResult<String?>(
        StorageFailure(message: 'Unable to read secure storage.', cause: error),
      );
    }
  }

  @override
  Future<AppResult<void>> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
      return const AppSuccess<void>(null);
    } on Object catch (error) {
      return AppFailureResult<void>(
        StorageFailure(
          message: 'Unable to write secure storage.',
          cause: error,
        ),
      );
    }
  }

  @override
  Future<AppResult<void>> delete(String key) async {
    try {
      await _storage.delete(key: key);
      return const AppSuccess<void>(null);
    } on Object catch (error) {
      return AppFailureResult<void>(
        StorageFailure(
          message: 'Unable to delete secure storage.',
          cause: error,
        ),
      );
    }
  }
}
