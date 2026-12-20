#!/usr/bin/env bash
# Whether the worker forces what it appends onto the disk before it goes on:
# Java's flight recorder counts each FileChannel.force for 15 seconds.
# forced-writes.sh <root name>. What RocksDB forces in its own code is not seen.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$here/box.sh" on "$1" bash -c '
p=$(pgrep -f -- "-Drama.home=.*[d]aemon.worker" | head -1)
jcmd $p JFR.start name=d1 settings=profile jdk.FileForce#enabled=true jdk.FileForce#threshold=0ms jdk.FileWrite#enabled=true jdk.FileWrite#threshold=0ms > /dev/null
sleep 15; jcmd $p JFR.stop name=d1 filename=/tmp/d1.jfr > /dev/null
jfr summary /tmp/d1.jfr | grep -E "FileForce|FileWrite|Duration"
jfr print --events jdk.FileForce,jdk.FileWrite /tmp/d1.jfr | grep -E "^jdk|path" | paste - - | sed -E "s/[0-9a-f-]{36}/<instance>/; s#/[0-9]+/#/<n>/#g; s/[0-9]+/N/g" | sort | uniq -c | sort -rn | head -12'
