#!/bin/sh
set -eu
umask 077
cd /tmp/fce023
exec 8>watch.lock
flock -n 8 || exit 1
while :; do
  sh /usr/lib/fce023/tick.sh || echo "Check failed" >health
  sleep 20 8>&-
done
