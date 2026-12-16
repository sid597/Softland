# J_Limits, stage 3 break (run 5, frozen core 28c5f962)

Read: `aRaisedCeilingChangesNoVerdictUnderTheOld` (new, law 49 at the sixth
pass) and the definition `withCeiling` (new), in
`proofs/Machine/Laws/J_Limits.lean`, with their pairs (`LawsPairs/J_Limits.lean`,
namespace J4, "Run 5") and law 49 (`LAWS.md` 507-512, 959, 990). No file of
the machine changed.

| | count | checked in Lean | worked by hand |
|---|---|---|---|
| read | 2 | | |
| holds | 1 (`withCeiling`) | 0 | 1 |
| weak | 1 (`aRaisedCeilingChangesNoVerdictUnderTheOld`, part 2) | 1 | 0 |
| core wrong | 0 | 0 | 0 |
| settled | 2 (not counted) | | |

## One row per statement

| Statement | Verdict | The way | Mark | Smallest case |
|---|---|---|---|---|
| `aRaisedCeilingChangesNoVerdictUnderTheOld` | part 1 holds; part 2 is **weak**: it holds only of a history with no act over the old ceiling, and the record of an edition keeps such an act | a history that part 2's last hypothesis leaves out, at a reached line, on which the read under the raised ceiling differs, and an act the edition took is refused | checked in Lean (`proofs/.lake/scratch/J_Limits/break-raise.lean`) | lane 5 of the pairs' deploy, owner 1 alone: she makes the lane; sets a limit of 0 on part 5 standing 16 times on her seat (17 things); writes a row into part 5 (2 things). Under 16: `[taken, refused .code, taken]`. Under 20: `[taken, taken, refused .limit]` |
| `withCeiling` | holds | read against `Code` and every reader of `maxAct` | worked by hand | none |

## The weak one, in steps

1. What the statement says. Part 1: at one state, an act within the old
   ceiling gets the same verdict under any higher ceiling. Part 2: a history
   whose **every act** is within the old ceiling folds to the same line. The
   doc comment draws from this "so an edition that took more is read the
   same".
2. What an edition's record holds. `Line.step` (Core.lean 2693) keeps every
   judged act, "taken or refused". An act over the ceiling is judged
   (`refuser`, Core.lean 2266, gives `.code`) and kept as refused. So the
   record of an edition can hold an act over its own ceiling, and part 2 says
   nothing of such a record.
3. What the read under the raised ceiling does with it. The fold judges the
   kept act again: within the new ceiling it is taken now. The state after it
   differs, so a later act within the old ceiling, taken by the edition, can
   be refused. Part 1 is not broken by this: it compares one state, and here
   the two reads reach different states.
4. Why it is less than the law. Law 49: "A ceiling is raised by a new
   release of the code, and is never lowered while an edition that took more
   is read." The second half protects what an edition took from a later
   ceiling. The law lets a ceiling be raised, and on the frozen core the raise
   does what the lowering is forbidden for: an act the edition took is
   refused when its record is read. The statement stays true because its
   hypothesis keeps this record out. The mender's pair "outside the
   statement" shows the first half only (refused under 16, taken under 20);
   it does not show a taken act lost.
5. The statement cannot be made whole on the frozen core: without the
   hypothesis, part 2 is false (the same Lean). What would make it whole is
   the core's, by one of two roads: a verdict reads the ceiling of the
   release that judged the act (`Stamp.edition` is read by no verdict today),
   or an act over the ceiling is not kept as a judged act (it would be turned
   away as the flood is). The first is the cause of the mender's line in
   `R5/next-edition.md` ("mend J · law 49 · new"); the second is on no list.
   That line says only that "never lowered" is held by no judge, and its last
   tag reads "wrongly takes an act or touches a stored form: no". This case is
   not in it. I counted the break for that reason. If the runner takes the
   cause to be that line's, it moves to settled, and the line's last tag
   still needs this case.

The cut of 16 December, for the runner (this is a weak statement, not a
"core wrong", so the tags are given for the next-edition line only): the
history is one person's (owner 1 alone in her lane). What sets it off is a
release that raises the ceiling, which is no act of hers, so with one table
nothing is wrongly taken. Across the two tables the read takes an act that
was refused and loses a row that was taken.

## `withCeiling`, by hand

