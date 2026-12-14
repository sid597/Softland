# The math that did not reach the machine page, in symbols

Written 15 December 2026 by a session of run 2 on the machine, for finding m
of [sort.md](sort.md). **Every line here is a session's or a quoted source's.
Nothing here is Sid's decision, and nothing here is proved unless the entry
says so and says where.** The page asks nothing of him.

- **forming**: a law of `proofs/LAWS.md` asks for it, or run 2 gives it a
  place. **seed**: no law asks for it. The mark is in each heading.
- **Sources.** Every formula names its source, and the passage is in
  [math-sources.md](math-sources.md) under that id: Papers A to D are
  `‹8ddb2f6d›`, model-1 and model-2 are `‹61b822e0›`, neon and carbon are
  cited by `«id»`. **draft** is [in-symbols-draft.md](in-symbols-draft.md)
  (`«08d13c17»`), which is not among those passages. **(mine)** is this
  session's, worked by hand and not run.
- **Places** of run 2 are those of `sort.md`. The briefs for gate 1 and for
  the fusion step (`fusion.md`) were not on disk when this was written.
- **Letters** are the draft's: σ = (A, S, E, r) the state, j(a) the judging
  point, π(b) the policy at base point b, W the winning sets, ▷ the overlay.
  Changed from the sources to fit: weight is w(X) (sources: W(X)); the silent
  owners are Z = O∖R (sources: S); stored code's input is `in` (Paper D: σ);
  picking a winner is `pick` (sources: ρ); `commit(b)` is Paper B's ρ(b).

## 1. The dual game: who can block — forming

- **Gives.** Before an owner gives her voice to a change of owners, her tool
  can show who could then block every later change, alone or together, and
  whether two groups could each pass acts without the other.
- **Math** (Paper C, unless named):
```
W  = { V ⊆ O : w(V) ≥ T }                   winning sets
W* = { B ⊆ O : O∖B ∉ W }                    blockers: those left cannot win
T* = w(O) − T + 1                            weighted:  B ∈ W* ⇔ w(B) ≥ T*
veto(i) ⇔ {i} ∈ W* ⇔ wᵢ ≥ T* ⇔ w(O∖{i}) < T
law 18, first line:    O ∈ W ⇔ ∅ ∉ W* ⇔ T* ≥ 1
silence, R = O∖Z ≠ ∅:  T′ = min(T, w(R)),   T′* = max(1, T* − w(Z))
proper ⇔ W ⊆ W* ⇔ ∀A, B ∈ W. A ∩ B ≠ ∅      (neon «d90e0729»)
```

