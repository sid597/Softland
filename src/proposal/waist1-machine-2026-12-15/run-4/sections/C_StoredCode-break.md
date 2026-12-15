# C_StoredCode: stage 3, break (fable)

Read (3, the statements whose text changed in this run): aStoredRuleCanOnlyRefuse,
aRuleRefusesOnlyARowOfItsOwnPart, aRuleReadsItsPartThroughWhatTheSenderMaySee.
Laws: 13 (`LAWS.md` 151-156), read with 39 and 59. Definitions from
`R4/core-digest.md`, `Core.lean` windows, `Reached.lean`, `NextAct.lean`.
`C_StoredCode-mend.md` was read after the view below was formed.

| Count (rule 7) | In all | Checked in Lean | Worked by hand |
|---|---|---|---|
| The statement is weak | 1 | 1 | 0 |
| The core is wrong | 0 | 0 | 0 |
| Settled by the map (not counted) | 1 | | |
| Holds | 2 | | |

Judge: `lake env lean .lake/scratch/C_StoredCode/Mutant4.lean` and
`.../Break4.lean`, from `proofs/`. `Mutant4.lean`: no error; two
`#print axioms` lines, each `[propext, Quot.sound]`; ten deprecation warnings
(`if_pos`, `if_neg`). `Break4.lean`: no error; its `#eval` outputs are quoted
below. No `lake build` was run. The library's `.olean` of the section file
(21:27:01) is newer than its source (21:25:41), so the statements imported are
the ones on disk.

## One row per statement

| Statement | Verdict | The way | The mark | The smallest case |
|---|---|---|---|---|
| aStoredRuleCanOnlyRefuse | holds (no break found; not proved) | A search at reached lines, and a read of every scan of `started` in the judge | Lean search, and by hand | `Break4.lean`: 9 reached lines × 17 next acts × the rule items that pass the hypotheses (4 places, 2 holders, 6 rules, 3 slots, `src`/`replaces`/`givenFrom`/`lentFrom` on existing items, hanging or not): 90576 cases where the hypotheses hold, 0 where the conclusion fails. Second half: 765 cases, 0 fail. |
| aRuleRefusesOnlyARowOfItsOwnPart | holds (no break found; not proved) | The statement as a Bool at the same lines and acts | Lean search, and by hand | 153 next acts, 8 refused in a rule's name, 0 fail. It carries `rowsNamed`: see the note under the weak row. |
| aRuleReadsItsPartThroughWhatTheSenderMaySee | **weak**: says less than law 13 | Two mutants of the judge under which the statement still holds, each proved; and its part (2) given by the definitions | **checked in Lean** (`Mutant4.lean`) | Lane 5: person 4 holds write `GW` and see `GS` of part 5; the part's rule is `bigRowsAtMost 10 1`; the owner ends `GS`. Her row of 11 naming `[GW, GS]`: she may not see part 5, and `rowsNamed` gives the part's rows all the same. |

## The weak one: aRuleReadsItsPartThroughWhatTheSenderMaySee

**What is wrong.** The statement says "what the act's sender may see" only
through `StoredCode.rowsNamed`, and `rowsNamed` reads no end: a see right the
act names and whose `holder` is the sender gives the part's rows whether it
still stands or not (`stood` filters by holder; `rightNow` takes no `ended`).
Nothing in the five parts ties the rows a rule is run on to `maySee`. The
frozen core is right here: it answers such an act `.refused .live` (`liveWith`
asks `stands` of every id the act stands on) before any rule runs. The
statement does not say so, and so a core that did run the rules on those rows
satisfies it.

**Part (2) is given for nothing.** `Break4.lean`, `part2_for_nothing`:
`(viewOf Table.v5 s (Table.v5.idsOf a) ag).rows = rowsNamed s a` for every
state, act and list of agents, with no reached line and no next act (the first
alternative, `rfl`, or a `simp` of the definitions closes it). `rowsNamed` is
`viewOf`'s own expression, copied into the section file. Part (2) also speaks
of `viewOf`, not of `judge`: nothing says the judge runs the rules on it.

**`rowsNamed` is not what she may see, at a reached line** (`Mutant4.lean`,
guards; `Break4.lean`, `#eval`):

- `hE1 = hR ++ [ownRow, endGS]`, `hE0 = hR ++ [endGS]`: both `ok`, every act
  taken, `herE = her 70 11 [GW, GS]` is the next act at each (`next`).
- `maySee (lineOf hE1).state (.person 4) (.part 5) = false`, the same at `hE0`.
- `rowsNamed (lineOf hE1).state herE = some [the owner's row]`; at `hE0`,
  `some []`.
- The frozen core: `jv hE1 herE = jv hE0 herE = .refused .live`.

