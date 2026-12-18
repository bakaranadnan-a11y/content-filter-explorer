#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
for file in flint4.sh tools/*.sh router/*.sh router/service tests/run.sh; do sh -n "$file"; done
for file in router/*.lua router/live router/fce tests/*.lua; do luac -p "$file"; done
for file in router/fce.js demo/sample.js tests/*.cjs; do node --check "$file"; done
sh tools/manifest.sh | diff -u router/manifest -
for file in router/fce router/fce.js demo/sample.js router/router.sh; do grep -qF "$(cat VERSION)" "$file"; done
lua router/dns.lua test
node tests/ui.cjs
python3 tests/sandbox.py