- Checks (mine): w(O∖B) < T ⇔ w(B) ≥ T* in whole numbers, and w(R) − T + 1 =
  T* − w(Z). T′* ≤ T*, so a veto is kept through silence (the fact is Paper
  D's). "Dual" gives one fact free: (W*)* = W.
- **Attaches, law and place.** A fold of the owner state, read by the owner
  tool; no check of the judge reads it. Laws 18 and 21, and section L's
  parked "who could then block every change". A definition in the core
  (mend-list 10), "In symbols", and gate-1 statements.
- **Wrong or unsettled.** T* and T′* are stated only in Paper C, with no
  proof in a source. Paper A, Paper D and carbon `«7acb135e»` give properness
  as 2T > w(O): enough, not needed, as (2,2,2) with T = 3 is proper (neon
  `«d90e0729»`). Paper B: one T-act can reach any valid state, so "who can
  block" is a fact of one owner state, never of a lane.

## 2. The metered evaluator and its four roles — forming

- **Gives.** A person can install a rule, an index, a sign-in way or a
  reaction that a stranger wrote, and know before it runs the most it can
  cost and the most it can touch.
- **Math.** One evaluator, at a cost in steps s, bytes m and depth d, and
  four roles as four limits on what goes in and what comes out (Paper D):
```
⟨c, in⟩ ⇓ₑ^(s, m, d) v          s ≤ S_max,  m ≤ M_max,  d ≤ D_max
verifier, at the door:     ExternalProof × π(b)      → Option PersonId
rule, in the gate:         Act × view(sender, p)     → pass | refuse
fold, in the gate:         IdxState × TakenAct_p     → stale | IdxState
reaction, in the runner:   TakenAct_p × view(p)      → list Act
```

- Paper C writes the same limits on one type, `T[Rd, Wr, (s, b), d](τ)`
  (reads, writes, cost, depth), with five roles: the rule is split in two.
  Law 13 as answered is `evalRule(code, act, senderView) → refuse` on a read
  outside the view, which depends on those three only (carbon `«81452c74»`).
- (mine) For any operations that do no I/O and cost at least one step each,
  a run ends within S_max operations, in a value or in "over", and a second
  run gives the same.
- **Attaches, law and place.** Operations, costs and ceilings are constants
  of the edition; the rule is the body of the Rules refuser in Allowed; no
  verdict reads a fold or a reaction. Laws 11, 12 and 44. Gate-1 statements
  for laws 11 and 12 over any operations with a cost bound; the roles here.
- **Wrong or unsettled.** No source gives the operations or their costs
  (Paper C: "~16"), or a theorem; they are open in section L. The run does
  not measure d: it rides on the cause, and across lanes no gate can count
  it (PASS-3, L26). Paper D adds rate budgets over a window; no law does.

## 3. The read side

### 3.1 Rows and layers — forming

- **Gives.** A person lays her own layer over a shared one, changes or hides
  single facts in it, and reads the same however the layers were grouped.
- **Math** (Paper D, its D(V) written M; last line model-1):
```
M = {inherit, hide} ∪ V      inherit ▷ y = y,   hide ▷ y = hide,   v ▷ y = v
(x ▷ y) ▷ z = x ▷ (y ▷ z)    inherit ▷ x = x = x ▷ inherit
read(x₁ … xₙ) = x₁ ▷ … ▷ xₙ  = the topmost row that is not inherit
```

- Paper C: the three states are the identity and the constant maps on an
  optional value. So regrouping is free (a stack of stacks is a stack), and
  the order of layers still matters.
- **Attaches, law and place.** Read side only: no verdict reads through
  layers (law 37). Laws 37 and 38; gate-1 statements.
- **Wrong or unsettled.** A middle layer the reader cannot see: L₂ inherit,
  L₁ hide, L₀ v. Skipping L₁ serves v; halting refuses. Paper D and carbon
  `«3dd14402»`: a read must halt, as the skip un-hides v. Model-1 and neon
  `«d90e0729»`: neither depends on what L₁ holds, so neither leaks; carbon
  `«81452c74»` agreed. Open (PASS-3, "Not for this pass").

### 3.2 The conflict of a cell is a set — forming

- **Gives.** When two people write one fact without knowing of each other,
  both writes stay, the part's readers see that there are two, and a person
  or a tool picks.
- **Math.** Three sets in the record; the conflict is raised when the set
  has more than one row:
```
heads(cell)    = rows that no row of the cell is :based-on  (model-2; neon «df57f8fe»)
liveRows(cell) = rows not ended; a plain write ends none    (carbon «73e6a4d5»)
conflict(cell) = the rows from its last replacing write on  (draft)
```

- (mine) On r₀, then r₁ and r₂ each plain and based on r₀: heads is
  {r₁, r₂}, and the other two are {r₀, r₁, r₂}.
- **Attaches, law and place.** A fold of started (`MACHINE.md` §3), served
  to the part's readers only. Law 39; this page, and `MACHINE.md` §7.
- **Wrong or unsettled.** heads trusts `:based-on`, which the code does not
  check. With liveRows a `:replaces R` is taken iff R = liveRows(cell), or
  iff R ⊆ liveRows(cell): two rules (carbon `«81452c74»`). Law 39's
  `:replaces` names one row, and what is stale is a rule of the part with a
  default (answer 3), so the choice is a value of that rule.

### 3.3 Picking a winner, and putting layers together — forming

- **Gives.** A reader gets the same value for a fact whichever of the two
  steps her tool does first, or knows that she does not.
- **Math.** Kᵢ is the conflict set of layer i at one cell:
```
order 1:   pick(K₁) ▷ pick(K₂) ▷ … ▷ pick(Kₙ)      pick, then overlay
order 2:   pick(K₁ ▷ₚₜ … ▷ₚₜ Kₙ)                   overlay, then pick
commute ⇔ pick(A ▷ₚₜ B) = pick(A) ▷ pick(B)        (Paper D)
A ▷ₚₜ B = { x ▷ y : x ∈ A, y ∈ B }                 (mine: no source says)
```

- **One side** (Paper D, as a conjecture; carbon `«7acb135e»`; neon
  `«71f8be04»`): no pick that can choose inherit over a value beside it
  commutes. Those that do keep inherit lowest in any conflict, or keep each
  conflict with its layer and pick only at the outermost read.
- **The other** (model-1): a pick that selects an act commutes; only one
  that merges values does not. **Between** (neon `«d90e0729»`): a pick by
  the upper layer's act ids commutes; it fails when an inherit takes the
  lower row's time.
- **Carbon against model-1** (`«3dd14402»`): upper layer a₁ = "v2" at time
  10 and a₂ = inherit at 20, lower a₀ = "v1" at 5, pick the latest. Order 1
  gives a₂ ▷ a₀ = "v1". Order 2 gives "v2".
- (mine, two layers) Order 2 gives "v2" only if a₂ ▷ a₀ carries a₀'s time;
  with a₂'s, both orders give "v1". The sides differ on what an overlaid
  inherit carries, which no source defines.
- **Attaches, law and place.** Read side only; pick is a default, as data
  (law 39). Laws 37 and 39; this page, as no verdict reads it.
- **Wrong or unsettled.** No proof on either side, and no law says which
  order. Carbon `«04698082»` and neon `«df57f8fe»` would fix order 1; then
  nothing needs to commute.

## 4. The theorems run 2 takes elsewhere — all forming

None is a seed. None has a proof in a source unless said.

**4.1 Replay under every interleaving.** Law 4, with 3 and 7. Gate 1, as the
statement of law 4; `fusion.md` at a store's size. Paper B: verdict(a) is a
function of ↓a, the acts before a in the order the laws fix, and tables =
F(that order). Paper C: the tables are the same under every interleaving of
lanes, base and runner iff a read of (person, b) waits only for the base to
reach b, and each part drops a reaction's act whose cause it has seen (law
54 now). The draft's `run(h, bytes) = run(h, bytes′)` is the bytes half only.

