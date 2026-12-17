#!/usr/bin/env bash
# What each process of the rehearsal's machine holds: memory.sh <root name>
# `outside in buffers` is what the JVM counts as Other: direct buffers, now and
# at their most since the worker started.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$here/box.sh" on "$1" bash -c '
for p in $(pgrep -f -- "-Drama.home="); do
  cmd=$(tr "\0" " " < /proc/$p/cmdline); name=$(grep -oE "QuorumPeerMain|daemon\.(conductor|supervisor|worker)" <<< "$cmd" | head -1)
  [[ -n "$name" ]] || continue
  rss=$(awk "/^VmRSS/ {printf \"%.0f\", \$2/1024}" /proc/$p/status)
  heap=$(jcmd $p GC.heap_info 2>/dev/null | grep -oE "used [0-9]+K" | head -1 | tr -dc 0-9)
  echo "$name pid $p: resident $rss MiB, heap in use $(( ${heap:-0} / 1024 )) MiB, started $(ps -o lstart= -p $p)"
  if [[ $name == daemon.worker ]]; then
    grep -oE -- "-XX:MaxDirectMemorySize=[^ ]+|-Xmx[^ ]+" <<< "$cmd" | tr "\n" " "
    jcmd $p VM.native_memory summary 2>/dev/null | grep -A3 -E "^- +Other" | tr -s " \n" " "; echo
  fi
done
echo "the whole machine: $(( $(cat /sys/fs/cgroup/memory.current) / 1048576 )) MiB with the page cache, $(awk "/^anon / {printf \"%.0f\", \$2/1048576}" /sys/fs/cgroup/memory.stat) MiB without; at its most $(( $(cat /sys/fs/cgroup/memory.peak) / 1048576 )) MiB"'
