#!/usr/bin/env bash
# Ends every worker of the rehearsal's machine at once (SIGKILL), and waits
# until as many run again: kill-worker.sh <root name>
# ([d] keeps the pattern from finding the shell that holds it.)
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$here/box.sh" on "$1" bash -c '
was=$(pgrep -f -- "-Drama.home=.*[d]aemon.worker"); echo "killed: $(tr "\n" " " <<< "$was")"; kill -9 $was
until [[ $(pgrep -f -- "-Drama.home=.*[d]aemon.worker" | grep -vxF "$was" | wc -l) -ge $(wc -l <<< "$was") ]]; do sleep 0.2; done
echo "$(date -u +%H:%M:%S) running again: $(pgrep -f -- "-Drama.home=.*[d]aemon.worker" | tr "\n" " ")"'