**4.2 Fusion.** Laws 4, 44 and 49. `fusion.md`, for carbon.
```
(S, E, r)  ≃  (LiveTenures with walks ≤ L_max, Heads[part, e, k],
               OwnerState, Quota[root person, part])     (carbon «2462f331»)
foldl step (xs ⧺ [x]) = step (foldl step xs) x           (neon «e827b3e4»)
```
Carbon does not state ≃. (mine) A relation ~ with σ₀ ~ t₀, and σ ~ t ⇒ the
same verdict on a and step(σ, a) ~ step′(t, a), where step′ touches a number
of entries set by the act, not by the length of S. The one fusion with a
proof named is neon's `unified_bisim`, on the laws before the papers.

**4.3 Footprints.** Laws 4, 14 and 36. `fusion.md`.
```
State = ∏ S_c over c ∈ C;   wr(g), rd(g), obs(φ) ⊆ C     (neon «df57f8fe»)
c ∉ wr(g) ⇒ proj_c(step s a) = proj_c s
the verdict and the change to wr(g) are functions of proj_rd(g) s
swap:  wr(g₁) ∩ (rd(g₂) ∪ wr(g₂)) = ∅
```
No source states the frame lemma. (mine) With the swap line both ways, two
acts give the same verdicts and state in either order; as written it is one
way. Carbon `«3dd14402»`: one S and E for a whole lane has no such split.

**4.4 Non-interference.** Laws 7, 13, 35, 36, 39, 40, 43–46, 57. Gate 1.
```
L₁ ≈_P L₂ ⇒ O_v(L₁) = O_v(L₂)      see(v) ⊆ P, no release into P   (Paper D)
h ≈ₓ h′ ⇒ verdict(h·a) = verdict(h′·a)      a sent by x, a root person (draft)
```
Paper D's six obligations: clocks per part (7); a reading rule refuses a
sender who cannot see (13); `:replaces` needs see (39); counts per lender
and part, no lane-wide number (36, 40, 43, 44); stored code stays in its
part without a release (45); salted holds per part (46). **Wrong as first
stated:** a writer who cannot see is judged at r(p) ⊔ cₐ, and acts she
cannot see move r(p). Through a slow door, across a policy change, her
receipt tells her one bit (Papers A, B, C; Paper D missed it). Law 36 now
makes the judging point hers to learn, so ≈ₓ has to hold it.

**4.5 Non-escalation.** Laws 17, 22, 24, 52, 53 and 56. Gate 1. neon
`«71f8be04»`: no C ∉ W, with any delegates it makes, performs a T-act,
changes another person's keys or extends a silence deadline. A target only.
It needs "but for law 21", which passes below T by design. Open against it:
the ending of a sign-in way with one challenger (section L), who may send a
T-act, and P15.

