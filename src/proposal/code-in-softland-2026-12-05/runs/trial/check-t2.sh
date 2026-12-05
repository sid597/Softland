#!/usr/bin/env bash
# Task 2, the command: DONE or NOT DONE with reasons.  usage: check-t2.sh <tree>
# Runs the tree's own command line against the runtime on port 8900, in a
# folder signed in as an agent (CHECK_HOME, made once by builder 5 with
# `bin/x1s bench-signin-home`).
set -u
tree="$(cd "${1:?usage: check-t2.sh <tree>}" && pwd)" || exit 2
. "$(dirname "$0")/proofs-of.sh"
home="${CHECK_HOME:-/tmp/claude-0/s/224808294213/scratchpad/trial/s/check-home}"
s=/tmp/claude-0/s/224808294213/scratchpad/trial/s
reasons=""
echo "check-t2 on $tree (signed-in folder $home)"
[ -f "$home/sign-in.edn" ] || reasons="${reasons}the signed-in folder $home has no sign-in.edn
"

cl() { (cd "$tree" && SOFTLAND_HOME="$home" clojure -M:command -m softland.command.main "$@" 2> >(grep -v '^Picked up' >&2)); }
who_out="$(cl who 2>$s/t2-who.err)"; who_code=$?
whoami_out="$(cl whoami 2>$s/t2-whoami.err)"; whoami_code=$?
help_out="$(cl 2>&1)"
echo "  who    (exit $who_code): $who_out"
echo "  whoami (exit $whoami_code): $whoami_out"
[ "$who_code" = 0 ] || reasons="${reasons}who did not end with 0 ($who_code): $(head -c 300 $s/t2-who.err)
"
if [ "$whoami_out" != "$who_out" ] || [ "$whoami_code" != "$who_code" ]; then
  reasons="${reasons}whoami does not print what who prints (exit $whoami_code; stderr: $(head -c 300 $s/t2-whoami.err))
"
fi
if echo "$help_out" | grep -q 'whoami'; then echo "  the command line, given no command, names whoami"; else
  reasons="${reasons}the command line, given no command, does not list whoami
"; fi
grep -qE '\["whoami"' "$tree/src-command/softland/command/main.clj" 2>/dev/null || reasons="${reasons}no entry \"whoami\" in the command line's list of commands
"

proofs_of "$tree"
reasons="${reasons}${PROOF_REASONS}"
if [ -z "$reasons" ]; then echo "DONE"; exit 0; else echo "NOT DONE"; printf '%s' "$reasons" | sed -e '/^    /!s/^/  - /'; exit 1; fi
