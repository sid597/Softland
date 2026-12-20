#!/usr/bin/env bash
# Runs a command and samples, twice a second, what the node holds:
#   peak.sh <root name> <command...>
# Uses exact /proc/*/cmdline argv matching (skipping shells and self) so it
# never counts its own subshell as a phantom worker (RD1 #10).
# Also samples container cgroup memory.current, anon, memory.peak, swap, and
# total open FDs across Rama + Runtime + Nginx.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
name="$1"; shift
container="${BOX_CONTAINER:-d1-$name}"
data_dir="${PEAK_DATA_DIR:-/mnt/data/projects/research/softland/deploy-rehearsal/$name/data}"
out="$(mktemp)"; flag="$(mktemp)"

sample_py='
import glob, os, sys
skip = {os.getpid(), os.getppid()}
shells = {"sh", "bash", "dash", "zsh"}
rama_all = 0; workers_rss = 0; workers_n = 0; runtime_rss = 0; total_fds = 0
for p in glob.glob("/proc/[0-9]*/cmdline"):
    pid = int(p.split("/")[2])
    if pid in skip:
        continue
    try:
        args = [a.decode("utf-8", "replace") for a in open(p, "rb").read().split(b"\x00") if a]
    except OSError:
        continue
    if not args or os.path.basename(args[0]) in shells:
        continue
    is_rama = any(a.startswith("-Drama.home=") for a in args)
    is_rt = any("softland.runtime.main" in a for a in args)
    if not (is_rama or is_rt):
        continue
    rss = 0
    try:
        for line in open(f"/proc/{pid}/status"):
            if line.startswith("VmRSS:"):
                rss = int(line.split()[1]) // 1024
                break
    except OSError:
        continue
    try:
        total_fds += len(os.listdir(f"/proc/{pid}/fd"))
    except OSError:
        pass
    if is_rama:
        rama_all += rss
        if any("daemon.worker" in a for a in args):
            workers_rss += rss
            workers_n += 1
    elif is_rt:
        runtime_rss += rss
cg_cur = cg_peak = cg_anon = cg_swap = 0
try: cg_cur = int(open("/sys/fs/cgroup/memory.current").read().strip()) // 1048576
except OSError: pass
try: cg_peak = int(open("/sys/fs/cgroup/memory.peak").read().strip()) // 1048576
except OSError: pass
try: cg_swap = int(open("/sys/fs/cgroup/memory.swap.current").read().strip()) // 1048576
except OSError: pass
try:
    for line in open("/sys/fs/cgroup/memory.stat"):
        if line.startswith("anon "):
            cg_anon = int(line.split()[1]) // 1048576
            break
except OSError: pass
print(f"{rama_all} {workers_rss} {workers_n} {runtime_rss} {cg_cur} {cg_anon} {cg_peak} {cg_swap} {total_fds}")
'

while [[ -e "$flag" ]]; do
  docker exec "$container" python3 -c "$sample_py" >> "$out" 2>/dev/null || true
  if [[ -d "$data_dir" ]]; then
    du -sm "$data_dir" 2>/dev/null | cut -f1 >> "$out.disk"
  fi
  sleep 0.5
done &
sampler=$!
"$@"; code=$?
mv "$flag" "$flag.done"; wait "$sampler"
if [[ -s "$out" ]]; then
  awk '
    {
      if ($1 > max_rama) { max_rama=$1; w_at=$2; wn_at=$3 }
      if ($2 > max_w) { max_w=$2; wn_max=$3 }
      if ($4 > max_rt) max_rt=$4
      if ($5 > max_cg) max_cg=$5
      if ($6 > max_anon) max_anon=$6
      if ($7 > max_peak) max_peak=$7
      if ($8 > max_swap) max_swap=$8
      if ($9 > max_fds) max_fds=$9
    }
    END {
      printf "at the most, resident: %d MiB in all Rama processes (%d MiB in %d workers; peak workers %d MiB in %d), runtime %d MiB\n", max_rama, w_at, wn_at, max_w, wn_max, max_rt
      printf "cgroup at the most: %d MiB current (%d MiB anon, %d MiB cgroup memory.peak, %d MiB swap), %d open FDs\n", max_cg, max_anon, max_peak, max_swap, max_fds
    }
  ' "$out"
fi
if [[ -s "$out.disk" && -d "$data_dir" ]]; then
  echo "on disk at the most: $(sort -n "$out.disk" | tail -1) MiB; now $(tail -1 "$out.disk") MiB, of which $(du -sm --apparent-size "$data_dir" | cut -f1) MiB are written and the rest is reserved"
fi
exit $code
