# Proposal: Open Tradeoff Axes & Due-Diligence Layer Over Pending Questions

> **Provenance:** Drafted by **Carbon (High)** on 2026-11-30 (`main` at `a0b039af`), from Sid's exploration on 29–30 Nov 2026. Nothing in `CLAUDE.md` or `.agents/skills/` has been changed yet — this page exists to be attacked by Fable and Neon before anything lands.
>
> **What was read vs. run:** Read `CLAUDE.md`, `.claude/skills/design-pitfalls/SKILL.md`, `history/docs/carry-on.md`, `.claude/output-styles/build.md`, `src/proposal/OPEN-FOR-SID.md`, `.agents/skills/multi-model/references/observations.md`, and 21–29 Nov `softland-memory` receipts. No cluster or proof runs were needed for this page.
>
> **Author's known lean to suspect:** Carbon leans toward closing early (`"small"`, `"clean"`, `"done"`), can under-specify how prose holds up on rushed passes, and shares Gemini-family priors with Neon (`observations.md`, `«b6fa0993»`). Reviewers should specifically attack where this proposal cuts too far, leaves an easy rationalization loophole, or bakes in a shared blind spot.

---

## 1. The Problem (Receipts From 26–29 Nov)

1. **Scattered, unscreened questions reached Sid as fake decisions.**
   Twenty-one items (`src/proposal/OPEN-FOR-SID.md`: `A1–A8`, `B1–B7`, `C1–C6`) accumulated across 8 handoff/review files. When audited on 29 Nov, at least 5 of the 8 items in Group A (`A2b`, `A3`, `A4`, `A6`, `A8`), plus `B1` and `B6` (`90cea545`, already on `main`), were not Sid decisions at all — they were unfixed races, seam bugs, misattributed quotes, disposable-scaffolding creep, or bundled multi-layer prompts.

