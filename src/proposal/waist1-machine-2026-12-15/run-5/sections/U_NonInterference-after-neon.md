# U_NonInterference after neon (run 5, stage 4)

Frozen core `28c5f962`. Neon's checked breaks in U: both statements, core
wrong, by two causes neon calls new (`proofs/.lake/scratch/neon-4/CoreBugs.lean`,
`Bug1_LiveRows`, `Bug2_ActRootHijack`, axioms `[propext]`). In both histories
`seenBy`, `rightsSeenBy` and `hersToLearn` are the same in the two lines
(neon's `#guard`s), so neither is D6's `rightsSeenBy` (`next-edition.md` line
33, the `_false` theorems LawsCheck lists).

## After neon

- `nonInterference`, `nonInterferenceForNamesNotHidden`, Bug1 (`countFor`
  with `liveRows`) — **2, the core is wrong.** Held against D11
  (`cause-map.md`): D11 turns the count to what stands, with a row counted
  while it is a live row of its cell; its "must not open" is about ended
  things, and nothing on the map or in `next-edition.md` says that another's
  `:replaces` on her row moves her count. The core's own comment at
  `countFor` says "another's write into the cell does not move her count
  (laws 36, 43)"; with `:replaces` it does, from a part she may not see. The
  statement says what laws 36 and 43 ask. Words kept; the comment marks it
  "false on the frozen core (neon, checked in Lean)".
- Same two statements, Bug2 (`actRoot` reads `(stood a started).head?` across
  parts) — **2, the core is wrong.** Held against D12 (receipts only; neon's
  receipts read alike) and `next-edition.md` line 6 / K278 (which lend counts
  a reaction when its root is not who it acts for stays open in section L):
  a lend on part 6 is not the lend a part-5 act is made under, and law 44's
  "no shared pool" is broken, so it is not that open choice. The same cause
  makes H's mended `oneCountAppliesToEveryParty` false
  (`H_Reactions-after-neon.md`). Words kept; the comment marks it.

Both statements already have `_false` theorems by D6
(`Ed4.U_NonInterference.*_false`); the prover adds one per new cause so that
the next edition sees that fixing D6 does not make U true.

## Pairs

None changed (no statement's words changed). Neon's two histories in
`CoreBugs.lean` are the prover's witnesses.

## The judge

`timeout 900 lake build Machine.Laws.U_NonInterference Machine.LawsPairs.U_NonInterference …`
(with E, H, T): "Build completed successfully (31 jobs)", exit 0.

## For the arbiter

Bug1 can be read as a pull between laws: law 39 (`:replaces` supersedes every
earlier row of its cell) with law 51 (no lifetime total) against law 36 and
law 43 ("a lender learns nothing of a borrower's writes in a part she cannot
see"). What a limit counts is the user's default (`cause-map.md`, "Theirs",
K218). Under the core's default, a blind writer learns of a hidden replace by
her limit. I took it as the core's, as its own comment at `countFor` asks.

## Recorded (rule 7)

Of neon's checked breaks in U (2 statements, 2 causes each): settled 0, core
wrong 2, weak 0, neon wrong 0.

Changed: none (comments only). To prove false: `nonInterference`,
`nonInterferenceForNamesNotHidden`, each by `countFor`/`liveRows` and by
`actRoot`'s first item across parts (neon's `CoreBugs.lean`). Neon's tags: one
person and her agents reach it: no (both); wrongly takes an act: yes (Bug1
takes her row over the limit; Bug2, by H's history, takes owner 1's reaction's
write over hers).
