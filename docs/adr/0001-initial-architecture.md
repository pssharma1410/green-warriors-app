# ADR 0001: Initial Architecture

## Status

Accepted

## Context

The application needs to support many features, multiple developers, Android and
iOS releases, API integrations, authentication, storage, testing, localization,
and future modularisation.

## Decision

Use one Flutter package with feature-first organization, MVVM-style
presentation, repository/service separation, Riverpod for state and dependency
injection, and GoRouter for navigation.

## Consequences

Feature code stays close to the domain it serves, while shared infrastructure is
kept in core. Riverpod avoids global mutable singletons and service locators.
GoRouter centralizes navigation and redirect behaviour. The project remains a
single package until ownership, reuse, release, or isolation needs justify Dart
workspace package splitting.

