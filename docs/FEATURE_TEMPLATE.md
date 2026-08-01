# Feature Template

Create a feature with:

```bash
dart run tool/scaffold_feature.dart --name feature_name
```

Use lower_snake_case for folders and files.

## Presentation

- Pages render immutable state.
- View models handle user actions and UI logic.
- Widgets are declarative and do not call APIs, storage, DTO mappers, or route
  constructors directly.

## Domain

- Entities and value objects are pure Dart.
- Repository contracts describe feature needs.
- Add use cases only when they represent meaningful behaviour.

## Data

- DTOs model infrastructure payloads only.
- Mappers explicitly convert DTOs to domain entities.
- Repository implementations coordinate data sources and services.
- Services wrap external systems.

## Registration

- Add routes centrally in `app/router`.
- Add dependency overrides in app wiring.
- Add localization keys to ARB files.
- Add tests for business behaviour.

