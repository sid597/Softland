#!/usr/bin/env zsh
# Runs the probes named on the command line, one after the other, each behind
# the one cluster lock. The whole stdout of a run goes to the logs folder;
# the probe's own lines go to <name>.log there.
#
#   ./run.sh p1 p2 p3
#   ./run.sh "p4 32 2 1 7 t032-13tables"
#
# The shell is zsh: a probe with arguments is one quoted word, split here.
set -u
here=${0:A:h}
lock=/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock
logs=/mnt/data/projects/research/softland/path2-module/logs
mkdir -p $logs
cd $here
for run in "$@"; do
  words=(${=run})
  alias=$words[1]
  rest=(${words[2,-1]})
  name=$alias
  if (( ${#rest} )); then
    name="$alias-${rest[-1]}"
    [[ ${rest[-1]} == quiet ]] && name="$alias-${rest[-2]}"
  fi
  print "== $run: start $(date +%H:%M:%S)"
  flock $lock clojure -M:$alias $rest > $logs/$name-stdout.txt 2>&1
  print "== $run: exit $? at $(date +%H:%M:%S)"
done
