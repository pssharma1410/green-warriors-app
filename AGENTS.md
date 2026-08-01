# Repository Instructions

## Mandatory preparation

Before modifying this repository:

1. Read `docs/ARCHITECTURE.md`.
2. Read the relevant feature files before making changes.
3. Inspect existing shared components, providers, repositories, services,
   routes, themes, and utilities.
4. Reuse existing project conventions instead of creating parallel
   implementations.
5. For substantial changes, state the affected layers before editing.

## Paired backend

- Backend project path: `/Users/abc_1/Desktop/green_warrior_backend`.
- When implementing or planning any feature that touches API contracts,
  authentication, persistence, validation, permissions, email, files, or other
  server-owned behavior, inspect and coordinate changes with the backend
  project as well as this Flutter app.
- Keep frontend routes, repository methods, DTOs, error mapping, tests, and
  backend endpoints/contracts aligned. Do not assume an endpoint exists without
  checking the backend project.

## Architecture

- Follow the feature-first layered architecture documented in
  `docs/ARCHITECTURE.md`.
- Keep UI, domain, and data responsibilities separate.
- Widgets must not contain business logic, network requests, database calls,
  DTO conversion, navigation configuration, or dependency construction.
- Presentation may depend only on domain abstractions and approved core APIs.
- Domain must remain pure Dart and independent of Flutter and plugins.
- Data may implement domain contracts but must not depend on presentation.
- Core must never import from features.
- A feature must not import internal implementation files from another feature.
- Repositories are the source of truth for application data.
- Services wrap external APIs and platform plugins.
- DTOs must not be exposed to presentation.
- Never introduce circular dependencies.

## New features

- Create new features through
  `dart run tool/scaffold_feature.dart --name <feature_name>`.
- Use lower_snake_case for directories and filenames.
- Use UpperCamelCase for Dart types.
- Add tests with every new piece of business logic.
- Register routes and providers in their existing central locations.

## State management and dependency injection

- Use Riverpod consistently.
- Prefer `Notifier` or `AsyncNotifier` for feature view models.
- Keep UI state immutable.
- Do not introduce another state-management framework.
- Do not use global mutable singletons.
- Do not introduce a service locator such as GetIt unless an ADR replaces
  Riverpod-based injection.

## Navigation

- Use the existing GoRouter configuration.
- Use named routes and central route paths.
- Do not call `Navigator` directly unless GoRouter cannot reasonably handle the
  case and the decision is documented.

## Networking and errors

- Use the central API client.
- Never instantiate Dio inside a feature widget or view model.
- Convert infrastructure exceptions into typed application failures.
- Do not silently swallow exceptions.
- Never log authentication tokens, passwords, personal data, or secrets.

## Configuration and security

- Do not commit secrets, API keys, signing files, certificates, or production
  credentials.
- Use compile-time environment configuration through `--dart-define` or
  `--dart-define-from-file`.
- Treat all client-side values as extractable.
- Store sensitive user credentials only through the approved secure-storage
  abstraction.
- Do not place environment-specific URLs directly inside feature code.

## UI

- Use central theme, spacing, typography, color, and radius tokens.
- Use const constructors where practical.
- Support text scaling, safe areas, keyboard insets, and accessibility
  semantics.
- Keep widgets focused and declarative.

## Code quality

- Avoid `dynamic` unless required at an external boundary.
- Avoid force-unwrapping nullable values without a proven invariant.
- Public APIs must have explicit types.
- Use trailing commas for multiline declarations and calls.
- Do not leave commented-out code, TODO placeholders, debug prints, or dead
  files.
- Keep generated code out of manual edits.
- Explain why any new production dependency is needed.

## Completion checklist

Before completing coding tasks, run:

1. `dart format .`
2. `flutter analyze`
3. `flutter test`
4. `dart run tool/verify_architecture.dart`

For generated models, also run the configured build-runner command. For platform
changes, run Android or iOS builds when the local environment supports them.
Never claim a command passed unless it actually executed successfully.
