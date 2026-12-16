# G_PartsReading, run 5 stage 3, break (on `Frozen: 28c5f962`)

Read: the seven statements whose text changed or that are new:
`replacesNamesARowOfItsCellAndNeedsSee`, `aStaleWriteIsRefusedByDefault`,
`aWriteThatNamesNoRowIsTaken`, `theCodeDoesNotCheckBasedOn`,
`aReceiptIsReadByItsSenderAndTheOwners`, `anActHasOnePlace`,
`aReadGivesBasedOnBack`. No file of the machine was changed.

## Counts (rule 7)

- **Holds:** 2 (`replacesNamesARowOfItsCellAndNeedsSee`, `anActHasOnePlace`).
- **The statement is weak:** 5 statements, 7 breaks, **7 checked in Lean**; 1 more worked by hand
  (the form of `:based-on`, under `theCodeDoesNotCheckBasedOn`).
- **The core is wrong:** 0 (0 checked in Lean, 0 by hand).
- **Settled by the map, not counted:** 2 (K274: a part's rule reads no `:based-on`; the D6 line of
  `next-edition.md`: `maySee` lets any party see what everyone holds).

The judge, from `proofs/`, each `lake env lean <file>`, exit 0 (outputs beside the files, `.out`):
`.lake/scratch/G_PartsReading/R5Break1.lean` (breaks 1 to 4), `R5Break2.lean` (breaks 5, 6),
`R5Break4.lean` (break 7 and the probes; `R5Break3.lean` is its first lemma alone). The one warning
is an unused simp argument in `R5Break2.lean:87`. No `lake build` was run.

