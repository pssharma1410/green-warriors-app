# Testing

## Categories

- Unit tests for pure Dart behaviour, configuration, result types, and view
  models.
- Widget tests for feature pages and shared widgets.
- Router smoke tests for app navigation.
- Integration tests for full app startup and critical flows.
- Architecture tests for validation scripts.

## Naming

Use `*_test.dart`. Match the production area when practical:

```text
test/features/home/presentation/home_view_model_test.dart
```

## Fakes and Mocks

Prefer small fakes at repository or service boundaries. Do not depend on live
APIs, arbitrary delays, or platform state.

## Commands

```bash
flutter test
flutter test integration_test
dart run tool/verify_architecture.dart
```

## Regression Tests

Every future bug fix should include a regression test when practical. Test the
observable behaviour rather than private implementation details.

