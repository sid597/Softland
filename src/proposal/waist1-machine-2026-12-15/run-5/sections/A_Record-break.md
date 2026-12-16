# A_Record, stage 3 break (run 5, on `Frozen: 28c5f962`)

Fable, 16 December 2026. Only job: to break. No file of the machine changed.
Scratch: `proofs/.lake/scratch/A_Record/r5_s2_mutant.lean`,
`proofs/.lake/scratch/A_Record/r5_s4_search.lean`, each run with
`lake env lean <file>` from `proofs/` (exit 0, no error, no `sorry`; outputs below).

## Read, and the counts (rule 7)

Statements read: 4 (`everyJudgedActIsKept`, `aTakenActWritesOnlyAtItsOnePlace`,
`anActInTheBaseIsJudgedAtItsOwnPosition`, `aVerdictReadsOnlyThePersonsItNames`).

| | count | checked in Lean | worked by hand |
|---|---|---|---|
| holds | 3 | 0 (one searched in Lean, no proof) | 3 |
| the statement is weak | 1 | 1 | 0 |
| the core is wrong | 0 | 0 | 0 |
| settled by the map, `next-edition.md` or LawsCheck | 0 | | |

Nothing for `next-edition.md`: no fault of the core found.

## One row per statement

| Statement | Verdict | The way | Mark | The smallest case |
|---|---|---|---|---|
| `everyJudgedActIsKept` (D2) | holds | read against `Line.answer`, `Line.step`, `Line.held`, `Line.laneOf` (`Core.lean` 2631-2700), clause by clause; edition 3's `Line.answer` as a mutant | worked by hand | none |
| `aTakenActWritesOnlyAtItsOnePlace` (D7) | **the statement is weak** (says less than laws 53 and 29, which its comment cites, and less than D7's own words) | two mutants of `State.take` under which the statement holds wherever it holds of the frozen core | **checked in Lean** (`r5_s2_mutant.lean`: `mutant_passes`, `mutant1_passes`, `mutant2_passes`, 8 guards) | lane 3 after owner 1's give of one exact cover to person 4; person 4's lend of it to her agent (`AfterRead.Neon.d7GiveForAg`, `d7LendAg`) |
| `anActInTheBaseIsJudgedAtItsOwnPosition` (D10) | holds | read against `baseStep` (`Core.lean` 2762), `Stamp.later`, `State.take`'s clock, `Whole.empty`; the mend's guards in `A5` | worked by hand | none |
| `aVerdictReadsOnlyThePersonsItNames` | holds (no break found) | every read of `si.` and `pol.` in `Core.lean` held against `Policy.sameFor`; then a search in Lean | worked by hand; the search ran in Lean and is not a proof (`r5_s4_search.lean`) | none in 203,419 agreeing pairs |

## The weak one: `aTakenActWritesOnlyAtItsOnePlace`

The `Table.v5` conjunct says `ended = s.ended ++ a.ends ++ used` and asks of
each `u ∈ used` only a test. The test is wider than what the core ends
(`usedBy`, `Core.lean` 2555) and than what D7 writes ("each right it stands on
that a start names as its source and whose right now covers one exact act, and
each right above it in its chain of lends whose cover is that exact act"), and
nothing in the statement says that anything is ended at all.

1. **A cover is "used" by any act that stands on it.** The statement's second
   disjunct asks: `i ∈ a.standsOn`, `u = i` or above it, and the item's right
   now covers *some* exact act. It leaves out three things the core holds:
   that `i` is the source of a start that is a write (not a permission, not a
   narrowing), that the cover is of *this* act (`r.reaches a`), and that a
   right above it covers that same exact act (`xr.covers == r.covers`). So a
   core in which a lend, a give or a narrowing made from a cover ends the
   cover passes. Laws 24, 26 and 29 forbid that (the readers' B9 and B10;
   the frozen guard `readNeon5_d7_lendAndNarrowKillExactCover`).
   Checked: `mutant1_passes`; and under the mutant the lend ends the cover and
   the one exact act it was for is refused, where the core takes it.
2. **Nothing has to be ended.** `used = []` meets the conjunct. Edition 3's
   `take`, which ended only what the act named, passes the statement as it is
   now said, so the statement does not say what D7 changed. The comment says
   "a taken act ends what it used" and cites law 53 ("a voice is used up by the
   one act it lets through"); the Lean says only "and nothing else".
   Checked: `mutant2_passes`; under it her voice for sign-in way 7 is not in
   `ended` and still `stands` after the act it let through is taken.

Both come from one theorem: any list of used ids that meets the statement's
test passes (`mutant_passes`). Counted once.

For the second mend, what would close it (the mender's to choose): in the
cover's disjunct, `i` the source of a start of `Table.v5.idsOf a` that is not a
permission or a narrowing, `r.reaches (Table.v5.idsOf a) = true`, and for a
right above, the same cover as `i`'s; and the positive half, where it is this
statement's to say and not D's (law 53) or E's (law 29): each voice the act
stands on that agrees to it, and each such cover, is in `ended` after the act.

The voice's disjunct is tight: it is the core's test word for word (`u ∈
a.standsOn`, a voice, `.names (contentOf (Table.v5.idsOf a)) _`).

### The Lean (`proofs/.lake/scratch/A_Record/r5_s2_mutant.lean`)

```lean
/-- The statement, word for word, said of any step function. -/
def stmtWith (stp : Table → BaseRecord → State → Act → State × Verdict) : Prop := …
example : stmtWith Machine.step ↔ aTakenActWritesOnlyAtItsOnePlace := Iff.rfl

/-- The core's step with another list of what a taken act used. -/
def stepU (U : State → Act → List Id) (t : Table) (base : BaseRecord) (s : State) (a : Act) :
    State × Verdict :=
  let v := judge t base s a
  let now := judgingPoint t s a
  (if v == .taken then
     { s.take (t.idsOf a) now (actRoot a s.started (base.at now.base).agents) with
       ended := s.ended ++ (t.idsOf a).ends ++ U s (t.idsOf a) }
   else s, v)

-- the core is the mutant with the core's own list
example (t base s a) : stepU usedBy t base s a = Machine.step t base s a := …

theorem mutant_passes (U : State → Act → List Id)
    (hU : ∀ s a u, u ∈ U s (Table.v5.idsOf a) → usedOk s a u)
    (H : stmtWith Machine.step) : stmtWith (stepU U)

def usedM (s : State) (a : Act) : List Id :=
  a.standsOn.filter (fun i =>
    match find s.started i with
    | some it =>
      (match rightNow s.started it a.place with
       | some r => (match r.covers with | .exact _ _ => true | .part _ => false)
       | none => false)
    | none => false)

theorem mutant1_passes (H : aTakenActWritesOnlyAtItsOnePlace) : stmtWith (stepU usedM)
theorem mutant2_passes (H : aTakenActWritesOnlyAtItsOnePlace) : stmtWith (stepU (fun _ _ => []))

-- mutant 1 against laws 24, 26, 29 (sC: lane3 after d7GiveForAg)
#guard (Machine.step .v5 b0 sC d7LendAg).2 == .taken && (stepU usedM .v5 b0 sC d7LendAg).2 == .taken &&
  d7LendAg.standsOn.contains d7ExId
#guard !(Machine.step .v5 b0 sC d7LendAg).1.ended.contains d7ExId
#guard (stepU usedM .v5 b0 sC d7LendAg).1.ended.contains d7ExId
#guard judge .v5 b0 (Machine.step .v5 b0 sC d7LendAg).1 (d7Row (ag 4 9) 572 d7LendId) == .taken
#guard judge .v5 b0 (stepU usedM .v5 b0 sC d7LendAg).1 (d7Row (ag 4 9) 572 d7LendId) != .taken

-- mutant 2 against law 53 (A5's xV, aW: the act that adds sign-in way 7)
#guard (stepU (fun _ _ => []) .v5 xV.2 xV.1.state aW).2 == .taken &&
  (Machine.step .v5 xV.2 xV.1.state aW).1.ended.contains ⟨p1 3, 0⟩ &&
  !(stepU (fun _ _ => []) .v5 xV.2 xV.1.state aW).1.ended.contains ⟨p1 3, 0⟩ &&
  stands (stepU (fun _ _ => []) .v5 xV.2 xV.1.state aW).1.started
    (stepU (fun _ _ => []) .v5 xV.2 xV.1.state aW).1.ended ⟨p1 3, 0⟩
```

Output of `lake env lean .lake/scratch/A_Record/r5_s2_mutant.lean`:

```
'R5BreakA.mutant1_passes' depends on axioms: [propext, Quot.sound]
'R5BreakA.mutant2_passes' depends on axioms: [propext, Quot.sound]
```

The two theorems are conditional ("if the statement holds of the core, it
holds of the mutant"): the statement is not yet proved on edition 4, so that
is the form a mutant claim can take before the prover. `lane3` is a state
written by hand (the frozen file's); the statement is said of every state.

## The three that hold, by hand

**`everyJudgedActIsKept`.** Clause 2's lane test and `Line.answer`'s match agree
case by case: at `.base` the id's lane against `t.code.baseLane`, at `.lane n`
against `n`, at `.notSaid` against `l.laneOf` when it is some, and nothing
asked of an id with no lane (a caused id); `ownLaneOf` gives those three
values. Clause 6's three disjuncts each land on a refused answer whichever
test fires first (`idOk`, the lane, the cause). Clause 7: `Table.idsOf` changes
only `starts`, so an act whose id is not its sender's own is kept with `idOk`
false; `held` and `laneOf` (it reads taken acts) do not see it. Edition 3's
`Line.answer` fails clause 6 at a lane that has taken nothing (the mend's
guard in `A5`), so the statement says D2. Not counted, by hand: clause 6 says
`∃ w, refused w` where the comment says "in the code's name"; run 4's words,
no law names the word.

**`anActInTheBaseIsJudgedAtItsOwnPosition`.** Conjuncts 1 and 2 are `baseStep`
with `Table.v5.baseAtOwnPosition = true` (`Core.lean` 3028). Conjunct 3 is the
hypothesis and the stamp just set (`nextActAt`'s base half), conjunct 5 is
`b ≠ []`; both true, both light. Conjunct 4 is the one with content: it needs
that at a reached base no place's clock has a base point above
`b.length - 1`. By hand: `Whole.empty` starts with one point and no clock;
`baseStep` stamps every act at the then newest point; `State.take` sets the
place's clock to the later of that and the old clock, coordinate by
coordinate; the record only grows; a lane's arrival does not touch the base's
line. For the prover: that invariant, by `reached_of_step`. A core that
stamps `b.length` (edition 3) fails conjunct 2 (the mend's last D10 guard).

**`aVerdictReadsOnlyThePersonsItNames`.** Every read of the base in `judge`
(`grep` of `si.` and `pol.` in `Core.lean`): ways, `maxLends`, cap, global
rules, `lanesByRight` (asked whole by `sameFor`); `signed` (her keys, the
sender's); `si.agents.contains (n, p)` for an agent a start is held by (1939,
1981) and `agents.find?` for the sender (`actRoot`, `writerOf`, `mayMake`),
all agents the act names; `signedIn` and `keys` for a person an ownership is
started for or who holds a seat (2276, `mayMake`); `makers` by the sender
(`mayMake`, `draftPairs`, under `readsItsMakers`) and ending at a named
person. `deployOpen` and `firstOwner` come from the state (`Policy.atDeploy`,
`SignIns.atDeploy`), both off in a lane, and `sameFor` does not ask them of
the base: the search flips them in the base and no verdict moves. The reads of
persons for an act on a part sit behind `placed`, as in run 4.

The search (`r5_s4_search.lean`): three reached lines of lane 5 from
`firstActs` (empty; made by person 1; after her lend to her agent, both
taken), 28 acts (making acts by persons 1, 4, 7, two agents, a deploy sender
and a signing sender, for owners 1, 4, 7; rows by a person, a stranger and
two agents; two lends to agents; a give), 3 bases, every pair of 37 changes to
the base (sign-in standing, keys, makers by person and by agent, agents, the
deploy's lock and first owner, the door's pace and distances). Output:

```
(344988, 203419, 37201, [])     -- cases, agreeing by sameFor with another policy, of those taken, breaks
35                              -- (line, act, base) taken
252                             -- of
```

What it does not cover: a draft (a lane an agent made), an owner act that adds
a seat, a start of a lane or an ownership sent at a part, a reaction or a run
as sender. The statement is not proved here; that is the prover's.

## Settled

None. The cause D7 is on the map, but the weakness is of the statement as the
stage 3 mend said it, on no list. `next-edition.md`'s line "older75 tier 1 ·
Shape · D7" is of another statement (`theGateEndsOnlyWhatIsNamed`).

## The cut of 16 December

No "core wrong", so nothing to tag.

## Rules

Two scratch files written with the Write tool under
`proofs/.lake/scratch/A_Record/`; this report. No `lake build`. Read outside
the brief's list: `proofs/Machine/Edition4Pairs.lean` 1000-1062 (frozen, for
its D7 fixtures) and the mend's new pairs in `LawsPairs/A_Record.lean`.
