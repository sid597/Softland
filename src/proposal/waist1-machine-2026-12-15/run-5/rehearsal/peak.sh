#!/usr/bin/env bash
# Runs a command and samples, twice a second, what the workers hold:
# peak.sh <root name> <command...>. At its end: the most resident memory of
# all processes of the machine together and of the workers together, with how
# many workers there were then; and the same of the data folder's disk.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
name="$1"; shift
out="$(mktemp)"; flag="$(mktemp)"
while [[ -e "$flag" ]]; do
  "$here/box.sh" on "$name" bash -c '
    all=0; w=0; n=0
    for p in $(pgrep -f -- "-Drama.home="); do
      r=$(awk "/^VmRSS/ {print int(\$2/1024)}" /proc/$p/status 2>/dev/null); all=$((all + ${r:-0}))
      tr "\0" " " < /proc/$p/cmdline 2>/dev/null | grep -q "daemon.worker" && { w=$((w + ${r:-0})); n=$((n + 1)); }
    done; echo "$all $w $n"' >> "$out" 2>/dev/null
  du -sm "/mnt/data/projects/research/softland/deploy-rehearsal/$name/data" 2>/dev/null | cut -f1 >> "$out.disk"
  sleep 0.5
done &
sampler=$!
"$@"; code=$?
mv "$flag" "$flag.done"; wait "$sampler"
sort -n "$out" | tail -1 | awk '{print "at the most, resident: " $1 " MiB in all Rama processes, " $2 " MiB of it in " $3 " workers"}'
echo "on disk at the most: $(sort -n "$out.disk" | tail -1) MiB; now $(tail -1 "$out.disk") MiB, of which $(du -sm --apparent-size "/mnt/data/projects/research/softland/deploy-rehearsal/$name/data" | cut -f1) MiB are written and the rest is reserved"
exit $code
