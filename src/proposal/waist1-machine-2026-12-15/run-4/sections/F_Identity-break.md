# F_Identity: the break (run 4, stage 3, step 2; fable)

Statements read: 13 (all of F: each one's text changed in this run).

| | Count | Checked in Lean | By hand |
|---|---|---|---|
| Holds (no break found) | 11 | 0 proved; 2 shown not empty | 11 |
| The statement is weak | 2 | 1 | 1 |
| The core is wrong | 0 | 0 | 0 |
| Settled by the map, `next-edition.md` or LawsCheck | 0 | | |

Judge: `lake env lean .lake/scratch/F_Identity/r4-break.lean` and
`lake env lean .lake/scratch/F_Identity/r4-probe.lean`, from `proofs/`, each
run once: no error, and `#print axioms` gives `[propext]` for
`R4F.everyKindSitsWhereTheTableSays_false`, `R4F.twoKeysRefused`,
`R4F.addsAKeyHoldsOfIt` and `R4P.countsOnceNotEmpty`. The built
`Machine/Laws/F_Identity.olean` (21:26:35) is newer than its source
(21:25:11), so the files ran against the mended statements.

"Holds" below means: I read the statement against its law and against the
frozen core's definitions and found no break. Nothing is proved; the way is
the steps named in the row.

## One row per statement

| Statement | Verdict | Way | Mark | Smallest case |
|---|---|---|---|---|
| everyActOnTheFixedPathIsSigned | holds | `mustSign` is true wherever the hypothesis holds: `signaturesOn` = `inBase ∨ ownerState.signatures`, and `inBase` is never an unmade line; `Backed` then asks `signed a si`, and `si` is `base.at` the judging point, which is `policyFor` (`judgingPoint` reads only `blindAtOwnStamp`, off in `.v3` and `.v5`; `signInAtJudging` on) | by hand | none |
| anActOnHerKeysIsSigned | holds | `Backed` asks `signed ∨ firstKey`; `firstKey` needs no end and no live key, which the hypothesis rules out | by hand | none (see the note under `onlyAPersonAddsAKeyForHerself`: its exception is wider than "her first key", and the other statement does not close it) |
| anActOnAPartOrThePolicyIsUnsigned | holds | the key is read only by `signed`, which is asked in `mustSign`, in the `onKeys` line, in `.ownKey` and in a voice's `voiceSigned`; each lies inside the two cases the statement leaves out, or the act is refused before it (a key started outside a person's record is `.code`; a voice in an unmade lane has no ownership to name) | by hand | none |
| severalKeysAreOneVoice | holds | `signed` asks only `si.keys.contains (p, k)`, and `si.keys` is `policyFor`'s | by hand | none |
| anOwnerCountsOnce | holds | first half: `weightOf` counts each member once. Judge half: nothing but `tBacked`'s voters reads a second voice, and `personsOf` then `Family.wins` is by person; the head of `standsOn` stays. **Not empty**: `R4P.countsOnceNotEmpty` | by hand; not empty checked in Lean | person 1 makes lane 5, two voices for its close, close citing both: taken; citing the first: taken; citing none: refused |
| aRevokedKeyStopsWorkingWithinTheDoorsLag | holds | the judging point's base is at least the stamp's, so at least `n`; `b.at` past the end reads the last point, also at least `n`; then `signed` is false and `mustSign` true. It follows from `everyActOnTheFixedPathIsSigned` and arithmetic | by hand | none |
| theBasesRecordIsItsLinesPolicy | holds | `baseStep` appends `policyOf l.state` exactly when the state's policy or a record changed, and a step that takes nothing leaves the state; conjuncts 3 to 5 are `policyOf`'s `liveOf` filters, read of the core's definition (a `policyOf` that kept an ended key would break them) | by hand | none |
| everyKindSitsWhereTheTableSays | **the statement is weak** (off its law: false of a history the laws allow) | the new clause, `st.kind = .lent → ∃ it ∈ started, st.src = some it.id ∧ it.place = a.place`, is said of every lend. A right on a part lent from an **ownership** sits on the part (laws 28, 29, 34), and the ownership sits on the fixed path (law 17). `placed` asks "where its source sits" only of a lend that carries no right on a part (a hand, a right to make lanes) | **checked in Lean**: `R4F.everyKindSitsWhereTheTableSays_false` | person 1 makes lane 5, then lends see and write on part 5 to agent ⟨1, 9⟩ standing on her ownership: taken at `.part 5`; every item of the line sits on `.fixed` |
| noRightReachesThePolicyOrAPersonsRecord | holds | at `.policy` or `.person q` `rightNow` is `none`, so `writeOk`, `seeOk`, `.give` and the right case of `.lend` read nothing; `handOf`, a lent right to make lanes, an ownership, a voice and a release are not `carriesARight` and stay | by hand | none. Not checked: a stored reaction as sender (`actRoot` reads the head of what it stands on, which the filter can change) |
| onlyAPersonAddsAKeyForHerself | **the statement is weak** (says less than law 56) | law 56: "her first key by signing in, and any further key signed by a key she already has". One unsigned act that starts **two** keys for a person who never held one satisfies the conclusion for both starts, since "has never held one" is read of the state before the act; and `anActOnHerKeysIsSigned` says nothing of it (no live key, no end). The frozen core refuses the act (B2: `firstKey` and `.ownKey` ask for one key), so the core is right and no statement says so | by hand (a core without B2 was not built); the instance is checked in Lean: `R4F.twoKeysRefused`, `R4F.signedSaysNothing`, `R4F.addsAKeyHoldsOfIt` | at the deployed base `d1`, person 4 (signed in, no key) starts keys 44 and 45 in one act with no key |
| onlyAPersonSaysWhoseAgentIsHers | holds | `.ownRecord` and `placed` give the sender's own record; `payloadOk` under `madeIds` gives `n.person` = the sender; the one ender is `.recordOwner` | by hand | none |
| anAgentIsOnePersonsAgent | holds | an `agentOf` item is started only by the act above, in the base (`baseOnly`), so its place is `.person n.person`; a deploy writes none | by hand | none |
| aLendToAnAgentNotHersNeedsTheRightToGive | holds | `.lend` to an agent asks `s.give ∨ si.agents.contains (n, p)`; a hand and a right to make lanes ask `toOwnAgent`; `srcItem` is in `stood`. **Not empty**: the lend of the break above is one (no fact kept for agent ⟨1, 9⟩) | by hand; not empty checked in Lean | as in the row of `everyKindSitsWhereTheTableSays` |

