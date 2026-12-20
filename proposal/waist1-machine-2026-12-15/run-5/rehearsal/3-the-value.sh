#!/usr/bin/env bash
# Steps 2 to 5 on a fresh node with the value that the deploy uses
# (ops/store-worker.yaml): a launch, an update and a killed worker while acts
# arrive, each held to the pure step; then a second run beside the store.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal; N=node-2
node="$R5/box.sh on $N bin/store-node $RR/$N"; hand="$R5/hand.sh $N softland.store.node-hand"
jar=target/softland-modules.jar; store=softland.store.module/Store; again=softland.store.second-run/SecondRun; value=ops/store-worker.yaml
said() { $R5/memory.sh $N | tee $RR/logs/$1.log; }
bin/store-node $RR/$N install $RR/zip/rama-1.6.0.zip && $R5/box.sh up $N
$R5/step.sh 20-up $node up &&
$R5/step.sh 21-launch $node launch $jar $store $value 32 2 1 && $R5/step.sh 22-first-acts $hand first-acts && $R5/step.sh 23-acts $hand acts a 4000 || exit 1
said 23-memory
$R5/step.sh 24-update $R5/peak.sh $N $R5/during.sh $N u1 50 $node update $jar $store $value
said 24-memory
$R5/step.sh 25-hold $hand hold
$R5/step.sh 26-kill-worker $R5/during.sh $N k1 50 $R5/kill-worker.sh $N
$R5/step.sh 27-hold $hand hold
$R5/step.sh 28-second-run $R5/peak.sh $N $R5/during.sh $N s1 100 $node launch $jar $again $value 32 2 1
$R5/step.sh 29-hold-second-run $hand hold $again
said 29-memory
$R5/step.sh 30-update-beside $R5/peak.sh $N $node update $jar $store $value
$R5/step.sh 31-hold $hand hold
$R5/step.sh 32-destroy-second-run $node destroy $again
