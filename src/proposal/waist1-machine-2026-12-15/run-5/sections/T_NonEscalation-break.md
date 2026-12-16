# T_NonEscalation: the break (stage 3, step 2), on `Frozen: 28c5f962`

Read: 1 statement, `nonEscalation` (its text changed in this run: part 1 and
part 4), with its pairs (`LawsPairs/T_NonEscalation.lean`, `T6`) and laws 16,
17, 21, 22, 24, 32, 52, 53, 56, 60 at the sixth pass. The mend's report was
read after the view was formed.

| | checked in Lean | by hand |
|---|---|---|
| the statement is weak | 1 | 1 |
| the core is wrong | 0 | 0 |
| settled by the map, `next-edition.md` or LawsCheck | 0 | 0 |

Judge, from `proofs/`:
`lake env lean .lake/scratch/T_NonEscalation/break5b.lean` (the theorem; last
line of output: `'Break5T.nonEscalation_false' depends on axioms: [propext]`,
no error) and `lake env lean .lake/scratch/T_NonEscalation/break5.lean` (the
guards and the probes of part 4; no error). No `lake build` was run.

## The statement

| Statement | Verdict | The way | Mark | Smallest case |
|---|---|---|---|---|
| nonEscalation | **the statement is weak** (off its law: it is false of a core that does what laws 16, 23 and 53 say) | part 1 reads `takesT l.state a`, the act as sent, while the judge, the record and part 1's own `backedByTheirOwners … (Table.v5.idsOf a)` read the ids the gate makes; `takesT` asks `firstSeat` of the ids as sent | **checked in Lean**: `Break5T.nonEscalation_false : ¬ nonEscalation`, axioms `[propext]` | the base after `firstKey1` (one act from the empty machine); the first owner's seat act with its two starts sent under `⟨p1 2, 7⟩` and `⟨p1 2, 8⟩`, its owner state naming the seat by the id the gate makes (`seat1`). Taken with no voice; `takesT` says it takes T; the line has no owner state, so `backedByTheirOwners` has no witness |
| nonEscalation, part 4 | **the statement is weak** (says less than law 24) | a lend to everyone is asked nothing but the right to give: for `st.kind = .lent`, `st.holder = .everyone` the clause needs only `q.give = true`; the new clause on everyone is said of `.given` alone | **worked by hand** (steps below); the frozen core refuses such a lend (probe (d), `#eval`) | person 4 holds a named give with give on part 5 and lends see on part 5 to everyone |

### 1. Part 1 reads `takesT` of the act as sent (checked in Lean)

What shows it, in `break5b.lean` and `break5.lean`:

- the hypotheses hold together: `reachedB1 : ReachedBase Table.v5 b1 l1`
  (`Whole.pointsExist` of `[.base firstKey1]` from `Whole.empty`, by
  `decide +kernel`); the act stamped at `b1.length - 1` (`nextActAt`'s base
  half); `voicesAtTheirDefaults l1.state` (no owner state).
- `#eval (l1.answer Table.v5 b1 seatRaw, takesT l1.state seatRaw, takesT l1.state (Table.v5.idsOf seatRaw))`
  gives `(judged taken, true, false)`.
- `#eval (l1.answer Table.v5 b1 seatMade, takesT l1.state seatMade)` gives
  `(judged taken, false)`: the act as `ReachedExamples.seated1` sends it is
  outside part 1, as the mend's report says. Only an act whose own ids are not
  the made ones falls in.

Why it is the statement's and not the core's: by law 53 at the sixth pass an
act's own items are named by their place, and by law 54 the gate makes each
item's id; the judge reads `Table.v5.idsOf a` and takes the first owner's seat
act without voices, as laws 16 and 23 ask. Nothing is wrongly taken. The
statement says of that taken act that voices back it.

