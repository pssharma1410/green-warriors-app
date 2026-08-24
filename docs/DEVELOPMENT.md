# Development

## Daily Workflow

1. Read `AGENTS.md` and the relevant feature files.
2. Run `flutter pub get` after dependency changes.
3. Use `flutter run --target lib/main_development.dart` for local work.
4. Run `scripts/verify.sh` before opening a pull request.

## Dependencies

Add dependencies only when the SDK or an existing package does not solve the
problem. Production dependencies must be explained in the pull request. Do not
add another state-management framework or service locator.

## Creating Features

```bash
dart run tool/scaffold_feature.dart --name authentication
```

Keep feature internals private. Expose only the minimum public API required by
the app shell.

## Code Generation

```bash
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
```

Run build runner only when generated models are introduced.

## Routes

Add names in `lib/app/router/route_names.dart`, paths in
`lib/app/router/route_paths.dart`, and GoRoute entries in
`lib/app/router/app_router.dart`.

## Environments

Use `--dart-define` values for `APP_ENV`, `API_BASE_URL`, and
`ENABLE_NETWORK_LOGS`. Development defaults to the local backend:
`http://10.0.2.2:8080` on the Android emulator and `http://localhost:8080` on
iOS simulator, web, and desktop. Android physical devices can use
`LOCAL_BACKEND_TARGET=usb` after `adb reverse tcp:8080 tcp:8080`, or
`LOCAL_BACKEND_TARGET=physical` with `PHYSICAL_DEVICE_API_BASE_URL` set to the
laptop's local network URL. Release builds must pass a live `API_BASE_URL`. Do
not commit secrets or production credentials.

Run against the live backend custom domain with:

```bash
scripts/run_live.sh
DEVICE=ios scripts/run_live.sh
```

## Builds

Android debug:

```bash
flutter build apk --debug --target lib/main_development.dart
```

Android release:

Copy `android/key.properties.example` to `android/key.properties`, fill the
real keystore values, and keep both the real `key.properties` file and keystore
file private.

```bash
flutter build apk --release \
  --target lib/main_production.dart \
  --dart-define-from-file=.env/production_beanstalk.json

scripts/build_playstore.sh
```

iOS archive preparation:

```bash
open ios/Runner.xcworkspace
```

Configure signing in Xcode or CI secret storage.

## Common Failures

- Missing generated localization: run `flutter gen-l10n`.
- Pod errors: run `flutter pub get`, then `cd ios && pod install`.
- Architecture validation errors: fix the import direction.
- Analyzer errors after dependency updates: update code rather than suppressing
  legitimate warnings.
