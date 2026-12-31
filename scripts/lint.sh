#!/bin/sh
# The lint checks of this repository, for the pre-push hook: no tests or builds.
# Usage: scripts/lint.sh [web|tokens|flutter ...]
#   With no target, runs those that match the files changed since origin/main.
#   --targets reads file paths from stdin and prints the targets they match.
set -eu
cd "$(dirname "$0")/.."

select_targets() {
	any='' web='' flutter=''
	while IFS= read -r file; do
		any=1
		case $file in
		packages/flutter/*) flutter=1 ;;
		*.js | *.mjs | *.cjs | *.ts | *.tsx | *.jsx | *.json | *.css) web=1 ;;
		esac
	done
	[ -z "$any" ] || echo tokens
	[ -z "$web" ] || echo web
	[ -z "$flutter" ] || echo flutter
}

need() {
	[ -e "$1" ] || {
		echo "lint: $1 is missing; run: $2" >&2
		exit 1
	}
}

lint_tokens() {
	node tools/build.mjs --check
}

lint_web() {
	need node_modules/.bin/biome 'pnpm install --frozen-lockfile'
	node_modules/.bin/biome ci .
}

lint_flutter() (
	cd packages/flutter
	for dir in . example; do
		need "$dir/.dart_tool/package_config.json" "(cd packages/flutter && fvm flutter pub get)"
	done
	# --no-pub: analyzing must not rewrite a lockfile.
	if command -v fvm >/dev/null 2>&1; then
		fvm flutter analyze --no-pub
	else
		flutter analyze --no-pub
	fi
)

if [ "${1-}" = --targets ]; then
	select_targets
	exit 0
fi

if [ $# -eq 0 ]; then
	base=$(git merge-base origin/main HEAD)
	# shellcheck disable=SC2046 # target names have no spaces
	set -- $(git diff --name-only "$base" | select_targets)
fi

for target in "$@"; do
	case $target in
	web | tokens | flutter)
		echo "lint: $target"
		"lint_$target"
		;;
	*)
		echo "lint: unknown target '$target' (web, tokens, flutter)" >&2
		exit 2
		;;
	esac
done
