#!/usr/bin/env bash
# The depots' copies of 4-backups.sh, run again after the copy's first error.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal; N=node-2
node="$R5/box.sh on $N bin/store-node $RR/$N"; hand="$R5/hand.sh $N softland.store.node-hand"; copy="$R5/hand.sh $N softland.store.depots-copy"
mkdir -p $RR/copies $RR/$N/copies
$R5/step.sh 40-depots-copy $R5/during.sh $N c1 20 $copy copy $RR/$N/copies/depots
$R5/step.sh 41-depots-copy-what-came-since $R5/during.sh $N c2 20 $copy copy $RR/$N/copies/depots
$R5/step.sh 42-ahead $hand ahead $RR/$N/copies/depots
$R5/step.sh 43-depots-copy-wrong-order $R5/during.sh $N c3 20 $hand copy-in-the-wrong-order $RR/$N/copies/wrong-order
$R5/step.sh 44-ahead-in-the-wrong-order $hand ahead $RR/$N/copies/wrong-order
COPY_KIB_A_SECOND=20000 $R5/step.sh 45b-live-copy-as-slow-as-a-network $R5/during.sh $N c4 20 $R5/copy-data.sh live $N copies/live-slow
