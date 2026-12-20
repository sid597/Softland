#!/usr/bin/env bash
# Step 6, the second half: each copy of node-2 put back into an empty root on
# a machine of its own, held to the pure step, given more acts, held again.
# One machine at a time. The slow live copy was not put back: the quick one had
# not started, and its root was closed to this step by hand.
R5="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; RR=/mnt/data/projects/research/softland/deploy-rehearsal
jar=target/softland-modules.jar; store=softland.store.module/Store; value=ops/store-worker.yaml
held() { # root name, number of the log
  local hand="$R5/hand.sh $1 softland.store.node-hand"
  $R5/step.sh $2-$1-hold $hand hold && $R5/step.sh $2-$1-acts $hand acts "after-$1" 2000 && $R5/step.sh $2-$1-hold-again $hand hold
}
away() { $R5/step.sh $2-$1-stop $R5/box.sh on $1 env STORE_NODE_STOP_WAIT_SECS=180 bin/store-node $RR/$1 stop; $R5/box.sh cut $1; sleep 2; }
"$R5/4b.sh"
away node-2 50
$R5/step.sh 51-node-cold-restore $R5/restore.sh node-2/copies/cold node-cold && held node-cold 51; away node-cold 51
$R5/step.sh 52-node-frozen-restore $R5/restore.sh copies/frozen node-frozen && held node-frozen 52; away node-frozen 52
$R5/step.sh 53-node-live-restore $R5/restore.sh copies/live node-live && held node-live 53; away node-live 53
$R5/step.sh 56-node-live-slow-restore $R5/restore.sh copies/live-slow node-live-slow && held node-live-slow 56; away node-live-slow 56
put_back() { # root name, number of the log, tasks
  bin/store-node $RR/$1 install $RR/zip/rama-1.6.0.zip && cp -a $RR/node-2/copies/depots $RR/$1/copied-back && $R5/box.sh up $1
  $R5/step.sh $2-$1-up $R5/box.sh on $1 bin/store-node $RR/$1 up
  $R5/step.sh $2-$1-launch $R5/box.sh on $1 bin/store-node $RR/$1 launch $jar $store $value $3 2 1
  $R5/step.sh $2-$1-put-back $R5/hand.sh $1 softland.store.depots-copy put-back $RR/$1/copied-back && held $1 $2; away $1 $2
}
put_back node-depots 54 32
put_back node-depots-on-16-tasks 55 16
