#!/bin/bash
# Runs the store's proofs in a tree and prints one TSV row for each:
#   proof  passed  failed  exit  seconds
# usage: proofs.sh <tree-dir> <log-dir> [pure|all|<proof-name>...]
# "pure" is the four pure proofs; "all" adds the door's proof (Rama, ~50 s).
set -u
tree="$1"; logs="$2"; shift 2
mkdir -p "$logs"
which="${1:-pure}"
case "$which" in
  pure) set -- act-proof pure-proof read-path-pure-proof permission-proof ;;
  all)  set -- act-proof pure-proof read-path-pure-proof permission-proof door-proof ;;
esac
cd "$tree" || exit 2
for p in "$@"; do
  alias=":store"; [ "$p" = door-proof ] && alias=":store-module"
  t0=$(date +%s.%N)
  clojure -M$alias -m softland.store.$p > "$logs/$p.log" 2>&1
  code=$?
  t1=$(date +%s.%N)
  pass=$(grep -c '^PASSED' "$logs/$p.log")
  fail=$(grep -c '^FAILED' "$logs/$p.log")
  printf '%s\t%s\t%s\t%s\t%.1f\n' "$p" "$pass" "$fail" "$code" "$(echo "$t1 - $t0" | bc)"
done
