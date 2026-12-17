#!/usr/bin/env bash
# Runs a command while acts arrive: during.sh <root name> <label> <pause ms> <command...>
# The sender starts first and goes on a while after the command's end.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$1" label="$2" pause="$3"; shift 3
stop="/mnt/data/projects/research/softland/deploy-rehearsal/$root/stop-$label"
[[ ! -e "$stop" ]] || { echo "the label $label was used on $root before" >&2; exit 2; }
out="$(mktemp)"
"$here/hand.sh" "$root" softland.store.node-hand traffic "$label" "$stop" "$pause" > "$out" 2>&1 &
sender=$!
sleep 20
echo "-- $(date -u +%H:%M:%S) begins: $*"
"$@"; code=$?
echo "-- $(date -u +%H:%M:%S) ended with $code"
sleep 10
touch "$stop"
wait "$sender"; echo "the sender ended with $?:"; cat "$out"
exit $code