**4.6 The small facts of silence.** Laws 18 and 21. Gate 1.
```
Z·W = (W ∩ 𝒫(O∖Z)) ∪ {O∖Z}        Z₁·(Z₂·W) = (Z₁ ∪ Z₂)·W        (Paper D)
V ⊆ R, w ≥ 1:   w(V) ≥ min(T, w(R)) ⇔ w(V) ≥ T ∨ V = R           (Paper D)
```
Paper D gives a short proof of the last line; Z₁·(Z₂·W) has one only for
weights. Whoever can shorten the timer without d's voice already reaches T
(Paper D, one sentence). `MACHINE.md` (header, §16 item 2) says the Lean
proved that silence keeps law 18 for every W, on the laws before the third
pass; this page did not read the Lean.

## 5. The seeds of the sources — all seeds but one row

- **5.1 Fractional and time-bounded leases** (Paper D). *Gives:* a person
  hands an agent "200 writes here, until Friday", the agent hands on part of
  it, and nothing under her spends more than she set. *Math:* words only,
  "sub-budgets … carved out of a lender's allowance without ever exceeding
  the parent". (mine) A lent right i carries q(i) and until(i); an act counts
  against every right up its chain, and is taken only if count(i, p) < q(i)
  and time(j(a)) < until(i) for each. *Attaches:* a number on a lent right,
  read by the limit of Allowed. *Unsettled:* its smallest case, a limit on
  one agent, is open in section L (law 43). "Time-bounded" is only in the
  source's heading, and a part's stamp has no time to judge until(i) by.
- **5.2 Encrypted parts** (Paper D). *Gives:* a group keeps a part that
  whoever runs the store cannot read; the store still orders its acts and
  checks who may write. *Math:* none in the source. (mine) A row's payload
  is enc(v). Live and Backed read ids and rights, so they stand. Only rules
  that look at the act alone can run (law 13); a rule about content needs a
  proof on the act that fixed code checks. *Attaches:* a setting of the
  part, and one more thing on an act. *Unsettled:* ending a see takes no key
  back; a fold cannot read the part. Nothing was worked.
- **5.3 The map of information flow** (Paper D). *Gives:* an owner sees
  every path by which stored code can carry a part's content out of it, and
  who lent each step. *Math:* none in the source. (mine) A graph with parts
  and the network as nodes and one edge p → q for each live release. Paper
  B, forming: every flow out of a part passes a person who sees it, by her
  hand or her live release. *Attaches:* read side only, a fold of started
  and ended. *Unsettled:* across lanes no gate sees the far end (law 3), and
  the map shows nothing of what a person retells.
- **5.4 Proof-carrying editions or rules** (Paper A). *Gives:* a base takes
  a new rules edition, or a stranger's rule, because a small fixed checker
  accepted a proof about it. *Math:* one sentence, "edition e+1 is admitted
  by edition e and rules carry proof objects checked by a tiny fixed
  checker". (mine) A rule (c, pf) is set only if check(c, pf, φ) = ok, and
  ok ⇒ φ holds of c on every input. *Attaches:* a refuser on the setting of
  a rule; for editions nothing in the machine, as an edition is code (law
  6). *Unsettled:* the evaluator already bounds cost with no proof, and no
  source says which φ is worth one.

**5.5 The others that a source marks as a seed**

| Seed | Source | The math, or one line | Attaches | Mark |
|---|---|---|---|---|
| A rule with bounded memory | Paper B; model-1 | (verdict, state′) = δ(state, act), the state bounded and kept in the gate | a fifth role in §2, and a new thing the judge reads | seed; its smallest case is parked in section L |
| A voice as an item that stands while | model-1 | live(voice) needs her ownership, the owner state it names, and her key | the Voice row of the table | forming: law 53, `MACHINE.md` §8. On the key it is stricter than law 32 |
| One pattern at four levels | Paper B | editions → base → lane → part, each "read at a stamped point with a monotone ratchet" | a part's stamp gains a lane point | seed; Paper B names three places where it breaks |
| Re-judging a lane under a proposed policy | Paper A; model-1 | (mine) flip(π′) = the acts of h whose verdict differs under π′ | read side only | seed |
| Layer values beyond single values | Paper D | lift (M, ▷) to values that merge, inherit the identity, hide the mask | read side only | seed; no laws given |
| The lender chain as a ledger for pricing | Paper A | none | a read of the counts of law 43 | seed |
| A discourse graph on rows | Paper C; neon `«71f8be04»` | `:based-on` orders over M, layers, released reactions | nothing new | seed; it rests on `:based-on` |

Since taken by a law: the act id made from the cause (neon `«afe9e35c»`;
laws 42, 54), and erasure as losing an opening (Paper A; law 46).