## For the mender (the one checked break)

`everyKindSitsWhereTheTableSays`: the lend's clause holds only of a lend
that carries no right on a part. As the core has it (`placed`, neon's B2b):
a lend whose payload is not `.body (.right _)` sits where its source sits;
a lend of a right sits on a part (and `lent` was taken out of the on-a-part
clause, so for a lend of a right nothing is said now). The comment's "a
voice's ownership lent on the fixed path" has no taken case: the same lend
at `.fixed` is refused (`example` after the theorem).

By hand, not for the mender's count: `onlyAPersonAddsAKeyForHerself` could
add that a taken act not signed by a key the base holds for her starts one
key.

## The Lean of the checked break

`proofs/.lake/scratch/F_Identity/r4-break.lean`, section 1:

```lean
def hMake : List Arrival := [.lane 5 (mk (pers 1) 10 1)]
def l1 : Line := laneOf t5 hMake
def b1 : BaseRecord := (wOf t5 hMake).base.2

def lendOwn : Act :=
  let i : ActId := .picked (.person 1) 0 30
  let src : Id := seatOf (pers 1) 10
  { id := i, sender := pers 1, place := .part 5,
    starts := [{ id := ⟨i, 0⟩, kind := .lent, holder := .agent ⟨1, 9⟩,
                 payload := .body (.right ⟨5, true, true, false⟩), src := some src,
                 hangs := true }],
    standsOn := [src] }

theorem reachedL1 : ReachedLane t5 b1 l1 :=
  ⟨wOf t5 hMake, 5, ⟨d1, [5], hMake, d1_ok, by decide +kernel, rfl⟩, rfl, by decide +kernel⟩

theorem nextLendOwn : nextActAt t5 b1 l1 lendOwn :=
  Or.inr ⟨reachedL1, by decide +kernel⟩

theorem lendOwnTaken : judge t5 b1 l1.state lendOwn = .taken := by decide +kernel

theorem everyKindSitsWhereTheTableSays_false : ¬ everyKindSitsWhereTheTableSays := by
  intro h
  obtain ⟨st, hst, hk⟩ : ∃ st ∈ lendOwn.starts, st.kind = .lent := by decide +kernel
  obtain ⟨it, hit, _, hpl⟩ := (h b1 l1 lendOwn nextLendOwn lendOwnTaken st hst).2.1 hk
  have hall : ∀ it ∈ l1.state.started, it.place ≠ lendOwn.place := by decide +kernel
  exact hall it hit hpl

example : judge t5 b1 l1.state { lendOwn with place := .fixed } ≠ .taken := by decide +kernel
```

`d1`, `mk`, `pers`, `seatOf`, `wOf`, `laneOf` are those of
`Machine/Reached.lean` (`ReachedExamples`). The two-keys instance is section
2 of the same file; the two voices of one owner are `r4-probe.lean`.

## Recorded (rule 7)

F, fable: weak 2 (1 checked in Lean, 1 by hand); core wrong 0; settled by
the map 0. Row 25 of the map says "a lend sits where what it is lent from
sits", of a lent hand; the break is of the clause the mend wrote from it, a
right lent from an ownership, which the map does not hold.
