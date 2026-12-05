#!/usr/bin/env bash
# Shared by check-t1..t3: runs the store's four pure proofs in a tree (with
# builder 2's proofs.sh) and prints one line per proof. Sets PROOF_REASONS
# (one reason per line) for the caller, which sources this file.
#   usage (sourced): proofs_of <tree>
proofs_of() {
  local tree="$1" here logs rows
  if [ -n "${CHECK_NO_PROOFS:-}" ]; then
    echo "  proofs: not run (CHECK_NO_PROOFS is set)"
    PROOF_REASONS="the proofs were not run (CHECK_NO_PROOFS)
"
    return
  fi
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  mkdir -p /tmp/claude-0/s/224808294213/scratchpad/trial/s
  logs="$(mktemp -d /tmp/claude-0/s/224808294213/scratchpad/trial/s/proofs-XXXXXX)"
  rows="$(bash "$here/../../src/x1/b2/proofs.sh" "$tree" "$logs" pure 2>/dev/null)"
  echo "  proofs (logs in $logs):"
  echo "$rows" | awk -F'\t' '{printf "    %-24s PASSED %5s  FAILED %3s  exit %s  %ss\n", $1, $2, $3, $4, $5}'
  PROOF_REASONS="$(echo "$rows" | awk -F'\t' 'NF>=4 && ($3 != 0 || $4 != 0) {printf "%s: FAILED %s, exit %s\n", $1, $3, $4}')"
  [ "$(echo "$rows" | grep -c .)" = 4 ] || PROOF_REASONS="${PROOF_REASONS}not all four proofs ran
"
}
