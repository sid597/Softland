# H_Reactions after neon (run 5, stage 4)

Frozen core `28c5f962`. Neon's checked break in H: W20 on
`oneCountAppliesToEveryParty` (`proofs/.lake/scratch/neon-4/WeakExtra.lean`).
Neon's two settled notes (replacing at the limit; an unkept agent's count,
`cause-map.md` section 6) are not taken.

## After neon

- `oneCountAppliesToEveryParty` (W20) — **3, the statement is weak**, and
  once mended **false on the frozen core** (neon's history on the core itself,
  `rxWriteP4First`). Not settled: the map's section 6 and `next-edition.md`
  line 6 (K278, "whose a reaction's count … stays open in section L") leave
  open which lend counts when a reaction stands on several; they do not make
  a lend on another part "its lend". Law 43: "for a run or a stored reaction,
  the person at the root of its lend"; law 44: "no shared pool exists that one
  party can drain for the others". `lawRoots` offered the root of every item
  the reaction stands on, a lend on part 6 for a write into part 5 among them.
  Mended: `lawRoots` offers, for a run or a stored reaction, the items it
  stands on that sit on the act's place or are releases (law 45: a release
  lets it write into another part); only if there is none, everything it
  stands on. The statement's words are kept.

  The core is then wrong here: `actRoot` (`Core.lean` 1015-1025) counts a
  stored reaction's act to the root of `(stood a started).head?`, whatever its
  part. Neon's history: the reaction's row into part 5, under owner 1's lend,
  standing first on person 4's lend on part 6, is taken while owner 1 holds 3
  counted on part 5 under a limit of 1, and the row is counted to person 4.
  With the mended `lawRoots` the only root is person 1, and `3 + 1 ≤ 1` fails.
  The cause is neon's Bug2 on U (`actRoot` across parts), new; the prover
  proves `_false` from it and writes the line.

Worked-by-hand breaks: none of H's.

## Pairs

`LawsPairs/H_Reactions.lean`, namespace `H6N`, neon's history (lane 5 after
`firstActs`, seven taken acts): `lawRoots` of the reaction's write is
`[.person 1]` in either order of what it stands on; `heldCount` for person 1
on part 5 is 3; with owner 1's lend first the core refuses `.limit`; with
person 4's lend first the core takes it, and the row it starts is counted to
person 4. These `#guard`s are the witness the prover needs for `_false`.

## The judge

`timeout 900 lake build Machine.Laws.H_Reactions Machine.LawsPairs.H_Reactions …`
(with E, T, U): "Build completed successfully (31 jobs)", exit 0.

## Recorded (rule 7)

Of neon's checked breaks in H (1): settled 0, core wrong 0, weak 1 (the mended
statement is false of the core by a new cause), neon wrong 0.

Changed: `oneCountAppliesToEveryParty` (through `lawRoots`; its Ed4 proof in
`Proofs/Ed4/H_Reactions_Proofs.lean` reads the old `lawRoots`). To prove
false: `oneCountAppliesToEveryParty` (`actRoot`'s first item across parts;
witness `H6N.rxWriteP4First` at `H6N.lSetup`). Tags for the line, as neon gives
them: one person and her agents reach it: no (two persons and a stored
reaction); wrongly takes an act: yes (the write over owner 1's limit).
