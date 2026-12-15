# H_Reactions: the statements broken (stage 2)

Against the frozen core `d7a609cc` (`Core.lean` and `LawsDefs.lean` on disk are the same as at
that commit). Statements read: **4**. Broken: **3**, each **checked in Lean**; 1 holds. Points
worked by hand only: 4 (listed apart; they do not go back to the mender).

The judge: `lake env lean .lake/scratch/H_Reactions/Break.lean` from `proofs/`, no error, every
`#guard` true. The three `¬ statement` theorems use `native_decide` for the verdicts of the core
(`#print axioms` shows only the `native_decide` axioms beside `propext`, `Quot.sound`,
`Classical.choice`); `sharedPool_gives_conjunct` uses none.

The mender's own point (`countFor` counts no release, so `oneCountAppliesToEveryParty` is false
of the frozen core) is not counted again here.

## One row per statement

| statement | laws | verdict | way | mark | smallest case |
|---|---|---|---|---|---|
| `aPersonIsNeverHeldBack` | 42, 45 | holds | - | by hand | The two tables part only where `causes` is read (`Line.answer`, `Backed` twice); with no cause and a sender that is no reaction each of the three gives the same. One note by hand below. |
| `oneCountAppliesToEveryParty` | 43, 44 | **broken** | too weak, twice | checked in Lean | (a) A gate with one pool for the whole part gives the first conjunct: law 44's "no shared pool" is not said. (b) The root is the core's `actRoot`, not the law's: agent 9 holds B's lend on part 6 and A's lend on part 5, writes two rows into part 5 on A's lend naming B's first; both are counted to B, B's own row in part 5 is then refused by the limit, A's is taken; the statement's conclusion holds of it. |
| `aChainOfLendsHasAMaximum` | 44 | **broken** | false as stated: the core breaks law 44 on one kind of lend | checked in Lean | Ceiling 0 (or the policy's number 0 under `Table.v3`): person 1 lends her hand of the cap to her own agent 9 (kind `.lent`, payload a piece); taken; the statement asks `chainLength + 1 ≤ 0`. |
| `storedCodeWritesOnlyWhereItsCauseSat` | 42, 45 | **broken** | false as stated: the hypotheses admit any starting state | checked in Lean | The line begins in a well-made state that holds A's release to reaction 7 with no giver on it (or an agent as giver; or not hanging, then not well-made). A's row lands in part 5; the reaction's write into part 6 on that release is taken; the conclusion asks that a person gave it and that it hangs. |

## What each break says

### `oneCountAppliesToEveryParty`

**(a) Too weak: one pool for all passes.** The statement only bounds from above: a taken act's
root is within the limit. `perRoot_le_total` and `sharedPool_gives_conjunct` (checked) show that
"everything counted in the part, whoever's, plus what the act starts, is within the limit" gives
the first conjunct for every root. By hand from there: a core whose `countFor` drops
`it.root == root` (and counts a release) makes the whole statement true, the second conjunct
untouched since `State.take` still stamps the root. In that core one party fills the part and
every other party is refused: law 44, "no shared pool exists that one party can drain for the
others", and law 43's "one count applies to every party" in its first sense. The sentence the
law asks for goes the other way too: an act the limit refuses has its own root's count, with
what it starts, over the limit in force (or: the answer to an act does not change with what is
counted to another root in that part).

**(b) Too weak: the root is whatever the core's `actRoot` gives.** The docstring says "the top of
the chain of the lend it stands on (with two, the first)". The Lean says `actRoot`, which takes
the first thing of `standsOn` that the sender holds, whether or not it reaches the part the act
writes into. History `hDrain` (checked, on `Table.v3`, `b0`, `lane3`):

1. `limit2`: limit 2 on part 5.
2. B (person 2) lends agent 9 write on part **6**.
3. A (person 1) lends agent 9 write on part 5.
4. 5. agent 9 writes two rows into part 5, `src` A's lend, `standsOn := [B's lend, A's lend]`:
   both taken, both counted to **B**.
6. B's own row into part 5: **refused by the limit**.
7. A's own row into part 5: taken.

B lent the agent nothing in part 5 and is shut out of it by writes made on A's lend. Law 43:
"for a run … the person at the root of its lend"; law 44: no pool one party drains for the
others. The statement's hypotheses and both conjuncts hold of step 5 (guards on `lD`, `aD`), so
it lets the history through. The mender names "with two, the first" as section L's; what is new
is that "the first" is the first thing held, a lend on another part included (and a release, by
the same code). Either the statement says the root in the law's words (the top of the chain of a
lend that reaches the place the act sits in), or the core's `actRoot` is a fault for edition 3.

### `aChainOfLendsHasAMaximum`

