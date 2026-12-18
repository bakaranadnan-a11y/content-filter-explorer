#!/bin/sh
# Invoked in a private temporary directory by flint4.sh.
set -eu
umask 077
fail(){ echo "FCE: $*" >&2; exit 1; }
hash(){ sha256sum "$1" | awk '{print $1}'; }
matches(){
  [ -f "$1" ] && [ ! -L "$1" ] && [ -n "$2" ] &&
    [ "$(hash "$1")" = "$2" ] || fail "Unexpected or missing file $1"
}
private(){
  [ ! -L "$1" ] && ls -nd "$1" | awk '$1=="drwx------" && $3=="0" {ok=1} END{exit !ok}' || fail "Unsafe directory $1"
}
home=/www/gl_home.html
js=/www/js/fce-023.js
rpc=/usr/lib/oui-httpd/rpc/fce
api=/usr/lib/oui-httpd/rpc/fcelive023
svc=/etc/init.d/fce023
lib=/usr/lib/fce023
ram=/tmp/fce023
stock=4e87911beee74359c73bcd1c65b2dc5ed14db458c6213f7535118f94ff9211a6
parts="core.lua dns.lua watch.sh tick.sh observe.sh"
mode=$1
[ "$(id -u)" = 0 ] || fail "Root required"
[ "$(cat /tmp/sysinfo/board_name)" = glinet,gl-be14000 ] || fail "Expected Flint 4 (GL-BE14000)"
if [ "$mode" = status ]; then
  nft -a list chain inet filter parental_control || true
  if [ -f "$svc" ]; then
    matches "$svc" "$(hash service)"
    "$svc" status || true
    if "$svc" enabled; then echo "Autostart on"; else echo "Autostart off"; fi
    if [ -d "$ram" ]; then
      private "$ram"
      if [ -f "$ram/health" ]; then head -1 "$ram/health"; fi
      if [ -f "$ram/state" ]; then head -1 "$ram/state"; fi
    fi
  else echo "FCE 0.2.3-rc.3 service absent"; fi
  exit 0
