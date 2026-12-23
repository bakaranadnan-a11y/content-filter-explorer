#!/bin/sh
# Invoked on the router from the uploaded package directory.
set -eu
umask 077
cd router
fail(){ echo "FCE: $*" >&2; exit 1; }
hash(){ sha256sum "$1" | awk '{print $1}'; }
matches(){ [ -f "$1" ] && [ ! -L "$1" ] && [ "$(hash "$1")" = "$2" ] || fail "Unexpected or missing file $1"; }
pin(){ awk -v file="$1" '$2==file {print $1}' manifest; }
private(){ [ ! -L "$1" ] && ls -nd "$1" | awk '$1=="drwx------" && $3=="0" {ok=1} END{exit !ok}' || fail "Unsafe directory $1"; }
mode=${1:-}
case "$mode" in check|install) ;; *) fail 'Expected check or install';; esac
[ "$(id -u)" = 0 ] || fail 'Root required'
[ "$(cat /tmp/sysinfo/board_name)" = glinet,gl-be14000 ] || fail 'Expected Flint 4'
grep -qxF "DISTRIB_REVISION='r32295+935-c25265953b'" /etc/openwrt_release || fail 'Unsupported firmware revision'
[ "$(cat /etc/version.type)" = beta7 ] || fail 'Expected Beta 7'
sha256sum -c manifest
exec 9</root
flock -n 9 || fail 'Another FCE operation is in progress'
lib=/usr/lib/fce023
js=/www/js/fce-023.js
rpc=/usr/lib/oui-httpd/rpc/fce
index=$lib/active.sha
private "$lib"
matches /etc/init.d/fce023 "$(pin service)"
matches /usr/lib/oui-httpd/rpc/fcelive023 "$(pin live)"
for part in core.lua dns.lua observe.sh tick.sh watch.sh; do matches "$lib/$part" "$(pin "$part")"; done
matches "$lib/original" 4e87911beee74359c73bcd1c65b2dc5ed14db458c6213f7535118f94ff9211a6
sed 's|</body>|<script src="/js/fce-023.js"></script></body>|' "$lib/original" >expected.home
matches /www/gl_home.html "$(hash expected.home)"
[ -f "$index" ] && [ ! -L "$index" ] || fail 'Missing checksum index'
for extra in "$js.gz" "$js.br"; do [ ! -e "$extra" ] && [ ! -L "$extra" ] || fail 'Unexpected compressed UI'; done
[ -f "$js" ] && [ ! -L "$js" ] || fail 'Missing UI'
old=$(hash "$js")
new=$(pin fce.js)
case "$old" in 4a4be985542c8b9d0e1a9669e73549d2920148e857edb97bc8c00757ebef699f|b1e16652e282c663dd0f7b622c147060c97bb7ff540d3050b395213ce926e422|38f228ad7af3f97848ec693f6ce895c98fa0c20b41bd2c4fcae8fb2cc771f06b|"$new") ;; *) fail 'Expected a known FCE 0.2.3 or 0.2.4 interface';; esac
[ -f "$rpc" ] && [ ! -L "$rpc" ] || fail 'Missing snapshot RPC'
old_rpc=$(hash "$rpc")
new_rpc=$(pin fce)
case "$old" in
  4a4be985542c8b9d0e1a9669e73549d2920148e857edb97bc8c00757ebef699f) matches "$rpc" 5732ab764e9fcbde958fb2da2ee3d7a2f553c23bf45a22bc8ee16a1a39193cd3;;
  *) matches "$rpc" "$new_rpc";;
esac
sha256sum /www/gl_home.html /etc/init.d/fce023 /usr/lib/oui-httpd/rpc/fcelive023 /usr/lib/oui-httpd/rpc/fce "$js" "$lib/core.lua" "$lib/dns.lua" "$lib/observe.sh" "$lib/tick.sh" "$lib/watch.sh" >before.index
awk 'NF!=2 || length($1)!=64 || $1 !~ /^[0-9a-f]+$/ {exit 1} {print $1 "  " $2}' "$index" >normalized.index || fail 'Invalid checksum index'
cmp -s before.index normalized.index || fail 'Installed checksum list differs'
sha256sum -c "$index"
/etc/init.d/fce023 status || true
if [ "$old" = "$new" ]; then echo 'FCE 0.2.4 already installed. No changes.'; exit 0; fi
if [ "$mode" = check ]; then echo 'FCE 0.2.4 update check passed. No changes.'; exit 0; fi
backup=$(mktemp -d /root/fce-netify.XXXXXX)
cp -p "$js" "$backup/fce.js"
cp -p "$index" "$backup/active.sha"
cp -p "$rpc" "$backup/fce"
matches "$backup/fce.js" "$old"
matches "$backup/active.sha" "$(hash "$index")"
matches "$backup/fce" "$old_rpc"
echo "Verified backup $backup"
awk -v path="$js" -v checksum="$new" -v rpc="$rpc" -v rpcsum="$new_rpc" '{if($2==path) $1=checksum; if($2==rpc) $1=rpcsum; print $1 "  " $2}' before.index >after.index
stage_js=$(mktemp -d /www/js/.fce-netify.XXXXXX)
stage_index=$(mktemp -d "$lib/.netify.XXXXXX")
stage_rpc=$(mktemp -d /usr/lib/oui-httpd/rpc/.fce-netify.XXXXXX)
changed=0
finish(){
  result=$?
  trap - EXIT INT TERM HUP
  if [ "$result" != 0 ] && [ "$changed" = 1 ]; then
    cp -p "$backup/fce.js" "$stage_js/restore"
    mv "$stage_js/restore" "$js"
    cp -p "$backup/active.sha" "$stage_index/restore"
    mv "$stage_index/restore" "$index"
    cp -p "$backup/fce" "$stage_rpc/restore"
    mv "$stage_rpc/restore" "$rpc"
    sha256sum -c "$index"
    echo 'Previous interface restored.' >&2
  fi
  rm -rf "$stage_js" "$stage_index" "$stage_rpc"
  exit "$result"
}
trap finish EXIT
trap 'exit 1' INT TERM HUP
cp -p "$js" "$stage_js/new"
cat fce.js >"$stage_js/new"
cp -p "$index" "$stage_index/new"
cat after.index >"$stage_index/new"
cp -p "$rpc" "$stage_rpc/new"
cat fce >"$stage_rpc/new"
matches "$stage_js/new" "$new"
matches "$stage_index/new" "$(hash after.index)"
matches "$stage_rpc/new" "$new_rpc"
matches "$js" "$old"
matches "$index" "$(hash "$backup/active.sha")"
matches "$rpc" "$old_rpc"
changed=1
mv "$stage_rpc/new" "$rpc"
mv "$stage_js/new" "$js"
mv "$stage_index/new" "$index"
sha256sum -c "$index"
echo 'FCE 0.2.4 installed. Reload the Admin Panel without cache.'
