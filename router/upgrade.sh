# Sourced after the platform checks and exclusive lock in router.sh.
absent(){ for path do
  if [ -e "$path" ] || [ -L "$path" ]; then fail "Conflict: $path"; fi
done; }
# One atomic rename per existing file. Never follow a changed destination.
replace(){
  matches "$2" "$3"
  d=$(mktemp -d "${2%/*}/.fce.XXXXXX")
  cp -p "$2" "$d/new"
  cat "$1" >"$d/new"
  matches "$d/new" "$(hash "$1")"
  matches "$2" "$3"
  mv "$d/new" "$2"
  rmdir "$d"
}
pin(){ awk -v v="$old" -v k="$1" '$1==v && $2==k {print $3}' sources.sha; }
layout(){
  case "$old" in
    022) original=/root/flint4-fce-0.1.0/original;;
    023) original=$lib/original;;
    *) fail "Unsupported source";;
  esac
  osvc=/etc/init.d/fce$old
  olib=/usr/lib/fce$old
  oapi=/usr/lib/oui-httpd/rpc/fcelive$old
  ojs=/www/js/fce-$old.js
  oram=/tmp/fce$old
  build_page "$original"
  sed "s|/js/fce-023.js|/js/fce-$old.js|" updated >before.html
  sed 's/fce023/fce020/g' observe.sh >legacy.sh
}
source_files(){
  private "$olib"
  matches "$osvc" "$(pin service)"
  matches "$oapi" "$(pin live)"
  for part in $parts; do matches "$olib/$part" "$(pin "$part")"; done
  matches "$ojs" "$(pin fce.js)"
  matches "$home" "$(hash before.html)"
  matches "$olib/active.sha" "$(hash old.list)"
  sha256sum -c "$olib/active.sha"
}
old_list(){
  # Reconstruct the exact original path order, including v0.2.2's shared RPC omission.
  set -- "$home" "$osvc" "$oapi"
  if [ "$old" = 023 ]; then set -- "$@" "$rpc"; fi
  sha256sum "$@" "$ojs" "$olib/core.lua" "$olib/dns.lua" "$olib/observe.sh" "$olib/tick.sh" "$olib/watch.sh" >old.list
}
verify_backup(){
  private "$save"
  for name in info original page active.sha fce fce.js service live $parts checks; do
    [ -f "$save/$name" ] && [ ! -L "$save/$name" ] || fail "Invalid backup: $name"
  done
  (cd "$save"; expected=$(sha256sum info original page active.sha fce fce.js service live $parts); [ "$expected" = "$(cat checks)" ] || fail "Backup checksum mismatch")
  read -r old running enabled period <"$save/info"
  case "$running:$enabled" in 0:0|1:0|1:1|0:1) ;; *) fail "Bad state";; esac
  case "$period" in 5|15|30|60) ;; *) fail "Bad retention";; esac
  layout
  matches "$save/original" "$stock"
  if [ "$old" = 022 ]; then
    private "$olib"
    matches "$osvc" "$(pin service)"
  fi
  matches "$save/page" "$(hash before.html)"
  for name in fce fce.js service live $parts; do matches "$save/$name" "$(pin "$name")"; done
}
restore_file(){
  if [ "$(hash "$2")" != "$(hash "$1")" ]; then replace "$1" "$2" "$3"; fi
}
restore(){
  trap - EXIT INT TERM HUP
  echo "Restoring from $save"
  verify_backup
  if [ "$old" = 023 ]; then
    restore_file "$save/fce.js" "$js" "$(hash fce.js)"
    restore_file "$save/fce" "$rpc" "$(hash fce)"
    restore_file "$save/observe.sh" "$lib/observe.sh" "$(hash observe.sh)"
    restore_file "$save/active.sha" "$lib/active.sha" "$(hash next.list)"
    rm -f "$lib/previous"
  else
    if [ "$started" = 1 ]; then stop_monitor; fi
    restore_file "$save/page" "$home" "$(hash updated)"
    restore_file "$save/fce" "$rpc" "$(hash fce)"
    if [ "$created" = 1 ]; then
      rm -f "$lib/previous"
      # The shared RPC belongs to the old installation.
      cleanup keep-rpc
    fi
    if [ "$running" = 1 ]; then
      if ! "$osvc" running >/dev/null 2>&1; then
        if [ ! -d "$oram" ]; then mkdir -m 700 "$oram"; fi
        private "$oram"
        printf '%s\n' "$period" >"$oram/minutes"
        "$osvc" start 9>&-
        sleep 5
      fi
      "$osvc" running >/dev/null
      sh legacy.sh verify
    fi
    if [ "$enabled" = 1 ]; then "$osvc" enable; "$osvc" enabled; fi
  fi
  old_list
  source_files
  matches "$rpc" "$(pin fce)"
  echo "Previous version restored. Reload the panel."
}
if [ "$mode" = rollback ]; then
  private "$lib"
  [ -f "$lib/previous" ] && [ ! -L "$lib/previous" ] || fail "No migration record"
  save=$(cat "$lib/previous")
  case "$save" in /root/fce-upgrade.??????) ;; *) fail "Invalid backup path";; esac
  case "${save##*.}" in *[!A-Za-z0-9]*) fail "Invalid backup name";; esac
  verify_backup
  matches "$home" "$(hash updated)"
  matches "$lib/original" "$stock"
  matches "$svc" "$(hash service)"
  matches "$rpc" "$(hash fce)"
  matches "$api" "$(hash live)"
  matches "$js" "$(hash fce.js)"
  for part in $parts; do matches "$lib/$part" "$(hash "$part")"; done
  sha256sum "$home" "$svc" "$api" "$rpc" "$js" "$lib/core.lua" "$lib/dns.lua" "$lib/observe.sh" "$lib/tick.sh" "$lib/watch.sh" >next.list
  matches "$lib/active.sha" "$(hash next.list)"
  if [ "$old" = 022 ]; then
    private "$olib"
    if [ -L "$oram" ] || [ -L "$oram/minutes" ]; then fail "Unsafe legacy runtime"; fi
    matches "$osvc" "$(pin service)"
    matches "$oapi" "$(pin live)"
    matches "$ojs" "$(pin fce.js)"
    for part in $parts; do matches "$olib/$part" "$(pin "$part")"; done
    matches "$olib/active.sha" "$(hash "$save/active.sha")"
    if "$osvc" running >/dev/null 2>&1 || "$osvc" enabled; then fail "Legacy service active"; fi
    if [ -d "$oram" ]; then private "$oram"; fi
    if "$svc" running >/dev/null 2>&1; then sh observe.sh verify; else sh observe.sh check; fi
  fi
  created=1 started=1
  restore
  exit 0
