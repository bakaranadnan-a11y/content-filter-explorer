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
  else echo "FCE 0.2.4 service absent"; fi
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
# In-place final update from the known RC3 builds. Keep runtime and migration records.
case "$mode" in
  final-check|final-update|final-revert)
    private "$lib"
    build_page "$lib/original"
    matches "$home" "$(hash updated)"
    matches "$svc" "$(hash service)"
    matches "$api" "$(hash live)"
    for part in core.lua dns.lua tick.sh watch.sh; do matches "$lib/$part" "$(hash "$part")"; done
    for extra in "$js.gz" "$js.br"; do
      if [ -e "$extra" ] || [ -L "$extra" ]; then fail "Unexpected compressed script"; fi
    done
    index=$lib/active.sha
    record=$lib/final.previous
    # Older RC3 recovery builds serialized one checksum with a single space.
    # Compare the complete ordered list after normalizing only separators.
    matches_index(){
      [ -f "$1" ] && [ ! -L "$1" ] || fail "Missing or unsafe checksum index $1"
      awk 'NF != 2 || length($1) != 64 || $1 !~ /^[0-9a-f]+$/ {exit 1} {print $1 "  " $2}' "$1" >normalized.index || fail "Invalid checksum index $1"
      matches normalized.index "$(hash "$2")"
    }
    sha256sum "$home" "$svc" "$api" "$rpc" "$js" "$lib/core.lua" "$lib/dns.lua" "$lib/observe.sh" "$lib/tick.sh" "$lib/watch.sh" >old.index
    matches_index "$index" old.index
    sha256sum -c "$index"
    pin_rc3(){ awk -v k="$1" '$1=="rc3" && $2==k {print $3}' sources.sha; }
    verify_rc3(){
      matches "$1/fce" "$(pin_rc3 fce)"
      j=$(hash "$1/fce.js")
      case "$j" in "$(pin_rc3 ui0)"|"$(pin_rc3 ui1)"|"$(pin_rc3 ui2)") ;; *) fail "Unknown RC3 interface";; esac
      matches "$1/fce.js" "$j"
      o=$(hash "$1/observe.sh")
      case "$o" in "$(pin_rc3 observer)"|"$(pin_rc3 observer_hotfix)"|"$(hash observe.sh)") ;; *) fail "Unknown RC3 observer";; esac
      matches "$1/observe.sh" "$o"
    }
    # The check accepts an active observer or the original rules with orphan sets.
    inspect_final(){
      if nft -a list chain inet filter parental_control | grep -q 'fce023_'; then sh observe.sh verify
      else sh observe.sh check; fi
    }
    inspect_final
    mkdir source target
    cp -p "$rpc" source/fce; cp -p "$js" source/fce.js
    cp -p "$lib/observe.sh" source/observe.sh; cp -p "$index" source/active.sha
    matches "$rpc" "$(hash source/fce)"; matches "$js" "$(hash source/fce.js)"
    matches "$lib/observe.sh" "$(hash source/observe.sh)"
    if [ "$mode" = final-revert ]; then
      matches "$rpc" "$(hash fce)"; matches "$js" "$(hash fce.js)"
      matches "$lib/observe.sh" "$(hash observe.sh)"
      [ -f "$record" ] && [ ! -L "$record" ] || fail "No final update backup"
      backup=$(cat "$record")
      case "$backup" in /root/fce-final.??????) ;; *) fail "Invalid backup path";; esac
      case "${backup##*.}" in *[!A-Za-z0-9]*) fail "Invalid backup name";; esac
      private "$backup"
      verify_rc3 "$backup"
      for part in fce fce.js observe.sh active.sha; do
        [ -f "$backup/$part" ] && [ ! -L "$backup/$part" ] || fail "Unsafe backup file"
        cp -p "$backup/$part" "target/$part"
      done
    else
      if [ "$(hash "$rpc")" = "$(hash fce)" ] && [ "$(hash "$js")" = "$(hash fce.js)" ] && [ "$(hash "$lib/observe.sh")" = "$(hash observe.sh)" ]; then
        echo "FCE 0.2.4 already installed. No changes."; exit 0
      fi
      [ ! -e "$record" ] && [ ! -L "$record" ] || fail "Existing final update record"
      verify_rc3 source
      for part in fce fce.js observe.sh; do cp "$part" "target/$part"; done
    fi
    sed -e "s/^$(hash source/fce) /$(hash target/fce) /" -e "s/^$(hash source/fce.js) /$(hash target/fce.js) /" -e "s/^$(hash source/observe.sh) /$(hash target/observe.sh) /" old.index >new.index
    if [ "$mode" = final-revert ]; then matches_index target/active.sha new.index
    else cp new.index target/active.sha; fi
    if [ "$mode" = final-check ]; then echo "FCE 0.2.4 update check passed. No changes."; exit 0; fi
    if [ "$mode" = final-update ]; then
      backup=$(mktemp -d /root/fce-final.XXXXXX)
      for part in fce fce.js observe.sh active.sha; do
        cp -p "source/$part" "$backup/$part"
        matches "$backup/$part" "$(hash "source/$part")"
      done
      echo "Verified backup $backup"
    fi
    replace_final(){
      [ "$(hash "$2")" != "$(hash "$1")" ] || return 0
      matches "$2" "$3"
      stage=$(mktemp -d "${2%/*}/.fce-final.XXXXXX")
      cp -p "$2" "$stage/new"
      cat "$1" >"$stage/new"
      matches "$stage/new" "$(hash "$1")"
      matches "$2" "$3"
      if ! mv "$stage/new" "$2"; then rm -f "$stage/new"; rmdir "$stage"; return 1; fi
      rmdir "$stage"
    }
    patch_files(){
      from=$1 to=$2
      replace_final "$to/fce" "$rpc" "$(hash "$from/fce")"
      replace_final "$to/fce.js" "$js" "$(hash "$from/fce.js")"
      replace_final "$to/observe.sh" "$lib/observe.sh" "$(hash "$from/observe.sh")"
      replace_final "$to/active.sha" "$index" "$(hash "$from/active.sha")"
    }
    on_failure(){
      result=$?
      trap - EXIT INT TERM HUP
      if [ "$result" != 0 ]; then
        patch_files target source
        sha256sum -c "$index"
        echo "Previous files restored." >&2
      fi
      exit "$result"
    }
    trap on_failure EXIT
    trap 'exit 1' INT TERM HUP
    patch_files source target
    sha256sum -c "$index"
    inspect_final
    if [ "$mode" = final-update ]; then
      record_stage=$(mktemp "$lib/.final-record.XXXXXX")
      printf '%s\n' "$backup" >"$record_stage"
      if ! mv "$record_stage" "$record"; then rm -f "$record_stage"; exit 1; fi
    else rm "$record"; fi
    trap - EXIT INT TERM HUP
    echo "FCE $mode complete. Reload the panel without cache."
    exit 0;;
esac
if [ "$mode" = rollback ] || [ "$mode" = remove ]; then
  if [ -e "$lib/final.previous" ] || [ -L "$lib/final.previous" ]; then fail "Use final-revert before the earlier rollback or removal"; fi
fi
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
assert(s.version=="0.2.4" and #s.apps>0 and #s.domains>0,"Cannot read filter rules")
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
