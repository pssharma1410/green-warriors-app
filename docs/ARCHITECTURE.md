# Architecture

## Goals

This application is designed to scale across features, developers, environments,
API integrations, authentication, local storage, localization, and automated
testing without becoming unnecessarily abstract.

## Directory Structure

```text
lib/
├── app/        # Flutter app shell, config, router, localization, theme
├── core/       # Feature-agnostic infrastructure and shared UI primitives
└── features/   # Feature-first vertical slices
```

Each feature may contain:

```text
feature/
├── data/
│   ├── datasources/
│   ├── dto/
│   ├── mappers/
│   ├── repositories/
│   └── services/
├── domain/
│   ├── entities/
│   ├── repositories/
│   ├── use_cases/
│   └── value_objects/
└── presentation/
    ├── pages/
    ├── state/
    ├── view_models/
    └── widgets/
```

## Dependency Direction

```mermaid
flowchart LR
    View --> ViewModel
    ViewModel --> RepositoryContract
    RepositoryImplementation --> RepositoryContract
    RepositoryImplementation --> DataSource
    DataSource --> Service
    Service --> ExternalSystem
    AppShell --> PublicFeatureApi
    AppShell --> Core
```

Rules:

- Presentation depends on domain abstractions and approved core APIs.
- Data depends on domain abstractions and approved core APIs.
- Domain is pure Dart and must not import Flutter, plugins, data, or
  presentation.
- Core must never import from features.
- Features must not import another feature's internal files.
- Repositories are the source of truth for application data.

## Layer Responsibilities

Presentation contains pages, widgets, immutable UI state, and view models. Views
render state. View models handle user actions and UI logic. Widgets do not call
APIs, read storage, map DTOs, or construct dependencies.

Domain contains entities, value objects, repository contracts, and meaningful use
cases. Avoid use cases that merely forward to a repository without adding
behaviour.

Data contains repository implementations, services, data sources, DTOs, cache
handling, and mappers. DTOs never escape to presentation.

Core contains reusable infrastructure that is not owned by a feature: typed
failures, result types, logging, networking, storage abstractions, reusable
state widgets, and narrowly scoped utilities.

## State Management and Dependency Injection

Riverpod is the only state-management and dependency-injection system. Feature
view models should use `Notifier` or `AsyncNotifier`. Global mutable singletons
and service locators are prohibited.

Feature dependencies are exposed as narrow providers near the layer that uses
the abstraction. The app shell provides concrete overrides for data
implementations.

## Routing

GoRouter is configured centrally in `lib/app/router`. Use named routes from
`route_names.dart` and paths from `route_paths.dart`. Redirect logic belongs in
the router and can later read authentication state.

## API and Repository Flow

```text
View -> ViewModel -> Repository contract -> Repository implementation
     -> Data source/service -> External API or platform plugin
```

The central Dio client is created in core/network from environment values. Dio
must never be constructed inside widgets, view models, or feature-specific UI.

## DTO Mapping

DTOs are infrastructure models. Repositories or mapper classes convert DTOs into
domain entities before returning data. Presentation receives only domain models
or UI state.

## Typed Errors

Infrastructure exceptions are mapped into `AppFailure` subclasses such as
network, timeout, authentication, validation, storage, and unexpected failures.
Do not show raw server or plugin exceptions directly to users.

## Environment Configuration

Environment values come from compile-time defines:

- `APP_ENV`
- `API_BASE_URL`
- `ENABLE_NETWORK_LOGS`

Use `AppConfig.fromEnvironment` in app entry points. Do not hardcode
environment URLs in features.

## Local and Secure Storage

Sensitive values use `SecureStorage` from `core/storage`. Presentation cannot
import `flutter_secure_storage` directly. Ordinary non-sensitive preferences
should use a separate abstraction when introduced.

## Theme and Design Tokens

Use `app/theme` for Material 3 themes, spacing, text styles, colors, and radii.
Repeated colors, typography, and spacing should be promoted to tokens.

## Localization

User-facing copy lives in ARB files under `assets/translations` and is generated
through Flutter's standard localization system. Reusable widgets should accept
localized strings from their callers when ownership is unclear.

## Testing Strategy

- Unit test configuration, result/failure behaviour, use cases, and view models.
- Widget test pages with fake domain contracts.
- Router smoke test the app shell.
- Integration tests live in `integration_test`.
- Architecture tooling has focused tests for important violations.

## Adding a Feature

Run:

```bash
dart run tool/scaffold_feature.dart --name feature_name
```

Then add meaningful domain contracts, data implementations, route registration,
provider overrides, localization keys, and tests as needed.

## Shared Code Rules

Move code to core only when it is feature-agnostic and likely to be reused. Keep
feature-specific business rules, DTOs, services, and widgets inside the owning
feature.

## Future Internal Packages

Do not split the repo into many packages until there is a real need for
independent ownership, reuse across apps, independent releases, stronger
compile-time isolation, or a separately maintained design system/API client.
When package splitting becomes justified, document it in an ADR and consider
Dart pub workspaces.

## Prohibited Patterns

- Feature-to-feature internal imports
- Dio or storage plugin access from presentation
- DTOs in presentation
- Domain imports of Flutter or plugins
- Duplicate routers, API clients, themes, or state-management frameworks
- Global mutable singletons
- Generic dumping grounds such as `helpers.dart`
- Business logic hidden in extensions
- Unnecessary abstractions with one trivial implementation

## Architecture Changes

Architecture changes require:

- Updating this document
- Adding or updating an ADR
- Updating `tool/verify_architecture.dart` when applicable
- Keeping `AGENTS.md` consistent

## Required Validation

```bash
dart format .
flutter analyze
flutter test
dart run tool/verify_architecture.dart
```

