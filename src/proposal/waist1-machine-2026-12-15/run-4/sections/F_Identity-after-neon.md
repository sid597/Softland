# F_Identity after neon (run 4, stage 4)

Neon's rows for F in `R4/check-neon-3.md` (table rows 70-82): three are
"weak" and checked in Lean (breaks 2, 3, 14;
`proofs/.lake/scratch/neon-3/Break_E_F.lean`, which the runner ran: 0
errors). The other ten "hold", worked by hand. No break of F is marked
"worked by hand", so none to take or leave.

Each was held first against `R4/cause-map.md`, `R4/next-edition.md` and
LawsCheck's list. None is settled there: the map's C8 (row 28,
`anActOnHerKeysIsSigned`) is run 3's keyless revoke, not the second key;
row 25 (`everyKindSitsWhereTheTableSays`) is the lend's place (K259), not
the narrowing's; `next-edition.md:9` is the leave's T, not one key; LawsCheck
lists `everyKindSitsWhereTheTableSays` stuck on per-kind `placed`, not false.
The core is right in all three: stage 1 mended it after the read
(`R4/mend-report.md` rows read-fable-2 = neon B11, and read-neon-13), and the
statements did not follow.

## After neon

- **anActOnHerKeysIsSigned** (break 2): 3, the statement is weak. Law 32:
  "for every act on a person's keys, her first key apart (law 56)". The
  hypothesis asked a signature only when she held a live key or ended a key,
  so an unsigned act with a second key, or a first key and another end, was
  out of reach. Mended: the hypothesis is now "not her first key", in the
  core's B2 reading (`firstKey`, `Core.lean:1889`): it ends nothing, starts
  one thing, a key of its sender's, in her own record, and she holds no live
  key. The new form implies the old (a live key, or a key ended, each falsify
  the exception).
- **onlyAPersonAddsAKeyForHerself** (break 3): 3, the statement is weak. Law
  56: "her first key by signing in, and any further key signed by a key she
  already has". Each start was checked against the state before the act, so
  two first keys in one act passed. Mended: both unsigned roads (a first key
  ever, a new first key on the leave) also ask that the act starts one key,
  `(a.starts.filter (fun x => x.kind == .key)).length = 1`, as `.ownKey` does
  (`Core.lean:1855-1870`).
- **everyKindSitsWhereTheTableSays** (break 14): 3, the statement is weak.
  Law 57: "An act has one place … Each is judged at its own place." A
  narrowing was asked only to sit on some part. Mended: a new conjunct, a
  narrowing's source is a started item at the act's place, as `placed` asks
  after B13 (`Core.lean:1310-1312`). Neon's second point is taken too: the
  owners' leave (`keyLeave`) now sits in the record of the person it is for
  (`∃ p, a.place = .person p ∧ st.holder = .person p`), as `placed` asks of
  every kind the table puts in a person's record (`keyLeave` sits `.person`,
  `Core.lean:2723`); "agent n is hers" keeps its own clause.

## Pairs (`LawsPairs/F_Identity.lean`, "After neon", in `F4`)

All on reached histories from `fD` (`ok v5 h`):

- Person 4 holds no key and her record holds entry 97 (`rec4`). Her one key
  unsigned: taken. Two keys unsigned (`twoKeys`): refused `.backed`. One key
  and the end of entry 97 unsigned (`keyAndEnd`): refused `.backed`. Person 1
  starting two keys signed with 11: taken.
- Lane 5, person 1 gives person 4 a right on part 5 (`gGive`, sits on part
  5); person 1's narrowing of it (`narrowAt n`) on part 6: refused `.code`;
  on part 5: taken.
- The owners' leave for person 4, by T on person 1's voice (`voiceB`,
  `leaveIn`): in person 2's record refused `.code`; in hers taken.

## The judge

`timeout 900 lake build Machine.Laws.F_Identity Machine.LawsPairs.F_Identity`:
"Build completed successfully (19 jobs)", 0 errors.

## For the prover

Changed statements: `anActOnHerKeysIsSigned`, `onlyAPersonAddsAKeyForHerself`,
`everyKindSitsWhereTheTableSays`. To prove false: none. The run-4 proofs of
the first two (`Proofs/Ed3/F_Identity_Proofs.lean:146`,
`F_Identity_Proofs2.lean:53`) are of the old text and need redoing (not
built here). For the first, Backed's C8 clause gives `signed ∨ firstKey`,
and the new hypothesis is `¬ firstKey` read as a Prop. For the second, the
`.ownKey` arm of `startBacked` carries the one-key count on both unsigned
roads. For the third, `placed`'s B13 clause and its `.person` clause (with
`Place.owner?`).

## For the arbiter

Nothing.

## Recorded (rule 7)

Of neon's 3 checked breaks in F: settled 0, core wrong 0, weak 3, neon
wrong 0.

A slip of rule 11: one probe file under `proofs/.lake/scratch/f-after-neon/`
was first written through a shell heredoc, and a probe line of the pairs
file was swapped once through `sed`; both were then written with the Write
and Edit tools, and the pairs file's final text is the Edit tool's.
