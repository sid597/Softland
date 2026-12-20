#!/usr/bin/env bash
# The way out of an update that hangs: the depots of the stuck store, copied
# while it hung (66c), put back into a new node. Then step 6's red run on that
# node: the depots copied in the wrong order while acts arrive.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal; N=node-way-out
node="$R5/box.sh on $N bin/store-node $RR/$N"; hand="$R5/hand.sh $N softland.store.node-hand"
bin/store-node $RR/$N install $RR/zip/rama-1.6.0.zip && cp -a $RR/node-red/copies/while-stuck $RR/$N/copied-back && $R5/box.sh up $N
$R5/step.sh 70-up $node up
$R5/step.sh 70-launch $node launch target/softland-modules.jar softland.store.module/Store ops/store-worker.yaml 32 2 1
$R5/step.sh 70-put-back $R5/hand.sh $N softland.store.depots-copy put-back $RR/$N/copied-back
$R5/step.sh 70-hold $hand hold
mkdir -p $RR/$N/copies
$R5/step.sh 71-depots-copy-wrong-order $R5/during.sh $N w1 20 $hand copy-in-the-wrong-order $RR/$N/copies/wrong-order
$R5/step.sh 71-ahead-in-the-wrong-order $hand ahead $RR/$N/copies/wrong-order
$R5/step.sh 72-hold $hand hold
$R5/step.sh 73-stop $node stop; $R5/box.sh cut $N
