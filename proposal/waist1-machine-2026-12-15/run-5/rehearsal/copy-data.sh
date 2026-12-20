#!/usr/bin/env bash
# Copies a node's whole data folder while the node runs, in one of two ways:
#   copy-data.sh live   <root name> <new folder under the rehearsal>
#   copy-data.sh frozen <root name> <new folder under the rehearsal>
# `live` is a plain copy of files that go on changing. `frozen` copies twice:
# once while the node runs, then what changed, with every Rama process and
# ZooKeeper stopped for that time (SIGSTOP), so the second pass is of one moment.
# COPY_KIB_A_SECOND holds the first pass to a speed, as a network would.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RR=/mnt/data/projects/research/softland/deploy-rehearsal
way="$1" name="$2" to="$(realpath -m "$RR/$3")"
[[ "$to" == "$RR"/?* && ! -e "$to" ]] || { echo "$to is there already or is not under $RR" >&2; exit 1; }
mkdir -p "$to"
signal() { "$here/box.sh" on "$name" bash -c "kill -$1 \$(pgrep -f -- '-Drama.home=.*(daemon|quorum)\.')"; }
t() { date +%s%N; }
# 24 is rsync's word for files that went away while it read them
copy() { rsync -a "$@" "$RR/$name/data/" "$to/data/" || [[ $? == 24 ]]; }
a=$(t); copy ${COPY_KIB_A_SECOND:+--bwlimit=$COPY_KIB_A_SECOND}; b=$(t)
echo "the copy while it runs: $(( (b - a) / 1000000 )) ms, $(du -sh "$to/data" | cut -f1)"
if [[ "$way" == frozen ]]; then
  a=$(t); signal STOP; copy --delete --checksum; signal CONT; b=$(t)
  echo "frozen for $(( (b - a) / 1000000 )) ms"
fi
