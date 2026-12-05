#!/usr/bin/env bash
# Task 3, the rename: DONE or NOT DONE with reasons.  usage: check-t3.sh <tree>
set -u
tree="$(cd "${1:?usage: check-t3.sh <tree>}" && pwd)" || exit 2
. "$(dirname "$0")/proofs-of.sh"
reasons=""
echo "check-t3 on $tree"

# the old name of the function: every `next-stamp` that is not the keyword
# `:next-stamp` (a key of the judge's form in test-store, another thing)
old="$(cd "$tree" && grep -rnI --exclude-dir=.git -E '(^|[^:a-zA-Z0-9*+!?<>=_-])next-stamp' . 2>/dev/null)"
if [ -n "$old" ]; then
  reasons="${reasons}the old name still stands ($(echo "$old" | wc -l) lines):
$(echo "$old" | head -20 | sed 's/^/    /')
"
fi
kw="$(cd "$tree" && grep -rnI --exclude-dir=.git ':next-stamp' . 2>/dev/null | wc -l)"
echo "  note: the keyword :next-stamp stands on $kw lines (not counted against the task)"

f="$tree/src-store/softland/store/gate/stamp.clj"
if [ ! -f "$f" ]; then
  reasons="${reasons}no src-store/softland/store/gate/stamp.clj
"
else
  grep -qE '^\(ns softland\.store\.gate\.stamp([[:space:]]|$)' "$f" || reasons="${reasons}gate/stamp.clj is no longer the namespace softland.store.gate.stamp
"
  grep -qE '^\(defn-?[[:space:]]+(\^[^[:space:]]+[[:space:]]+)*following-stamp([[:space:]]|$)' "$f" || reasons="${reasons}following-stamp is not defined in gate/stamp.clj
"
fi
uses="$(cd "$tree" && grep -rlI --exclude-dir=.git 'following-stamp' . 2>/dev/null | sort | tr '\n' ' ')"
echo "  files that name following-stamp: $uses"

proofs_of "$tree"
reasons="${reasons}${PROOF_REASONS}"
if [ -z "$reasons" ]; then echo "DONE"; exit 0; else echo "NOT DONE"; printf '%s' "$reasons" | sed -e '/^    /!s/^/  - /'; exit 1; fi
