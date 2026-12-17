#!/usr/bin/env bash
#
# Fails when a release version reference drifts from .release-please-manifest.json:
# an annotated line that does not carry the manifest version, or an image tag
# reference that release-please would not update because it lacks the annotation.

set -euo pipefail

cd "$(dirname "$0")/.."

version=$(sed -n 's/.*"\.": *"\([^"]*\)".*/\1/p' .release-please-manifest.json)
[ -n "$version" ] || { echo "no version in .release-please-manifest.json" >&2; exit 1; }

fail=0

while IFS= read -r line; do
    case "$line" in
        *"$version"*) ;;
        *) echo "stale version (want $version): $line" >&2; fail=1 ;;
    esac
done < <(git grep -n 'x-release-please-version' -- ':!scripts/check-release-version.sh' ':!release-please-config.json' ':!AGENTS.md')

while IFS= read -r line; do
    echo "unannotated image tag (add '# x-release-please-version' or drop the tag): $line" >&2
    fail=1
done < <(git grep -nE 'ghcr\.io/jesseheady/technician:v[0-9]+\.[0-9]+\.[0-9]+' -- ':!CHANGELOG.md' | grep -v 'x-release-please-version' || true)

exit "$fail"
