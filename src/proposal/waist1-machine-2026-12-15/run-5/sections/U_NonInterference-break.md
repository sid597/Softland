# U_NonInterference: the break (stage 3, step 2), on `Frozen: 28c5f962`

Read: 2 statements, `nonInterference` and `nonInterferenceForNamesNotHidden`
(their hypothesis changed in this run through `State.rightHiddenUnder`; their
doc comments changed), with their pairs (`LawsPairs/U_NonInterference.lean`,
`U5`) and laws 7, 13, 24, 25, 28, 35, 36, 39, 40, 43, 45, 46, 54, 59 at the
sixth pass. The mend's report was read after the view was formed.

| | checked in Lean | by hand |
|---|---|---|
| the statement is weak | 0 | 0 |
| the core is wrong | 0 | 0 |
| settled by the map, `next-edition.md` or LawsCheck | 3 breaks, one cause (D6), all checked in Lean | 0 |

Judge, from `proofs/`:
`lake env lean .lake/scratch/U_NonInterference/break5.lean` (`#eval`s; no
error). No `lake build` was run. No `_false` theorem was written: every break
found is settled.

## The statements

| Statement | Verdict | The way | Mark | Smallest case |
|---|---|---|---|---|
| nonInterference | the statement says its laws; **false on the frozen core, the core's, settled** (D6) | (i) `Line.rightsSeenBy` differs; (ii) her own next act gets two answers | checked in Lean (`#eval`), settled: `next-edition.md`, "mend E (pilot) … law 28 … D6", both lines, and "mend U" | lane 5, owner 1 gives everyone give (no see) on part 5, person 4 gives person 9 from it; against the line without that give, for person 7 |
| nonInterferenceForNamesNotHidden | the statement says its laws; **false on the frozen core, the core's, settled** (D6) | `Line.rightsSeenBy` differs; its last conjunct is not reached (the act names the hidden give) | checked in Lean (`#eval`), settled: the same lines | the same |

No break was found that is the statements' own, and none with a cause off the
map and `next-edition.md`.

### What is new beside the mend's own guard (settled, not counted)

The mend's `U5` guard shows the read (`rightsSeenBy`). The same pair of lines
also turns the **last** conjunct of `nonInterference`, the verdict, by the
other of mend E (pilot)'s two lines (`endBacked`'s `.giverById` and `namesSee`
take "the giver" as whoever holds the source). `break5.lean`, section 1, with
person 7 signed in by one more base act (`door 7 8`):

- `#eval (okA hG9, okA hG, bA hG9 == bA hG, (bA hG).length, …)` gives
  `(true, true, true, 6, [taken, taken, taken], [taken, taken])`: two reached
  lines of lane 5 under one base record.
- `#eval (Line.differOnlyInHiddenUnder (agentsA hG) 7 (runA hG9) (runA hG), Sent.butBefore … == …, <the give is hidden from 7>)`
  gives `(true, true, true)`.
- `end7`: person 7 ends person 4's give to person 9, standing on the give to
  everyone. `#eval ((runA hG9).answer … end7, (runA hG).answer … end7)` gives
  `(judged taken, judged (refused live))`. The judging point is 5 in both
  (below the record's length 6), and the later of its stamp and the clock of
  part 5 is the same in both (`true`).
- `namesNothingHiddenUnder … end7` is `false` at the line with the give, so
  `nonInterferenceForNamesNotHidden`'s last conjunct is not reached; that
  statement breaks on `rightsSeenBy` alone.

So for `nonInterference` the break does wrongly take an act: person 7, none of
law 28's four, ends another's give. The line "mend U" in `next-edition.md`
tags its break "wrongly takes an act or touches a stored form: no", which is
right of the read it names; the verdict half comes under mend E (pilot)'s
first line, tagged yes. One person and her agents do not reach it (three
persons). No line was added: this step writes only its report.

A third instance, the same read on a give that carries see (owner 1 gives
everyone see and give on part 6, person 4 gives person 9 see from it):
`rightsSeenBy (.person 7)` differs, `seenBy 7` and the clock of part 6 agree
(`break5.lean`, section 2). The same cause.

## The hiding as mended, read against the laws (by hand)

- `it.heldBy who`: a give to everyone is hers, so both lines hold the same
  gives to everyone. Law 28, "its holder … The same four can see it". It
  narrows the pairs of lines only by what she sees.
- The giver: `it.giver == some who`, the source held by her or by everyone,
  and standing. Law 28, "its giver while the permission she gave it from
  still stands". The old reading (any holder of the source) made every person
  a giver of what anyone gave from a give to everyone, so such a give was
  never hidden and the statement asked nothing of it. The new reading hides
  it, which is what turns the core's two readers above. The source's
  `heldBy` test adds nothing the line does not already keep (`State.take`
  writes the giver as the sender, `Core.lean:2589`, and a give is backed by
  `stood`); read, not proved.
- A lender above: unchanged, a holder (`x.holder == who`). Nothing is lent
  from what everyone holds (T's probe (e), `T_NonEscalation/break5.lean`:
  refused).
- The hypotheses hold together on reached lines: `U5`'s third guard and the
  two `#eval`s above.

Left as it was, and not this run's text: both statements are said of a person
`p` only, so what an agent or a stored reaction reads of a part given to
everyone (`next-edition.md`, "mend after the read … laws 25, 35 … D6") is
outside them. The doc comment of `twoReachedLinesOfOnePlace` still says the
next act at the base is judged at `b.length`; D10 stamps it at
`b.length - 1`, and the statements read `nextActAt`, so it is text only.

## The cut of 16 December, for the settled core fault

- One person and her agents reach it: no (owner 1, person 4, person 7).
- Wrongly takes an act or touches a stored form: the read (`rightsSeenBy`),
  no; the verdict (`end7`), yes, an act is wrongly taken and a give is ended.

## The Lean of the checked (settled) break

`proofs/.lake/scratch/U_NonInterference/break5.lean`, section 1:

```lean
def arr (h : List Act) : List Arrival := [.base (door 7 8)] ++ h.map (.lane 5)
def runA (h : List Act) : Line := laneE Table.v5 (arr h)
def okA (h : List Act) : Bool := okE Table.v5 (arr h)
def bA (h : List Act) : BaseRecord := (wE Table.v5 (arr h)).base.2
def agentsA (h : List Act) : List (AgentId × Nat) := (bA h).flatMap (·.agents)

def hG : List Act := h0 ++ [gE ⟨5, false, false, true⟩]
def g49 : Act := giveT 4 31 eid (.person 9) ⟨5, false, false, true⟩
def hG9 : List Act := hG ++ [g49]

def end7 : Act :=
  { id := lid 7 40, sender := pers 7, place := .part 5, stamp := { base := 5 },
    ends := [lmid 4 31], standsOn := [eid] }

#eval ((runA hG9).answer Table.v5 (bA hG9) end7, (runA hG).answer Table.v5 (bA hG) end7)
-- (judged taken, judged (refused live))
```

## Recorded (rule 7)

U: weak 0; core wrong 0 counted; settled by the map 3 breaks of one cause
(D6: `rightsSeenBy` for each statement, and the verdict for
`nonInterference`), all checked in Lean.
