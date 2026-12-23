#!/bin/sh
set -eu
case "${1:-}" in
  update-check) shift; exec sh "$(dirname "$0")/tools/netify-update.sh" check "$@";;
  update) shift; exec sh "$(dirname "$0")/tools/netify-update.sh" install "$@";;
esac
cd "$(dirname "$0")/router"
usage() {
  echo "Usage: sh flint4.sh update-check|update|final-check|final-update|final-revert|check|install|upgrade-check|upgrade|rollback|status|start|stop|enable|disable|perf|remove ROUTER" >&2
  exit 2
}
[ "$#" -eq 2 ] || usage
case "$1" in final-check|final-update|final-revert|check|install|upgrade-check|upgrade|rollback|status|start|stop|enable|disable|perf|remove) ;; *) usage;; esac
case "$2" in ''|-*|*[!A-Za-z0-9._-]*) usage;; esac
set -f
files='core.lua dns.lua fce fce.js live observe.sh perf.sh router.sh service tick.sh watch.sh upgrade.sh sources.sha rc3.original'
if command -v shasum >/dev/null; then shasum -a 256 -c manifest
else sha256sum -c manifest; fi
# Build the archive before starting SSH. Keep stdin for tar and the tty for SSH.
umask 077
bundle=$(mktemp "${TMPDIR:-/tmp}/fce.XXXXXX")
trap 'rm -f "$bundle"' EXIT
COPYFILE_DISABLE=1 tar -cf "$bundle" $files manifest
ssh -T "root@$2" "set -eu; umask 077; d=\$(mktemp -d /tmp/fce.XXXXXX); cd \"\$d\"; trap 'rm -rf \"\$d\"' EXIT; tar -xf -; sha256sum -c manifest; sh router.sh $1" <"$bundle"
