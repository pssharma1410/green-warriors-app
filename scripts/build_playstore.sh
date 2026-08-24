#!/usr/bin/env sh
set -eu

root_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$root_dir"

build_type="${BUILD_TYPE:-appbundle}"
env_file="${ENV_FILE:-.env/production_beanstalk.json}"
target="${TARGET:-lib/main_production.dart}"

if [ ! -f "$env_file" ]; then
  echo "Missing environment file: $env_file" >&2
  exit 1
fi

flutter build "$build_type" \
  --release \
  --target "$target" \
  --dart-define-from-file="$env_file" \
  "$@"