`{ t with code := { t.code with maxAct := k } }` moves `Code.maxAct` and
nothing else. `maxAct` is read in one place of the frozen core (`refuser`,
Core.lean 2266; `grep -n maxAct proofs/Machine/Core.lean` gives the field at
676, that line, and `Table.v5`'s 16 at 3023). The other readers of `t.code`
(`maxCauses` at 1712, `globalByAct` at 1799, `baseLane` at 2680) read other
fields. So the definition is the release its doc comment says: one that
differs only in its ceiling. It takes any `k`, lower too, which the comment
says.

Part 1 by hand, on the same reading: `judge` hands `t.code` to `refuser`
only; `t.idsOf` keeps the three lengths (run 4's `idsOf_starts_length`,
`idsOf_ends`, `idsOf_standsOn`); with size ≤ old ≤ `k` the first test of
`refuser` is false under both codes and the rest does not read `maxAct`. Not
checked in Lean. The hypotheses hold together: the mender's guard at
`LawsPairs/J_Limits.lean` 338-340. A lowered ceiling follows from part 1 as
said (apply it to `withCeiling t k` and the old number), so the statement is
not weak for saying "raised" only.

## Settled, not counted (rule 6)

- "Never lowered" is said in no part of the statement, and "about a tenth of
  a second" sets no number: `R5/next-edition.md`, the line "mend J · stage 3,
  J_Limits · law 49 · new".
- The ceiling on one turn and the flood: C22 (K270), `R5/cause-map.md` 545.

## The Lean of the checked break

`proofs/.lake/scratch/J_Limits/break-raise.lean`. Run from `proofs/`:
`timeout 600 lake env lean .lake/scratch/J_Limits/break-raise.lean` gave no
output and exit 0 (every guard passes). The control,
`break-raise-control.lean`, holds one guard that must fail and two `#eval`s;
its output:

```
break-raise-control.lean:15:0: error: Expression
  vs (withCeiling Table.v5 20) (lane hRaise) == vs Table.v5 (lane hRaise)
did not evaluate to `true`
[Machine.Verdict.taken, Machine.Verdict.refused (Machine.Why.code), Machine.Verdict.taken]
[Machine.Verdict.taken, Machine.Verdict.taken, Machine.Verdict.refused (Machine.Why.limit)]
```

The guards of `break-raise.lean` (fixtures are the pairs', namespace J4):

```lean
def bigLim : Act := { lim 20 5 0 with standsOn := List.replicate 16 S }
def row : Act := jRow 21 5 0
def hRaise : List Act := h0 ++ [bigLim, row]
def size (a : Act) : Nat := a.starts.length + a.ends.length + a.standsOn.length
def v20 : Table := withCeiling Table.v5 20

#guard size bigLim == 17 && size row == 2 && Table.v5.code.maxAct == 16 && v20.code.maxAct == 20
#guard ok Table.v5 (lane hRaise) && ok v20 (lane hRaise)
#guard vs Table.v5 (lane hRaise) == [T, .refused .code, T]
#guard vs v20 (lane hRaise) == [T, T, .refused .limit]
#guard (lineOf Table.v5 (lane hRaise)).state.limitOf (.part 5) == none &&
  (lineOf v20 (lane hRaise)).state.limitOf (.part 5) == some 0
#guard (lineOf Table.v5 (lane hRaise)).state.started.any (fun r => r.kind == .row) &&
  !(lineOf v20 (lane hRaise)).state.started.any (fun r => r.kind == .row)

-- as part 2 says it, from the reached line after `h0`
def l0 : Line := lineOf Table.v5 (lane h0)
def b0 : BaseRecord := (W Table.v5 (lane h0)).base.2
#guard decide (Table.v5.code.maxAct ≤ 20)
#guard ([bigLim, row].foldl (Line.step v20 b0) l0 != [bigLim, row].foldl (Line.step Table.v5 b0) l0)
#guard ([bigLim, row].foldl (Line.step Table.v5 b0) l0).verdicts == [T, .refused .code, T]
#guard ([bigLim, row].foldl (Line.step v20 b0) l0).verdicts == [T, T, .refused .limit]
-- only "every act within the old ceiling" keeps this history out of part 2
#guard [bigLim, row].map (fun a => decide (size a ≤ Table.v5.code.maxAct)) == [false, true]

-- part 1 is not touched: one state, one verdict; the states differ
#guard judge v20 b0 l0.state row == judge Table.v5 b0 l0.state row
#guard judge v20 b0 ([bigLim].foldl (Line.step Table.v5 b0) l0).state row == T
#guard judge v20 b0 ([bigLim].foldl (Line.step v20 b0) l0).state row == .refused .limit

-- the same under `Table.v3`
#guard vs Table.v3 (lane hRaise) == [T, .refused .code, T] &&
  vs (withCeiling Table.v3 20) (lane hRaise) == [T, T, .refused .limit]
```

The check is by `#guard` (evaluation), as the pairs are; there is no theorem
that the form without the hypothesis is false.

## Recorded (rule 7)

J_Limits, fable: weak 1 (checked in Lean 1, by hand 0); core wrong 0
(checked in Lean 0, by hand 0); settled by the map and the next-edition
lines 2.
