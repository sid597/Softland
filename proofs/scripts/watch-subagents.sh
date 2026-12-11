#!/bin/bash
# Wake an orchestrating session when a background subagent has gone silent.
#
# A subagent can stop writing without ending (a lost login, a command that
# waits for an approval). Its transcript is a file whose time of last change
# says whether it is still at work. Run this in the background from the
# orchestrating session; when it exits, the session is woken.
#
#   scripts/watch-subagents.sh <subagents-dir> <markers-dir> name:agent-id:seconds ...
#
#   <subagents-dir>  ~/.claude/projects/<project>/<session-id>/subagents
#   <markers-dir>    any folder; `touch <markers-dir>/done-<name>` when the
#                    subagent has reported, so that it is no longer watched
#   name:id:seconds  a name of your own, the agent's id, and how long its
#                    transcript may stand still (a Fable subagent at max
#                    thinks for a long time between writes: allow 45 minutes)
#
# It exits with a line "STILL: <name> ..." when one has stood still too long,
# or "all done" when every marker is there. It prints a line every ten
# minutes, since the harness takes a silent background command for hung.
# It reads only the times of the transcripts, never the transcripts.
D=$1; M=$2; shift 2
n=0
while true; do
  alldone=1
  line=""
  for spec in "$@"; do
    name=${spec%%:*}; rest=${spec#*:}; id=${rest%%:*}; lim=${rest#*:}
    [ -e "$M/done-$name" ] && continue
    alldone=0
    f="$D/agent-$id.jsonl"
    now=$(date +%s); mt=$(stat -c %Y "$f" 2>/dev/null || echo $now)
    age=$((now-mt))
    line="$line $name:${age}s"
    if [ $age -gt $lim ]; then echo "STILL: $name has not written for $((age/60)) min (limit $((lim/60)))"; exit 0; fi
  done
  [ $alldone = 1 ] && { echo "all done"; exit 0; }
  n=$((n+1))
  [ $((n % 10)) = 0 ] && echo "$(date +%H:%M) watching:$line"
  sleep 60
done
