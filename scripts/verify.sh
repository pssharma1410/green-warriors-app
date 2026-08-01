#!/usr/bin/env sh
set -eu

dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
dart run tool/verify_architecture.dart

