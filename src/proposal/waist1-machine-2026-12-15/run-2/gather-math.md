Model opus, effort high. Waits for nothing. Collection only: it copies, it does not judge.

# Gather the math that is not on the machine page (for finding m of run 2)

## The goal

On 14 December 2026 four blind math papers (A, B, C, D) and several texts
from two other models ("neon" and "carbon") explored `proofs/LAWS.md`. The
session that merged them into `proofs/MACHINE.md` left part of their math
off the page. Run 2 has to place each piece. For that the main session needs
the source passages on disk, word for word, in one file. Copy them. Do not
improve, merge or rate them.

## What exists

- The record of the project (`softland-memory`): every line Sid typed, with
  his pastes, and every text a session wrote. Reach it with the tools
  `mcp__softland-memory__search`, `line`, `around`, `who`, `replies`,
  `reply` (load them with ToolSearch,
  `select:mcp__softland-memory__search,mcp__softland-memory__line,mcp__softland-memory__around,mcp__softland-memory__who,mcp__softland-memory__replies,mcp__softland-memory__reply`),
  or with `/mnt/data/projects/softland-memory/bin/memtool <tool> <args>`
  through Bash. `‹id›` is a line Sid typed, `«id»` is a session's text,
  `[paste #k]` is text he pasted. Times are UTC.
- Where to start:
  - `‹ca7b6a22›` (2026-12-14 16:21): his line with six pastes, papers A to D.
  - `‹42f59242›` (2026-12-14 17:34): four pastes, reviews from carbon, neon
    and two more models.
  - `‹df5c2170›`, `‹e7f05cad›`, `‹bd0155f9›`, `‹2394ec58›` (14 December):
    more of neon's and carbon's text.
  - `«d389d8bf»` (2026-12-14 20:17): the merging session's own list of what
    it did not carry, items 1 to 8. That list is the index for this job.
  - `«08d13c17»` (2026-12-14 20:13): its one page of the machine in symbols.
  - Sessions named in the record: "fable-max merger", "orchestrator neon",
    "native language neon". Search `replies` for the terms below, between
    2026-12-13 and 2026-12-15.
- Files on disk that may hold the same math: `proofs/gemini/` (four overnight
  trees). Read there only if the record does not hold a passage; change
  nothing there.

## The eight items to find

For each, the definitions, the theorem statements and any proof sketch or
counterexample, as their authors wrote them:

1. The dual game: `W* = { B : O∖B ∉ W }`, `T* = w(O) − T + 1`, veto players,
   silence in dual form `T′* = max(1, T* − w(S))`.
2. The interpreter as a metered evaluator, `⟨c, σ⟩ ⇓ v` at cost (steps,
   bytes, depth), and its four roles: verifier, rule, fold, reaction.
3. Non-interference as one theorem, with its six obligations. All six, each
   as stated.
4. The store-level theorems: replay under every interleaving of lanes, base
   and runner; carbon's fusion (the fold machine equals a store with bounded
   tables); neon's footprints `wr(g)`, `rd(g)`, `obs(φ)` and the frame lemma.
5. Non-escalation as a global invariant (no coalition below T, with any
   delegates it makes, performs a T-act, changes another's key or extends a
   deadline).
6. The small silence theorems: vetoes are kept; `S₁·(S₂·W) = (S₁ ∪ S₂)·W`;
   no coalition gains by shortening the timer.
7. The read side: the laws of `(M, ▷, inherit)`, the conflict as a frontier,
   which resolvers commute with overlay.
8. Their seeds: fractional and time-bounded leases, encrypted parts, the map
   of information flow, proof-carrying editions, and any other named as a
   seed.

## What done is

One file, `src/proposal/waist1-machine-2026-12-15/run-2/math-sources.md`:
one section per item, 1 to 8. In each section, every passage found, copied
word for word in a fenced block, with above it: who wrote it (paper A to D,
neon, carbon, another model), the record id it was copied from, and the
date. Where two sources state the same thing differently, both are copied.
At the end: what was searched for and not found.

No summary of the math, no corrections. A passage that looks wrong is copied
as it is and marked "copied as written".

## What not to touch

Change no file but `math-sources.md`. No commit, no push. Never read
`src/app/server/env.clj` or a `.env` file. The shell is zsh.

## The judge

The record: a passage in the file must be findable in the record under the
id given.

## Your last reply

At most 15 lines: done or not, the file you wrote, which of the eight items
were found and which were not, and what stopped you if anything did.
