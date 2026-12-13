# MATH-ARC — 9 to 13 December 2026: one story, three layers, and what Lean is owed before deploy

Written 13 December 2026 by one Claude Code session, on the prompt Sid pasted.
A session's reading: nothing here is a decision, and no other page is changed.
Read for it: `OVERVIEW.html`, `pages/5-map.md`, `pages/3-statements.md`,
`pages/packets/B.md`, the five files of `sketch-2026-12-13/`, Antigravity's
`Emergence.lean`, `Softland/M1/World.lean`, the table of `pages/7-m1-proofs.md`,
and the digest of today's chat-only mathematics in the prompt. The chats
themselves were not read: every row marked **[chat]** rests on that digest alone.

## 0. How to read this page

Three layers, and every row says which one it is in:

1. **Product**: what Softland is for and what you want to do inside it.
2. **Middle**: the working concepts (acts, cites, cuts, chains, readings, keepers, grants, slices, waists, Rama tasks).
3. **Maths and Lean**: the field, the theorem by name, the file.

Evidence marks, strongest first. They are not interchangeable, and most of
today's work sits in the weak half.

| Mark | Means | How much there is |
|---|---|---|
| **[gate]** | replayed on the store's own gate code (M0 agreed with it on 21 million pairs of acts) | the 42 breaks of the store as built |
| **[M1∀]** | proved in Lean for every history of M1 d5, the mended design with 21 kinds of act | **seven sentences**, the ten walks, one deploy |
| **[M1 search]** | no break in 18 small worlds of 2 to 4 people | the other 65 sentences |
| **[main]** | a theorem in `proofs/Softland/` about an abstract machine, not about a design | `Machine`, `Theory`, `Lanes`, `Standing`, `Overlay`, `Building` |
| **[Core]** | proved today in `sketch-2026-12-13/Core.lean` for every history of one small model: one line, four kinds of act | 22 headline theorems |
| **[toy]** | proved in a sketch file on that file's own toy or abstract model | Algebra, Math, Ground, Keepers, Check, Emergence |
| **[paper]** | a published result, as `5-map.md` cites it (looked up or from memory, as marked there) | |
| **[chat]** | said in a chat today, nothing on disk | most of M1's and M2's passes |
| **[✗]** | falsified or withdrawn | four things |

**The one sentence to keep:** nothing proved on 13 December is about `src-store`,
and nothing proved on 13 December is about M1 d5 either. Every theorem of the
sketches and of `Core.lean` is a true statement about a small model. That the
store's gate, or M1, is an instance of those models is not proved anywhere.

A small correction of the baseline: `7-m1-proofs.md` names **seven** sentences
proved of M1 (`RecordGrows`, `EveryActKept`, `RefusedChangesNothing`,
`NamesOnlyEarlier`, `OnlyWithStanding`, `PointsKeep`,
`ActsChangeOnlyTheirLayer`). Packet B and the overview say eight.

