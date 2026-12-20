#!/usr/bin/env bash
# Step 2, red again: a store launched at Rama's default memory whose worker
# ends once, and the way out of it; then an update with 700 MB. That update hung
# until the machine was cut, 25 minutes on, so this sequence was ended there.
# What was left of it ran as 7-way-out.sh.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal; N=node-red
node="$R5/box.sh on $N bin/store-node $RR/$N"; hand="$R5/hand.sh $N softland.store.node-hand"
store=softland.store.module/Store
bin/store-node $RR/$N install $RR/zip/rama-1.6.0.zip && $R5/box.sh up $N
$R5/step.sh 60-up $node up
$R5/step.sh 61-launch-default $R5/box.sh on $N env STORE_NODE_ALLOW_RAMAS_DEFAULT_MEMORY=1 bin/store-node $RR/$N launch target/softland-modules.jar $store $R5/overrides/ramas-default.yaml 32 2 1
$R5/step.sh 62-first-acts $hand first-acts && $R5/step.sh 63-acts $hand acts a 4000
$R5/step.sh 64-kill-worker-at-the-default timeout 420 $R5/during.sh $N r1 200 bash -c "$R5/kill-worker.sh $N; sleep 75; $R5/box.sh on $N $RR/$N/release/rama changeConfigOverrides $store ops/store-worker.yaml; sleep 45"
$R5/memory.sh $N | tee $RR/logs/64-memory.log
grep -h -E 'Cannot reserve' $RR/$N/release/logs/worker-*.log | sort | uniq -c | sort -rn | head -3 | tee $RR/logs/64-evidence.log
$R5/step.sh 65-hold $hand hold
$R5/step.sh 66-update-700m $R5/during.sh $N n700 200 $node update target/softland-modules.jar $store $R5/overrides/bracket-700m.yaml
$R5/box.sh cut $N
