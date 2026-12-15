#!/usr/bin/env bash
# The two-node Rama cluster of the night of 16 December 2026 (N3): one
# ZooKeeper, one conductor and two supervisors, each in a container of its
# own on one Docker network. Rama 1.6.0 from a copy of the release unpacked
# under the research folder; the release is mounted read-only into every
# container, and each node has a folder of its own for its rama.yaml, its
# logs and its data.
#
#   cluster.sh up        make the network and the node folders, start the four
#   cluster.sh status    the containers, and what the conductor says
#   cluster.sh down      stop the four containers, each by its name (they remove
#                        themselves), and remove the network; the node folders stay
#   cluster.sh rama ...  run the rama CLI in the conductor's container
#
# Two supervisors is where Rama's free licence ends (LICENSE.txt, section 2:
# "clusters of at most 2 nodes each"; the conductor and ZooKeeper do not
# count, Rama's page on operating a cluster, "Adding a license").
#
# It touches no container, image, network or volume that it did not make:
# every name begins with n3-.
set -euo pipefail

ROOT=/mnt/data/projects/research/softland/path2-module/two-node
REL=$ROOT/release
NODES=$ROOT/nodes
IMAGE=n3-rama-node:1
NET=n3-rama-net
SUBNET=172.30.77.0/24
IP_ZK=172.30.77.9
IP_COND=172.30.77.10
IP_SUP1=172.30.77.11
IP_SUP2=172.30.77.12
ME="$(id -u):$(id -g)"

node_dir() { # name, the text of its rama.yaml
  mkdir -p "$NODES/$1/logs" "$NODES/$1/local" "$NODES/$1/local-zk"
  printf '%s\n' "$2" > "$NODES/$1/rama.yaml"
}

start() { # name, ip, command...
  local name=$1 ip=$2; shift 2
  docker run -d --rm --name "$name" --hostname "$name" --network "$NET" --ip "$ip" \
    --user "$ME" -e HOME=/tmp \
    -v "$REL":/opt/rama:ro \
    -v "$NODES/$name/rama.yaml":/opt/rama/rama.yaml:ro \
    -v "$NODES/$name/logs":/opt/rama/logs \
    -v "$NODES/$name/local":/data/rama \
    -v "$NODES/$name/local-zk":/opt/rama/local-zk \
    -v "$ROOT/jars":/jars:ro \
    -w /opt/rama "$IMAGE" "$@" > /dev/null
  echo "started $name at $ip"
}

case "${1:-}" in
  up)
    [ -x "$REL/rama" ] || { echo "no release at $REL" >&2; exit 1; }
    # devZookeeper keeps its data in local-zk beside the rama script; the
    # release is mounted read-only, so that folder is a mount of its own
    mkdir -p "$ROOT/jars" "$REL/local-zk"
    docker network inspect "$NET" > /dev/null 2>&1 || docker network create --subnet "$SUBNET" "$NET" > /dev/null
    # conductor.host is required in every rama.yaml, ZooKeeper's too
    common="zookeeper.servers:
  - \"$IP_ZK\"
conductor.host: \"$IP_COND\"
local.dir: \"/data/rama\""
    node_dir n3-zk "$common"
    node_dir n3-conductor "$common"
    node_dir n3-sup1 "$common
supervisor.host: \"$IP_SUP1\""
    node_dir n3-sup2 "$common
supervisor.host: \"$IP_SUP2\""
    start n3-zk "$IP_ZK" ./rama devZookeeper
    sleep 5
    start n3-conductor "$IP_COND" ./rama conductor
    sleep 10
    start n3-sup1 "$IP_SUP1" ./rama supervisor
    start n3-sup2 "$IP_SUP2" ./rama supervisor
    ;;
  status)
    docker ps -a --filter name=n3- --format '{{.ID}} {{.Names}} {{.Status}}'
    docker exec n3-conductor ./rama numSupervisors 2>&1 | tail -3 || true
    ;;
  rama)
    shift
    docker exec n3-conductor ./rama "$@"
    ;;
  down)
    for c in n3-sup1 n3-sup2 n3-conductor n3-zk; do
      if docker inspect "$c" > /dev/null 2>&1; then
        # started with --rm: a stopped container removes itself
        docker stop -t 20 "$c" > /dev/null && echo "stopped $c"
      fi
    done
    if docker network inspect "$NET" > /dev/null 2>&1; then
      docker network rm "$NET" > /dev/null && echo "removed the network $NET"
    fi
    ;;
  *)
    echo "usage: cluster.sh up|status|down|rama ..." >&2; exit 2 ;;
esac
