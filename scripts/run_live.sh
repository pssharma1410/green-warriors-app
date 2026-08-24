#!/usr/bin/env sh
set -eu

root_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$root_dir"

device="${DEVICE:-android}"
env_file="${ENV_FILE:-.env/development_beanstalk.json}"
target="${TARGET:-lib/main_development.dart}"

if [ ! -f "$env_file" ]; then
  echo "Missing environment file: $env_file" >&2
  exit 1
fi

flutter run \
  -d "$device" \
  --target "$target" \
  --dart-define-from-file="$env_file" \
  "$@"
