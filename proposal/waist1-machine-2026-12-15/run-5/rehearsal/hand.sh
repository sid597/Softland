#!/usr/bin/env bash
# Runs a Clojure namespace of the store on the rehearsal's machine, as a
# client of its cluster: hand.sh <root name> <namespace> <arguments...>
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tree=/mnt/data/projects/Softland-path2-deploy
classpath="$(cd "$tree" && clojure -Spath -M:store-module)"
name="$1"; shift
exec "$here/box.sh" on "$name" java "-Dlog4j.configurationFile=file:$here/quiet-log4j2.properties" -Xss16m -Xmx2g -XX:-OmitStackTraceInFastThrow -cp "$classpath" clojure.main -m "$@"