fi
if [ "$mode" = perf ]; then exec sh perf.sh; fi
grep -qxF "DISTRIB_REVISION='r32295+935-c25265953b'" /etc/openwrt_release || fail "Unsupported revision"
[ "$(cat /etc/version.type)" = beta7 ] || fail "Expected Beta 7"
matches /www/views/gl-sdk4-ui-contentprotection.common.js.gz e02cd6292acd27e230ad1ed38347c73bef6462285aa4538755e535c91594ecff
matches /usr/lib/lua/oui/rpc.lua 1ee24aff1241655ca5a96fb4c17cbbf3795e20e133952ce2a57a309c198c7b92
for cmd in flock nft lua uci ubus; do command -v "$cmd" >/dev/null || fail "Missing $cmd"; done
# Lock the existing root directory inode without creating a shared temporary file.
exec 9</root
flock -n 9 || fail "Another operation is in progress"
build_page(){
  matches "$1" "$stock"
  sed 's|</body>|<script src="/js/fce-023.js"></script></body>|' "$1" >updated
  grep -qF '/js/fce-023.js' updated || fail "No script anchor"
}
switchpage(){
  stage=$(mktemp -d /www/.fce.XXXXXX)
  cp -p "$home" "$stage/page"
  cat "$1" >"$stage/page"
  matches "$stage/page" "$(hash "$1")"
  matches "$home" "$2"
  mv "$stage/page" "$home"
  rmdir "$stage"
}
preflight(){
  [ "$(uci -q get gl_dpi_content_protection.content_protection.enabled)" = 1 ] || fail "Enable Content Filter first"
  ubus list dnsmasq.dns | grep -qx dnsmasq.dns || fail "Missing DNS events"
  lua dns.lua test
  lua dns.lua check
  lua - <<'LUA'
local api,live=dofile("fce"),dofile("live")
local role="guest"
package.loaded["oui.rpc"]={session=function()return {aclgroup=role}end}
assert(api.get_snapshot().denied and live.get_live().state=="denied")
assert(not live.set_retention({minutes=60}).ok)
role="root"
local s=api.get_snapshot()
assert(s.version=="0.2.3-rc.3" and #s.apps>0 and #s.domains>0,"Cannot read filter rules")
for _,note in ipairs(s.notes) do assert(not note:find("IP%-Liste")) end
print("Apps",#s.apps,"Domain mappings",#s.domains,"IP entries",#s.ips)
LUA
  if [ "${1:-}" != migration ]; then sh observe.sh check; fi
}
cleanup(){
  if [ "${1:-}" != keep-rpc ]; then rm -f "$rpc"; fi
  rm -f "$js" "$api" "$svc" "$lib/active.sha" "$lib/original"
  for part in $parts; do rm -f "$lib/$part"; done
  rmdir "$lib"
}
stop_monitor(){
  if "$svc" enabled; then "$svc" disable; fi
  if "$svc" running >/dev/null 2>&1 || [ -d "$ram" ]; then
    "$svc" stop || true
    sleep 2
    if "$svc" running >/dev/null 2>&1; then fail "Service still running"; fi
  fi
  if [ -d "$ram" ]; then
    private "$ram"
    exec 8>"$ram/watch.lock"
    flock -n 8 || fail "Watcher still active"
    for f in state new minutes minutes.tmp health history history.new probe action chain plan current expected watch.lock again handles sets; do
      rm -f "$ram/$f"
    done
    rmdir "$ram"
  fi
  sh observe.sh stop
}
install_files(){
    cp "$1" "$lib/original"
    for part in $parts; do cp "$part" "$lib/$part"; matches "$lib/$part" "$(hash "$part")"; done
    cp service "$svc"
    chmod 755 "$svc"
    cp live "$api"
    if [ "${3:-}" = migration ]; then replace fce "$rpc" "$(pin fce)"; else cp fce "$rpc"; fi
    cp fce.js "$js"
    chmod 644 "$api" "$rpc" "$js"
    matches "$lib/original" "$stock"
    matches "$svc" "$(hash service)"
    matches "$api" "$(hash live)"
    matches "$rpc" "$(hash fce)"
    matches "$js" "$(hash fce.js)"
    switchpage updated "$2"
    matches "$home" "$(hash updated)"
    sha256sum "$home" "$svc" "$api" "$rpc" "$js" "$lib"/*.lua "$lib"/*.sh >"$lib/active.sha"
    sha256sum -c "$lib/active.sha"
}
launch(){
    "$svc" start 9>&-
    sleep 5
    "$svc" running >/dev/null || fail "Service failed"
    grep -Eq '^[0-9]+$' "$ram/health" || fail "Watcher failed"
    sh observe.sh verify
    lua -e 'local s=dofile("/usr/lib/fce023/core.lua").query(false);assert(s.state=="on" and s.dns=="on")'
}
case "$mode" in
  upgrade-check|upgrade|rollback) . ./upgrade.sh; exit 0;;
  check|install)
    build_page "$home"
    for f in /www/js/fce*.js* "$rpc"* /usr/lib/fce0* /tmp/fce0* /etc/init.d/fce0* /etc/rc.d/*fce0*; do
      if [ -e "$f" ] || [ -L "$f" ]; then fail "Existing FCE file $f. Fresh installs only."; fi
    done
    for dir in /www/js /usr/lib/oui-httpd/rpc /etc/init.d; do [ -d "$dir" ] || fail "Missing $dir"; done
    preflight
    if [ "$mode" = check ]; then echo "Preflight passed. No installation."; exit 0; fi
    backup=$(mktemp -d /root/fce-023.XXXXXX)
    cp -p "$home" "$backup/gl_home.html"
    matches "$backup/gl_home.html" "$stock"
    echo "Verified original saved in $backup"
    mkdir -m 700 "$lib"
    undo(){
      trap - EXIT INT TERM HUP
      echo "Install failed. Checking page before cleanup." >&2
      if [ "$(hash "$home")" = "$(hash updated)" ]; then switchpage "$backup/gl_home.html" "$(hash updated)"; fi
      matches "$home" "$stock"
      cleanup
    }
    trap undo EXIT
    trap 'exit 1' INT TERM HUP
    install_files "$backup/gl_home.html" "$stock"
    trap - EXIT INT TERM HUP
    echo "Installed. Reload the panel. Monitoring and autostart are off."
    exit 0;;
  start|stop|enable|disable|remove) ;;
  *) fail "Unknown command";;
esac
private "$lib"
build_page "$lib/original"
matches "$home" "$(hash updated)"
matches "$svc" "$(hash service)"
matches "$api" "$(hash live)"
matches "$rpc" "$(hash fce)"
matches "$js" "$(hash fce.js)"
for part in $parts; do matches "$lib/$part" "$(hash "$part")"; done
sha256sum -c "$lib/active.sha"
case "$mode" in
  start)
    if "$svc" running >/dev/null 2>&1; then fail "Already running. Check status."; fi
    if [ -e "$ram" ] || [ -L "$ram" ]; then fail "Runtime files present. Check status and stop first."; fi
    preflight
    trap stop_monitor EXIT
    trap 'exit 1' INT TERM HUP
    launch
    trap - EXIT INT TERM HUP
    echo "Monitoring active. Use enable for autostart.";;
  enable)
    "$svc" running >/dev/null || fail "Start monitoring first"
    sh observe.sh verify
    "$svc" enable
    "$svc" enabled;;
  disable) if "$svc" enabled; then "$svc" disable; fi;;
  stop) stop_monitor;;
  remove)
    [ ! -e "$lib/previous" ] || fail "Use rollback for a migrated installation"
    stop_monitor
    switchpage "$lib/original" "$(hash updated)"
    matches "$home" "$stock"
    cleanup
    echo "Original page restored. Reload the panel. Verified backup retained in /root.";;
esac
