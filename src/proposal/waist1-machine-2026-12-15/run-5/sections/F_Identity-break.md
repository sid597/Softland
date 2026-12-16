# F_Identity: the break (stage 3, step 2), on `Frozen: 28c5f962`

Read (5, rule 7: the four whose text changed in this run and the new one):
`everyActOnTheFixedPathIsSigned`, `anActOnAPartOrThePolicyIsUnsigned`,
`aRevokedKeyStopsWorkingWithinTheDoorsLag`, `everyKindSitsWhereTheTableSays`,
`theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay`.

| | Count | Checked in Lean | Worked by hand |
|---|---|---|---|
| holds | 4 | 0 (a probe by evaluation, no proof) | 4 |
| the statement is weak | 0 | 0 | 0 |
| the core is wrong | 1 | 1 | 0 |
| settled by the map, `next-edition.md` or LawsCheck | 0 | | |

The judge: `lake env lean` from `proofs/`, on three scratch files under
`proofs/.lake/scratch/F_Identity/`. No `lake build` was run. The built
library was fresh (`Laws/F_Identity.olean` 19:38:49, its source 19:38:49).

- `break5-thm.lean`: exit 0, 0.50 s, 519 MB; prints
  `'R5FBreakThm.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false' depends on axioms: [propext]`.
- `break5.lean`: exit 0; its four `#guard`s pass.
- `break5-probe.lean`: exit 0; `(28, 35, 7350)`, `178`, and `[]` four times
  (28 reached lines, 35 acts, 7,350 instances that `nextActAt`'s stamp
  admits, 178 of them taken, no instance failing statements 1, 2, 4 or 5).

## One row per statement

