#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
git rev-parse --verify HEAD >/dev/null
[ -z "$(git status --porcelain)" ] || { echo "Commit or set aside local changes first." >&2; exit 1; }
sh tests/run.sh
base="content-filter-explorer-$(cat VERSION)"
mkdir -p dist
git archive --format=zip --prefix="$base/" -o "dist/$base.zip" HEAD
cd dist
if command -v shasum >/dev/null; then shasum -a 256 "$base.zip" >"$base.zip.sha256"
else sha256sum "$base.zip" >"$base.zip.sha256"; fi
cat "$base.zip.sha256"
