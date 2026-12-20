#!/usr/bin/env bash
# Step 2, after the red run: what the store takes outside the heap, read with
# room to spare. An update out of the default, an update from there, a worker
# that is killed, each while acts arrive and each held to the pure step.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal; N=node-1
node="$R5/box.sh on $N bin/store-node $RR/$N"; hand="$R5/hand.sh $N softland.store.node-hand"
jar="target/softland-modules.jar softland.store.module/Store"; room=$R5/overrides/measure-2000m.yaml
$R5/step.sh 08-update-2000m $R5/during.sh $N m1 100 $node update $jar $room
$R5/memory.sh $N | tee $RR/logs/08-memory.log
$R5/step.sh 09-update-again-2000m $R5/peak.sh $N $R5/during.sh $N m2 100 $node update $jar $room
$R5/memory.sh $N | tee $RR/logs/09-memory.log
$R5/step.sh 10-hold $hand hold
$R5/step.sh 11-kill-worker $R5/during.sh $N m3 100 $R5/kill-worker.sh $N
$R5/memory.sh $N | tee $RR/logs/11-memory.log
$R5/step.sh 12-hold $hand hold