**Mutant 1** (`judgeM`): the frozen judge, but an act it answers `.live`,
whose sender may not see the part and to a row of which a rule of the part
objects when run on `rowsNamed`, is answered `.refused .rule`. It differs from
the frozen judge only in a refusal's words, so it reaches the same states.
`mutant_keeps_the_statement : aRuleReadsItsPartThroughWhatTheSenderMaySee → S3 judgeM`
is proved, where `S3 J` is the statement's text with `J` for `judge Table.v5`
and `S3 (judge Table.v5) = aRuleReadsItsPartThroughWhatTheSenderMaySee` holds
by `rfl`. What the mutant does: `judgeM … hE1 … herE = .refused .rule` and
`judgeM … hE0 … herE = .refused .live`. The words she gets are the part's row
count, which she may not see: a rule read its part outside what its sender may
see (law 13, first clause; the statement's own last sentence, "never of the
rows").

**Mutant 2** (`judgeM2`): in the same place it runs the part's rules on those
rows and takes the act where none objects. `mutant2_keeps_the_statement` is
proved in the same form. `judgeM2 … hE0 … herE = .taken` and
`judgeM2 … hE1 … herE = .refused .rule`, while
`(Rule.bigRowsAtMost 10 1).reads` of her row is true and the rule objects to it
on `none`. Law 13: "an act on which it reads outside that is refused". This
mutant takes one. It is said at the next act of a line the frozen machine
reaches (the first act at which it departs), not of its own later lines.

**What would close it** (for the mender; not written into any file of the
machine). One more conjunct, which both mutants break and which held at all 153
next acts of the search (`Break4.lean`, `tie`, 0 fail):

```lean
∀ (b : BaseRecord) (l : Line) (a : Act), nextActAt Table.v5 b l a →
  judge Table.v5 b l.state a ≠ .refused .live →
  (rowsNamed l.state a).isSome = true →
  maySee l.state a.sender.who a.place = true
```

Mutant 1 breaks it at `hE1` (`.refused .rule`, rows given, may not see);
mutant 2 at `hE0` (`.taken`). Making `rowsNamed` ask `stands` instead would
make part (2) false at `hE1` unless it too is said where the verdict is not
`.live`, and it would leave mutant 1 standing (a rule objects to her row on
`none` as well), so the conjunct is the smaller change. That the conjunct holds
of the frozen core is a search result, not a proof: `liveWith` is what gives
it.

**Note for aRuleRefusesOnlyARowOfItsOwnPart.** Its witness is run on the same
`rowsNamed`. Its own clause of law 13 ("only ordinary writes into its own
part") is not broken by either mutant, so it is not counted; the conjunct
above covers what it borrows.

## Settled, not counted

- `rowsNamed` gives nothing to a sender who holds a live see of the part and
  does not name it, so a rule that reads the part refuses her (`hM` in the
  pairs: her row of 1 naming only `GW` under `rowsAtMost 5`). Law 13 alone
  would run the rule for her. Cause **C4** of `R4/cause-map.md` (law 59: "a
  verdict reads her standing from those ids and nowhere else"), and the line
  "C_StoredCode mend" of `R4/next-edition.md`. Settled.

## What was looked for and not found (by hand, with the steps)

aStoredRuleCanOnlyRefuse, first half. The new item has kind `.rule` and a new
id; its place, holder, `src`, `replaces`, `givenFrom`, `lentFrom`, `hangs`,
`root` and stamp are free. Each read of `started` in `judge` was read for one
that is neither by kind nor by an id the hypotheses shut out:

1. `unmade`, `isBase`, `openOf`, `ownerState`: by kind (`.lane`, `.ownerState`).
2. `countFor`: `Kind.counted` is row, given, lent, release; a rule is not counted.
3. `rightOn`: ownership, given, lent only; a rule item gives no right, so
   `maySee`, `rightNow`, `seesItem` do not move.
4. `timedOut`: under `stopsBySetting`, `answers` asks kind here, voice,
   challenge or ownerState; `stoppedBySent` reads positions before the end of
   the list, which appending does not move.
5. `seatsAccount`, `leaveFor`, the key clauses of `startBacked`: by kind.
6. Ids inside a payload, which the hypotheses do not shut out (a voice's
   `under` and its content's ends, an owner state's seats, a row's
   `basedOn`): `under` asks kind `.ownerState`; seats ask kind `.ownership`;
   `endLevel` gives 1 for an id that is not there and `max 1 0 = 1` for a
   rule, so a voice's level does not move; `voiceSigned` asks kind `.lane`.
7. The table gives `.rule` no ender, so no rule is ended and `rulesOf` not
   asking `stands` breaks nothing.

Assumed, not checked: that `Backed` holds no other scan of `started` than the
windows read (1639-1760, 1856-1872, and the greps for `started.any`,
`ids.contains`, `dropWhile`); `tBacked`, `endBacked` and `startBacked` were not
read whole.

aRuleRefusesOnlyARowOfItsOwnPart and parts (4), (5). `Rule.objects` reads a
start's payload, `replaces` and slot, never its id, so `st ∈ a.starts` and the
gate's made start agree. `Table.v5.code.globalByAct = true`, so a global rule
is run on `none`, as the statement says. A row raises `Act.level` to 3;
`timerOnShape` needs the one start to be an owner state; an act that rests on
silence sits on the fixed path, where `placed` refuses a row. `namesHers`
answers `.live` to a row that replaces one without a named see, before the
default on a stale write is asked: not a break, the act is refused either way.
Part (3) was checked by cases on the four forms of `Rule` by hand; each clause
holds, and each is turned by a wrong `reads` or `objects`.

## The Lean of the checked break

`proofs/.lake/scratch/C_StoredCode/Mutant4.lean` (whole file there; the parts
that carry the claim):

```lean
/-- The statement's text, with `J` where it says `judge Table.v5`. -/
def S3 (J : BaseRecord → State → Act → Verdict) : Prop := …   -- the five parts, copied

theorem S3_is_the_statement :
    S3 (judge Table.v5) = aRuleReadsItsPartThroughWhatTheSenderMaySee := rfl

def leaks (s : State) (a : Act) : Bool :=
  !maySee s a.sender.who a.place &&
  a.starts.any (fun st => st.kind == .row &&
    (rulesOf Table.v5 s a.place).any (fun r =>
      r.objects Table.v5.code.rulesBySee st (rowsNamed s a)))

def judgeM (b : BaseRecord) (s : State) (a : Act) : Verdict :=
  if judge Table.v5 b s a = .refused .live ∧ leaks s a = true then .refused .rule
  else judge Table.v5 b s a

theorem mutant_keeps_S3 (h : S3 (judge Table.v5)) : S3 judgeM := …   -- proved

def objected (b : BaseRecord) (s : State) (a : Act) : Bool := …   -- part (4)'s hypothesis, as a Bool
def region (s : State) (a : Act) : Bool :=
  !maySee s a.sender.who a.place && (rowsNamed s a).isSome

def judgeM2 (b : BaseRecord) (s : State) (a : Act) : Verdict :=
  if judge Table.v5 b s a = .refused .live ∧ region s a = true then
    if objected b s a = false then .taken
    else if leaks s a = true then .refused .rule
    else .refused .live
  else judge Table.v5 b s a

theorem mutant2_keeps_S3 (h : S3 (judge Table.v5)) : S3 judgeM2 := …   -- proved

def ownRow : Act := cRow (pers 1) 50 5 S 1
def endGS : Act :=
  { id := aid (pers 1) 25, sender := pers 1, place := .part 5, ends := [GS], standsOn := [S] }
def hE1 : List Act := hR ++ [ownRow, endGS]
def hE0 : List Act := hR ++ [endGS]
def herE : Act := her 70 11 [GW, GS]

#guard ok hE1 && vs hE1 == [T, T, T, T, T, T] && next hE1 herE
#guard ok hE0 && vs hE0 == [T, T, T, T, T] && next hE0 herE
#guard !maySee (lineOf hE1).state (.person 4) (.part 5)
#guard !maySee (lineOf hE0).state (.person 4) (.part 5)
#guard (rowsNamed (lineOf hE1).state herE).map (·.length) == some 1
#guard (rowsNamed (lineOf hE0).state herE).map (·.length) == some 0
#guard jv hE1 herE == R .live && jv hE0 herE == R .live
#guard judgeM (baseOf hE1) (lineOf hE1).state herE == R .rule
#guard judgeM (baseOf hE0) (lineOf hE0).state herE == R .live
#guard (Rule.bigRowsAtMost 10 1).reads (Machine.LawsPairs.firstStart herE)
#guard (Rule.bigRowsAtMost 10 1).objects true (Machine.LawsPairs.firstStart herE) none
#guard judgeM2 (baseOf hE0) (lineOf hE0).state herE == T
#guard judgeM2 (baseOf hE1) (lineOf hE1).state herE == R .rule
```

`proofs/.lake/scratch/C_StoredCode/Break4.lean`: `part2_for_nothing`, the
search (`hyp1`, `concl1`, `s2`, `s4`, `s5`, `tie`) and its outputs:

```
(90576, 0)                      -- first half: hypotheses hold, conclusion fails
(765, 0)                        -- second half
(153, 153, 8, 0, 0, 0, 0)       -- pairs, next, refused .rule, s2 / s4 / s5 / tie failing
```

## Recorded (rule 7)

C_StoredCode, fable: weak 1 (checked in Lean 1); core wrong 0 (checked in
Lean 0); settled by the map 1 (C4). Over the budget: the brief gives 20
minutes; the search alone ran 2 min 56 s, and the whole took longer than 20
minutes. 23 tool rounds of 30.