2. **Why existing docs didn't stop it:**
   - `history/docs/carry-on.md` (532 lines) and `vision/LOG.md` (1,360+ lines) are broad narrative records across all phases; sessions do not actively run them against each question.
   - `.claude/skills/design-pitfalls/SKILL.md` (104 lines) *did* work on stored-form conflations (Q1–Q8, Q10), **but**:
     - It lives only in `.claude/skills/` (missing from `.agents/skills/`, so Carbon, Neon, and Codex don't see it in their skill lists).
     - Only 2 of Sid's 7 moves in Group A (conflated fields Q1/Q2, false binary Q7) are straightforwardly in it; host-code-vs-material, disposable scaffolding, live-table-vs-linked-history query, inert-depot-act-vs-ETL-vs-consumer, and replay/untrusting-party checks are either cryptic leaps or missing.
     - Line 101 says *"Name no fix beyond the split"*, which actively encouraged sessions to dump splits onto Sid's desk instead of resolving plain engineering fixes.

3. **The deeper design trap Sid flagged (avoiding BOTH local minima):**
   - **Local Minimum #1 (No lens — anchor on what exists):** Reading current Clojure code first captures the session's frame; the model proposes local patches or false binaries inside today's code shapes.
   - **Local Minimum #2 (Imperative checklist — obey the slogan):** Writing new checks as commandments (*"put policy in data"*, *"query instead of carry"*, *"express updates as acts on acts"*) violates `CLAUDE.md:164-166` (*"don't write in language that would make it seem like everything is fixed and HAS TO BE DONE like the way it is described"*). Models mechanically obey the slogan, stop pushing back when floor code or materialized state actually wins, and stop inventing orthogonal directions Sid wouldn't have defaulted to.
   - **Target:** *"The heuristic to reach a decision is as much if not more important than the final answer."* Widen the space the model searches, ground it in Softland's stack tradeoffs, invite directions different from Sid's first instinct, and still force a committed, falsifiable call (never *"there are tradeoffs on both sides, up to you"*).

---

## 2. The Proposal (Three Small Parts)

### Part A — Add 5 Open Tradeoff Lenses (Not Commandments) to `design-pitfalls`

Move `.claude/skills/design-pitfalls/` to `.agents/skills/design-pitfalls/` (symlinked back to `.claude/skills/`), drop workpackage-specific bug IDs/dead filenames so future UI/MCP/Trail sessions don't treat the file as "store-only," and add **11–15** framed as **axes + assumption-breaking + mandatory owned position**:

11. **Stratum axis (`compiled floor ↔ Softland material ↔ disposable bootstrap`):**
    Locate the choice on this line and test sliding it both ways. What unlocks if inhabitants and agents can inspect, fork, and compose this as Softland material — versus what breaks, slows down, or hits bootstrap circularity (gate determinism, bounded reads, OS/crypto boundaries, cross-lane agent tax) if it leaves host code? If it sits in temporary pre-self-hosting scaffolding (CLI, `/yes` HTML), are we investing permanent complexity in a tool meant to be replaced (while still keeping its seam honest on errors and exit codes)? Is there a smaller floor primitive that unlocks the whole range above?

12. **Commitment-time axis (`carried on the act ↔ live projected table ↔ queried over linked history`):**
    Separate write-vs-read on one act (Q4/Q5) from **live state vs. linked history**. What is lost forever unless captured at the moment of the act (such as author intent in `:based-on`), versus what recorded acts and stamps already answer by query or rebuildable projection? Across Softland's full life (thousands of live readers, years of dead sessions, zero caching patches), weigh write seeks, table key growth, push fanout, and query cost at each point on the axis.

13. **Meaning & lifecycle axis (`inert recorded act ↔ gate/ETL derivation ↔ consumer/view lens`):**
    Which layer actually owns this concern? An act in the depot is raw, sender-authored input; gates/ETL deterministically derive PStates; consumers query PStates through their own lenses. Test moving the concern up or down a layer: does a sender-written field accidentally select gate security rules? What happens on `t=0` replay if gate rules change later? Where do new acts referencing prior acts cleanly replace special-case mutations — and where do **true erasure or live revocation** forbid an overlay because state must physically leave tables or stop pushing bytes immediately?

14. **Adversarial & concurrency axis (`one mind ↔ delegated agent ↔ untrusting parties, under retries`):**
    Where does a happy-path design fail under duplicate delivery, out-of-order `t=0` replay, async module boundaries (e.g. Auth vs. Store), narrowed agent lends, or **two parties who do not trust each other** (one party cannot write receipts into another's lane; a sender can lie in any act field)? When a valid combination of acts leaks or races today, check whether fixing the underlying mechanism (such as a monotonic stamp) keeps the full spectrum legal and safe before proposing to ban the combination.

15. **Local-minimum escape & owned position (required before settling or asking Sid):**
    - *Break the frame first:* What hidden assumption makes the obvious options look like the whole space or an either/or? Look explicitly for an orthogonal split or an unexpected direction — **including one Sid wouldn't default to, or one that pushes back on moving things into data/queries because the stack tradeoffs favor the floor.**
    - *No fence-sitting:* None of axes 11–14 has a pre-ordained winner. After mapping the range, **take a concrete position**: state what you pick, the exact cost your pick pays in this stack (Rama, Electric, WebGPU, multi-agent use), why that cost beat the alternatives, and what concrete case or measurement would prove your pick wrong. Never conclude *"there are tradeoffs on both sides, up to you."*

*(Plus update `SKILL.md:101`: "Name no fix beyond the split" applies only when reviewing a builder's diff. When screening open questions, if a check exposes a plain bug, race, or scaffolding leak with one sound fix, resolve it as engineering rather than handing a broken binary to Sid.)*

---

### Part B — One Reusable `/due-diligence` Skill Over `src/proposal/OPEN-FOR-SID.md`

Create `.agents/skills/due-diligence/SKILL.md` (symlinked to `.claude/skills/`), usable both **upstream** (before a builder/reviewer adds an item to `OPEN-FOR-SID.md`) and **on demand** (typing `/due-diligence` or `/swarm /due-diligence` whenever `OPEN-FOR-SID.md` accumulates items):

1. **Bounded collection (1 read-only gatherer subagent):**
   - Pulls 3–5 short verbatim past lines of Sid's from `softland-memory` (`bin/memtool`) per topic cluster (plus `recall` when wording shifted across phases), so relevant past pushbacks wake up dynamically for the current domain *without* growing static phase manifestos like `carry-on.md`.
   - Verifies bare `file:line` and `git log` receipts on `main` (catching already-merged zombies like `B6` and misattributed quotes like `A1`), returning a compact packet (< 2 pages, zero opinions) so the parent judge's context stays clean.

2. **Two-sided collision & local-minimum pass:**
   - Applies `design-pitfalls` (Q1–Q15) + pulled precedents **against** `rama-pitfalls` and hard security/erasure/locality physics.
   - Actively checks whether an orthogonal framing dissolves the apparent tradeoff.

3. **Three-bucket output (no silent drops):**
   - **Bucket 1 — Engineering calls (removed from `OPEN-FOR-SID.md` into build queue):** Items where one side cleanly wins (bugs, races, zombies, scaffolding cleanup, or reversible defaults). Recorded in a compact 3-line receipt (*pick · cost paid · what would turn it*) so Sid can still spot and flip any fork without answering a 21-item quiz.
   - **Bucket 2 — Genuine deadlocks & irreversible forks (stay in `OPEN-FOR-SID.md`):** Items where two real constraints genuinely collide or "Who decides what" applies (stored act shape, product word, trust/erasure boundary). Unbundled (1 concern per item) and rewritten in plain words with a concrete lived example — plus the session's recommended position and grounds, never a neutral menu.
   - **Bucket 3 — Pull-only evolution:** No manual tracking tables. New lines enter `design-pitfalls` only when `softland-memory` shows Sid turning sessions **twice in the same direction**.

---

### Part C — Minimal Supporting Repo Hygiene

1. Fix the broken review pointer in `CLAUDE.md:174` (currently points all reviews to `.claude/skills/staff-product-architect.md`, an August WebGPU 4px-grid UI doc) and clean up duplicate un-symlinked skill folders between `.claude/skills/` and `.agents/skills/`.
2. Flip `review-template.md` so fresh reviewers read **diff + Sid's raw ask first** before seeing the builder's design notes, and flag edited/removed proof lines.
3. Add a tiny `bin/check-quotes` script (`memtool who` + substring check on `‹id›` citations in READMEs) so `A1`-style misattributed quotes fail mechanically.

---

## 3. Four Live Fault Lines (Attack These Specifically)

1. **Does "no pre-ordained winner" reopen the back door to Local Minimum #1?**
   When a rushed session reads *"none of axes 11–14 has a pre-ordained winner"*, will it just rationalize keeping convenient Clojure code as *"paying the floor cost"* — effectively neutralizing Softland's bias toward malleable material? How do we preserve full freedom to push back *without* letting laziness masquerade as "principled engineering"?

2. **Will dynamic `memtool` lookup retrieve signal or anchoring noise?**
   Keyword `memtool` misses when vocabulary shifts (e.g., from Store gates to Trail views), while broad searches can pull exploratory spitballing from months ago and anchor the model on outdated context (`carry-on.md:410` — *"seems right while thinking aloud must not be repackaged as a ruling"*). What exact retrieval rule separates high-value past pushbacks from historical noise?

3. **Silent cumulative drift across Bucket-1 "engineering" resolutions:**
   One reversible engineering choice rarely hurts; twenty in the same direction (always picking the slightly more code-bound, store-heavy, ordinary-software option) quietly builds the wrong product. Does the 3-line Bucket-1 receipt actually prevent cumulative drift, or will Sid skip reading 15 receipts just like a 21-item sheet?

4. **One skill or two (`design-pitfalls` vs. `/due-diligence`)?**
   Is `/due-diligence` genuinely a separate job (workflow + `memtool` gatherer + `OPEN-FOR-SID.md` pruning), or is creating a second skill already over-splitting and guaranteeing sessions load one and forget the other?
