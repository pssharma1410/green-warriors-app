# Green Warrior App

`green_warrior_app` is a production-oriented Flutter foundation for Android
and iOS. It uses a feature-first structure with MVVM-style presentation,
Riverpod dependency injection, GoRouter navigation, typed failures/results,
central API and storage abstractions, localization, tests, CI, and architecture
validation tooling.

## Required Tools

- Flutter stable channel
- Dart bundled with the installed stable Flutter SDK
- Android Studio or Android command-line tools
- Xcode on macOS for iOS builds

## Setup

```bash
flutter --version
flutter doctor -v
flutter pub get
```

`main.dart` defaults to development for local runs. Dedicated entry points are
available for development, staging, and production.

## Environment

Use compile-time values:

```bash
flutter run \
  --target lib/main_development.dart \
  --dart-define=APP_ENV=development \
  --dart-define=ENABLE_NETWORK_LOGS=true
```

Development defaults to the local backend. Android emulator uses
`http://10.0.2.2:8080`; iOS simulator, web, and desktop use
`http://localhost:8080`. Android physical devices can use either USB reverse
proxy or the laptop's local network address:

```bash
adb reverse tcp:8080 tcp:8080
flutter run -d android \
  --target lib/main_development.dart \
  --dart-define=LOCAL_BACKEND_TARGET=usb

flutter run -d android \
  --target lib/main_development.dart \
  --dart-define=LOCAL_BACKEND_TARGET=physical \
  --dart-define=PHYSICAL_DEVICE_API_BASE_URL=http://192.168.1.20:8080
```

Pass `API_BASE_URL` only when testing against a different backend. Release
builds and production builds must pass a live `API_BASE_URL`.

Never commit real secrets. Client-side values are always extractable.

## Run

```bash
flutter run --target lib/main_development.dart
flutter run --target lib/main_staging.dart
flutter run --target lib/main_production.dart
```

Run against the live backend custom domain:

```bash
scripts/run_live.sh
DEVICE=ios scripts/run_live.sh
```

For Android:

```bash
flutter run -d android --target lib/main_development.dart
```

For iOS:

```bash
flutter run -d ios --target lib/main_development.dart
open ios/Runner.xcworkspace
```

## Code Generation

Localization is configured through `l10n.yaml` and ARB files in
`assets/translations`.

```bash
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
```

Build runner is included for future generated DTOs when they become justified.
Do not manually edit generated files.

## Features

Create new features with:

```bash
dart run tool/scaffold_feature.dart --name authentication
```

See `docs/FEATURE_TEMPLATE.md` before adding feature code.

## Validation

```bash
scripts/verify.sh
```

This runs formatting checks, static analysis, tests, and architecture rules.

## Builds

For Android release signing, copy `android/key.properties.example` to
`android/key.properties`, fill the real keystore values, and keep both the
real `key.properties` file and keystore file private.

```bash
flutter build apk --debug --target lib/main_development.dart
flutter build apk --release \
  --target lib/main_production.dart \
  --dart-define-from-file=.env/production_beanstalk.json
scripts/build_playstore.sh
flutter build ios --release --target lib/main_production.dart
```

Release signing is intentionally not committed. Configure Android keystores and
iOS signing profiles locally or in CI secrets.

## Architecture

The app follows feature-first architecture with presentation, domain, and data
layers inside each feature. The app shell wires routes and dependency overrides.
Core contains reusable, feature-agnostic infrastructure.

Read `docs/ARCHITECTURE.md` for the source of truth.

## Troubleshooting

- If generated localization imports fail, run `flutter gen-l10n`.
- If a feature cannot resolve a repository, register the repository override in
  the app dependency wiring.
- If architecture validation fails, fix the import direction instead of
  suppressing the rule.
- If iOS pods are stale, run `cd ios && pod install` after `flutter pub get`.
