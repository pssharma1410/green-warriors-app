import 'package:flutter_test/flutter_test.dart';
import 'package:green_warrior_app/core/errors/app_failure.dart';
import 'package:green_warrior_app/core/result/app_result.dart';

void main() {
  group('AppResult', () {
    test('maps success values through when', () {
      const result = AppSuccess<int>(3);

      final value = result.when(
        success: (value) => value * 2,
        failure: (_) => 0,
      );

      expect(value, 6);
      expect(result.isSuccess, isTrue);
    });

    test('maps typed failures through when', () {
      const result = AppFailureResult<int>(TimeoutFailure(message: 'Timeout'));

      final value = result.when(
        success: (_) => 'success',
        failure: (failure) => failure.message,
      );

      expect(value, 'Timeout');
      expect(result.isFailure, isTrue);
    });
  });
}
