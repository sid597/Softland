# F_Identity after neon (run 5, stage 4)

Frozen core `28c5f962`. Neon's report: `R5/check-neon-4.md`, breaks W8
(`proofs/.lake/scratch/neon-4/WeakABEFG.lean`) and W19 (`WeakExtra.lean`),
both checked in Lean; and, on the runner's word, neon's
`Bug3_DeployReaction.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false`
(`CoreBugs.lean`; the runner's `lake env lean`: no error, `[propext]`).

## After neon

- `theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay` (neon's Bug3): **1,
  settled.** Law 23 (road (b)): the deploy's outcome is taken "only in the
  base, only from the base's first owner". Neon's history (one person, her
  lane, a lend to reaction 3, the reaction's row with `deploy := true`, taken)
  is the cause on `R5/next-edition.md`, "prove F tier 1" (`Backed` reads
  `isReaction` before `deploy`), proved false as
  `Ed4.F_Identity.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false`
  and listed in LawsCheck. Nothing to change. Not counted.
- `anActOnAPartOrThePolicyIsUnsigned` (W8): **3, the statement is weak.**
  `onKeys a … = false` left out every act on a person's keys, her first key
  with them, so a judge refusing her first key unless it carries key 99
  passed. Law 32: "for every act on a person's keys, her first key apart
  (law 56). Every other act is unsigned." Mended: `(onKeys a … = false ∨
  isHerFirstKey l.state a)`. New `isHerFirstKey` (F's file): the first-key
  test `anActOnHerKeysIsSigned` spells out (ends nothing, one start, a key of
  hers, in her own record, she holds no live key). Pair:
  `LawsPairs/F_Identity.lean`, `F5N` (person 4's first key at the reached
  base: on her keys, taken unsigned and with key 99).
- `aRevokedKeyStopsWorkingWithinTheDoorsLag` (W19): **3, weak.** It asked
  only acts on the fixed path where signatures are on, so a judge taking
  person 1's new key signed with her revoked key passed. Law 32: a revoked
  key "stops working in every lane", of every act a signature is required
  of. Mended: the act is on the fixed path where signatures are on, or makes
  a lane born with them (as `everyActOnTheFixedPathIsSigned`), or is on a
  person's keys and not her first key. Pair: `F5N` (neon's `wRev`: key 22
  added signed with 11, key 11 ended signed with 22, 8 taken; key 33 signed
  with 11 in her record is `.refused .backed`).

Worked by hand: none in F.

## The judge

`timeout 900 lake build Machine.Laws.F_Identity Machine.LawsPairs.F_Identity`
(with A, B, G): `Build completed successfully (33 jobs)`; every new `#guard`
passed. Not built: `Proofs/Ed4/F_Identity_Proofs.lean`, which proves the old
words of `aRevokedKeyStopsWorkingWithinTheDoorsLag`.

## Recorded (rule 7)

Of neon's checked breaks in F: settled 1 (Bug3, not counted by neon
either), core wrong 0, weak 2, neon wrong 0.

## For the prover

Changed: `anActOnAPartOrThePolicyIsUnsigned` (stuck before; now also her
first key, whatever key it carries), `aRevokedKeyStopsWorkingWithinTheDoorsLag`.
To prove false: none known. Not checked: whether the core takes a first key
carrying a key the base does not hold for her (the pair tried key 99, taken).

## For the arbiter

Nothing.
