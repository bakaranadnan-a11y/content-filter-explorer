#!/bin/sh
set -eu
sample(){
  awk '/^cpu /{for(i=2;i<=9;i++) t+=$i; printf "cpu %.0f %.0f\n",t,$5+$6}' /proc/stat
  for f in /proc/[0-9]*/cmdline; do
    [ -r "$f" ] || continue
    base=${f%/cmdline}
    read -r name <"$base/comm" || continue
    case "$name" in lua*|sh|ash) ;; *) continue;; esac
    tr "\000" " " <"$f" | grep -qE '/usr/lib/fce023/(watch.sh|dns.lua)' 2>/dev/null || continue
    rss=$(awk '/^VmRSS:/ {print $2}' "$base/status" 2>/dev/null) || continue
    awk -v mem="${rss:-0}" '{print $1,$14+$15+$16+$17,mem}' "$base/stat" 2>/dev/null || true
  done
}
echo '5-second sample, CPU as a share of all cores'
sample >one
sleep 5
sample >two
awk 'NR==FNR{v[$1]=$2;old[$1]=$3;next}
 $1=="cpu"{d=$2-v[$1]; if(d<=0)exit 1; printf "System busy %.2f %%\n",100*(1-($3-old[$1])/d);next}
 ($1 in v){n++;printf "Explorer PID %s · CPU %.3f %% · RSS %.2f MiB\n",$1,100*($2-v[$1])/d,$3/1024}
 END {if(!n)print "No continuous Explorer process measured"}' one two
awk '/MemAvailable:/{printf "Available RAM %.0f MiB\n",$2/1024}' /proc/meminfo
for dir in /tmp/fce023; do if [ -d "$dir" ]; then du -sk "$dir"; fi; done