The mend is one word of the statement: `takesT l.state (Table.v5.idsOf a)`
(checked: it is `false` on this act, `break5.lean`'s fourth guard). The
mender then checks that `takesT`'s `firstSeat (({} : SignIns).atDeploy s)`
and the judge's read the same sign-ins on the act as kept; this breaker did
not.

**On rule 6.** The cause has a line in `R5/next-edition.md` ("mend after the
read (neon's B13) … D1 … `LawsDefs.takesT` asks `firstSeat` of the act as
sent"). That line does not mend it and says whose it is: "which table's ids a
statement reads is the statement's to say". The first mend of T did not take
it up (its report: "D1's `takesT` … keeps the first owner act out of part
1"). So it is counted here as a break of the statement and goes back to the
mender; the frozen `takesT` is not asked to change. If the runner reads the
line as settling it, the count is weak 0 checked, settled 1, and
`nonEscalation` goes to its prover false.

One person and her agents reach the history (the first owner alone, at
deploy). It is not a fault of the core: no act is wrongly taken and no stored
form is touched.

### 2. Part 4 says nothing of a lend to everyone (worked by hand)

Law 24: "The right to give reaches named parties. Giving to everyone is apart
from it: until a permission can carry that, only an owner gives to everyone."
Part 4 reads a lend to another party as a passing of a right (it asks
`q.give`), so the sentence reaches a lend.

Steps. Take a line where person 4 holds a live named give `it` with see and
give on part 5, and the act `a` of person 4 that starts one `.lent` item, held
by `.everyone`, of see on part 5, `src = it.id`. Part 4's clause for that
start: `it ∈ started`, `st.src = some it.id`, `it.heldBy (.person 4)`, `stands`,
`rightNow … = some q`, `r.within q`, and, since `st.holder ≠ a.sender.who` and
`toHerOwnAgent = false`, `q.give = true`: all hold. The last conjunct,
`st.kind = .given → …`, is true for nothing, the start being `.lent`. So a
core that took this act would not be caught by part 4, and no other part
speaks of it. No mutant was built in Lean.

The frozen core refuses it, and refuses the owner's too
(`break5.lean`, probe (d): `[taken, refused backed]` and
`[taken, taken, refused backed]`). A mend: say the clause on everyone of every
start it reads (`st.holder = .everyone → st.kind = .given ∧ it.kind = .ownership ∧ it.holder = a.sender.who`).

## What held

Probes of part 4's new clause, `break5.lean`, section 2, each an `#eval` of
the verdicts on `T6`'s lane (the last verdict is the probe's):

| Probe | Verdict | Reads |
|---|---|---|
| (a) person 4, holding give only through the give to everyone, gives to everyone from it | refused, backed | as part 4 asks |
| (b) owner 1 gives to everyone from the give to everyone, not from her ownership | refused, backed | as part 4 asks; the clause pins "from her own ownership", and the core agrees |
| (c) owner 1 gives herself, then to everyone from that | refused, backed; refused, live | as part 4 asks |
| (d) a lend to everyone, by the owner and by person 4 | refused, backed (both) | break 2 above |
| (e) person 4 lends from the give to everyone to an agent | refused, backed | D6: nothing is lent from what everyone holds |
| (f) person 4 gives herself from the give to everyone, with and without give | refused, backed (both) | law 24, "nobody raises her own standing" |

Part 1's signing clause reads `mustSign Table.v5 j.act l.state.started` with
no line (`ln := .notSaid`), where the judge gives the line. At the base with
signatures off in the first owner state, and at the base as `firstActs`
leaves it, both readings are `true` (`break5b.lean`, section 3), and an
unsigned voice is refused there. No break. Not checked for a line that holds
a `.lane` item and is the base (none is reached, by `isBase`'s reading;
assumed).

Parts 2, 3 and 5 were read against laws 56, 22 and 21 and no history was run
against them; their text did not change in this run.

## The Lean of the checked break

`proofs/.lake/scratch/T_NonEscalation/break5b.lean`:

```lean
def w1 : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) [.base firstKey1]
def l1 : Line := w1.base.1
def b1 : BaseRecord := w1.base.2

def seatRaw : Act :=
  { id := p1 2, sender := atDeploy (some 11), place := .fixed,
    stamp := { base := b1.length - 1 },
    starts := [{ id := ⟨p1 2, 7⟩, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := ⟨p1 2, 8⟩, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seat1, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }

theorem reachedB1 : ReachedBase Table.v5 b1 l1 :=
  ⟨w1, ⟨[5], [.base firstKey1], by decide +kernel, rfl⟩, rfl⟩

theorem notBacked (now : Stamp) (a : Act) (h : ownerState l1.state.started = none) :
    ¬ backedByTheirOwners l1 now a := by
  rintro ⟨x, os, hos, _⟩
  rw [h] at hos
  cases hos

theorem nonEscalation_false : ¬ nonEscalation := by
  intro h
  have h1 := (h b1 l1 seatRaw (Or.inl ⟨reachedB1, fun _ => rfl⟩) (by decide +kernel)).1
    (by decide +kernel)
  exact notBacked _ _ (by decide +kernel) (h1.1 (by decide +kernel)).1

#print axioms nonEscalation_false
-- 'Break5T.nonEscalation_false' depends on axioms: [propext]
```

## Recorded (rule 7)

T: weak 2 (1 checked in Lean, 1 by hand); core wrong 0; settled by the map 0
(the checked one stands beside a line of `next-edition.md` that passes it to
the statement; see "On rule 6").
