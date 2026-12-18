#!/usr/bin/env bash
# Puts a copy of a node's data folder into an empty root, starts a machine on
# it, and waits until the store answers: restore.sh <folder of the copy> <new root name>
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; tree=/mnt/data/projects/Softland-path2-deploy
RR=/mnt/data/projects/research/softland/deploy-rehearsal
from="$RR/$1/data" name="$2"
"$tree/bin/store-node" "$RR/$name" install "$RR/zip/rama-1.6.0.zip"
began=$(date +%s)
cp -a "$from/." "$RR/$name/data/"; echo "copied back in $(( $(date +%s) - began )) s"
"$here/box.sh" up "$name" > /dev/null
"$here/box.sh" on "$name" bin/store-node "$RR/$name" up
"$here/hand.sh" "$name" softland.store.node-hand answers
echo "restored: the store answers $(( $(date +%s) - began )) s after the copy back began"