fi
old=022
if [ -e "$lib" ] || [ -L "$lib" ]; then old=023; fi
layout
absent "$lib/previous" "$js.gz" "$rpc.so" "$api.so"
if [ "$old" = 022 ]; then
  absent "$js" "$svc" "$api" "$ram" "$lib" /etc/rc.d/*fce023
  nft list sets inet >sets
  if grep -q 'set fce023_' sets; then fail "New observer already present"; fi
fi
matches "$rpc" "$(pin fce)"
private "$olib"
old_list
source_files
running=0 enabled=0 period=5
if "$osvc" enabled; then enabled=1; fi
if "$osvc" running >/dev/null 2>&1; then
  running=1
  private "$oram"
  absent "$oram/minutes.tmp"
  [ ! -L "$oram/minutes" ] || fail "Unsafe retention file"
  if [ -f "$oram/minutes" ]; then period=$(cat "$oram/minutes"); fi
  case "$period" in 5|15|30|60) ;; *) fail "Unknown retention";; esac
  if [ "$old" = 022 ]; then sh legacy.sh verify; else sh observe.sh verify; fi
else
  absent "$oram"
  sh observe.sh check
  if [ "$old" = 022 ]; then sh legacy.sh check; fi
fi
preflight migration
echo "Source $old, monitoring $running, autostart $enabled, retention $period min"
if [ "$mode" = upgrade-check ]; then echo "Upgrade checks passed. No changes."; exit 0; fi
save=$(mktemp -d /root/fce-upgrade.XXXXXX)
printf '%s %s %s %s\n' "$old" "$running" "$enabled" "$period" >"$save/info"
cp -p "$home" "$save/page"
cp -p "$original" "$save/original"
cp -p "$osvc" "$save/service"
cp -p "$oapi" "$save/live"
cp -p "$rpc" "$save/fce"
cp -p "$ojs" "$save/fce.js"
cp -p "$olib/active.sha" "$save/active.sha"
for part in $parts; do cp -p "$olib/$part" "$save/$part"; done
(cd "$save"; sha256sum info original page active.sha fce fce.js service live $parts >checks)
verify_backup
matches "$save/active.sha" "$(hash old.list)"
source_files
echo "Verified backup $save"
created=0 started=0
if [ "$old" = 023 ]; then
  # Update the UI, snapshot RPC and watcher recovery logic from RC2.
  sed -e "s/^$(pin fce) /$(hash fce) /" -e "s/^$(pin fce.js) /$(hash fce.js) /" -e "s/^$(pin observe.sh) /$(hash observe.sh) /" old.list >next.list
fi
trap 'restore; exit 1' EXIT
trap 'exit 1' INT TERM HUP
if [ "$old" = 022 ]; then
  if [ "$enabled" = 1 ]; then
    "$osvc" disable
    if "$osvc" enabled; then fail "Legacy autostart still enabled"; fi
  fi
  if [ "$running" = 1 ]; then
    "$osvc" stop
    sleep 2
    if "$osvc" running >/dev/null 2>&1; then fail "Old service still running"; fi
    exec 7>"$oram/watch.lock"
    flock -n 7 || fail "Legacy watcher still active"
    exec 7>&-
    sh legacy.sh stop
  fi
  sh observe.sh check
  mkdir -m 700 "$lib"
  created=1
  install_files "$save/original" "$(hash before.html)" migration
  if [ "$running" = 1 ]; then
    mkdir -m 700 "$ram"
    printf '%s\n' "$period" >"$ram/minutes"
    started=1
    launch
  fi
  if [ "$enabled" = 1 ]; then started=1; "$svc" enable; "$svc" enabled; fi
else
  replace fce.js "$js" "$(pin fce.js)"
  replace fce "$rpc" "$(pin fce)"
  replace observe.sh "$lib/observe.sh" "$(pin observe.sh)"
  replace next.list "$lib/active.sha" "$(hash old.list)"
fi
sha256sum -c "$lib/active.sha"
printf '%s\n' "$save" >"$lib/previous"
[ "$(cat "$lib/previous")" = "$save" ]
trap - EXIT INT TERM HUP
echo "Upgrade complete. Reload the panel. Use rollback to revert."
