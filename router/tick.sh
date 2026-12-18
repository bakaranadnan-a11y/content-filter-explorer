#!/bin/sh
set -eu
lib=/usr/lib/fce023
if [ "$(uci -q get gl_dpi_content_protection.content_protection.enabled)" != 1 ] ||
   ! nft -a list chain inet filter parental_control >probe 2>/dev/null; then
  echo "Waiting for Content Filter" >health
  rm -f history
  exit 0
fi
if ! grep -q 'fce023_' probe; then
  (cd "$lib"; sha256sum -c active.sha >/dev/null)
  sh "$lib/observe.sh" start >action 2>&1
fi
sh "$lib/observe.sh" verify
if [ -f minutes ] && [ "$(cat minutes)" != 5 ]; then
  lua -e 'dofile("/usr/lib/fce023/core.lua").query(true)'
else rm -f history; fi
date +%s >health