`startBacked`'s `.lend` branch holds a lend of a right against `lendMax`
(`Core.lean`, the `.body (.right r)` arm) and holds a lend of a piece against nothing (the
`.body (.piece k)` arm: a hand, to one's own agent). Both are kind `.lent`, so the statement
covers both. With the ceiling at 0, `judge (v3WithMaxChain 0) bAg sHand actL = .taken`, and
`chain_false : ¬ aChainOfLendsHasAMaximum` follows. Under `Table.v3` itself with the base's
number at 0 the same act is taken (guard), against the statement's last clause. The starting
state is made by hand (a hand of the cap held by person 1, put into `lane3`) and
`State.wellMade` is true of it; the statement asks nothing of the state. A chain of pieces never
grows past 1 in a line that was run (only a person lends one, only an agent holds one), so the
break is at the maximum 0 only: small, and exact. The law is on the statement's side ("a chain
of lends has a maximum length … its number is data in the base's policy"), so this reads as a
fault of the core for edition 3 (the piece arm asks `lendMax` too), not as a statement to
weaken. If the statement is narrowed to lends of a right instead, it says less than law 44.

### `storedCodeWritesOnlyWhereItsCauseSat`

`s` is any state and the core reads none of what the conclusion asks of the release:
`released` looks at the kind, the holder and the payload; nothing at judging reads `giver` or
`hangs`. `payloadOk` asks both only when a release is **started**, so they hold of releases a
run makes and of none that the starting state holds. Checked:

- `sNoGiver` (giver `none`) and `sAgentGave` (giver agent 9): `State.wellMade` is true of both;
  after A's row, the reaction's write into part 6 is taken. `storedCode_false :
  ¬ storedCodeWritesOnlyWhereItsCauseSat` is proved from `sNoGiver`.
- `sNoHang` (the release not hanging): taken as well; that state is not well-made.

So a hypothesis of `wellMade` mends "hangs" (`Item.shaped`) and does not mend "a person gave
it": `wellMade` says nothing of `giver`. The statement needs a hypothesis on the starting state
that says it (every release it holds hangs and was given by a person, or the same folded into
`wellMade`/`wellBegun` in `LawsDefs.lean`, which this session may not change), or the two
clauses fall on the state the line began in.

## Worked by hand (not checked; not for the mender as breaks)

- `aPersonIsNeverHeldBack`, too weak in one sense: it compares the core with itself under its
  own flag. A core that asked a release of a person in a check that does not read `causes` would
  give the same answer on both sides. No such check exists in the frozen core.
- `storedCodeWritesOnlyWhereItsCauseSat`, "its cause sat in this lane": the Lean says only that
  the stamp names a place (`c.place = some pl`), not that the line's record holds a taken act
  under `c.act` at `pl`. The frozen core gives it (`Line.causeOk`), so the statement could say
  it: `∃ j, l.held c.act = some j ∧ j.verdict = .taken ∧ j.act.place = pl`. A core with no
  `causeOk` still makes the statement as written true.
- The same statement, "a release from a person who may see the source … ends when the see it
  was lent from ends": the Lean asks that the release's own payload says see on the part, that
  it hangs and stands. It does not say what it hangs **on** (a right of the giver's with see on
  that part). A core that let a person with write and no see lend a release, or hang one on a
  right of another part, makes it true.
- `oneCountAppliesToEveryParty` and `aChainOfLendsHasAMaximum` are not empty: the pairs in
  `LawsPairs/H_Reactions.lean` hold their hypotheses together (read, not rerun).

Not got to: a history for `aChainOfLendsHasAMaximum` run from the base's own first state (the
hand started by T in the base) in place of the hand-made state.

## The Lean of each checked break

Whole file: `proofs/.lake/scratch/H_Reactions/Break.lean` (imports `Machine.Laws.H_Reactions`
and `Machine.LawsPairs.H_Reactions`; `open Machine Machine.Pairs Machine.LawsPairs
Machine.Laws`).

### `storedCodeWritesOnlyWhereItsCauseSat`

```lean
def sGood : State :=
  (run .v3 b0 lane3 [install 330 7 5, install 331 7 6, release 332 (me 1) 101 7 5]).state
def doctor (f : Item → Item) (s : State) : State :=
  { s with started := s.started.map (fun it => if it.id == 332 then f it else it) }
def sNoGiver : State := doctor (fun it => { it with giver := none }) sGood
def sAgentGave : State := doctor (fun it => { it with giver := some (.agent 9) }) sGood
def sNoHang : State := doctor (fun it => { it with hangs := false }) sGood
def actZ : Act := react 543 7 aRow 6 331 1 [332]
def cz : Cause := ⟨aRow.id, some aRow.place, 1⟩

#guard sNoGiver.wellMade && sAgentGave.wellMade
#guard (run .v3 b0 sNoGiver [aRow]).answer .v3 b0 actZ == .judged T
#guard (run .v3 b0 sAgentGave [aRow]).answer .v3 b0 actZ == .judged T
#guard (run .v3 b0 sNoHang [aRow]).answer .v3 b0 actZ == .judged T

theorem storedCode_false : ¬ storedCodeWritesOnlyWhereItsCauseSat := by
  intro h
  have ht : (run Table.v3 b0 sNoGiver [aRow]).answer Table.v3 b0 actZ = .judged .taken := by
    native_decide
  have hc : actZ.cause = some cz := by native_decide
  have h1 := h b0 sNoGiver [aRow] actZ cz hc ht
  obtain ⟨_, pl, hpl, hor⟩ := h1
  have hpl5 : pl = .part 5 := by
    have h2 : cz.place = some (.part 5) := by native_decide
    rw [h2] at hpl
    exact (Option.some.inj hpl).symm
  subst hpl5
  rcases hor with hsame | ⟨it, hmem, hid, _, hk, _, _, ⟨p, hg⟩, _⟩
  · exact absurd hsame (by native_decide)
  · have hall : (run Table.v3 b0 sNoGiver [aRow]).state.started.all
        (fun it => decide (it.id ∈ actZ.standsOn → it.kind = .release → it.giver = none)) = true := by
      native_decide
    have h3 := of_decide_eq_true (List.all_eq_true.mp hall it hmem)
    have h5 := h3 hid hk
    rw [hg] at h5
    cases h5
```