A second one: `Keepers.lean` on disk has five sections. The "§6" (game theorems
were only over unnamed relations) and "§7" (what remains is a reading, not a
stored table; holdings on the holder's own line) that the prompt cites are not
in the file. They are chat-only. `Core.lean` now holds a Lean form of both.

### The middle words, as this page uses them

My reading of the words in the digest. Where a chat meant something else, the row is wrong.

| Word | The mathematical object | In Lean |
|---|---|---|
| act | an element of the record | `Core.Act` (who, name, basedOn, kind); `Ground.Act` (id, who, under, kind); M1 `Act`, 21 kinds |
| cite | an edge from an act to an older act it names: the standing it acts under, what it draws on, the voucher it spends | `Ground.Parent`, `Anc`; M1 `Act.named`, `NamesOnlyEarlier` [M1∀] |
| cut | a set of acts closed under cites; on one line, a prefix | `Core.sealed`, `Keepers.sealed` |
| chain | a totally ordered run of acts: a line as its gate saw it, or a run of grants | `Core.gate`'s record; `Ground.Anc` |
| reading | any function of a cut | `Core.stateAt`, `tally`; `Ground.Stands`; `Math.eval` |
| keeper | the one line that orders a set of rivals or holds a shared count | `Keepers.least_restrictive_iff_splits` says when one is needed |
| grant | a lend act; it is a standing while it `Stands` | `Ground.Stands` |
| slice | the part of the record one reader's reading lets through | `keep vis db` in `Math` and `Check` |
| waist 1 / 2 | the least restrictive gate that keeps the laws / any narrowing of it kept as data | `Math.floorGate`, `any_narrowing_is_lawful` |
| Rama task | the executor of one keeper: one thread, one partition, one chain | not in Lean |

---

## 1. The story, and the loop

### 1.1 What happened, causally

| When | What you asked or said | What came out | Did it change something that cannot be changed after the first kept act? |
|---|---|---|---|
| 9 Dec | "How do we add stuff under the :system from softland itself … what is it in softland?" You want permissions and the record shape checked so you can deploy, move in, and experiment. | The wall is one fact: `:system` alone owns the base. That is what makes it stable and what makes it closed. | Named the problem. |
| 10 Dec | "how do i formalize the product side in lean to get first the full scope of loopy loops or edge cases … derive the spec … implement" | 76 statements. M0 = the store as built, as a Lean machine. **42 of 76 broken [gate]**, three of them takeovers. `5-map.md`: six fields. In parallel: Antigravity's clean-room chain (30 operations, 56 theorems) and a run on a stripped copy (stopped that day). | **Yes.** The three takeovers and "nobody inside holds the base" are real, on the real gate. |
| 11 Dec | You approve A1 to A7 and "yes to the rest". | The statements are set: 59 must hold. | **Yes.** Your last decision in this work. |
| 11 Dec | (sessions) | M1: three designs, 14 breaks, then 1, then 0 in 18 worlds. One root under 10 of the 14: *a verdict read another line's present*. Seven sentences proved. 57 choices, 13 to you as packet B. | **Partly.** The root finding is the between-lines law. The 57 choices are mostly rules, and rules are not irreversible once an edition mark exists (§3). |
| 11 Dec | You ask what "for all" covers: "we were not catching all the spectrum and hence the claim of softland that anything can be built in it is false" | The two waists: code only what must hold when every fact is hostile; the rest data. | **Frame only.** It restates S35 and S40. It also opened the wide reading (an evaluator in the core), and most of the later load comes from there. |
| night 11 to 12 | (six cold sessions) | The split held. Six holes, four forks, three new calls. Four Lean trees, each about its own core. Nothing merged. | **The six holes: yes** (the outside world, leaks through verdicts and stamps, the two-act takeover and the vanished owner, the wake-up pool, Rama traps). **The four Lean trees: no.** |
| 12 Dec | "do we have a place where we have the laws list now … I think i have asked this question multiple times" | A deck, a 35,000-word road read, a ledger. The list of 18 laws was written in a chat. | **No.** The same findings in a new form. |
| 13 Dec am | You ask for the work zoomed out. | `OVERVIEW.html`. Audit: about 125,000 lines, 2,300 theorems, no `sorry`. Each tree proves things about its own machine. | Orientation. |
| 13 Dec | (several sessions sent out for unifying mathematics) | Five sketch files and `Emergence.lean`; M1's and M2's passes in chat (§2). One claim withdrawn, one game form and one formula disproved in Lean. | **Three results: yes**, they say what the record must carry (§3 Tier 1). **The rest: no stored shape depends on it.** |
| 13 Dec pm | this prompt | `Core.lean`, the 59 counted (§4), the swap table (§5), this page. | |

### 1.2 The loop, named

The same four decisions were asked four times, in four vocabularies, and none was answered after 11 December (the overview lists the overlaps):

| The decision | As packet B | As a two-waist call | As a "law" of 12 Dec | As mathematics of 13 Dec |
|---|---|---|---|---|
| How owners are removed, and what falls with them | B1, B2, B7 | Calls 4, 8 | law 5 | `two_owners`, `Wins`, down-only `Stands` |
| What is recorded with a judged act | B3, B6 | Call 1 | laws 1, 2 | gate = reading, ratchet |
| Who reads what, and from when | B9, B12, B13 | Calls 3, 9 | laws 6, 8 | the guarded square |
| Who may sign in and what a person holds from the start | B8 | Calls 5, 6 | law in waist 2 | binding is lending |

The mechanism, as I read it: no step of the work was gated on your answer, so
each unanswered packet was met with a more general frame, and each frame
re-derived the same forks one level up. The mathematics of 13 December is the
fourth turn of that wheel. It did real work on the second row. On the other
three rows it gives a better language and the same forks.

**Genuine progress** (it found a break on the real gate, or it fixed what an act must carry):

1. M0 against the gate: 42 breaks, three takeovers. [gate]
2. Your answers to packet A.
3. The between-lines law: a verdict reads its own line's past and another line only as of a named point. [main: `Lanes.lanes_commute`, `reading_another_lane_breaks_order`; M1 search]
4. The six holes of the cold night (found by reading and by prototypes, not by Lean).
5. Today: gate = reading, ratchet, naming, "what remains is a reading". They turn "which rules are right" from a question that blocks the first kept act into one that does not (§3).
6. Today's three falsifications, because each removed something that looked like a result: the inductive `ForcesGoal`, the 3-term change formula, the matroid claim.

**Traps and diminishing returns** (they pulled away from deploying):

1. M1 past d5 as a proving target for all 72 sentences *before* any choice was answered: "a proof of a choice you turn is thrown away" (packet B's own words).
2. Four unmerged Lean trees of the night, each with its own evaluator. Confidence: low, by the overview's own table.
3. The deck, the road read and the ledger of 12 December.
4. The search for one unifying mathematics. Measured by M2's own test (§4): of 59 must-hold statements, 13 are derived in full, on small models, and 21 are not touched at all. The whole road of asks and replies, which is what S11 and your pages of 10 December are about, got no mathematics on 13 December.
5. The wide reading (rules as data run by an evaluator in the core) treated as part of the deploy question. With values in ranges the code knows, three of the six holes do not arise yet (the overview's read, which I share).

---

## 2. The three-layer map: how each piece of mathematics moved

### 2.1 From the six fields of `5-map.md` to 13 December

| Field in `5-map.md` | What stood on 10 and 11 Dec | What it became | Kept or broken |
|---|---|---|---|
| **A. Never, each act** (safety) | Alpern–Schneider; Schneider's enforceable policies [paper]; `Machine.never_iff_invariant` [main] | `Inv/Pol` [chat]; the `N` half of `Math.Lawful` [toy] | Kept, unchanged. |
| **B. Can alone, can always** (games, control) | Ramadge–Wonham's largest controllable set, ATL, coteries [paper]; `Machine.canAlways_*` [main]; "can alone" with the others still | `Wmax` [toy]; `ForcesGoal` [✗]; `Wins`, `rank_wins` [toy], now on a gate [Core]; `two_owners`, even and odd [toy] | "Can alone" is too weak (it is the race X64). The adversarial form is `Wins`. |
| **C. Who may** (access control) | HRU, take-grant, Li–Mitchell–Winsborough, capabilities, Knaster–Tarski, confused deputy [paper]; `circle_stands_nowhere`, `outsiders_alone_never` [main] | down-only `Stands` [toy: Ground]; binding is lending [chat]; `λ_cap` [toy]; naming [Core] | Kept and sharpened. "Keep the rules within the decided kind" (map item 7) was not revisited. |
| **D. Cannot tell** (information flow) | Goguen–Meseguer, Rushby's unwinding, hyperproperties, changing "may"s, intransitive flow [paper]; nothing in Lean | provenance semirings and the square [toy: Math, Check, Emergence] | The square replaces "three local checks" for *views*. Nothing new for verdict bits, stamps, counts, timing. |
| **E. Any order** (concurrency) | Mazurkiewicz traces, CALM, Pnueli–Rosner, invariant confluence [paper]; `lanes_commute` [main] | when a floor across lines exists [toy: Keepers §1]; Winskel [chat]; matroid [✗]; ratchet [Core] | Kept. Traces grow into event structures once rivals are named. |
| **F. Reads, the road, a deploy, a choice** | left-regular band, DBSP, typed protocols, Rice, refinement [paper]; `read_repeat`, `old_record_runs_the_same` [main] | change formula [toy]; `glue` and `override` [toy]; three layers that fit two by two [toy]; zoom adjoints, diagonal [chat]; gate = reading, `replay` [Core] | The road itself (asks, replies, passing down) got nothing. |

### 2.2 Topic by topic

Each block: **Before → After → Discarded**, then the middle layer, then the status.
"Record" is the act and verdict record. "July 3" is `vision/LOG.md`, 3 July:
the knowns and unknowns question, the zoomable map, "how we got here".

#### T1 · One algebra of "what remains" (`LawAlg`, a residuated monoid; `Algebra.lean`)

- **Before:** the wall as the edge of a closure; "a most permissive set of rules exists" was map item 10, not in Lean.
- **After:** a structure `(Q, ≤, ·, 1, \, /, ∧)` with `a·x ≤ b ⟺ x ≤ a\b ⟺ a ≤ b/x`. Proved once for all such: `parts` (`(a·b)\c = b\(a\c)`), `gate_is_grounds`, `two_laws`, `done`, `only_narrows`, `any_order`. Five instances: sets of histories, sets of warrants, amounts, sets of readers, and products of these.
- **Discarded:** nothing false. But it adds no fact that `Math.lean` did not already prove directly (`after_after`, `res_res`). It has no parties and no adversary, so it carries none of the game or secrecy results.
- **Middle:** *waist* = `h \ Wmax`, the law divided by the past. *Permissions*: what a group decision still needs = `W \ Φ`. *Record*: no stored shape. *PStates*: a PState is a kept `h \ W`. *July 3*: none.
- **Status:** [toy], abstract. Not connected to M1 or the store. Tier 2.

#### T2 · The state is what remains (Myhill–Nerode; `Keepers.lean` §2)

- **Before:** "the record is the free thing on acts and a state is the one fold out of it" (map, his question answered straight).
- **After:** `keeps_at_least`: any store that answers right puts two pasts in one state only if what they still allow is the same. `what_remains_is_enough`: that remainder is itself a store. So the least state is the remainder.
- **Discarded:** a stored table of pending claims as a thing of its own (the chat's "§7"). `Core.a_dead_voice_is_not_counted` shows a stored count and the reading come apart the moment a voter is ended.
- **Middle:** *PStates*: every PState is a reading that can be dropped and folded again; none is truth. *Record*: a stored verdict is a memo of a reading (T15). *Permissions*: a tally is read over who holds now.
- **Status:** [toy], abstract over any act type; [Core] for the tally.

#### T3 · When a floor exists across two lines (the ∃/∀ keepers; `Keepers.lean` §1)

- **Before:** Pnueli–Rosner (no algorithm, for two checks that do not see each other); "word each never within one line" (map item 9).
- **After:** `least_restrictive_iff_splits`: for a law over two lines whose gates each read their own past, a least restrictive safe floor exists **exactly when** the law does not tie the lines together (`K u [] ∧ K [] v → K u v`). `shared_count_has_none`: one thing to spend between two lines has none; `give_it_to_line_one`, `give_it_to_line_two`: each division is a floor, neither is the largest.
- **Discarded:** the hope that every "for all" has one floor that mathematics picks.
- **Middle:** *waist 1* holds a cross-line law only if it splits, or if one **keeper** line holds the shared thing. *Rama*: a keeper is one partition and one task. *Permissions*: a total over a person's lanes (B5) has no floor: someone divides it. *Record*: a holding lives on the holder's own line.
- **Status:** [toy], an exact "iff" on an abstract two-line model. It is the theorem behind founder call C3 (§3).

#### T4 · Rivals: Winskel's event structures (`Con`) [chat]

- **Before:** traces: a history up to swapping acts that do not depend on each other; `Lanes.lanes_commute` [main].
- **After:** `(Acts, ≤, Con, Ways)`: `≤` is cites, `Con` the sets of acts that can stand together, a rivalry is a smallest set outside `Con`. Corrected merge theorem: `x ∪ y` is a state iff `x ∪ y ∈ Con` (the first version said merges always exist).
- **Discarded:** "any two states merge".
- **Middle:** a cut is a `Con` set closed under cites. A line exists to order rivals; lines with no rivals between them need no order (F4). *Rama*: one depot partition per set of rivals.
- **Status:** definitions [chat]. Two concrete rivalries [Core]: `chosen_names_rival`, and voices at the number. For M1: the swap table, §5.

#### T5 · Matroid exchange [✗ withdrawn by its author]

- **Claim:** gates and stacked reads are one greedy structure (Rado–Edmonds).
- **Broken by three cases** [chat; I did not re-run them]: several facts in one act that pass or fail as one (a matchoid, not a matroid); weighted budgets of bytes and steps (knapsack); four holders at number 2 removing co-owners.
- **What is left:** the contention statement about weighted withdrawals [chat]. In Lean, the same failure in plain form: `Core.two_of_five_take_the_layer`.
- **Middle:** no local, greedy test says which acts can stand together for budgets or for removals. They stay rivals, ordered by a line. Nothing to store.
- **Status:** withdrawn. No Lean disproof was written.

#### T6 · Provenance semirings and the guarded square (Green–Karvounarakis–Tannen; `Math.lean` §3, `Check.lean` C, `Emergence.lean` §1)

- **Before:** "cannot tell" by Rushby's three local checks, not in Lean (map items 3, 17); what a reply tells on purpose has to be named (X133).
- **After:** rows carry a mark `k`; a joined row carries `k₁·k₂`. For a reading with `vis(a·b) = vis a ∧ vis b`:
  `keep vis (eval db q) = eval (keep vis ∘ db) q`.
  - `Math.keep_eval`: union, select, map, join. `Math.S34`: the mark is who × when × which grants stand.
  - `Math.not_breaks_the_square` [✗ for the unguarded language]: with "not", a hidden row changes what the reader is shown.
  - `Check.square`: the whole language, "not" included, under one guard (whoever sees a kept row sees all of the side it was checked against). `Emergence.keep_eval_stratified` proves a narrower case; `poised_join_zero_leak`.
  - M2 [chat]: one polynomial per row, four evaluations (stands, sight, cost, point); the coupled form `Ψ_D(a) = Φ[x ↦ Σ P(w)]`.
- **Discarded:** "restriction commutes with answering for every view".
- **Middle:** *permissions*: S34 becomes "everything shown to `p` is a guarded view evaluated on `p`'s slice". Time travel is the "when" coordinate; dependency is the "stands" coordinate. *Record*: each row needs its three marks, and they are exactly the lane's read scope, the gate-seen point and the cite to the standing. *PStates*: filter at read or build per slice, same answer. *July 3*: evidence grounds in sources = the provenance of a claim.
- **Left out, on purpose to say:** verdict bits, stamps, counts and timing are not views. The cold night's leaks are all there.
- **Status:** [toy]: a list-relational language with abstract marks. Not a Rama dataflow. Not M1's `CannotTell`, which is [M1 search] and which its own session names as where the next break most likely is.

#### T7 · The change of a view behind a permission (two terms; `Math.lean` §6, `Emergence.lean` §3)

- **Before:** the live read as an incremental view [seeds].
- **After:** `gated_change`: `c′v′ − cv = c′(v′ − v) + (c′ − c)·v`. `gated_change_old`: with the old permission in front a third term is needed. `new_in_front_with_third_term_is_wrong` [✗]: the three-term form with the new permission in front counts a grant's own tick twice. `Emergence.fundamental_zero_cache_streaming`: the sum over any trace telescopes. `symmetric_bilinear_double_counts` [✗].
- **Middle:** a live read pushes `c′·Δv + Δc·v_old`: on a grant, the whole view; on an ending, the retraction of the whole old view. That is the fence the overview asks for on live pushes. *PStates*: no cache between. *Record*: none.
- **Status:** [toy]: identities over the integers. Nothing about a topology or Electric. Tier 2.

#### T8 · Down-only `Stands`, and binding is lending (`Ground.lean`; converse and binding [chat])

- **Before:** least fixed points; `circle_stands_nowhere`, `TiesTo` [main]; cascading removal (Griffiths–Wade), the three lines of taking back (Hagström) [paper]; "never against its source is ours"; `LentNeverEndsItsSource`, `TiesBackToAPerson` not proved.
- **After:** every act names the standing it acts under. `Stands` is inductive: an owner's own standing not ended; or a lend not ended whose parent stands. It looks only **down** the chain (`anc_lt`: what a thing rests on is older).
  `narrow` (S29, S32, S48) · `no_cut_above` (S74) · `fall` (B7, S59) · `rooted` (S30) · `nothing_floats` (S31) · `whole`, `taint` (two halves of S34) · `no_coup`, `any_two_fails_at_five` · a worked history.
  M2 [chat]: the exact converse: let one ending point upward and you get the Liar; let it point sideways without a chain and two arrival orders split. So "nothing lent ends what it is lent from" (your A5) is the exact condition for authority that needs no clock. Binding is lending [chat]: a rule that narrows rides down the same chain; A6's exception and the singleton `:base` go; everyone's session and room are lends from a root charter.
- **Discarded:** `:system` as a holder; ending as a stored clean-up; **B7 as a free choice for lends**: with down-only `Stands`, `fall` is a theorem. For gives it stays a choice: Ground's model has only lends, so it does not say whether a give stands on its giver.
- **Middle:** *permissions* are one relation over acts. *Record*: the cite "under" on every act is a Tier 1 edge. *PStates*: `Stands` is a least fixed point over a graph ordered by ids, so it is maintained incrementally and never stored as a cascade. *Waist*: the check is small and reads only named cites.
- **Status:** [toy]: Ground's model has five kinds of act and scopes that are numbers. M1's grants (`Parent`, `prune`, `endVictims`) are [M1 search] and are not shown to be an instance. Converse and binding: [chat].

#### T9 · `λ_cap`: authority outside the term (`Emergence.lean` §5)

- **Before:** the confused deputy; S37, S48.
- **After:** `PureTerm` has slots, never a grant; `Bundle = (code, capEnv)`; `promote` empties `capEnv`; `promote_zero_authority`.
- **Said plainly:** the proof is `⟨rfl, rfl⟩`. It is true by the construction of a record with two fields. It shows a shape, not that an evaluator cannot leak.
- **Middle:** code kept as data never contains a grant; taking a thing over (S27, S37) binds its slots again under the taker's standings. Matters only on the wide reading.
- **Status:** [toy, by construction]. Tier 2.

#### T10 · The floor as a largest set, and winning against an adversary (`Math.lean` §1–2, `Emergence.lean` §2, `Check.lean` A–B, `Core.lean` §4)

- **Before:** Ramadge–Wonham: a largest set of allowed acts exists, no least [paper]; "can alone" means the others are still; the gap to "whatever the others do" is the race (X64).
- **After, cooperative:** `Lawful W` = no never broken ∧ closed under prefixes ∧ every goal reachable inside `W`. `Wmax` = the union of all lawful sets. `Wmax_lawful`, `Wmax_largest`, `floor_reach`, `floor_least_restrictive`, and the range: `any_narrowing_is_lawful` (any rules, by anyone, that never refuse a protected move keep the laws). M2's `[L, U]` [chat] I read as this, with `U = Wmax`.
- **After, adversarial:** Emergence's `ForcesGoal`, `GameWmax`, `any_narrowing_preserves_game_win`. **[✗]** `Check.noop_blocks`: if the adversary has any move that changes nothing and the goal does not hold yet, `ForcesGoal` is false. A refused act is such a move. So those three theorems hold of nothing real. `Check.Wins` (the adversary plays any number of moves between each honest move) and `rank_wins` survive.
- **Today [Core]:** `enough_can_end`: for any number of holders `n` and any number `k`, a group that reaches `k`, facing others who are fewer than `k`, ends a holding within `k` voices, whatever the others send in between: voices, vouchers, bring-ups, refused acts, taken names. `fewer_cannot_end`. `two_of_five_take_the_layer`: the condition "fewer than `k`" is needed.
- **Discarded:** the inductive game form; "can alone" as the form of S44 and S50.
- **Middle:** *waist 1* is the least restrictive gate that keeps the nevers and keeps the goals winnable; *waist 2* is anything narrower that leaves the protected moves alone. *Permissions*: the number `k` is safe and live exactly when both sides cannot reach it.
- **Not done:** the range theorem for the adversarial form. The old one is void and no new one is written.
- **Status:** `Wmax`: [toy], abstract and cooperative. `Wins` on a gate: [Core], for `voice` only: no let-in, no number change, no close, no leave.

#### T11 · Two owners with no clock (`Math.lean` §4; `Emergence.saddle_point…`)

- **Before:** quorums that can act alone must meet (coteries) [paper]; X102; map item 14.
- **After:** `no_split` (if `n < 2k`, two groups with nobody in common cannot both reach `k`). `two_owners`: **any** rule for two owners that never lets two disjoint groups both decide and never gets stuck makes one of the two decide alone. `even_equal_owners`: no number does both. `odd_equal_owners`: exactly the bare majority does. With a clock: `saddle_point_safety_and_liveness` (`t_cool < t_inactive`).
- **Discarded:** "a number ≥ 2 settles two owners". B1's "neither can remove the other" is one horn of the theorem (safe and stuck), not a free option among many. The options are four: one owner decides alone; each can act against the other (the store today); stuck; or a clock.
- **Middle:** the majority moves to a default kept as data [chat: the floor keeps only M1's four bounds]. A clock is an input of the floor (T15).
- **Status:** [toy]: small exact facts. The saddle point is four lines of arithmetic about a predicate, not a protocol.

#### T12 · `Inv/Pol`, and cuts as down-sets (Birkhoff) [chat]

- **Before:** a never is proved by an invariant [main]; "the tight wall is ours".
- **After:** a Galois correspondence between a waist `W` and the invariants it keeps. A breach is a law outside `Inv(W)`; a wall is an invariant inside `Inv(W)` that nobody asked for; the 57 choices are `Inv(W) \ Closure(Laws)`. Cuts are finite down-sets and acts are their join-irreducibles.
- **Middle:** it gives `choices.md` a definition, and S11's wall a name: an unrequested invariant.
- **Status:** [chat]. Not in Lean. Not computed for M1.

#### T13 · Diagonal and Rice [paper; chat]

- **Before:** Rice: no general test for "can this need be met from inside" (map F). The stripped-copy run: if a part can always be changed from inside, that fact is one nobody inside can change, so there is always a floor.
- **After:** no total rule language evaluates itself (`d(x) = u(x,x) + 1`).
- **Middle:** waist 1 is never empty. An evaluator in the core is metered (steps and bytes) or weaker than its language. A reply's kind (S16, S18) is a claim, not a computed fact.
- **Status:** classical. Not in Lean here.

#### T14 · Gluing, override, three layers, argumentation, zoom (`Emergence.lean` §4, `Check.lean` D, `Keepers.lean` §5; Dung and zoom [chat])

- **Before:** a read through a stack: order matters, a repeat does not (`Overlay.read_repeat` [main]).
- **After:** a value is silent, known, or in tension. `glue` is commutative and idempotent [Emergence], and associative (`Check.glue_assoc`: needed for any number of layers, and missing before). `override_eq_glue_iff_compatible`: nearest-covers and gluing agree exactly where two layers do not contradict. `pairs_fit`, `overlaps_agree`, `no_whole`: three layers that fit two by two and agree on all they share, with no picture that fits all three; `chain_glues`: along a chain that cannot happen (Beeri–Fagin–Maier–Yannakakis). Dung [chat]: "in" is down-only `Stands`; attacks between peers stay undecided. Zoom [chat]: a zoom level is a pair of adjoints on cuts.
- **Middle:** *July 3*: silent is a known unknown when asked for, known is a known known, tension is the disagreement kept visible. A stack read (F5) is one lens among several, so it is data. Rests-on shaped as a tree glues; a circle (S36 allows them) can hide a contradiction no pair shows.
- **Status:** [toy]: small algebra. Dung and zoom: [chat]. Tier 2.

#### T15 · Gate = reading computed early; the floor is where "when" matters; ratchet; naming ([chat] this morning, `Core.lean` now)

- **Before:** "reading another line as it stood at a point never changes" (`PointsKeep`, now [M1∀]); "each act names the point that judges it" (map item 22).
- **After [Core]:**
  - `gate_is_reading`, `sealed`: what the gate wrote at arrival `i` is what a reader computes later from the sequence of acts alone, and later arrivals never change it. `replay_gate`: a rebuild that reads kept verdicts gives the gate's state without judging.
  - `a_filter_is_not_a_refold`: moving a rule from the gate to a reading is sound only if the reading folds the sequence again. Hiding the refused act afterwards is not the same.
  - `judging_again_under_new_code_differs`: judging an old record again under changed code changes an old answer. So the record must say which code judged, or keep the verdict.
  - `seen_mono`, `ratchet`, `basedOn_is_inert`, `backdating_works_when_the_claim_judges`: the gate-seen point only rises on a line; once the line has seen the point that bars a party, every later act of hers is refused whatever she claims; a gate that judged by the claim is backdated.
  - `content_names_block_only_retries`, `content_names_never_rival`, `chosen_names_rival`: with names that are digests, an act finds its name taken only by itself; with chosen names two parties are rivals for one name.
- **Still prose [chat]:** *the floor is where "when" matters*: code must act early exactly when an input cannot be checked later (who was at the door, which rival arrived first, the outside world, the clock) or an output cannot be taken back (what was shown, what was sent, room used), plus the evaluator. *Kept reading = an act*: editing through a zoom level utters an act that rests on the kept reading. The counts "9 rivalries to 5 in the store, 5 to 1 in M1" [chat; not checked by me; see §5 for M1].
- **Middle:** *waist*: "rule at the gate or rule as a reading" is one dial, given the order of arrival. *Record*: the order of arrival of every act, the gate-seen point, the edition of the code, a digest name. *PStates*: a verdict table is a memo. *July 3*: "how we got here" is recomputable from the line.
- **Status:** [Core], one line, four kinds of act, and the base given as a function of its points. "The floor is where when matters" is a criterion, not yet a theorem.

---

### 2.3 Where the mathematics lands on packet B

Added the same evening. This, and not the sort of §3, is what the mathematics
is for: it answers most of what waits on Sid, or says exactly why it cannot.

| Packet B | What the mathematics says | Theorem | So it is |
|---|---|---|---|
| **B1** two owners: neither; from three: any two | With two, any rule that is safe and never stuck lets one of them decide alone; "neither" is the safe one. With three and the number two, two end the third whatever she does. "Any two" stops being safe at four: the number has to be more than half. | `two_owners`, `no_split`, `enough_can_end`, `fewer_cannot_end`, `any_two_fails_at_five`, `two_of_five_take_the_layer` | **corrected**: the default number is more than half. The stuck two-owner layer is a pick (C5). |
| **B3** a setting judges from a point the layer's line names | With no order between layers (F4, his), a verdict can read the base only as of a point fixed on the layer's own line. That road cannot be backdated. | `reading_another_lane_breaks_order` [main], `ratchet` | **forced** by F4. Who may move a layer up is left. |
| **B6** a deploy changes no old verdict | With S66 and the rebuild from depots (both his), something on the act must say which rules judge it. "A new kind of act" is one form of it. | `judging_again_under_new_code_differs`, `replay_gate` | **forced**; the form of the mark is his. |
| **B11** anyone can put a need to any layer | To refuse it the gate would have to read another layer as it is now (packet B's own note). | `reading_another_lane_breaks_order` [main] | **forced** by the same law as B3. |
| **B7** everything given from it ends with it | For a lend: it stands on what it was lent from, and falls with it. For a give: not said. | `fall`, `rooted`, `narrow` | **forced for lends**; for gives, a pick. |
| **B4** one person changes a judging setting alone | If "one alone cannot act against the others" (S73) covers a setting that judges everyone, it takes the number. | `fewer_cannot_end` | follows, if S73 is read that wide. |
| **B5** no limit on what a lane holds in all | A total shared across lines has no least restrictive rule: someone has to divide it. | `shared_count_has_none` | **a pick, provably.** |
| **B9, B10, B12, B13** who reads what | Each is a reading. Under the guard, nothing she may not see can change what a reader is shown, whichever way these are set. | `Math.S34`, `Check.square` | **safe either way**: a layer's choice with a default. |
| **B2, B8** | nothing | — | plain picks. |

Limit, said once: these theorems hold for every history of small models. On
the full mended design (M1, 21 kinds of act) the same sentences are searched
in 18 worlds and seven are proved. The swap table (§5) shows the kinds do
interact, so that limit is real.

## 3. Lean triage: what is owed before you deploy

The hinge is one fact from the overview: *the store's own rule freezes the gate's
rules from the first kept act until there is a way to mark which edition of the
rules judged an act.* So what is irreversible is small: **what an act carries
when it enters the record.** Once an act carries the edition and the point it
was judged at, a wrong rule is mended by a new edition and old acts keep their
answers (`replay_gate`; M1's deploy theorem). Rules then stop being Tier 1.

> **Corrected the same evening, after Sid asked what "first kept act" is and by
> what rule this section sorts.** Read this before the tables.
>
> *Kept for good* is his decision of 2 December (`src-store/README.md`,
> "Decisions of 2 December 2026", entry 1): the experiments' logs are never
> thrown away, and they run in the live depot. The **first kept act** is the
> first act of that log. The phrase is a session's. No act has been kept yet.
>
> Two different things are fixed from that act on, and this section first ran
> them together. (1) The act's form: his decision. (2) The gate's rules: **a
> session's pick** (the same section, entry 6, A5: "No gate rule changes after
> the first kept act until the way to mark the rules' edition is built"), made
> when he handed A5 to the session, and his to turn.
>
> **The rule this section sorts by is a session's:** *can it be put right later
> without throwing the log away?* It came with the pasted prompt ("ONLY the
> irreversible record/edge properties"), and I added one step of my own: if a
> mark for the rules' edition is built first, a rule can change later, so the
> choices of packet B do not block. That mark is not built. Against this sort
> stands his line of 2 December on this very point: "what is pending on a5 that
> might require later on to fix it i would rather do it now".
>
> **One error, mended below.** `:version` is the edition of the act's list of
> parts (entry 6: "`:version` stays what `act.clj` says"). It is not the rules'
> edition and must not be given that second job. R3 and step 2 of §6 now say
> "a mark for the rules' edition": a new thing, whose form is his to decide.
>
> By this sort, of what is marked "before the first kept act" below only one
> thing strictly is: the mark for the rules' edition (R3; C1; packet B's B6).
> With it, both ways of rebuilding stay open (`replay_gate`: a kept verdict is
> a memo). R2 and C2 (B3) are needed when the first setting that judges goes
> into the base (S70). R4 and C3 are a check of the code first. R7 and C4
> default to a lane for each audience, as the store has it. "Not blocking by
> this sort" does not mean "not his": every rule of the store is his.

### Tier 1 — settle before the first kept act

Stored shapes and cites. For each: what exists in the store (as the overview reports it; I did not read `src-store`), the statements that need it, and the Lean owed **on M1 d5**, not on a toy.

| # | On the record | In the store today | Statements | Lean, and where it stands |
|---|---|---|---|---|
| R1 | The order of arrival of every act on its line, refused ones too | Yes: a row on the lane's line; a refused act is kept | S23, S33, S51, F1 | **Done** [M1∀]: `RecordGrows`, `EveryActKept`, `RefusedChangesNothing`. Template: `Core.gate_is_reading`. |
| R2 | The base point the **gate** saw, on each judged act, apart from the writer's `:based-on` | No. `:based-on` exists and no gate reads it | S25, S49, S70, S75 (B3) | **Owed:** `JudgedAtItsPoint` and "the named point never goes back", for every history of M1. Today [M1 search]. Template: `Core.ratchet`, `seen_mono`. |
| R3 | Which edition of the rules judged: a mark of its own (not `:version`, which is the edition of the act's parts) | Not built (A5). A session's freeze on gate rules stands in for it | S66, S49 (B6) | **Owed:** "a deploy that only adds kinds changes no old verdict", for any added kind. Today proved for one (`old_record_runs_the_same`, the deploy of `7-m1-proofs.md`). Template: `Core.replay_gate`. |
| R4 | The act's id is a digest of its content | `:act-id` is added at the door, and a `:digest` is kept. **Whether the id is that digest I did not check.** | S51, F1, B's entry 54 | None owed if it is a digest: `content_names_block_only_retries`. If it is chosen: `chosen_names_rival` applies. |
| R5 | The cite "under": each act names the permission it acts under, each permission what it was given or lent from | Yes, per the overview | S29–S32, S48, S74 (B7) | `OnlyWithStanding` **done** [M1∀]. The other five are [M1 search]. Not a blocker once R3 is in: a rule here is an edition. |
| R6 | A voice is an act on the layer's line with its voter; a tally is read over who holds now | No voices at all: one owner alone ends another | S44, S50, S72, S73 | [M1 search]. Template: `Core.enough_can_end`, `snap_back`, `a_dead_voice_is_not_counted`. Not a blocker once R3 is in. |
| R7 | One lane with named parts, or a lane for each audience | One lane | S34, S45 | No Lean. A key shape. Yours (C4). |

**So the Lean owed before the first kept act is two proofs on M1 d5: R2 and R3.**
Everything else in Lean is either done (R1) or can follow as an edition.
And one check that is not Lean: the same acts through the mended gate code and
through M1, with the harness that gave the 21 million pairs.

**Tier 1b — before a second party is let in.** An edition mends a rule from now
on. It does not undo what a wrong rule already let through, and three kinds of
thing cannot be taken back at all: who holds a layer after a takeover, what was
shown to someone, what was sent outside. While you are alone inside, a breach
of these costs a fresh start. From the second person on it does not. So before
anyone else gets standing: S50, S73, S74 (who holds) and S34 (what is shown)
have to hold on the gate as built. Today each is [M1 search], and the session
that argued the mend names S34 as where the next break most likely is. The
Lean worth writing then is R5 and R6 on M1 d5 (the five theorems of
`Ground.lean` and the two of `Core.lean` §4, on M1's own grants and voices),
and the square on M1's reads.

### Tier 2 — do not block the deploy on these

Each is a rule, a default or a reading: changeable by a new edition or by an act once R2 and R3 hold.

| Thing | Why it can wait | Where it stands |
|---|---|---|
| The number and the majority default; B1, B2, B4 | data on the layer; a new edition changes the rule | `enough_can_end` [Core]; M1 search |
| The cascade (B7), lending rules | `fall` says the cascade is a reading; rule = edition | [toy]; M1 search |
| Who is shown what: B9, B10, B11, B12, B13, the late joiner | readings | the square [toy] |
| Limits and their values (B5 as a default) | values in the base; ceilings in code are an edition | — |
| The evaluator, its operations, `λ_cap`, watchers and wake-ups | arise only on the wide reading | four unmerged trees |
| The change formula, zero-cache pushes | an optimisation of a reading | [toy] |
| Glue, tension, zoom, argumentation | readings and lenses | [toy], [chat] |
| `LawAlg`, `Inv/Pol`, event structures, provenance as four evaluations | language; no stored shape | [toy], [chat] |
| The clock way out for a vanished second owner (Call 8) | ship B1's "neither" as the default; add the clock as an edition | [toy] |
| The road of asks and replies | new kinds of act; adding kinds keeps old answers (R3) | untouched on 13 Dec |
| A signature on the act | a new version of the act; old acts keep the door's word | — |

### Tier 3 — what Lean cannot settle: the founder calls

Each with the theorem that says mathematics stops there. The first four touch a stored shape and belong before the first kept act.

| # | The call | The theorem that stops | Before first kept act? |
|---|---|---|---|
| C1 | **What a rebuild reads.** The door stamps the point and the edition and a rebuild judges again from the depots (your decision of 13 October), or the kept verdict is the truth. | `replay_gate`: for one edition the two are the same function. `judging_again_under_new_code_differs`: judging again needs the edition on the act. Mathematics does not prefer one. | **Yes** (R3) |
| C2 | **How a setting that judges reaches a layer** (B3, S25). Each line names a point of the base and anyone can move it up; or changes of that kind are ordered against every line. | "Nobody is judged by an older value than the newest" cannot be kept with no order between lines [paper: Bailis and others; main: `reading_another_lane_breaks_order`]. `ratchet`: the per-line road cannot be backdated. | **Yes** (R2) |
| C3 | **Which names people choose** (a lane's name, a handle), and who wins a clash. | `chosen_names_rival`; with digests the question does not arise (`content_names_never_rival`). | **Yes** for the act id (R4) |
| C4 | **Parts of a lane, or a lane for each audience** (Call 3). | none: a key shape | **Yes** (R7) |
| C5 | **Two owners** (B1, Call 8): one decides alone, or neither can, or a clock. | `two_owners`; `saddle_point_safety_and_liveness` for the clock | No: a default |
| C6 | **The number for an even count of owners.** | `even_equal_owners`: none is both safe and never stuck; `odd_equal_owners`: for odd, the bare majority | No |
| C7 | **How a shared room is divided** (B5: a total across a person's lanes). | `shared_count_has_none` | No |
| C8 | **A requirement that asks for a silence** (a veto, "no objection"). | `silence_is_not_kept`: it does not stay met; it needs a point or a clock | No |
| C9 | **"Not" in a view beyond the guard** (what a hidden row may cancel; B9 and the late joiner live here). | `not_breaks_the_square`, and `Check.square` for the guard that is enough | No |
| C10 | **The core holds values in ranges, or an evaluator** (Calls 1, 2). | the diagonal: an evaluator is metered or weaker than its language; nothing says which to build | No, if you start narrow |
| C11 | **Who the sender is** (B8, Calls 5, 6). | none: every model assumes it | No: the door's word is on each act |
| C12 | **The person a layer was made for is not special** (B2). | none; your line: "is choice not a softland made fact" | No |

Changed by the mathematics: **B7** is forced for lends (`fall`); for gives it is still his. **B6** is C1 seen from the other side.

---

## 4. Deliverable 2: `Core.lean`, and the 59 counted

### 4.1 `proofs/sketch-2026-12-13/Core.lean`

Compiles with Lean 4.36, core only: no error, no warning, no `sorry`; every
printed theorem rests on at most `propext`, `Classical.choice`, `Quot.sound`.
927 lines. Run: `cd proofs && lake env lean sketch-2026-12-13/Core.lean`.

**The model.** One line. `Act = (who, name, basedOn, kind)`. Four kinds:
`voice t` (a holder's voice to end the holding of `t`), `issue to` (a one-use
voucher, named by the act's name), `spend v`, `bringUp m`. The state: who holds,
the voices as stored, the vouchers, which are spent, which names are on the
line, the base point the line has seen. The code is given `n`, the number `k`,
and what the base bars at each of its points. Every arrival is kept with the
point the line had seen and the verdict.

| Asked for | Theorems | What they say |
|---|---|---|
| Gate as early reading | `gate_state`, `gate_is_reading`, `sealed`, `replay_gate`, `a_filter_is_not_a_refold`, `judging_again_under_new_code_differs` | T15 |
| Ratchet | `pt_mono`, `seen_mono`, `ratchet`, `basedOn_is_inert`, `backdating_works_when_the_claim_judges` | T15 |
| Naming | `named_inj`, `taken_iff`, `content_names_block_only_retries`, `content_names_never_rival`, `chosen_names_rival` | T15. The digest's injectivity is a hypothesis: it is the one assumption about hashing. A real hash is collision-resistant, not injective, so on the store the theorem reads "unless two acts collide". |
| `Wins` on a governance step | `adv_keeps`, `hon_step`, `enough_can_end`, `fewer_cannot_end`, `three_holders_two_end_the_third`, `two_of_five_take_the_layer` | T10. `Star`, `Wins`, `rank_wins` are copied word for word from `Check.lean`. The adversary is any act of the model by a party outside the group. |
| Snap-back | `countP_drop_one`, `snap_back`, `ending_a_holder_reopens_what_she_voiced`, `a_dead_voice_is_not_counted` | When a holder is ended, every count she had voiced in drops by exactly one. Nothing is updated: the count is read off who holds now. A stored table would have let one holder alone end another. |
| The one-use voucher | `voucher_spent_at_most_once`, `dead_issuer_voucher_never_spends` | In every record, from every state, at most one heard spend of a voucher. A voucher whose issuer no longer holds is never spent. |

**What `Core.lean` is not.** It is not the store and not M1. It has no let-in,
no change of the number, no close, no leave, no write, no ask, one line only,
and the base is a function given whole (a real gate must also refuse a point
the base has not reached on its task). The voucher's chain is one link long;
the general chain is `Ground.fall`, on Ground's model. "Poised" claims across
two pending proposals are not modelled: the voucher theorem is about spends.

### 4.2 M2's test: the 59 must-hold statements against the shape

The rule of the count. Against `Core.lean` and the five sketch files only.
**D** = a theorem states the sentence, for every history of that file's small model.
**D½** = a theorem states part of it; the part missing is named.
**C** = true by construction: the model has no way to say the contrary. Weaker than D.
**A** = follows with one named assumption that no file states.
**P** = a founder pick, with the theorem that stops.
**U** = no theorem in these files bears on it.
None of the 59 is derived for M1 or for the store.

| Class | Count | Statements |
|---|---|---|
| **D** | **13** | S8, S24, S29, S30, S31, S32, S37, S40, S44, S48, S55, S74, S66 |
| **D½** | **13** | S3, S23, S26, S27, S28, S33, S35, S45, S49, S51, S70, S73, S75 |
| **C** | **3** | S54, S69, S71 |
| **A** | **6** | S1, S9, S13, S34, S43, S50 |
| **P** | **3** | S12, S25, S46 |
| **U** | **21** | S2, S4, S6, S7, S11, S14, S15, S16, S17, S18, S19, S20, S21, S22, S36, S39, S52, S53, S56, S68, S72 |

So: **13 of 59 in full, 16 more in part or by construction, 6 on one assumption, 3 picks, 21 untouched.**
"A few theorems replace the 64" is not shown. Twelve of the 21 untouched are the road (S14–S22, S52, S53, S56).

The trace, row by row:

| S | Class | Theorem | What is missing, or the assumption |
|---|---|---|---|
| S1 | A | — | a root charter that lends seeing the base to everyone [chat: binding is lending] |
| S2 | U | — | a fact about what is stored; shown only by building |
| S3 | D½ | `Ground.nothing_floats` | "a few" is who holds, not a theorem |
| S4 | U | — | a "can": resting on the base |
| S6, S7 | U | — | product facts |
| S8 | D | `Ground.nothing_floats`, `rooted` | permissions are acts on the record |
| S9 | A | = S24 (D) + S50 (A) + S66 (D) | S50's assumption |
| S11 | U | = S68 (U) + S69 (C) + S70 (D½) | S68 |
| S12 | P | `Keepers.shared_count_has_none` | B5 |
| S13 | A | — | the door says truly who sends |
| S14–S22 | U | — | the road: no ask, reply or passing down in any of the six files |
| S23 | D½ | `Core.gate_is_reading`, `sealed` | "audited" only; "to the point" is not a sentence |
| S24 | D | `Ground.nothing_floats`; `Core.fewer_cannot_end` | |
| S25 | P | `Core.ratchet` for the per-line road | B3 (C2) |
| S26 | D½ | `Emergence.override…` | "can choose" is not stated |
| S27 | D½ | `Emergence.promote_zero_authority` | the act of the base's holders that takes it in |
| S28 | D½ | `Ground` (a lend by an owner is heard; `wg2`) | letting in a holder: not in these files |
| S29 | D | `Ground.narrow`, `agent_cannot_widen` | |
| S30 | D | `Ground.rooted` | |
| S31 | D | `Ground.nothing_floats` | |
| S32 | D | `Ground.narrow` | |
| S33 | D½ | `Core.gate` keeps every arrival | who is shown it: B12 |
| S34 | A | `Math.S34`, `Check.square`, `Ground.whole`, `taint` | everything a party is shown is a guarded view: no verdict bit, stamp, count or timing outside it |
| S35 | D½ | `Math.any_narrowing_is_lawful` | says what may be data; the list of what must be code is prose (T15) |
| S36 | U | — | |
| S37 | D | `Emergence.promote_zero_authority` | by construction of the bundle |
| S39 | U | — | [M1 search]: nothing by name |
| S40 | D | `Math.any_narrowing_is_lawful`, `Wmax_largest`; `Keepers.least_restrictive_iff_splits` | |
| S43 | A | `Ground.Under` (the standing's holder is the sender) | the door says truly who sends |
| S44 | D | `Core.enough_can_end` | the default number: C5, C6 |
| S45 | D½ | `Ground.narrow` (a standing over less) | a "part" is a number there |
| S46 | P | `Keepers.sealed` for content | B3 says a setting that judges cannot be tried first |
| S48 | D | `Ground.narrow`, `Under` | |
| S49 | D½ | `Core`: the seen point is on each entry | the edition of the code: R3 |
| S50 | A | `Core.fewer_cannot_end` | the last holder cannot leave or close as a side effect; two owners: C5 |
| S51 | D½ | `Core.sealed` | a reply naming its ask: no reply act |
| S52, S53, S56 | U | — | the road |
| S54 | C | `Ground`: a standing is a root or a lend | |
| S55 | D | `Math.keep_eval`, `Check.square` | reading a pointer = evaluating it on the reader's own slice |
| S68 | U | — | proved as a walk on M1 |
| S69 | C | `Ground.nothing_floats` | someone holds if anything is on the record |
| S70 | D½ | `Core.judge` reads the base at the seen point | the narrow reading only; the wide one is C10 |
| S71 | C | — | no model gives a name any power |
| S72 | U | — | no close in these files; [M1 search] |
| S73 | D½ | `Core.fewer_cannot_end`, `a_dead_voice_is_not_counted` | ending only; closing and handing away not modelled |
| S74 | D | `Ground.no_cut_above`, `agent_cannot_end_lender` | |
| S75 | D½ | `Keepers.sealed` | following by default is a setting |
| S66 | D | `Core.replay_gate` | which road: C1 |

---

## 5. The swap table on M1

Run by a helper session with a Lean script it wrote
(`sketch-2026-12-13/SwapTable.lean`), on M1's own `judge` and `step`. The table
for `ground` is complete and kept in `sketch-2026-12-13/swap-table-ground.txt`;
I ran that part a second time myself and it came out the same. I did not check
the script's classifier line by line. A second table, over all 18 worlds of
`World.all`, was stopped unfinished: after ten minutes it was on its third
world. The script runs both tables; nothing of the second is reported here.

**What was run.** The world `ground` of `M1/World.lean` with all 21 kinds of act
switched on, every state within two heard acts of its start: 384 states. At
each state, every pair of distinct candidate acts on the same line: 1,510,626
pairs, in 45 seconds. For a pair `a`, `b`: is each heard alone, is each heard
after the other, and are the two end states the same.

| Class | Meaning | Pairs |
|---|---|---|
| Dead | neither is ever heard | 1,025,378 |
| **F** Free | same verdicts and same state in both orders | 467,546 |
| **S** Rests-on | one is heard only after the other | 11,454 |
| **O** Order | both heard in both orders, the states differ | 2,991 |
| **W** One-way | each heard alone; one shuts the other out, not the reverse | 2,967 |
| **R** Rivals | each heard alone; whichever comes first shuts the other out | 290 |

Six kinds have no candidate act in `ground` (it has one layer): `write2`, `make`,
`rest`, `stay`, `bringUp`, `extra`. The other fifteen, worst class seen per pair
of kinds (`.` no pair, `-` only dead pairs):

```
    en wr gi le em li eh sn cl lv as aa rp rc la
en  .  .  .  .  .  .  .  .  .  .  F  F  .  .  .    enter
wr  .  O  S  S  W  S  F  F  F  W  .  .  F  F  F    write
gi  .  S  S  S  R  W  F  F  F  W  .  .  S  S  F    give
le  .  S  S  F  R  S  F  F  F  W  .  .  S  S  F    lend
em  .  W  R  R  R  W  F  F  F  W  .  .  W  .  F    endMay
li  .  S  W  S  W  O  S  O  F  W  .  .  S  S  F    letIn
eh  .  F  F  F  F  S  F  F  F  W  .  .  F  F  F    endHolding
sn  .  F  F  F  F  O  F  F  F  W  .  .  F  F  F    setNumber
cl  .  F  F  F  F  F  F  F  -  F  .  .  F  F  -    close
lv  .  W  W  W  W  W  W  W  F  R  .  .  W  F  F    leave
as  F  .  .  .  .  .  .  .  .  .  F  F  .  .  .    ask
aa  F  .  .  .  .  .  .  .  .  .  F  F  .  .  .    askAbout
rp  .  F  S  S  W  S  F  F  F  W  .  .  F  F  F    reply
rc  .  F  S  S  .  S  F  F  F  F  .  .  F  F  F    replyCode
la  .  F  F  F  F  F  F  F  -  F  .  .  F  F  -    letAnswer
```

**The four Rivals cells, each with its witness:**

| Cell | After | The two acts | What it is |
|---|---|---|---|
| `leave × leave` | p0 lets p1 in | p0 leaves G · p1 leaves G | The last holder cannot leave (S50). A true rivalry between holder acts. |
| `endMay × endMay` | p0 gives p1 the changing of x0 | p0 ends that grant · p1 ends that grant | The same grant ended by its giver and by its holder: the second finds nothing to end. Both orders end the grant. (The script sorts on verdicts and did not compare end states for this class: that the states agree is my reading of the witness.) |
| `give × endMay` | p0 gives p1 the giving of x0; p1 lends it to agent0 | agent0 gives it to p1 · agent0 ends its own lend | After the give, the end is refused: it would take down something of p1, whom agent0 borrows from (the lend-back rule, X138). After the end, there is nothing to give with. |
| `lend × endMay` | p0 gives agent0 the giving of x0; agent0 gives it to p1 | p1 lends it back to agent0 · agent0 ends its own grant | The same rule from the other side. |

**The claim, "Rivals appears only among holder acts": false as worded.** With
"holder acts" read as the five acts on who holds a layer (`letIn`, `endHolding`,
`setNumber`, `close`, `leave`), three of the four Rivals cells are outside it.
What the table does show: **every Rivals cell is between two acts that change
who holds something**, a layer (`leave`) or a permission (`give`, `lend`,
`endMay`). No rivalry involves a write, an ask, a reply, an entry or a close.
Two of the three grant rivalries exist only because of the lend-back rule.

**Twelve One-way cells:** `write×endMay`, `write×leave`, `give×letIn`,
`give×leave`, `lend×leave`, `endMay×letIn`, `endMay×leave`, `endMay×reply`,
`letIn×leave`, `endHolding×leave`, `setNumber×leave`, `leave×reply`. Eleven of
the twelve have an ending in them (`leave` or `endMay`): using a standing
against ending it. Two come from one rule of M1, a holder holds from nobody:
once p1 is let in, a give to her is refused (`give×letIn`) and no grant of hers
is left to end (`endMay×letIn`).

**Three Order cells:** `write×write` (the last one wins: `G.says`),
`letIn×letIn` and `letIn×setNumber` (the open motions and the number).

**One thing the table found that nobody asked it:** 195,482 pairs are Free only
after the script renames grant ids. Compared strictly, the two orders differ in
`G.grants` (194,915 pairs) and `G.motions` (567): M1 numbers a grant by the
order it arrived in. That is the naming theorem's case, inside M1: name a grant
by the digest of the act that made it and those states are equal as they stand
(`Core.content_names_never_rival` is the small-model form). The chat's count
"M1's 5 rivalries to 1" I could not confirm: none of the four Rivals cells here
is a rivalry over a name.

**Limits.** One world, depth 2, 15 of 21 kinds. A cell marked F is "no
interference found", not a proof. Rests, stays, bring-ups, makes and
two-thing writes are not in this table at all.

---

## 6. Monday morning: the path to deploying `src-store`

1. Answer three things: **B6** (C1: the act says which rules judge it); whether the core starts narrow (C10: values in ranges the code knows, no evaluator); whether packet B's positions stand as the defaults of edition 1. **B3** (C2) is yours when the first setting that judges goes into the base.
2. In `src-store`: build the mark for the rules' edition (A5) as a thing of its own, not on `:version`; its form is yours to decide. An old edition's rules are never edited. `:based-on` stays the writer's claim, read by no gate, as today. The base point the gate saw comes in with B3.
3. Check how `:act-id` is made. If it is not a digest of the act, make it one; a second sending stays a no-op.
4. Give the base a holder who is a person (S69, yours), and make voices acts on the line, as M1 d5 does. Put in edition 1 only the three takeovers you already ruled wrong (A3, A4, A5), as M1 d5 mends them.
5. Run the harness you have: the same acts through the new gate code and through M1, until they agree.
6. One Lean proof on M1 d5, for every history: a deploy that adds kinds keeps old answers (R3; `Core.replay_gate` is the template). The point that judges (R2; `Core.ratchet`) is owed when B3 goes in.
7. Deploy on one node. Sign in. Send the first kept act. (The overview notes two things a deploy still needs that no page of this work checked: a deploy config for the runtime and a signed-in surface for sending acts.)
8. From here a rule is an edition and a default is an act. Packet B's thirteen are defaults of edition 1; turn each when it bites, in use. Before you let a second person in: Tier 1b.
9. Keep one page of what bit you. That page, not a new frame, is what the next proof is for.
10. Left for later, on purpose: the evaluator, the road as acts, the unifying mathematics. Each waits for an experiment that needs it.