A word on "settled": breaks 1 to 4 have their cause on the map (K347/D9, D6, D1), but what is
broken is the statement as the mend left it, which nobody has listed (the mend report: "assumed, not
checked: that the hypotheses … still suffice"). They are counted, and go back to the mender.

## One row per statement

| Statement | Verdict | The way | Mark | The smallest case |
|---|---|---|---|---|
| replacesNamesARowOfItsCellAndNeedsSee | holds | read against `startBacked` (`Core.lean:1910-1953`): `seeOk` is `stood`'s items (`Item.heldBy`) with `rightNow … seesPart`, which is conjunct 3; the mender's pairs (`G5`) for a person and an agent on a give to everyone | by hand, no break found | none. Noted: conjunct 2 (`maySee`) is true of an agent through a give to everyone while conjunct 3 is not; the cause is the D6 line of `next-edition.md` (settled) |
| aStaleWriteIsRefusedByDefault (second half) | **weak: off its law (false as said)**, twice | a history the hypotheses admit, refused by the judge | **checked in Lean** (breaks 2, 4) | from the empty machine: owner 1 makes lane 5, stores `.stale .never`, gives person 4 see, write and give on part 5, writes row R0; person 4's row naming R0 on that give: (a) the row held by everyone (or by any party but her), (b) her sign-in outcome naming the deploy (`sender.deploy := true`, verifier 7 live): each `.refused .backed` |
| aWriteThatNamesNoRowIsTaken | **weak: off its law (false as said)**, twice | the same | **checked in Lean** (breaks 1, 3) | the same lane without the rule and the row; person 4's row naming none: (a) and (b), each `.refused .backed` |
| theCodeDoesNotCheckBasedOn | **weak: says less than its law** | a mutant under which it still holds | **checked in Lean** (break 7); and by hand, the form | the statement is `rfl` of `judge` at every state and uses no hypothesis; a line whose `answer` refuses an act whose `:based-on` names an id it has not started leaves it true |
| aReceiptIsReadByItsSenderAndTheOwners | **weak: says less than its law** | a mutant under which it still holds | **checked in Lean** (break 5) | a read that serves every receipt but the newest to every party: person 4's refused act is read by person 9 once one more act is judged |
| anActHasOnePlace | holds | Lean unchanged (comment only); probed at a reached lane | by hand; probes in Lean | none. A key at `.person 1`, a sign-in way at `.policy` and a row at `.policy` sent at lane 5 are all refused (`R5Break4.out`): "in the base also" is the core's and is F's to say (`everyKindSitsWhereTheTableSays`), not said here |
| aReadGivesBasedOnBack | **weak: says less than its law** | a mutant under which it still holds | **checked in Lean** (break 6) | a step that wipes `:based-on` from every older receipt: the statement's words are proved of it at every line |

## The breaks

### 1 to 4. The two "is taken" statements admit acts the judge refuses

Both statements end in `judge Table.v5 b s a = .taken`. Edition 4 added two checks that no
hypothesis of theirs speaks of:

- **(a) who holds the row.** `payloadOk`, `Core.lean:1780`: `| .row, .body (.row _ _) => st.holder == a.sender.who`
  ("after the read: fable R2, neon B3; K347", the map's D9); and `startBacked`, `Core.lean:1954`:
  `st.holder != .everyone || st.kind == .given || st.kind == .narrowing` (D6). The statements leave
  `st.holder` free. With `st.holder := .everyone`, and also with `.person 9`, `.system`,
  `.agent ⟨4, 9⟩`, `.reaction 1`, the act is `.refused .backed`.
- **(b) the deploy's outcome.** `Backed`, `Core.lean:2087`: `if a.sender.deploy then si.deployOpen && … else si.ways.contains a.sender.verifier`.
  The statements ask only `a.sender.verifier ∈ (policyFor b s a).ways`. With `a.sender.deploy := true`
  the verifier is not read; a lane's lock is never open (`State.deployOpen` asks `s.line == .base`),
  so the act is `.refused .backed`.

The core is right in both (law 23: everyone and `:system` hold no row; laws 23, 31: the deploy's
outcome is the base's first owner's, while the lock is open). The statements say more than their
law: "a party … that came through a live sign-in way" is not what `verifier ∈ ways` says once the
sender carries `deploy`, and "her act starts one row" is not said to be a row she holds.

**The mend each needs:** `st.holder = a.sender.who` and `a.sender.deploy = false` among the
hypotheses of `aWriteThatNamesNoRowIsTaken` and of the second half of `aStaleWriteIsRefusedByDefault`.
With both, the control acts (`good`, `goodS`) meet every hypothesis and are taken.

`R5Break1.lean`: the lines are reached (`Whole.empty`, `firstActs`, `okE`); `hyps` is every
hypothesis of the statement as a Bool (`stale := false` for `aWriteThatNamesNoRowIsTaken`, `true`
for the second half of `aStaleWriteIsRefusedByDefault`):

```lean
#guard okE Table.v5 hL && allTaken lL && ((wE Table.v5 hL).lanes.line 5) == some lL
#guard okE Table.v5 hS && allTaken lS && ((wE Table.v5 hS).lanes.line 5) == some lS
-- the control
#guard hyps false bL lL.state good Gid 5 && judge Table.v5 bL lL.state good == .taken
#guard hyps true bS lS.state goodS Gid 5 && judge Table.v5 bS lS.state goodS == .taken
-- breaks 1, 2 (a): the row held by everyone
def evRow := row4 (pers 4) .everyone
def evRowS := row4 (pers 4) .everyone (some R0)
#guard hyps false bL lL.state evRow Gid 5 && judge Table.v5 bL lL.state evRow != .taken
#guard hyps true bS lS.state evRowS Gid 5 && judge Table.v5 bS lS.state evRowS != .taken
-- breaks 3, 4 (b): the sign-in outcome names the deploy
def dep4 : Sender := { who := .person 4, verifier := 7, deploy := true }
#guard hyps false bL lL.state depRow Gid 5 && judge Table.v5 bL lL.state depRow != .taken
#guard hyps true bS lS.state depRowS Gid 5 && judge Table.v5 bS lS.state depRowS != .taken
#guard lL.answer Table.v5 bL evRow == .judged (judge Table.v5 bL lL.state evRow) &&
  lL.answer Table.v5 bL depRow == .judged (judge Table.v5 bL lL.state depRow)
```

`R5Break1.out`: all four verdicts `Verdict.refused Why.backed`; the four other holders
`.refused .backed`; a key that is not hers (`key := some 99`) is taken, so the key is no third way.
`ReachedLane` itself is shown by the three facts of the first two guards (the history's points
exist, the whole is its run from `Whole.empty`, lane 5 is its line), not by a term of that type.

### 5. `aReceiptIsReadByItsSenderAndTheOwners` speaks only of the newest receipt

Every `↔` of the statement is of the one receipt the step has just appended, read at
`(l.step …)`. Law 40's "and by nobody else" is of a receipt for as long as it is kept. No statement
of the section speaks of an older receipt (`grep receipts Machine/Laws/G_PartsReading.lean`: lines
354, 384, 393, 413, each at `(l.step …)`).

`R5Break2.lean`:

```lean
/-- MUTANT 1: every receipt but the newest is served to every party. -/
def seenByPartyM (l : Line) (who : Party) : Seen :=
  { rows := (l.seenByParty who).rows,
    receipts := l.record.filter (fun j => readsIt l who j || l.record.getLast? != some j) }

theorem mutant1_same_on_newest (l : Line) (r : List Judged) (J : Judged) (who : Party)
    (h : l.record = r ++ [J]) :
    (J ∈ (seenByPartyM l who).receipts ↔ J ∈ (l.seenByParty who).receipts)

#guard (seenByPartyM l2 (.person 9)).receipts == [j1] &&
  (l2.seenByParty (.person 9)).receipts == [] && …
```

`readsIt` is the core's own test (`core_receipts … := rfl`). The statement's first conjunct gives
`(l.step …).record = l.record ++ [J]`, so by `mutant1_same_on_newest` each of its `↔` holds of the
mutant read exactly when it holds of the core's. The same for `Line.seenBy`, by the same filter
(worked by hand; not written).

**The mend it needs:** say it of every receipt of a reached line, not of the newest: for `j` in
the record of the line after the step (or of any reached line), party `w` reads `j` iff `w` sent
it, or it is an agent's act counted to `w` (`j.root`), or `w` owns now. The core's filter gives it.

### 6. `aReadGivesBasedOnBack` asks only for the newest act's `:based-on`

"`:based-on` is kept on every act, and a read can give it back." The statement asks for it on the
receipt of the act just judged.

```lean
/-- MUTANT 2: the step keeps `:based-on` on the newest receipt only. -/
def stepM (b : BaseRecord) (l : Line) (a : Act) : Line :=
  match l.answer Table.v5 b a with
  | .judged v =>
    { state := (l.step Table.v5 b a).state,
      record := l.record.map (fun j => { j with act := j.act.withBasedOn [] }) ++
        [⟨Table.v5.idsOf a, v, judgingPoint Table.v5 l.state a, a.sender.who⟩] }
  | _ => l

theorem mutant2_gives_back (b : BaseRecord) (l : Line) (a : Act) (v : Verdict)
    (h : l.answer Table.v5 b a = .judged v) :
    ∃ j ∈ ((stepM b l a).seenByParty a.sender.who).receipts,
      j.act.id = a.id ∧ j.verdict = v ∧ j.act.basedOn = a.basedOn

theorem mutant2_forgets … : ∀ j ∈ (stepM b l a).record.dropLast, j.act.basedOn = []
```

What limits this one: `stepM` breaks the first conjunct of
`aReceiptIsReadByItsSenderAndTheOwners` (`record = l.record ++ [J]`), so the section as a whole
catches a step that forgets. A read that forgets (older receipts served with `:based-on` wiped)
passes both statements, by break 5's argument; that variant is worked by hand, not written in Lean.

**The mend it needs:** said of every receipt she reads, not of the newest: at a reached line, for
every `j` of the record that its sender reads, the receipt she reads is `j` itself (so its
`:based-on` is the one the line kept); together with break 5's mend this is one sentence.

Not counted, a reading of the law: the statement takes "a read" to be the sender's read of her
receipt. A reader of the part who is neither sender nor owner gets no `:based-on` of the act that
wrote a row she reads (`Seen.rows` are `Item`s, which hold none since D5). Whether law 39's "a read
can give it back" is owed to the part's readers is not a session's to answer.

### 7. `theCodeDoesNotCheckBasedOn` is said of `judge` alone

`R5Break4.lean`:

```lean
theorem judge_reads_no_basedOn (b : BaseRecord) (s : State) (a : Act) (f : List (Id × Nat)) :
    judge Table.v5 b s (a.withBasedOn f) = judge Table.v5 b s a := rfl

theorem theStatement : theCodeDoesNotCheckBasedOn :=
  fun b l a f _ => judge_reads_no_basedOn b l.state a f

/-- MUTANT: the line holds `:based-on` against its state before it judges. -/
def answerM (b : BaseRecord) (l : Line) (a : Act) : Answer :=
  if a.basedOn.any (fun p => (find l.state.started p.1).isNone) then .judged (.refused .code)
  else l.answer Table.v5 b a

#guard … lL.answer Table.v5 bL (row1.withBasedOn [(⟨.picked (.person 9) 5 1, 0⟩, 3)]) == .judged .taken &&
  answerM bL lL (row1.withBasedOn [(⟨.picked (.person 9) 5 1, 0⟩, 3)]) == .judged (.refused .code)

theorem answer_fresh (b : BaseRecord) (l : Line) (a : Act) (f : List (Id × Nat))
    (h : l.held a.id = none) :
    l.answer Table.v5 b (a.withBasedOn f) = l.answer Table.v5 b a
```

The statement is proved by `rfl`, of every state, and its hypothesis `nextActAt` is not used: it
reads neither the reached lines nor `Line.answer`, so it stays true under any line. Law 39's "the
code … holds it against nothing" is of the code, and the line reads the act before the judge does
(`Line.answer`), where `:based-on` is in fact read (`Act.sent`, the `.again`/`.used` answer, which
the comment names). A line that refuses on `:based-on` (`answerM`) makes the statement true.

**The mend it needs:** say it of the line. `answer_fresh` is what the core gives and is proved
here: under an id the line does not hold, `l.answer (a.withBasedOn f) = l.answer a`. The state
after the step is then the same too (worked by hand: `State.take` and `judgingPoint` read no
`:based-on`; not written).

**By hand, the form.** The law: "It is a map from an id to a whole number and holds nothing else …
The code checks that form." The field is `List (Id × Nat)`, and the comment says "no check is left
to the judge". Two numbers under one id are a value of the type and no map; the statement says the
act is judged as any other, and the core takes it (`R5Break4.lean`,
`row1.withBasedOn [(S5, 1), (S5, 2)]`, `.judged .taken`). Either the type is the form (then the
statement is right and the law's "map" is a list of pairs), or one check is left and the statement
pins it away. One step: the type admits `[(i, 1), (i, 2)]`; `judge_reads_no_basedOn` covers it.

## Core wrong

None. So nothing for the cut of 16 December, and no line was added to `R5/next-edition.md`.

## Settled, not counted

- K274 (`next-edition.md`, first line): "a part's rule may read it" has no rule in the core; the
  statement's comment names it.
- D6 (`next-edition.md`, "mend after the read · laws 25, 35"): `maySee` lets an agent or a stored
  reaction see what everyone holds; it is what makes conjunct 2 of
  `replacesNamesARowOfItsCellAndNeedsSee` wider than conjunct 3 for a sender that is no person.

## What was assumed

- `ReachedLane` for the lines of `R5Break1.lean` and `R5Break4.lean` is shown by evaluation of its
  three parts (`okE`, the run from `Whole.empty`, `lanes.line 5`), as the pairs do, not by a proof
  term.
- `hyps` was written by hand from the two statements; the controls (`good`, `goodS`: every
  hypothesis, taken) are its check.
- The other nine statements of the section, and the other sections, were not read.
- Time: the brief's twenty minutes were not measured; 24 tool rounds.
