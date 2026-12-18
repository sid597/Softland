#!/usr/bin/env bash
# Step 2, the bracket: an update under the peak that was read, and one over it.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal; N=node-1
node="$R5/box.sh on $N bin/store-node $RR/$N"; hand="$R5/hand.sh $N softland.store.node-hand"
jar="target/softland-modules.jar softland.store.module/Store"
$R5/step.sh 13-update-900m $R5/during.sh $N n9 200 $node update $jar $R5/overrides/bracket-900m.yaml
$R5/step.sh 14-update-1000m $R5/during.sh $N n10 100 $node update $jar $R5/overrides/bracket-1000m.yaml
$R5/memory.sh $N | tee $RR/logs/14-memory.log
$R5/step.sh 15-hold $hand hold
$R5/step.sh 16-stop $node stop; $R5/box.sh cut $N
