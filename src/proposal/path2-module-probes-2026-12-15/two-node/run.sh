#!/usr/bin/env zsh
# Runs the two-node probes named on the command line, one after the other,
# each behind the one cluster lock for its whole length (launch to destroy).
# The whole stdout of a run goes to the logs folder as n3-<label>-stdout.txt;
# the probe's own lines go to n3-<label>.log there.
#
#   ./run.sh "measure 32 2 1 7 t032-13tables full"
#   ./run.sh "measure 32 2 1 0 q032-6tables quiet"
#   ./run.sh "measure 64 2 1 7 t064-13tables-2g full direct2g"
#   ./run.sh "q11 16 pause-3s" "load 32 one-thread"
#
# The cluster must be up: ./cluster.sh up. The module's jar is built here
# from src/twonode/module.clj: Rama's release brings Clojure, and the module
# needs nothing else.
#
# The shell is zsh: a probe with arguments is one quoted word, split here.
set -u
here=${0:A:h}
lock=/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock
logs=/mnt/data/projects/research/softland/path2-module/logs
root=/mnt/data/projects/research/softland/path2-module/two-node
mkdir -p $logs $root/jars
cd $here
jar cf $root/jars/twonode.jar -C src twonode/module.clj || exit 1
cp overrides/*.yaml $root/jars/ || exit 1
for run in "$@"; do
  words=(${=run})
  alias=$words[1]
  rest=(${words[2,-1]})
  # the label is the word before the mode (full or quiet), or the last word
  label=${rest[-1]}
  for k in {1..${#rest}}; do
    [[ ${rest[$k]} == quiet || ${rest[$k]} == full ]] && label=${rest[$((k-1))]}
  done
  print "== $run: waiting for the lock $(date +%H:%M:%S)"
  flock $lock zsh -c 'print "== lock held $(date +%H:%M:%S)"; exec clojure -M:'$alias' "$@"' -- $rest > $logs/n3-$label-stdout.txt 2>&1
  print "== $run: exit $? at $(date +%H:%M:%S)"
done
