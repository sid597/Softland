#!/usr/bin/env bash
# The trial's one way to run a task's check, for both agents.
#   usage: run-check.sh <S|F> <1|2|3> <tree> [quick]
# full (the default): the task's whole check, with the store's four pure
#   proofs. Only one full check runs at a time in the whole trial (a lock):
#   each proof is a JVM, and the machine's memory is tight tonight.
# quick: the same check without the proofs, in seconds. It never prints
#   DONE (the proofs were not run); it shows the check's other reasons.
# Each call appends one line to the trial's check log: agent, task, kind,
# asked, started, ended (seconds since 1970), exit code.
set -u
agent="${1:?S or F}"; n="${2:?1, 2 or 3}"; tree="${3:?the folder of the tree}"; kind="${4:-full}"
here="$(cd "$(dirname "$0")" && pwd)"
x=/tmp/claude-0/s/224808294213/scratchpad/trial
asked=$(date -u +%s)
if [ "$kind" = quick ]; then
  started=$asked
  CHECK_NO_PROOFS=1 bash "$here/check-t$n.sh" "$tree"; code=$?
else
  exec 9>"$x/check.lock"; flock 9
  started=$(date -u +%s)
  bash "$here/check-t$n.sh" "$tree"; code=$?
  flock -u 9
fi
ended=$(date -u +%s)
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$agent" "$n" "$kind" "$asked" "$started" "$ended" "$code" >> "$x/check-log.tsv"
exit $code
