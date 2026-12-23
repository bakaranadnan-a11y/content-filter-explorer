#!/bin/sh
# Run on the Mac. Transfer the verified package over SSH.
set -eu
cd "$(dirname "$0")/.."
[ "$#" = 2 ] || { echo 'Usage: sh tools/netify-update.sh check|install ROUTER' >&2; exit 2; }
case "$1" in check|install) ;; *) exit 2;; esac
case "$2" in ''|-*|*[!A-Za-z0-9._-]*) echo 'Invalid router address' >&2; exit 2;; esac
(cd router; if command -v shasum >/dev/null; then shasum -a 256 -c manifest; else sha256sum -c manifest; fi)
umask 077
bundle=$(mktemp "${TMPDIR:-/tmp}/fce-netify.XXXXXX")
trap 'rm -f "$bundle"' EXIT
COPYFILE_DISABLE=1 tar -cf "$bundle" router tools/netify-apply.sh
ssh -T "root@$2" "set -eu; umask 077; d=\$(mktemp -d /tmp/fce-netify.XXXXXX); cd \"\$d\"; trap 'rm -rf \"\$d\"' EXIT; tar -xf -; sh tools/netify-apply.sh $1" <"$bundle"
