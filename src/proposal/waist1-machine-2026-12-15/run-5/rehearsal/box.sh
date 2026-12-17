#!/usr/bin/env bash
# The rehearsal's machine: one container that stands for the one machine of
# the deploy. It has no network but its own loopback, 12 GiB of memory, and of
# this machine's disk only one root under the rehearsal's folder, to write,
# and the worktree and the Maven jars, to read. So nothing in it can reach
# /mnt/data/rama, a port of this machine, or another program.
#
#   box.sh up <root name>              start the machine (nothing runs on it yet)
#   box.sh on <root name> <command...>   run a command on it
#   box.sh cut <root name>             cut its power: every process ends at once
#
# `cut` is also how a machine is put away after `store-node stop`.
set -euo pipefail
RR=/mnt/data/projects/research/softland/deploy-rehearsal
TREE=/mnt/data/projects/Softland-path2-deploy
IMAGE=n3-rama-node:1
command="$1"; name="$2"; shift 2
root="$(realpath -m "$RR/$name")"
[[ "$root" == "$RR"/?* ]] || { echo "$root is not under $RR" >&2; exit 1; }
case "$command" in
  up)
    echo "the rehearsal's root: $root"
    [[ -d "$root" ]] || { echo "no such root" >&2; exit 1; }
    docker run -d --rm --init --name "d1-$name" --hostname softland-node --add-host softland-node:127.0.0.1 --network none \
      --memory 12g --memory-swap 12g --user "$(id -u):$(id -g)" -e HOME=/tmp \
      -v "$root:$root" -v "$TREE:$TREE:ro" -v "$HOME/.m2/repository:$HOME/.m2/repository:ro" \
      -w "$TREE" "$IMAGE" sleep infinity ;;
  on) docker exec -w "$TREE" "d1-$name" "$@" ;;
  cut) docker kill "d1-$name" ;;
  *) echo "box.sh up|on|cut <root name>" >&2; exit 2 ;;
esac
