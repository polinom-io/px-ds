#!/bin/sh
# Builds the example app with a build number that only grows and the commit it came from.
# Usage: tool/build.sh apk|ios [flutter build options]
set -eu
cd "$(dirname "$0")/.."
number=$(( ($(date -u +%s) - 1577836800) / 60 ))
sha=$(git rev-parse --short HEAD)
[ -z "$(git status --porcelain)" ] || sha="$sha-dirty"
exec fvm flutter build "$@" --build-number="$number" --dart-define=BUILD_SHA="$sha"