### `aChainOfLendsHasAMaximum`

```lean
def handItem : Item :=
  { id := 650, kind := .hand, holder := .person 1, payload := .body (.piece .cap),
    place := .policy, giver := some (.person 1) }
def sHand : State := { lane3 with started := lane3.started ++ [handItem] }
def stL : Start :=
  { id := 700, kind := .lent, holder := .agent 9, payload := .body (.piece .cap),
    src := some 650, hangs := true }
def actL : Act :=
  { id := own (me 1) 700, sender := me 1, place := .part 5, starts := [stL], standsOn := [650] }
def bAg : BaseRecord := [{ pol0 with agents := [(9, 1)] }]
def bAg0 : BaseRecord := [{ pol0 with agents := [(9, 1)], maxLends := some 0 }]

-- #eval (sHand.wellMade, chainLength sHand.started 650)  gives  (true, 0)
#guard judge (v3WithMaxChain 0) bAg sHand actL == T
#guard judge .v3 bAg0 sHand actL == T

theorem chain_false : ¬ aChainOfLendsHasAMaximum := by
  intro h
  have ht : judge (v3WithMaxChain 0) bAg sHand actL = .taken := by native_decide
  obtain ⟨it, _, _, hle, _⟩ := h 0 bAg sHand actL ht stL (by simp [actL]) (Or.inl rfl)
  omega
```

### `oneCountAppliesToEveryParty`

```lean
theorem perRoot_le_total (started : List Item) (pl : Place) (root : Party) :
    (started.filter (fun it => it.place == pl && countedKind it.kind && it.root == root)).length ≤
    (started.filter (fun it => it.place == pl && countedKind it.kind)).length := by
  induction started with
  | nil => simp
  | cons x xs ih =>
    simp only [List.filter_cons]
    cases h1 : (x.place == pl && countedKind x.kind) <;> cases h2 : (x.root == root) <;>
      simp at ih ⊢ <;> omega

theorem sharedPool_gives_conjunct (started : List Item) (pl : Place) (root : Party) (k n : Nat)
    (h : (started.filter (fun it => it.place == pl && countedKind it.kind)).length + k ≤ n) :
    (started.filter (fun it => it.place == pl && countedKind it.kind && it.root == root)).length + k ≤ n := by
  have := perRoot_le_total started pl root
  omega

def hDrain : List Act :=
  [limit2,
   lend 320 (me 2) 102 (.agent 9) ⟨6, false, true, false⟩,
   lend 321 (me 1) 101 (.agent 9) ⟨5, false, true, false⟩,
   { rowIn 501 (agent 9) 5 321 1 with standsOn := [320, 321] },
   { rowIn 502 (agent 9) 5 321 2 with standsOn := [320, 321] },
   rowIn 503 (me 2) 5 102 3,
   rowIn 504 (me 1) 5 101 4]

#guard verdicts .v3 b0 lane3 hDrain == [T, T, T, T, T, R .limit, T]
#guard ((run .v3 b0 lane3 hDrain).record.map (·.root)).drop 3 ==
  [.person 2, .person 2, .person 2, .person 1]

-- the statement's hypotheses and conclusion on the agent's second row
def lD : Line := run .v3 b0 lane3 (hDrain.take 4)
def aD : Act := { rowIn 502 (agent 9) 5 321 2 with standsOn := [320, 321] }
#guard lD.answer .v3 b0 aD == .judged T
#guard actRoot aD lD.state.started (b0.at (judgingPoint .v3 lD.state aD).base).agents == .person 2
#guard limitInForce (viewOf .v3 lD.state aD (b0.at (judgingPoint .v3 lD.state aD).base).agents).limit
  (policyFor b0 lD.state aD).cap == some 2
#guard decide ((lD.state.started.filter (fun it =>
    it.place == aD.place && countedKind it.kind && it.root == .person 2)).length +
  (aD.starts.filter (fun st => countedKind st.kind)).length ≤ 2)
#guard ((lD.step .v3 b0 aD).state.started.drop lD.state.started.length).all
  (fun it => it.root == .person 2)
-- B lent the agent nothing on part 5
#guard (lD.state.started.filter (fun it => it.holder == .agent 9 && it.kind == .lent)).map
  (fun it => (it.id, it.place, it.giver)) ==
  [(320, .part 6, some (.person 2)), (321, .part 5, some (.person 1))]
```
