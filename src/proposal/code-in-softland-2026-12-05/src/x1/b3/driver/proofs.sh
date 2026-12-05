#!/bin/bash
# one pure-proof per tree, in order; TSV: tree passed failed exit seconds
cd /tmp/claude-0/s/224808294213/scratchpad/b3/trees
mkdir -p ../proof-logs
for t in base-only case-*; do
  [ -f "$t/deps.edn" ] || continue
  t0=$(date +%s)
  (cd "$t" && clojure -J-Xmx1g -M:store -m softland.store.pure-proof > ../../proof-logs/$t.log 2>&1)
  code=$?
  printf '%s\t%s\t%s\t%s\t%s\n' "$t" "$(grep -c '^PASSED' ../proof-logs/$t.log)" "$(grep -c '^FAILED' ../proof-logs/$t.log)" "$code" "$(( $(date +%s) - t0 ))"
done