| Statement | Verdict | The way | The mark | The smallest case |
|---|---|---|---|---|
| everyActOnTheFixedPathIsSigned | holds | `mustSign` (`Core.lean:1669`) read against the hypothesis, case by case: a line that is the base is not `unmade` and `isBase` is true; a lane whose owner state turns signatures on holds an owner state, so it is not `unmade`; `unmade` with a signing owner state in the act is `mustSign`'s first branch. `signed` (`:1234`) then reads the keys of `base.at now.base`, the point `policyFor` reads | by hand; the probe finds no failing instance | tried: her seat at deploy with no key and with key 99 (the mender's `F5`), a stored reaction on the fixed path, the seat that leaves signatures off, a lane born with signatures on |
| anActOnAPartOrThePolicyIsUnsigned | holds | every reader of the key is `signed`, read at four places (`Core.lean:1833, 2032, 2093, 2096`; `grep sender.key` finds no other). 2093 is `mustSign`, the first hypothesis. 2096 is `onKeys`, the second. 2032 is a start of a key: with `onKeys` false the act is not in a person's record, so `placed` fails whatever the key. 1833 is a voice: `voiceSigned` (`:1649`) is true only where `isBase` or the owner state signs, and a voice off the fixed path fails `placed` | by hand; the probe varies five keys on every instance, none differs | tried: way 7 in the policy at deploy, a row in lane 5, a key started in the policy, a key ended from the policy and from the fixed path |
| aRevokedKeyStopsWorkingWithinTheDoorsLag | holds | hypotheses 3 and 4 give `n ≤ a.stamp.base`; the judging point is the later of the stamp and what the place reached, so the key is not in the policy read there; `mustSign` holds since signatures are on; `Backed` fails. It follows from statement 1 | by hand. Assumed, not read: `Stamp.later` does not lower the base point | the mender's `F5`: key 11 revoked at deploy, her seat signed with it refused |
| everyKindSitsWhereTheTableSays | holds | the changed clause only ("started only in the base"): all 13 kinds it names have `baseOnly := true` in `Table.v3` (`Core.lean:2954-3026`; `.v5` is `.v3` with made ids, `:3061`); `startBacked` asks `!e.baseOnly ‖ inBase t started ln` (`:1941`); `inBase` is false of a line that says it is a lane (`isBase`, `:872`); `judge` passes `s.line` to `Backed` (in `judge`, `:2490` on). D8's two kinds sit in the policy in the table. The other clauses are run 4's text and were not re-derived | by hand; the probe is weak here (few acts of these kinds are taken in the pool) | tried: a cap, a pace, the distances and a sign-in way sent at lane 5; a key at lane 5 (the mender's `F5`) |
| theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay | **the core is wrong** | `Backed`'s sign-in test (`Core.lean:2083-2091`) passes a stored reaction (`t.causes && a.sender.who.isReaction`) before it reads `a.sender.deploy`. So a stored reaction's act whose outcome names the deploy is taken wherever the same act without it is taken: in a lane, and after the base has a sign-in way | **checked in Lean**, a theorem: `R5FBreakThm.theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false` | below |

## The break: `theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay`

**The law.** Law 23: "The gate takes that outcome only in the base, only from
the base's first owner, and only until its policy has ever held a sign-in way:
once one is added, the deploy's outcome is refused for good." The cause map's
D1, "Must not open": "The deploy's outcome in a lane; after a way was added
and ended; from anyone but her". The statement says the law's sentence: a
taken act whose outcome names the deploy is at the base, at a line that never
started a sign-in way, from the first owner.

**The history** (nine arrivals from the empty machine, then the act):

1. The base's first acts, `ReachedExamples.firstActs`: person 1's key 11, her
   seat, her voice, way 7 (the lock closes here), the door's entries for
   persons 1 and 4.
2. Person 1 makes lane 5 (`mk5 (pers 1) 10 1 4`).
3. Person 1 writes a row on part 5 (`wr`).
4. Person 1 lends write on part 5 to stored reaction 3, from her ownership
   (`lendRx`).
5. The act: reaction 3's row on part 5, caused by her row, standing on that
   lend, with `sender := { who := .reaction 3, deploy := true }` (`rxRow`).

`judge Table.v5` takes act 5 at the reached lane 5, which is not the base,
beside a base that has started a sign-in way. Without the flag the verdict is
the same (`break5.lean`, third `#guard`): the flag is read by nothing there.
Run through the line itself, all four acts at lane 5 are taken, and the
lane's record keeps the reaction's act with its outcome still naming the
deploy (`break5.lean`, first and fourth `#guard`).

**Why "the core is wrong" and not "the statement is weak".** The statement
says what law 23 says of the outcome, and the frozen core takes an act that
carries it in a lane. The other reading: a stored reaction signs in through
nothing ("the core's runner signs in through none", `Core.lean:2081`), so
its act has no sign-in outcome and the law's sentence is not about it. Under
that reading the statement says more than its law and gains one hypothesis.
The frozen core cannot change in this run, so both readings lead the mender
to the same text; which is right is the next edition's.

**The cut of 16 December.**

- *One person and her agents reach it:* no. Arrivals 1 to 4 are one
  person's. The fifth is a stored reaction's act. No act of a person or an
  agent passes with the flag outside the lock: for them `Backed` reads it
  (`:2087`). Assumed, not shown: the runner, which sends a reaction's act
  and is not on the core (K274), never stamps the deploy's outcome.
- *Wrongly takes an act:* no. The same act without the flag is taken.
- *Touches a stored form:* yes, narrowly. The lane's record keeps a taken act
  whose sign-in outcome names the deploy (law 31's outcome is what enters a
  line).
- *In the readers' diff:* yes by the code's own mark ("(D1, edition 4)" at
  `Core.lean:2084`); the `git diff` was not run.

**Not settled.** No line of `R5/next-edition.md` names it. The cause map's
D1 wrote the order ("a stored reaction as today; an act whose outcome names
the deploy passes only if …", `cause-map.md:108`) and did not list what it
opens. `LawsCheck.lean` does not name the statement yet. The mender's report
left "a stored reaction's act at the empty base" unchecked; this is a
different case of the same sender.

**For the mender.** Two ways, the mender's to choose:

- The statement, of acts that sign in: add the hypothesis
  `a.sender.who.isReaction = false`. With it the conclusion follows from
  `Backed` (`:2087-2091`) by hand, given the mender's own assumption that a
  reached base's first item is a key.
- A line for `R5/next-edition.md` (not written by this session, which may
  write only this file and scratch): `Backed` tests the deploy's outcome
  before it lets a stored reaction through, or refuses a stored reaction's
  act whose outcome names the deploy, so that no line keeps the flag outside
  the lock.

**Still not checked, by this session either:** whether a stored reaction's
act can be taken at the empty base. If one could start an item there, the
base's first item would not be a key, `State.firstOwner` would stay `none`,
and each person's first key would pass at deploy. By hand none can: the
empty base holds nothing to stand on, an act that starts and ends nothing is
refused (`refuser`, `:2267`; the probe's first five lines), and the kinds
that need no standing ask a person or `:system` as sender. This is not a
proof.

## The Lean of the checked break

`proofs/.lake/scratch/F_Identity/break5-thm.lean` (whole file there; the
acts and the theorem):

```lean
def wr : Act := { wr5 (pers 1) 20 S5 with stamp := { base := 4 } }
def c20 : ActId := .picked (.person 1) 5 20
def lendId : Id := ⟨.picked (.person 1) 5 21, 0⟩

def lendRx : Act :=
  { id := .picked (.person 1) 5 21, sender := pers 1, place := .part 5, stamp := { base := 4 },
    starts := [{ id := lendId, kind := .lent, holder := .reaction 3,
                 payload := .body (.right ⟨5, false, true, false⟩), src := some S5,
                 hangs := true }],
    standsOn := [S5] }

def rxRow : Act :=
  let i : ActId := .caused (.reaction 3) c20
  { id := i, sender := { who := .reaction 3, deploy := true }, place := .part 5,
    stamp := { base := 4 }, cause := some ⟨c20, some (.part 5), 1⟩,
    starts := [{ id := ⟨i, 0⟩, kind := .row, holder := .reaction 3,
                 payload := .body (.row (.value 2)), slot := some (1, 2), src := some lendId }],
    standsOn := [lendId] }

def hBefore : List Arrival := made5 ++ [.lane 5 wr, .lane 5 lendRx]

def W : Whole := Whole.run Table.v5 (Whole.empty Table.v5 [5]) hBefore
def L : Line := (W.lanes.line 5).getD ⟨{}, []⟩

theorem reachedL : ReachedLane Table.v5 W.base.2 L :=
  ⟨W, 5, ⟨[5], hBefore, by decide +kernel, rfl⟩, rfl, by decide +kernel⟩

theorem theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay_false :
    ¬ theDeployIsTakenOnlyFromTheFirstOwnerBeforeAWay := by
  intro h
  have h1 := (h W.base.2 L rxRow
    (Or.inr ⟨reachedL, by decide +kernel⟩) (by decide +kernel) rfl).1
  exact absurd h1 (by decide +kernel)
```

`made5`, `S5` are `LawsPairs.F5`'s; `firstActs`, `mk5`, `wr5`, `pers` are
`ReachedExamples`'. The proof is by evaluation of a nine-act history in the
kernel and took half a second; no `sorry`, no `native_decide`, no new axiom.

## Remarks that are not breaks (by hand, not counted)

- `policyFor` (`LawsDefs.lean:42`) reads `judgingPoint .v3` of the act as
  sent, and `judge Table.v5` reads `judgingPoint .v5` of `idsOf a`. They are
  one point only because `.v5` is `.v3` with made ids and `idsOf` changes
  only `starts`. Statements 1 and 3 rest on that; it is run 4's shape.
- Statements 1 and 2 count the act that makes a lane born with signatures on
  as signed. The core's comment calls it "a session's reading: the law does
  not say" (`Core.lean:1665`). Statement 3 says nothing of that act.
  Unchanged since run 4.
- The probe is evaluation over a pool this session picked: it shows no
  instance failing, not that none exists.

## Recorded (rule 7)

F_Identity, fable: read 5. The statement is weak: 0 (0 checked in Lean, 0 by
hand). The core is wrong: 1 (1 checked in Lean, 0 by hand). Settled by the
map: 0.
