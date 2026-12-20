#!/usr/bin/env bash
# Step 2, red: launch at Rama's default memory, acts, and one update while
# acts arrive.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal; N=node-1
export_default="env STORE_NODE_ALLOW_RAMAS_DEFAULT_MEMORY=1"
node="$R5/box.sh on $N bin/store-node $RR/$N"; red="$R5/box.sh on $N $export_default bin/store-node $RR/$N"
hand="$R5/hand.sh $N softland.store.node-hand"
$R5/step.sh 01-up $node up &&
$R5/step.sh 02-launch-default $red launch target/softland-modules.jar softland.store.module/Store $R5/overrides/ramas-default.yaml 32 2 1
$R5/memory.sh $N | tee $RR/logs/02-memory.log
$R5/step.sh 03-first-acts $hand first-acts && $R5/step.sh 04-acts $hand acts a 4000 && $R5/step.sh 05-hold $hand hold
$R5/memory.sh $N | tee $RR/logs/05-memory.log
$R5/step.sh 06-update-default $R5/during.sh $N red 200 $red update target/softland-modules.jar softland.store.module/Store $R5/overrides/ramas-default.yaml
$R5/memory.sh $N | tee $RR/logs/06-memory.log
$R5/step.sh 07-hold $hand hold