## 6. The seeds of `MACHINE.md` §17 — all seeds

- **6.1 Seat kinds as stored winning sets.** *Gives:* a lane can say "most
  founders and most investors must agree". *Math* (Paper C; Paper B):
  W = ⋂ₘ { V : wₘ(V) ≥ Tₘ }. Silence is the Z·W of 4.6. By rows, Tₘ′ =
  min(Tₘ, wₘ(R)), it is wrong: O = {F, I₁, I₂}, founders (2,0,0) with 2,
  investors (0,1,1) with 1. F silent gives 0 and 1, so I₁ alone wins with
  two owners left; Z·W = {{I₁, I₂}}. *Attaches:* a table value; "every W
  that meets law 18" is a column of `MACHINE.md` §15. *Unsettled:* parked in
  section L; the stored form of the owner state is open. With a whole kind
  silent, its consent is gone either way (Paper B).
- **6.2 A threshold for each owner power.** *Gives:* owners say that an
  erase takes all of them and a limit one. *Math:* Paper B, "an antitone map
  from acts, ordered by how irreversible they are, to up-sets. Law 52 is its
  two-point case." (mine) W_k per power k, with W_k′ ⊆ W_k when k′ is harder
  to undo. *Attaches:* a column of the table; a T-act reads W_k.
  *Unsettled:* law 52 leaves the numbers open as data. (mine) Silence must
  act on each W_k, and changing a W_k must take the hardest one, or 4.5
  fails. `MACHINE.md` §12: three rationales for law 52's list each missed a
  case, so the order itself is not settled.
- **6.3 A root of identity in the policy, with proofs on acts.** *Gives:* a
  lane is checked from its own line and the policy alone. *Math* (Paper B):
  commit(b) ∈ π(b) commits to the base's record of each person's standing
  and keys at b. A fixed-path act carries proofₐ, and who(a) ⇔
  verify(commit(j(a)), x, keys, proofₐ), at a size of O(log people).
  *Attaches:* a value of the policy and a new thing on the act; Backed no
  longer reads the keys. *Unsettled:* with r(fp) ahead of the door's stamp
  the proof is for the wrong root and the act is refused (Paper B), an "I am
  here" among them, against law 21 (carbon `«7acb135e»`). Section L has it
  as a later edition.
- **6.4 Time read from the base point.** *Gives:* a silence timer does not
  rest on one door's clock (P16). *Math:* words only (neon `«afe9e35c»`).
  (mine) time(b) is a fact in the base's line, and now(a) = time(base point
  of j(a)). *Attaches:* a value of the stamp, whose third coordinate goes.
  *Unsettled:* `MACHINE.md` §17: a heartbeat in the base, and one early time
  there moves every lane's timers. The door's lag stays (law 58).
- **6.5 Groups as lenders.** *Gives:* added to "editors" once, she holds
  what editors hold. *Math:* words only (Paper B; neon `«71f8be04»`). (mine)
  member(x, g) hangs on g's right, and x holds it while both are live.
  *Attaches:* a table kind; giver and lender differ (`MACHINE.md` §17).
  *Unsettled:* who is the root person that law 43 counts against.
- **6.6 A second base as a second coordinate of the stamp.** *Gives:* a lane
  of two organisations obeys both policies. *Math* (Paper D): c ∈ ∏ⱼ Bⱼ × E,
  ⊔ by coordinate, so a clock still ignores order. (mine) The refusers of
  both policies meet; caps take the lower. *Attaches:* a value of the stamp.
  *Unsettled:* law 32 has one base as the authority on a key. Not worked.
- **6.7 A retention label.** *Gives:* erasing a file finds what agents made
  from it. *Math* (Paper B): retention ∈ {kept, erasable}, "erasable never
  flows to kept"; derived-from and erase-with are two edges. *Attaches:* a
  label on a row beside its part; a refuser on stored code. *Unsettled:*
  people and workers read bytes and write what they like into a line that
  only grows, so it is a default and not a guarantee (Paper B).
- **6.8 Layers as gluing** (Paper A; not in §17). *Gives:* a tool says where
  a set of layers has no single reading. *Math:* words only (Paper A: the
  conflicts are "the obstruction to a single global reading"; Paper B: "I am
  only naming it"). (mine) One reading exists iff no cell's conflict set has
  two rows; the measure is those cells. *Attaches:* read side only.
  *Unsettled:* no theorem is applied, so the name gives nothing yet. It
  waits on 3.2 and 3.3.
