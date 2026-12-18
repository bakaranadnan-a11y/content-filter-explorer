#!/bin/sh
set -eu
fail(){ echo "FCE: $*" >&2; exit 1; }
no_sets(){
  nft list sets inet >sets || fail "Could not enumerate sets"
  if grep -Eq 'set fce023_(ip|dpi)[[:space:]]*\{' sets; then fail "Unexpected FCE set, inspect manually"; fi
}
unchanged(){
  nft -a list chain inet filter parental_control >again || fail "Chain disappeared"
  sed -E 's/packets [0-9]+ bytes [0-9]+/packets N/g' again >current
  sed -E 's/packets [0-9]+ bytes [0-9]+/packets N/g' chain >expected
  [ "$(sha256sum <current)" = "$(sha256sum <expected)" ] || fail "Chain changed"
}
case "$1" in check|start|stop|verify) ;; *) exit 2;; esac
if ! nft -a list chain inet filter parental_control >chain 2>/dev/null; then
  [ "$1" = stop ] || fail "Content Filter chain missing"
  no_sets
  exit 0
fi
if [ "$1" = stop ] && ! grep -q 'fce023' chain; then no_sets; exit 0; fi
# Accept only the observed three-rule layout, or the same layout plus our two observers.
awk -v mode="$1" '
BEGIN { live=(mode=="stop" || mode=="verify") }
{
  sub(/^[[:space:]]+/,"")
  if (/^table inet filter [{]/ || /^chain parental_control [{]/ || /^}$/ || /^$/) next
  if (/^type filter hook forward priority mangle - 10; policy accept;$/) {hook++; next}
  if (!/ # handle [0-9]+$/) {bad=1; next}
  id=$NF; sub(/ # handle [0-9]+$/,"")
  n++
  if (live && n==1 && $0=="ip daddr @GL_DPI_BLOCK update @fce023_ip { ip saddr . ip daddr timeout 5m counter } comment \"fce023-ip\"") {print id; next}
  if (n==1+live && $0=="ip daddr @GL_DPI_BLOCK counter name \"block\" drop") {if(!live)print id; next}
  if (n==2+live && /^ct label "netify-allow" counter packets [0-9]+ bytes [0-9]+ accept$/) next
  sub(/ meta nfproto ipv4 update /," update ")
  if (live && n==4 && $0=="ct label \"netify-block\" update @fce023_dpi { ip saddr . ip daddr timeout 5m counter } comment \"fce023-dpi\"") {print id; next}
  if (n==3+2*live && $0=="ct label \"netify-block\" counter name \"block\" drop") {if(!live)print id; next}
  bad=1
}
END {exit (bad || hook!=1 || n!=3+2*live)}
' chain >handles || fail "Unrecognized rule layout. No changes made."
ip=$(head -1 handles)
dpi=$(tail -1 handles)
case "$ip:$dpi" in :*|*:|*[!0-9:]*) fail Handles;; esac
if [ "$1" = verify ]; then exit 0; fi
if [ "$1" = stop ]; then
  for id in "$ip" "$dpi"; do echo "delete rule inet filter parental_control handle $id"; done >undo
  printf '%s\n' 'delete set inet filter fce023_ip' 'delete set inet filter fce023_dpi' >>undo
  nft -c -f undo
  unchanged
  nft -f undo
  exit 0
fi
no_sets
cat >plan <<PLAN
create set inet filter fce023_ip { type ipv4_addr . ipv4_addr; flags dynamic,timeout; timeout 5m; size 500; }
create set inet filter fce023_dpi { type ipv4_addr . ipv4_addr; flags dynamic,timeout; timeout 5m; size 500; }
insert rule inet filter parental_control handle $ip ip daddr @GL_DPI_BLOCK update @fce023_ip { ip saddr . ip daddr timeout 5m counter } comment "fce023-ip"
insert rule inet filter parental_control handle $dpi ct label "netify-block" meta nfproto ipv4 update @fce023_dpi { ip saddr . ip daddr timeout 5m counter } comment "fce023-dpi"
PLAN
nft -c -f plan
if [ "$1" = start ]; then
  unchanged
  nft -f plan
fi
