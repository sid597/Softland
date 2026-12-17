#!/usr/bin/env bash
# One step of the rehearsal, behind the one lock of this machine's cluster
# proofs, its output kept under the rehearsal's logs with the time it took.
#
#   step.sh <log name> <command...>
set -uo pipefail
LOCK=/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock
LOGS=/mnt/data/projects/research/softland/deploy-rehearsal/logs
name="$1"; shift
asked=$(date +%s)
exec 9>"$LOCK"; flock 9
began=$(date +%s)
{ echo "\$ $*"; "$@" 9>&-; code=$?
  echo "== exit $code, $(( $(date +%s) - began )) s, after $(( began - asked )) s for the lock, $(date -u +%H:%M:%S) UTC"; exit $code
} 2>&1 | tee "$LOGS/$name.log"
exit "${PIPESTATUS[0]}"
