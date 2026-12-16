# D_Owners: the break (stage 3, step 2; fable), on `Frozen: 28c5f962`

Statements read (17, those the mend changed; `votedAsSaid` is a definition, read
through its two users): onlyAPersonIsAnOwner, onlyAnOwnerActChangesTheOwnerState,
anActThatTakesTPassesInOneWay, aVoiceIsUsedUpByTheActItLetsThrough,
herVoiceIsTakenBack, votedAsSaid, anOwnerActIsJudgedByTheStateItLeaves,
onlyTheMakingOfALaneIsJudgedByThePolicy, whatOnlyTakesAwayIsAtLevelZero,
theBaseNeverCloses, whatAClosedLaneTakes, aClosedLaneStaysReadable,
aRemovalBySilenceIsTaken, anOwnerMayChallengeAnother, anIAmHereIsTakenWhileSheOwns,
whoMayMakeALaneIsThePolicys, aPersonWhoHasSignedInMakesALane.

Counts (rule 7):

- **The statement is weak: 7** (checked in Lean 1, by hand 6).
- **The core is wrong: 0** (checked in Lean 0, by hand 0).
- **Settled by the map, `next-edition.md` or LawsCheck: 0.** The one checked break
  has its cause on a line of `next-edition.md` (line 23, neon's B13, D1). That line
  does not settle it: it says "not mended: `takesT` reads no table, and which
  table's ids a statement reads is the statement's to say", and D's mend did not
  say it. T's breaker counted the same cause the same way and T's second mend
  made the change. If the runner reads the line as settling it, the counts are
  weak 6 (checked 0, by hand 6), settled 1, and the statement still goes to its
  prover false.
- Holds: 10 (by hand; two of them, anOwnerActIsJudgedByTheStateItLeaves and
  aRemovalBySilenceIsTaken, are narrowed only through `votedAsSaid`, counted there).

Judge, from `proofs/`:

- `timeout 580 lake env lean .lake/scratch/D_Owners/r5-break.lean`: no error, one
  line of output, `'R5DBreak.anActThatTakesTPassesInOneWay_false' depends on
  axioms: [propext]`. Its theorems are closed by `decide` (the kernel); its
  `#guard`s are evaluated.
- `timeout 580 lake env lean .lake/scratch/D_Owners/r5-break2.lean`: exit 0; the
  two `#eval`s print three and four `Verdict.taken`; every `#guard` passes.
- Assumed, not checked by me: that a false `#guard` fails under this toolchain
  (E's breaker checked it, `R5/sections/E_Permissions-break.md`).

Only break 1 goes back to the mender. The by-hand rows are recorded with their
steps; the facts of the core they lean on are in the two scratch files.

## One row per statement

| Statement | Verdict | The way | Mark | The smallest case |
|---|---|---|---|---|
| onlyAPersonIsAnOwner | holds | the refuser's test of an ownership (`Core.lean:2271`) is the statement's, clause by clause; the added `a.sender.who = .person p` follows from `Backed`'s sign-in test: with the lock open the base's record holds no way, so only the deploy's outcome passes, and that only from `firstOwner` | by hand | the seat at deploy (break 1's act) meets it: `#guard lA.state.deployOpen && lA.state.firstOwner == some seatRaw.sender.who` |
| onlyAnOwnerActChangesTheOwnerState | holds | an owner state starts by `tBacked` (it stands on the current one) or by `birth`: `makes` (the line is unmade, read by the line) or `firstSeat` (lock open, her act, nothing on the fixed path). At break 1's act the second disjunct holds, so `takesT` as sent does no harm here | by hand | none |
| anActThatTakesTPassesInOneWay | **the statement is weak** (off its law: false of a core that does what laws 16, 23 and 53 say) | `takesT l.state a` reads `firstSeat` of the act as sent; the judge of `Table.v5` reads it of `Table.v5.idsOf a`. The base's first owner act, sent with placeholder ids, is taken with no voice, `takesT` says it takes T, and the base holds no owner state | **checked in Lean**: `R5DBreak.anActThatTakesTPassesInOneWay_false` | the base after `firstKey1`; `seatRaw` = `seated1` with its two start ids written 77 and 78 |
| aVoiceIsUsedUpByTheActItLetsThrough | **the statement is weak** (empty at the base for the acts law 22 names) | the later line is `Line.after b (l.step … a) h` under the same record `b`, and `c` must be the next act there (`nextActAt … b`). At the base a taken act that changes the policy or a person's record adds a point to the record (`baseStep`), so no reached base pairs the later line with `b`. On a lane, and for an owner act at the base, it holds (D7: `usedBy` ends the voice, `liveWith` refuses what stands on it) | by hand; the premise checked: `#guard (baseStep Table.v5 (lB, bB) wayB).2.length == bB.length + 1` | the base after key, seat and `voiceFor7`; `way7` on that voice |
| herVoiceIsTakenBack | **the statement is weak** (silent in the lock's window) | followed through `judge` with the hypotheses: taken. But `a.sender.deploy = false ∧ verifier ∈ ways` cannot hold at the base while the lock is open (no way yet), so from her seat to the first sign-in way it says nothing of the first owner, whose acts carry the deploy's outcome (law 23) | by hand | the same window as the "I am here" row |
| votedAsSaid | **the statement is weak** (two narrowings of what its users claim) | (a) the lock's window, as above: her owner act under the deploy's outcome is outside it. (b) it asks that the sender holds a seat; law 53 says "whoever sends that act", and the core takes an owner act that a person with no seat sends on the owner's voice. A core that refused both keeps both users. Laws 30 and 32, which its comment cites, are F's and were not read | by hand; (b)'s case checked: `#guard (laneE Table.v5 h4).verdicts == [.taken, .taken, .taken]` | lane 5 made by person 1; her voice; the timer switched on by person 4 |
| anOwnerActIsJudgedByTheStateItLeaves | holds (narrowed through `votedAsSaid`, counted there) | half 1 is the refuser's `lawfulState` on every `statesOf` (`eachStart`, `perPerson` on). Half 2 followed through `liveWith`, the voice test, `Backed`, `seatsAccount`, the refuser: no refusal found. `inBase Table.v5 l.state.started` is read without the line; at a reached line that holds an owner state it agrees with the line | by hand | none |
| onlyTheMakingOfALaneIsJudgedByThePolicy | **the statement is weak** (half 2 moves three of six) | half 2 lets `cap`, `globalRules` and `lanesByRight` differ. The policy also holds `maxLends` (law 44), and since edition 4 `lanesPace` and `distances` (D8); none is law 19's exception (ways, keys, persons). A core that refused an "I am here" by `lanesPace` keeps both halves. Both halves hold as written: a row or a lane start that would reach the rule or policy branch on the fixed path is stopped by `placed` or `makes` first | by hand | none |
| whatOnlyTakesAwayIsAtLevelZero | **the statement is weak** (it says a level, and the law a verdict) | its conclusion reads only `Act.level` and `levelAt`; `judge` does not occur in it. Law 20's new sentence, "a closed lane takes any voice", is said in D only here (a level) and in whatAClosedLaneTakes (let through). A core that refused every voice at a closed lane keeps every statement of D read here. The statement holds as written (each kind named is at level 0 in `Table.v3`, each `endsFreely` kind has end level 0) | by hand; the law's case checked: the core takes a voice for an "I am here" at a closed lane, `#guard (laneE Table.v5 h5).verdicts == [.taken, .taken, .taken, .taken]` | lane 5 closed on her voice; then a voice for an "I am here" |
| theBaseNeverCloses | holds | `step` keeps the line; `openOf` of a line that says `.base` is `.base`; a lane item starts only by `.making`, which asks `makes`, false on a line that says `.base` | by hand | none |
| whatAClosedLaneTakes | holds | close reaches level 1 and up; level 0 in a lane is here, challenge, voice, narrowing, the free ends, and an owner state only by `restsOnSilence` or `timerOnShape`. `contentOf a` as sent and as kept give `timerOnShape` the same answer (it reads no start id). In a lane the only ends not free are an ownership and the "open" | by hand | none |
| aClosedLaneStaysReadable | holds | a taken act with no start ends the "open" and the voices it used (`usedBy` has no cover without a write); `maySee` reads ownerships and permissions, and nothing hangs on an "open" or a voice. Said of persons' rows and of the closing act alone | by hand | none |
| aRemovalBySilenceIsTaken | holds (narrowed through `votedAsSaid`, counted there) | the state it leaves is lawful whenever the old one is and a seat remains (T' = min(T, weight left): if T' = T no weight reached T; if lower, two or more weights of at least 1 are each below their sum); level 0 by `restsOnSilence`; each end backed by `.ownerAct` | by hand | none |
| anOwnerMayChallengeAnother | holds | `.oneOwner` by `ownsNow`; the challenge's payload test; level 0. `deploy = false` loses nothing: in the lock's window nobody but the first owner can be seated (no way, so nobody has signed in), so there is no other owner to challenge | by hand | none |
| anIAmHereIsTakenWhileSheOwns | **the statement is weak** (silent in the lock's window) | law 21: "an 'I am here', which nothing can refuse while she is an owner". The first owner is an owner from her seat; until the first sign-in way the hypotheses cannot hold at the base, and the core does take her "I am here" under the deploy's outcome. A second disjunct (deploy's outcome, lock open, she is `firstOwner`) would say it. `unmade l.state.started = false` is read without the line; her ownership gives it either way | by hand; the case checked: `#guard judge Table.v5 bC lC.state hereD == .taken`, `#guard (policyFor bC lC.state hereD).ways.isEmpty` | the base after key and seat; her "I am here" with `deploy := true` |
| whoMayMakeALaneIsThePolicys | holds | at a line with nothing in it every start needs a source or an owner state but the making; `.making` gives one state of one seat; the three clauses are `mayMake`'s. "Lends nothing" is said of `.lent`; a `.release` is refused the same way (no source to stand on) | by hand | none |
| aPersonWhoHasSignedInMakesALane | holds | followed through `liveWith`, `Backed` (`birth`, `.making`, `seatsAccount` on the made id `itemId a.id 1`, `mustSign` by the state it says), the refuser (law 16, `mayMake`, level 1 on an unmade line) | by hand | none |

No "core wrong", so the cut of 16 December has no row here. Of break 1: one
person reaches it (the base's first owner, at deploy); the core takes the act
rightly and no stored form is touched; the fault is the statement's.

## Break 1, checked in Lean: anActThatTakesTPassesInOneWay reads `takesT` of the act as sent

`LawsDefs.takesT` leaves the base's first owner act out by
`!firstSeat (({} : SignIns).atDeploy s) a s.started`, and `firstSeat` compares
the seat's id with the ownership start's id (`os.seats.map (·.id) == [o.id]`).
The statement gives it `a`, the act as sent. The judge of `Table.v5` reads
`Table.v5.idsOf a`, where the ownership has the id the gate makes. An act whose
start ids are placeholders and whose seat names the made id is the base's first
owner act for the judge and an act that takes T for the statement, at a base
with no owner state.

The mend is the statement's (the line of `next-edition.md` says so):
`takesT l.state (Table.v5.idsOf a)` in the hypothesis. `firstSeat` reads only
`deployOpen` and `firstOwner` of its sign-ins, and both readings set them from
the state, so the two then agree (T's second mend checked the same,
`R5/sections/T_NonEscalation-remend.md`).

```lean
def wA : Whole := Whole.run Table.v5 (Whole.empty Table.v5 []) [.base firstKey1]
def lA : Line := wA.base.1
def bA : BaseRecord := wA.base.2

def seatRaw : Act :=
  { seated1 with
    stamp := { seated1.stamp with base := bA.length - 1 },
    starts := [{ id := 77, kind := .ownership, holder := .person 1, payload := .body .none },
               { id := 78, kind := .ownerState, holder := .person 1,
                 payload := .body (.owners { seats := [⟨seat1, 1, 1⟩], T := 1, signatures := true }),
                 slot := some (0, 0) }] }

#guard judge Table.v5 bA lA.state seatRaw == .taken
#guard lA.answer Table.v5 bA seatRaw == .judged .taken
#guard takesT lA.state seatRaw == true
#guard takesT lA.state (Table.v5.idsOf seatRaw) == false
#guard (ownerState lA.state.started).isNone

theorem pointA :
    Whole.pointsExist Table.v5 (Whole.empty Table.v5 []) [.base firstKey1] = true := by
  decide

theorem nextA : nextActAt Table.v5 bA lA seatRaw :=
  Or.inl ⟨⟨wA, ⟨[], [.base firstKey1], pointA, rfl⟩, rfl⟩, fun _ => by decide⟩

theorem takenA : judge Table.v5 bA lA.state seatRaw = .taken := by decide
theorem takesTA : takesT lA.state seatRaw = true := by decide
theorem noStateA : ownerState lA.state.started = none := by decide

theorem anActThatTakesTPassesInOneWay_false : ¬ anActThatTakesTPassesInOneWay := by
  intro h
  obtain ⟨x, os, hos, _⟩ := h bA lA seatRaw nextA takenA (Or.inl takesTA)
  rw [noStateA] at hos
  cases hos
```

## The by-hand rows, with their steps

**aVoiceIsUsedUpByTheActItLetsThrough, at the base.** (1) `nextActAt Table.v5 b
l' c` at a line that says `.base` is `ReachedBase Table.v5 b l'`: a reached
lane's line says its number. (2) In a reached whole the base's record grows by
one point at each taken act that sits in the policy or a person's record, or
that changes `policyOf` (`baseStep`, `pointsOnChange`), and only then; the
line's record holds every judged act with its verdict, so the line fixes how
many points its record has. (3) `l' = Line.after b (l.step … a) h` holds all of
`l`'s record, then `a`, then more. If `a` adds a point, `l'` has at least one
point more than `l`, whose record is `b`. So no reached base is `(l', b)`, and
the statement asks nothing of that `a`. Those acts are law 22's: a change to
the base's policy, a hand, the revoking of another's key, the owners' leave.
Checked of the premise only: `way7` on her voice is taken at the base and the
record grows by one. The core does end the voice there (`#guard … ended
contains ⟨p1 3, 0⟩`); what is missing is the statement's reach. A form that
would reach it: say the base's half with `baseStep` (the record that follows
the act), or of the state alone (`v.id ∈ (step …).1.ended` for each cited,
agreeing voice of a taken act), which also needs no later history.

**The lock's window (herVoiceIsTakenBack, anIAmHereIsTakenWhileSheOwns,
`votedAsSaid` (a)).** At a reached base with the lock open no sign-in way was
ever started, so the newest policy holds none, and `Backed` passes only the
deploy's outcome, from `firstOwner`. The three ask `a.sender.deploy = false` and
a live way, so at the base they begin to speak when the first way lands. The
mend's report says the positive "her first acts are taken" is not written.
Nobody else can be an owner in that window, so the challenge loses nothing.

**`votedAsSaid` (b), the sender holds a seat.** `tBacked` reads the voices and
never the sender's seat; `payloadOk` asks only that the owner state's holder is
its sender. `r5-break2.lean`, part 4: person 4, who owns nothing in lane 5,
switches the timer on with person 1's voice, and the act is taken. The two
positive statements claim nothing of that act.

**onlyTheMakingOfALaneIsJudgedByThePolicy, half 2.** `Policy` holds `ways`,
`keys`, `maxLends`, `agents`, `signedIn`, `makers`, `cap`, `globalRules`,
`lanesByRight`, `lanesPace`, `distances`. Law 19's exceptions and law 55's draft
take the first six but `maxLends`; half 2 varies three of the other five and
leaves `maxLends`, `lanesPace`, `distances` equal.

**whatOnlyTakesAwayIsAtLevelZero.** The mutant: `refuser` answers `.close` at a
closed lane to any act that starts a voice. Levels do not change, so this
statement holds; whatAClosedLaneTakes and aVoiceIsItsOwnersOwnAct are
"only if"; herVoiceIsTakenBack starts no voice; the removal by silence is said
given its voices. Other sections were not read: a statement of E, F or T may
say it.

## Notes, not counted

- `inBase` and `unmade` are read without the line at
  anOwnerActIsJudgedByTheStateItLeaves (`Laws/D_Owners.lean:305`) and
  anIAmHereIsTakenWhileSheOwns (`:546`), where the other changed statements
  read `l.state.line`. At a reached line with an owner state both readings
  agree; the text is not uniform.
- What was assumed, not shown: every "holds" above is a reading of the core's
  text against the statement, not a proof; the invariants it leans on (one
  owner state slot, an ownership beside an owner state, nothing hangs on a
  voice) are `Reached.lean`'s names, taken as run 4 proved them on edition 3.

## Recorded (rule 7)

D, fable: weak 7 (1 checked in Lean, 6 by hand); core wrong 0 (0, 0); settled by
the map 0 (1 if `next-edition.md` line 23 is read as settling break 1).
