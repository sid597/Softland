#!/usr/bin/env bash
# Step 6: five copies of node-2, each taken while acts arrive, then each put
# back into an empty root and held to the pure step. The red one is the copy
# of the depots in the wrong order.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal; N=node-2
node="$R5/box.sh on $N bin/store-node $RR/$N"; hand="$R5/hand.sh $N softland.store.node-hand"; copy="$R5/hand.sh $N softland.store.depots-copy"
mkdir -p $RR/copies $RR/$N/copies
$R5/step.sh 39-forced-writes $R5/during.sh $N f1 50 $R5/forced-writes.sh $N
$R5/step.sh 40-depots-copy $R5/during.sh $N b1 20 $copy copy $RR/$N/copies/depots
$R5/step.sh 41-depots-copy-what-came-since $R5/during.sh $N b2 20 $copy copy $RR/$N/copies/depots
$R5/step.sh 42-ahead $hand ahead $RR/$N/copies/depots
$R5/step.sh 43-depots-copy-wrong-order $R5/during.sh $N b3 20 $hand copy-in-the-wrong-order $RR/$N/copies/wrong-order
$R5/step.sh 44-ahead-in-the-wrong-order $hand ahead $RR/$N/copies/wrong-order
$R5/step.sh 45-live-copy $R5/during.sh $N b4 20 $R5/copy-data.sh live $N copies/live
$R5/step.sh 46-frozen-copy $R5/during.sh $N b5 20 $R5/copy-data.sh frozen $N copies/frozen
$R5/step.sh 47-hold $hand hold
$R5/step.sh 48-cold-copy $R5/during.sh $N b6 50 $node backup $RR/$N/copies/cold
$R5/step.sh 49-hold $hand hold
