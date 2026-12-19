#!/bin/sh
set -eu
cd "$(dirname "$0")/../router"
set -- core.lua dns.lua fce fce.js live observe.sh perf.sh router.sh service tick.sh watch.sh upgrade.sh sources.sha rc3.original
if command -v shasum >/dev/null; then shasum -a 256 "$@"; else sha256sum "$@"; fi
