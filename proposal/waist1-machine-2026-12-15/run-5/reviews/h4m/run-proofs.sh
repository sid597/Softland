#!/bin/bash
# Every proof of the store that needs Clojure alone, one after the other.
# From the root of a clone: run-proofs.sh <a folder for the outputs>
out=${1:?a folder for the outputs}
mkdir -p "$out"
echo "commit $(git rev-parse --short HEAD)" > "$out/summary.txt"
for p in act-proof allowed-proof cover-fence-proof door-proof editions-proof intents-proof pins-proof read-path-pure-proof seam-proof stands-proof voices-proof; do
  clojure -J-Dstdout.encoding=UTF-8 -M:store -m softland.store.$p > "$out/$p.txt" 2>&1
  echo "$p exit=$?" >> "$out/summary.txt"
done
echo done >> "$out/summary.txt"
