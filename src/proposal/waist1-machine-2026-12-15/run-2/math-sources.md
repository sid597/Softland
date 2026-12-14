# Math left off the machine page: the source passages (for finding m of run 2)

Gathered on 2026-12-15 for `gather-math.md`. Collection only: every passage
below is copied word for word from the record, with no change, summary or
correction. The index is the merging session's own list of what it did not
carry, «d389d8bf» (session "fable-max merger", 2026-12-14 20:17 UTC), items 1
to 8; one section per item follows.

## How to read the source lines

- Each passage is in a fenced block. Above it: who wrote it, the record id it
  was copied from, and the date and time (UTC). `‹id›` is a line of Sid's (here
  always a paste or long prompt holding another model's text, not his words);
  `«id»` is a session's own text.
- Every passage was checked, by script, to be an exact substring of the text
  the record holds under the id given (`memtool line ‹id›` / `memtool reply
  «id»`, or the record's index `live/idx/fetch.db`).
- **Papers A to D.** The merging session received them as ‹ca7b6a22› pastes #2
  to #6 (2026-12-14 16:21 UTC). The record does not keep the text of tagged
  pastes, so the papers are cited from ‹8ddb2f6d›, where Sid pasted the same
  four papers into neon's session at 16:22 UTC and the record keeps the whole
  text (it is also whole in ‹63077832›, carbon's session, 16:21 UTC). Every
  paper passage below was also checked against the ‹ca7b6a22› pastes as they
  stand in the merging session's transcript; they are identical. Paper B is
  two pastes (#3 and #4), named "first part" and "second part" below.
- **Who wrote the papers.** The record names only two: "model-1" says "Paper
  A is this session's own first answer" and "model-2" says "Paper B is my own
  first two answers" (both in ‹61b822e0›). Papers C and D are unlabelled
  (carbon «59be4b9b», neon «f60e762d»: Antigravity sessions, "Viewed
  LAWS.md:1-385"). Below they are named only as Paper A to D.
- **neon** is the session f45dd08c (its texts «71f8be04», «d90e0729»,
  «afe9e35c», «9467e738», «df57f8fe», «0a08c39b»), and also "orchestrator
  neon" for three texts written at 02:08 and 04:41 UTC on 14 December, before
  the papers. **carbon** is the session f0d3579c («7acb135e», «3dd14402»,
  «04698082», «81452c74», «2462f331», «ab7d6ee1», «73e6a4d5», «3af8fb13»).
  The attribution is Sid's own labelling in ‹df5c2170› ("neon::" before
  «71f8be04», "carbon:::" before «7acb135e»).
- **model-1 and model-2** are two more models whose syntheses Sid pasted in
  ‹61b822e0› (session "orchestrator neon", 16:55 UTC); they reached the
  merging session in ‹19d0e75c› paste #1.

| Source | Record id | Time (UTC, 2026-12-14) |
|---|---|---|
| Papers A–D | ‹8ddb2f6d› (= ‹ca7b6a22› pastes #2–#6) | 16:22 (16:21) |
| neon, synthesis | «71f8be04» | 16:27 |
| carbon, synthesis | «7acb135e» | 16:32 |
| model-2 and model-1, syntheses | ‹61b822e0› | 16:55 |
| neon, four-way collision | «d90e0729» | 17:03 |
| carbon, four-way collision | «3dd14402» | 17:05 |
| neon, on fable-max | «afe9e35c» | 17:10 |
| carbon, on fable-max | «04698082» | 17:10 |
| neon, ranking and next steps | «9467e738» | 17:13 |
| neon, review of the merged version | «df57f8fe» | 17:17 |
| carbon, review of the merged version | «81452c74» | 17:19 |
| carbon, ordering and Fusion.lean | «2462f331» | 17:39 |
| neon, takes carbon's plan | «0a08c39b» | 17:40 |
| carbon, /goal brief | «ab7d6ee1» | 17:42 |
| carbon, on fable-max round 4 | «73e6a4d5» | 17:44 |
| carbon, roadmap | «3af8fb13» | 18:11 |
| neon (orchestrator neon), earlier | «3a1d558c», «e827b3e4» | 02:08 |
| neon (orchestrator neon), earlier | «7747bc48» | 04:41 |


## 1. The dual game

W* = { B : O∖B ∉ W }, T* = w(O) − T + 1, veto players, silence in dual form T′* = max(1, T* − w(S)).

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
### Lens IV: Dynamic Simple Games, Alexander Blocking Duality & Constitutional Mechanism Design
*(Focus: [Laws 16–22](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L92-L142), [32–33](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L189-L196), [52](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L149-L154), [Section L L310–321](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L310-L321))*

1. **Primal Winning Game $\mathcal{W}$ vs. Alexander Dual Blocking Game $\mathcal{W}^*$ (`[AIRTIGHT]`)**:
   $(O, w, T)$ defines a weighted **Monotonic Simple Game** $\mathcal{W} = \{C \subseteq O \mid W(C) \ge T\}$, whose **Alexander Dual** $\mathcal{W}^* = \{B \subseteq O \mid O \setminus B \notin \mathcal{W}\}$ has threshold:
   $$T^* \;=\; W(O) - T + 1.$$
   Coalitions in $\mathcal{W}^*$ block every $T$-act; singletons $\{i\} \in \mathcal{W}^*$ ($w_i \ge T^* \iff W(O \setminus \{i\}) < T$) are **veto players**.
   - Look at [Law 18](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L110-L117) and [Call 2](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L362) through $(\mathcal{W}, \mathcal{W}^*)$:
     - Law 18.1 ($W(O) \ge T \iff T^* \ge 1$): $\emptyset \notin \mathcal{W}^*$ (live).
     - Law 18.2 ($|O| \ge 2 \implies \forall i,\; \{i\} \notin \mathcal{W}$): **no dictators** in $\mathcal{W}$.
     - Call 2 retired $\forall i,\; \{i\} \notin \mathcal{W}^*$ — explicitly **allowing veto players** in $\mathcal{W}^*$ (including unanimity $T = W(O) \iff T^* = 1$), because [Law 21](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L127-L140) resolves veto-deadlock in extensive form!

2. **Exact Primal–Dual Formula of Silence Removal & Multi-Seat Generalization (`[AIRTIGHT THEOREM + COUNTEREXAMPLE]`)**:
   Under [Law 21](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L133-L137), when silent set $S \subsetneq O$ is removed leaving active survivors $R = O \setminus S \neq \emptyset$, the primal threshold becomes $T' = \min(T, W(R))$, which transforms the **dual blocking threshold** as:
   $$T'^* \;=\; W(R) - \min(T, W(R)) + 1 \;=\; \max\bigl(1,\; T^* - W(S)\bigr).$$
   Notice what this actually means as a **pure simple-game operator** $\mathcal{F}_{\text{sil}}(\mathcal{W}, R)$:
   $$\mathcal{F}_{\text{sil}}(\mathcal{W}, R) \;=\; \begin{cases} \{C \subseteq R \mid C \in \mathcal{W}\} & \text{if } R \in \mathcal{W} \;\text{ (silent } S \text{ had no veto; treat } S \text{ as voting NO)} \\ \{R\} & \text{if } R \notin \mathcal{W} \;\text{ (silent } S \text{ held a veto; survivors } R \text{ collapse to unanimity!)}. \end{cases}$$
   - **Critical Discovery for [Section L L310–311](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L310-L311) (*"founders and investors must each agree"*) (`[AIRTIGHT COUNTEREXAMPLE]`)**:
     Multi-class seats are dimension-$k$ simple games $\mathcal{W} = \bigcap_{m=1}^k \mathcal{W}(w_m, T_m)$ where players can have weight $0$ in another class's clause. **Naive coordinatewise $T'_m = \min(T_m, W_m(R))$ FAILS [Law 18.2](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L113)!**
     *Proof*: Take $O = \{F_1, I_1, I_2\}$ with Founder clause $w_1 = (2, 0, 0), T_1 = 2$ and Investor clause $w_2 = (0, 1, 1), T_2 = 1$. Pre-state has zero dictators ($F_1$ needs an investor; $I_1, I_2$ need $F_1$). Now $F_1$ times out, leaving $R = \{I_1, I_2\}$ ($|R| = 2$). Coordinatewise `min` yields $T'_1 = \min(2, 0) = 0$ and $T'_2 = \min(1, 2) = 1$, under which **$\{I_1\}$ and $\{I_2\}$ each pass both clauses alone — two solo dictators with $|R|=2$!**
     By contrast, the game-theoretic operator $\mathcal{F}_{\text{sil}}(\mathcal{W}, R)$ sees $R = \{I_1, I_2\} \notin \mathcal{W}$ and sets $\mathcal{W}' = \{\{I_1, I_2\}\}$ (unanimity of surviving investors), preserving both liveness and non-dictatorship across **all** monotonic simple games of any dimension $k \ge 1$!

3. **Anti-Griefing Separation of CAS vs. Liveness Heartbeats (`[AIRTIGHT]`)**:
   [Law 17](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L102-L105) separates the CAS versioned governance state $S_0$ from silence-timer heartbeats (`challenge`, `"I am here"`). Game-theoretically, this prevents **minority CAS-abort griefing**: if `"I am here"` mutated $S_0$, a weight-$1$ dissident could perpetually invalidate a majority's multi-step owner-act assembly without having blocking weight $T^*$.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
- **Waist 2 (Day-1 Base Data)**: The Clojure-to-$\mathcal{E}_e$ compiler ([Lock 1](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L340)), default read-time conflict resolvers $\rho$ ([Law 39](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L211-L215)), OAuth/passkey verifiers ([Law 30](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L183-L186)), and owner-tool preflight analyzers ([Section L L318](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L318-L319): computing dual veto thresholds $T^*$ and part-clearance diffs before a voice is cast!) are all pure Waist-2 data/code in $L_0$, needing zero kernel changes.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
1. **Universal Silence Residuation & Multi-Seat Dictatorship Counterexample (`[AIRTIGHT — Prove & Falsify Now]`)**:
   - *Prove* for **all** finite $O$, **all** integer weights $w_i \ge 1$, and **all** $T \ge 1$ (closing [Section L L324](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L324-L328)'s finite sweep): under [Law 21](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L133-L137), removing any $\emptyset \subsetneq S \subsetneq O$ updates $(T, T^*) \mapsto (\min(T, W_R),\; \max(1, T^* - W_S))$ and universally preserves [Law 17](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L96-L97) and both clauses of [Law 18](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L110-L114).
   - *Falsify* naive coordinatewise $T'_m = \min(T_m, W_m(R))$ on dimension-$2$ multi-class seats ([Section L L310](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L310-L311)) via the 3-owner `{Founder, Investor1, Investor2}` counterexample, and *prove* that the simple-game operator $\mathcal{F}_{\text{sil}}(\mathcal{W}, R)$ preserves liveness and non-dictatorship for **every** finite monotonic simple game $(O, \mathcal{W})$.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
## Lens C — Games: a weighted simple game, a meet and a compare-and-swap

**Objects.** The owner state is (O, w, T, timer, signatures). The winning sets are W = {S ⊆ O : w(S) ≥ T}. Law 18 says exactly two things: O ∈ W (the lane can act), and no singleton is in W when |O| ≥ 2 (no dictator). The page leaves two things free:
- **veto players** — stated on the page as the owners' choice;
- **properness** — whether two disjoint sets can both win; not stated anywhere.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
**Flows it opens.** The stored owner state can be row-shaped with one row today, which makes dimension a value and not a kind. The record's form is Sid's call; my position is that it is the right default. The owner tool's parked display becomes computable: blockers are the dual game, and "proper or not" is one inequality.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| Blockers are the sets that meet every winning set | C | This answers the parked "who could then block every change". | **[tight]** corollary |
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| What the owner tool shows | blockers are the sets meeting every winning set; a new owner reads every part | **[tight]** |
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
  - Clojure-to-$\mathcal{I}_e$ compiler ([Lock 1](file:///mnt/data/projects/Softland/proofs/LAWS.md#L341)), OAuth/passkey verifiers, caps, global rules, default conflict resolvers $\rho$, and the owner-tool preflight analyzer ([Section L](file:///mnt/data/projects/Softland/proofs/LAWS.md#L318-L319): Alexander dual veto sets $\mathcal{W}^*$, properness test, clearance diffs) all live as day-1 Base data.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
2. **`Core/Game.lean` (~60 LOC):** `SimpleGame O := Finset O → Bool` (monotone), `ValidGame` (generalized Law 18), `silenceContract W R := (W ∩ P(R)) ∪ {R}`, `WeightedGame` (`w ≥ 1, T ≥ 1`), Alexander dual `blockingGame`, `isProper`.
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC** · one table row

~~~~text
| **`carbon`** | **Wrong properness formula (`2T > w(O)`)** | Repeated Paper A/D's mistake in Section 3C; falsified by integer weights `(2,2,2), T=3` and `(3,3,3), T=4`. Exact properness is $\mathcal{W} \subseteq \mathcal{W}^*$ ($\forall A,B \in \mathcal{W},\, A \cap B \neq \emptyset$). |
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
- `Softland/Governance.lean` (~55 LOC): `SimpleGame`, `ValidGame`, `blockingGame` (`W*`), `isProper := W ⊆ W*`, `silenceContract W R`, CAS voices, put-if-absent challenges.
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
1. **Universal Silence & Properness:** Prove $\mathcal{F}_{\text{sil}}(\mathcal{W}, R)$ preserves `ValidGame`, `isProper` ($\mathcal{W} \subseteq \mathcal{W}^*$), vetoes, and confluence for all finite monotone games; prove equivalence to $\min(T, W(R))$ iff $w \ge 1$; exhibit counterexamples `(5,0,1; 6)`, `(2,2,2; 5)` (batch-only), `{F₁, I₁, I₂}` (coordinatewise `min` dictator), and `(2,2,2; 3)` / `(3,3,3; 4)` (proper despite $2T \le W(O)$).
~~~~

**neon · record «9467e738» · 2026-12-14 17:13 UTC**

~~~~text
  8. *Governance:* Keep 1D weights in Waist 1 storage, expose $\mathcal{W} \subseteq \mathcal{W}^*$ properness and dual blockers $\mathcal{W}^*$ in the owner tool.
~~~~

**neon · record «afe9e35c» · 2026-12-14 17:10 UTC** · one table row

~~~~text
| **Missed 4 real seams** | Missed [Law 2 × Law 17](file:///mnt/data/projects/Softland/proofs/LAWS.md#L39-L40) ("judged once" vs. waiting for voices), [Law 21 × Law 30](file:///mnt/data/projects/Softland/proofs/LAWS.md#L183-L186) (sign-in revocation capture + keyless-seat squat), properness $\mathcal{W} \subseteq \mathcal{W}^* \not\Leftrightarrow 2T > W(O)$, [Law 24 × Law 16](file:///mnt/data/projects/Softland/proofs/LAWS.md#L160-L161) (lending voices/`"I am here"`), and [Law 39](file:///mnt/data/projects/Softland/proofs/LAWS.md#L211) "stale" under open conflicts. |
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC** · copied as written: it gives properness as 2T > w(O); neon «d90e0729» line "Wrong properness formula" and carbon's own «3dd14402» say that formula is not properness

~~~~text
- **Waist 2 (`[AIRTIGHT DATA ON BASE]`):** Initial Base acts installing the Clojure-to-$\mathcal{I}_e$ compiler ([Lock 1](file:///mnt/data/projects/Softland/proofs/LAWS.md#L341)), OAuth/passkey verifiers, default conflict resolvers $\rho$, and owner-tool preflight analyzers computing dual veto blockers $\mathcal{W}^*$, properness ($2T > w(O)$), and read-clearance diffs ([Section L](file:///mnt/data/projects/Softland/proofs/LAWS.md#L318-L319)).
~~~~

## 2. The interpreter as a metered evaluator, and its roles

⟨c, σ⟩ ⇓ v at cost (steps, bytes, depth); verifier, rule, fold, reaction as typed limits on one evaluator.

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
3. **Graded Evaluation & Cost Semiring ([Laws 11–12, 43–44, 49–51](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L73-L78)).**
   Every execution of the single interpreter $\mathcal{I}_e$ carries an immutable, edition-pinned resource grade:
   $$\langle c, \sigma \rangle \Downarrow_e^{(s,\, m,\, d)} v, \qquad (s \le S_{\max},\; m \le M_{\max},\; d \le D_{\max})$$
   tracking steps $s$, bytes $m$, and causal depth $d$, alongside windowed per-`(root_lender, part)` rate budgets with **no lifetime total** ([Law 51](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L259)).
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
#### Primitive 5 — **One Edition-Pinned Metered Pure Interpreter $\mathcal{I}_e$ in Four Typed Harnesses** *(Lens I + III + IV)*
One pure, deterministic, `(steps, bytes)`-metered evaluator $\mathcal{I}_e$ fixed per edition $e$, wrapped by four capability-enforcing harnesses (the *harness*, not the guest code, enforces security):
1. **Door Verifier:** `ExternalProof × Π_b → Option(PersonId)` (seals outcome only).
2. **Gate Rule:** `Act × View_guarded(sender, p) → Pass | Refuse` (pure veto; refuses if rule reads $p$ and $\neg\mathrm{see}(\text{sender}, p)$).
3. **Part Index Fold:** `IdxState × TakenAct_p → Either(Stale, IdxState)` (isolated, asynchronous, never blocks/fails writes).
4. **Core Reaction Runner:** `TakenAct_p × View(p) → List(Act)` enforcing cause-idempotency `(reaction_id, cause_act_id)`, depth $d < D_{\max}$, confinement to $p$ unless carrying live `rel(p → dst)` tenure, and per-`(root_lender, p)` quota.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)** · one item of a list of required witnesses

~~~~text
   - Non-stubbed metered interpreter: $\mathcal{I}_e$ executes nontrivial bounded computation hitting step/byte caps across at least two distinct rules editions $e_1 < e_2$ that genuinely diverge on some act while old acts keep $e_1$'s verdict.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
2. **One Graded Pure Monad $\mathbb{T}$ Specializing to All Five Stored-Code Roles (`[AIRTIGHT]`)**:
   The bounded total interpreter of edition $e$ ([Laws 11–12](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L73-L78)) evaluates judgments in a coeffect/effect-graded monad:
   $$\Gamma \;\vdash_e\; M \;:\; \mathbb{T}_{\bigl[\mathrm{Rd} \subseteq \mathbf{Loc},\; \mathrm{Wr} \subseteq \mathbf{Loc},\; (s, b) \in \mathbb{N}^2,\; d \in \{0..D_{\max}\}\bigr]}(\tau)$$
   All five execution contexts in [LAWS.md](file:///home/antigravity/sid597/Softland/proofs/LAWS.md) are simply static grade constraints on $\mathbb{T}$:
   - *Door Verifier ([Law 30](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L183-L186))*: $\mathrm{Rd} = \{\text{BaseKeys}(b)\},\; \mathrm{Wr} = \emptyset,\; \tau = \mathrm{Option}(\mathbf{PersonId})$.
   - *Act-Only Rule ([Law 13](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L82))*: $\mathrm{Rd} = \emptyset,\; \mathrm{Wr} = \emptyset,\; \tau = \{\mathsf{ok}, \mathsf{refuse}\}$ (runs for all senders).
   - *Part-Reading Rule ([Law 13](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L80-L82))*: $\mathrm{Rd} = \{p\},\; \mathrm{Wr} = \emptyset$; **Coeffect Guard**: requires $\mathsf{See}(p) \in \mathrm{Eff}(\text{sender})$, else immediate $\mathsf{refuse}$.
   - *Index Fold ([Law 14](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L84-L86))*: $\mathrm{Rd} = \{p\},\; \mathrm{Wr} = \{\mathrm{idx}_p\},\; \tau = \mathrm{Idx}_p \oplus \mathsf{Stale}$ (error sum severed from Gate verdict).
   - *Stored Reaction ([Laws 41–45](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L222-L236))*: $\mathrm{Rd} = \{p\}$ at depth $d < D_{\max}$, emits intents to $q \in \mathrm{Wr}$ at depth $d+1$ iff $q = p \lor \mathsf{Release}(q) \in \mathrm{Eff}(\kappa_r)$.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
- **Multi-Timescale Flows Opened**:
  - *Waist 2 (`[Lock 1](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L340)`) *: Because $\mathcal{E}_e$ is ~16 immutable cost-fixed operations, compilers (Clojure $\to \mathcal{E}_e$, query planners, DSLs, formal verifiers) live as **ordinary user-upgradable Waist-2 data in the Base**, enabling Softland to compile and evolve itself from inside the medium without touching Waist 1.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
5. **One Graded Evaluator $\mathcal{E}_e$ + Cause-Idempotent Projections**:
   Total $(s,b)$-bounded pure interpreter running rules, isolated `Idx ⊕ Stale` folds, door verifiers, and depth-bounded reactions deduplicated by target-part `seen_causes`.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
## Lens D — Information: views, measurable verdicts, graded code

**Objects.** A clearance is a set of parts. view_c is the restriction of the history to those parts, plus c's own acts and receipts. Non-interference for c means every observation c can make factors through view_c.

Stored code lives in a total language whose every term carries a cost in (steps, bytes), a grading. It has three hooks with three typed powers:
- a rule returns refuse or pass;
- a fold writes only its own index, or marks it stale;
- a reaction is a party holding only lent tenures, with a bounded cause depth and per-lender accounts.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
- **The floor** is what cannot move: growth, purity, groundedness to a person, the game on root tenures, the quotient, the meter.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
- **Cost**: each operation has a fixed cost, so a run is total and deterministic under a ceiling.
~~~~

**Paper B (second part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #4 (2026-12-14 16:21 UTC)**

~~~~text
- **C** is rules and folds as level-1 tenures holding metered code.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
- **One Metered Pure Evaluator $\mathcal{I}_e$** in four capability-enforcing harnesses: (1) Door verifier (seals outcome only), (2) Gate rule (view $\in \{\emptyset, \pi_{\text{sender}}(p), p\text{ if see else Refuse}\}$), (3) Async per-part fold (`Idx ⊕ Stale`, no arrow to Gate), (4) Core reaction runner (depth $d < D_{\max}$, confined to $p$ unless live `Release(p → dst)` tenure, submits via Door).
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC** · one table row

~~~~text
| Take-away immunity, closed-lane retraction, runaway kill-switch ([Laws 19–20](file:///mnt/data/projects/Softland/proofs/LAWS.md#L118-L126)) | Edition interpreter $\mathcal{I}_e$, ceilings $(s, b, D_{\max}, L_{\max})$, Base policy $\Pi(b)$, read-time conflict resolver $\rho$ |
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
- **Explicit domain parameters ($\theta_{\mathrm{W1}} \in \Theta$):** The `(pol, auth)` assignment table (encoding [Calls 6–8](file:///mnt/data/projects/Softland/proofs/LAWS.md#L366-L368) and [Law 52](file:///mnt/data/projects/Softland/proofs/LAWS.md#L149-L154)), 1D weighted rows for $\mathcal{W}$, anti-dictatorship & person-only owner predicates ([Laws 16, 18.2](file:///mnt/data/projects/Softland/proofs/LAWS.md#L92-L114)), enabled rule-view modes (`{ActOnly, PartRead}` vs. `SenderOnly`), edition opcode table $\mathcal{I}_e$ & ceilings $(S_{\max}, B_{\max}, D_{\max})$, and whether new owners must co-sign ([Section L](file:///mnt/data/projects/Softland/proofs/LAWS.md#L320-L321)).
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
- `Softland/Machine.lean` (~120 LOC): `BaseSnap` (`Π`, `Σ`), `SideStore` (omitted from `stepLane`!), `PartState`, `CtlState`, `LaneState`, 4-conjunct `evalVerdict` + `stepLane`, total fuel-metered `evalCode`, and fail-closed lazy `readLayered`.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| 11 | One metered interpreter. A role (rule, fold, verifier, reaction) is only a harness: what it may read and what it may return. | A B C D | 11–14 |
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
- operations and costs (11–12);
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
4. The judge (about 120): kinds and the table, acts, an environment holding the policy and per-person lookup as plain functions and stored rules as an abstract total evaluator, the step, and the run of a history.
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| 8 | One metered evaluator; its roles differ only in what it may read and what its output may do. | A B C D |
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| Judge | operations, acts, the base read and the evaluator as parameters; verdict, step, run as a fold | 80 |
~~~~

**neon (session "orchestrator neon") · record «3a1d558c» · 2026-12-14 02:08 UTC** · written before the papers, against the laws as they stood then

~~~~text
> 4. **Bounded Resource & Quiescence Monoid** (Single 16-op dual-fuel `(steps, bytes)` VM, hard ceilings, effective `min(laneLimit, baseCap)` lattice, per-`(root-lender, part)` isolated quotas, bounded cause-chain depth & dedup)
~~~~

**neon (session "orchestrator neon") · record «7747bc48» · 2026-12-14 04:41 UTC** · written before the papers, against the laws as they stood then

~~~~text
     - **Three — and only three — doors for stored code** (all running on one dual-fuel `(steps, bytes)` pure VM with fixed per-edition op costs):
       1. `narrow`: monotone endomorphism on `Shape` (`Shape.narrow`), restricted strictly to writes to its own part (never running on governance, recovery, or its own lifting).
       2. `read`: pure projection (index folds whose failure stales only their own index; door verifiers whose output is sealed by value).
       3. `act`: borrowed party under $\mathcal{M}$ with core-stamped `cause`, depth cap, root-lender per-part quota, and same-fiber-or-borrowed-release IFC.
~~~~

## 3. Non-interference as one theorem, with its six obligations

The six obligations are Paper D's (Lens III, "Six Scattered Laws Are One Inductive Proof"); the other statements of the same theorem follow it.

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)** · copied as written: see the note on Paper D's theorem 3 below

~~~~text
1. **Observational Equivalence (PER / Projection Semantics).**
   For a lane $\ell$, let $P_{\text{low}} \subseteq \text{Parts}(\ell)$ be any subset of parts, and define the trace-projection equivalence $L_1 \approx_{P_{\text{low}}} L_2$ iff deleting all acts purely touching $\overline{P_{\text{low}}}$ (holding Base snapshots $\Psi$, fixed-path acts, and active releases fixed) yields identical projected logs. For any viewer $v$, let $\mathcal{O}_v(L)$ denote all observations legal for $v$: whole histories of parts with `see(v, p)` ([Law 35](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L202-L203)), refusal receipts of $v$'s own acts ([Law 40](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L216-L218)), side-store bytes referenced by facts $v$ may see ([Law 46](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L240-L244)), and layer reads through authorized hops ([Law 37](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L206-L209)).

2. **The Master Equation — Mechanized Per-Part Non-Interference:**
   For every non-owner viewer $v$ with $\mathrm{see}(v) \subseteq P_{\text{low}}$, in the absence of (a) human acts by a principal holding `see` on $\overline{P_{\text{low}}}$ and (b) active lent declassification releases $\mathrm{rel}(p_{\text{hi}} \to p_{\text{lo}})$:
   $$L_1 \approx_{P_{\text{low}}} L_2 \;\implies\; \mathcal{O}_v(L_1) = \mathcal{O}_v(L_2).$$
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
#### Non-Obvious $\leftrightarrow$ Laws & Dualities Revealed

- **[Airtight] Six Scattered Laws Are One Inductive Proof:**
  Look at six seemingly unrelated rules in `LAWS.md`:
  1. *Per-part watermarks* ([Law 7](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L56-L59)) — stops secret-part activity from shifting public-part $b_{\text{eff}}$;
  2. *Blind-writer rule veto* ([Law 13](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L79-L83)) — a state-reading rule unconditionally refuses a `write`-only sender (constant function of secret state!), killing adaptive probing;
  3. *`:replaces` requires `see`* ([Law 39](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L211-L215)) — kills the CAS probing oracle for blind writers;
  4. *Per-lender per-part non-shared quotas & no lane-wide numbers* ([Laws 36, 40, 43, 44](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L204-L205)) — closes covert timing/exhaustion and sequence-number gap channels;
  5. *Confinement + dynamic release* ([Law 45](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L233-L236)) — closes indirect stored-code exfiltration;
  6. *Upload-only per-part salted holds* ([Law 46](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L240-L244)) — closes cross-part deduplication probing AND post-erasure dictionary guessing.
  Under Lens III, these are literally the **six proof obligations** of a single Non-Interference + Hiding theorem!
- **[Airtight] Exact Epistemic Justification for Section L's Blind-Voting Rules:** [Section L](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L313-L314) parks "a stored rule that reads only its sender's own earlier acts, which would refuse a second vote at write." Lens III proves immediately why this is **safe without weakening non-interference**: the sender's own earlier acts already lie in $\mathcal{O}_{\text{sender}}(L)$! Refining the rule-read view for blind writers from $\emptyset$ to $\pi_{\text{sender}}(p)$ keeps the PER invariant intact.
- **[Airtight] Human-vs.-Machine Asymmetry:** Laws 37 ("A holder can still retell what she read") and 45 ("A person is never held back by this") formalize the exact realistic boundary of IFC: **mechanized non-interference** holds strictly for all ambient store mechanics and code, while human persons are explicit declassifiers of their own clearance.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
- **Type-level Non-Interference:** $\delta_p$ never receives `State(p')` for $p' \neq p$. Layering is strictly a read-time functor over `(D(V), ▷, inherit)` checking `see` at every hop.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)** · copied as written: neon «71f8be04» §2 item 4 says this blanket claim misses the blind-writer leak

~~~~text
### 3. **[Airtight Core + Boundary Falsification Target]** Coupled Per-Part Mechanized Non-Interference
> **Theorem / Falsification Target:** For any two depot traces $L_1, L_2$ of lane $\ell$ agreeing on Base snapshots, fixed-path acts, and acts touching $P_{\text{low}}$ (with no active release from $\overline{P_{\text{low}}}$ to $P_{\text{low}}$ and no human cross-part writes), every non-owner viewer $v$ with $\mathrm{see}(v) \subseteq P_{\text{low}}$ satisfies $\mathcal{O}_v(L_1) = \mathcal{O}_v(L_2)$ — covering verdicts, watermarks, refusal receipts, quotas, indexes, and blob probes. Moreover, extending blind-writer stored rules to read $\pi_{\text{sender}}(p)$ ([Section L](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L313-L314)) preserves the theorem.

- **Why test in Lean next:** Formalizing this single theorem mechanically verifies Laws 7, 13, 14, 35, 36, 39, 40, 43, 44, 45, and 46 *together* — and is predicted to **falsify on multi-part acts ([Law 5](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L52))** and **global sequential `act_id`s ([Section L](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L303-L304))**, forcing those two Path-2 design calls cleanly.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
4. **Non-Interference as Coalgebraic Bisimulation $\approx_Q$ (`[AIRTIGHT]`, with one subtle leak below)**:
   For a non-owner observer with `See`-clearance $Q \subseteq \mathrm{Parts}(L)$, define $\sigma_1 \approx_Q \sigma_2 \iff \forall p \in Q,\; \sigma_{1,p} = \sigma_{2,p}$. Requiring $\approx_Q$ to be a **Mealy bisimulation** (actions on $p' \notin Q$ cannot alter any observation or receipt available to the $Q$-observer) *derives* four laws as corollaries of one equation:
   - Refused acts cannot move $\Gamma_p$ ([Law 7](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L58-L59));
   - All counters, base points, indexes, and receipts must be fibered per-part with zero lane-wide sequence numbers ([Laws 36, 40](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L204-L218));
   - State-reading rules on $p'$ must refuse senders lacking `See(p')` *without running on $\sigma_{p'}$* ([Law 13, Call 4](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L79-L83));
   - `:replaces` must require `See(p')` ([Law 39](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L211)), because staleness refusal leaks whether a secret write landed!
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
  1. **The Slow-Door Blind-Write Covert Channel Breaks $\approx_Q$ (`[AIRTIGHT COUNTEREXAMPLE]`)**: Suppose Alice holds `Write` *without* `See` on secret part $p' \notin Q$ ([Law 29](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L179)). Public base policy $\mathcal{P}\mathit{ol}$ lowers an act-size cap from $50\text{ KB}$ at $b_1$ to $10\text{ KB}$ at $b_2 > b_1$ (or revokes verifier $V$ at $b_2$). Alice wants to learn 1 secret bit: *"Did Eve land a taken write on secret part $p'$ at or after $b_2$?"* Alice sends a $20\text{ KB}$ blind write to $p'$ through a slow door still at $b_1$ ([Section L](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L315-L317)). By [Law 7](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L56-L59), if Eve wrote to $p'$ ($\Gamma_{p'} = b_2$), Alice's act is judged at $\max(b_1, b_2) = b_2$ and **refused**; if Eve did not ($\Gamma_{p'} = b_1$), it is judged at $b_1$ and **taken**. By [Law 40](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L216-L218), Alice reads her receipt, distinguishing $\sigma_1 \approx_Q \sigma_2$!
  2. **Multi-Part `:version` Metadata Leak ([Law 5](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L52-L53) vs. [Laws 35–36](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L202-L205)) (`[AIRTIGHT FRICTION]`)**: Law 5 says `:version` *"names only the act's list of parts"*. If one atomic act writes to `[public, secret-acquisition]` and a reader of `public` *"reads all it ever said"* ([Law 35](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L202)), exposing the unprojected `:version` list leaks secret part names (and atomic all-or-nothing refusal across multiple parts couples their refusal channels).
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
3. **Per-Part Coalgebraic Non-Interference $\approx_Q$ under Slow Doors & Blind Writers (`[AIRTIGHT — Falsifies Blind Receipts, Then Proves Bisimulation]`)**:
   - Formalize $\sigma_1 \approx_Q \sigma_2$ for an arbitrary non-owner holding arbitrary `(See, Write)` subsets across $\mathrm{Parts}(L)$ with asynchronous door stamps $b_{\text{door}} \le b_{\text{head}}$.
   - *Falsify* literal [Law 7](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L56-L59) + [Law 40](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L216-L218) for a blind writer (`Write` without `See` on $p' \notin Q$) probing $\Gamma_{p'}$ across a base policy cap change (and for unprojected multi-part `:version` lists in [Law 5](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L52-L53)).
   - *Prove* exact $\approx_Q$ Mealy bisimulation once blind-write receipts mask $p'$'s internal verdict bit (returning submission-ack only to non-seers) and acts are single-part (or `:version`-projected to $Q$).
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
**Objects.** A clearance is a set of parts. view_c is the restriction of the history to those parts, plus c's own acts and receipts. Non-interference for c means every observation c can make factors through view_c.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
**What it reveals.**
- **[airtight]** Call 4 (a reading rule refuses senders who cannot see) and "`:replaces` needs see" are the same repair: a verdict may depend on a part's content only for senders who see it.
- **Law 45 is robust declassification.** Stored code may move information exactly as far as a person who sees the source could by retelling it. That is why a release is a lend from her, why it ends with her see, and why "a person is never held back".
- **A digest is not a capability.** "Naming a digest gives nothing" removes the confused deputy that content-addressed stores have. The salt makes erasure real: the line keeps a binding commitment that hides again once the bytes are gone.
- **Law 14 is one-way flow** from the write path to the read path. Folds are downstream observers, which is why they can never refuse or delay a write.

**Flows it opens.** Per-reader worlds that are consistent by construction. Third-party rules, folds and reactions that are safe to install without review, because the bounds are in the type and not in a promise. **[seed]** The lender-answers chain is a ready ledger for pricing.

**Where the page breaks it.**
- **[forming, likely false as a blanket claim] Blind writers.** See and write are separate (law 29), so a sender can write a part she cannot see. Her verdict still depends on that part's ratchet (law 7), which other senders' taken acts move. Through a lagging door she learns whether the part has had a taken act since a base change. The same hole exists if any limit is counted per part across senders.
- The page closed two of the four blind-writer channels (reading rules, `:replaces`) and left these two.
- Law 7 protects integrity and laws 13, 29 and 36 protect confidentiality. They pull against each other here, and the trade is Sid's.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
## Lens 4 — Non-interference, separation, and a second label

**Objects**

- **Labels** are parts. The clearance of x is the set of parts she may see; owners have all (law 28).
- **Observation** obs_x: every part in her clearance, whole, with its per-part numbers (laws 35, 36), plus her own acts with their verdicts (law 40).
- **Non-interference**: two stores that agree on Π, on her visible parts and on her own acts and permissions give the same obs_x.
- **Separation**: State = Π ∗ Fixed ∗ a separating product over parts. An ordinary write, a fold and a stored reaction each have a one-part footprint (laws 14, 45).
- **Cost**: each operation has a fixed cost, so a run is total and deterministic under a ceiling.
- **Bytes**: the line holds a salted commitment and the side store holds its opening. Erasing deletes the opening.

**What it reveals**

1. **[tight] Call 4 is forced.** A sender always sees her verdict (law 40). A rule whose verdict varies with content she cannot see is a channel. Non-interference leaves two constants for non-seers: always pass, which breaks the rule's invariant, or always refuse. Integrity picks refuse.
2. **[tight] Per-part now is forced.** A lane-wide ratchet lets a taken act in P raise the judging point in Q, and where Π differs the verdict in Q differs. Laws 7, 36, 43 and 44 are one theorem: no mutable number shared across an audience boundary. Law 44 is the quantitative form, non-interference of availability.
3. **[from page] A residual channel.** A writer without see is judged at max(her stamp, the part's ratchet), and the ratchet moved by acts she cannot see. Where Π changed in between, her verdict tells her someone's write was taken there. Capacity is bounded by the number of policy changes. It is small and real, and it is not on L.
4. **[from page] Reactions.** Law 45 keeps flows inside a label unless a person who sees the source releases them. That is intransitive non-interference with people as the only downgraders. Automation gets exactly the reach of its lender's hands, and unlike her memory it can be recalled.
5. **[tight, if "no I/O" in law 11 covers the side store] Replay ∘ Erase = Replay.** No verdict, fold or stored reaction reads bytes, so the tables are invariant under erasure. This is how law 1 and laws 46–48 coexist: the line is a chain of commitments, and erasing destroys an opening, never a commitment.
6. **[tight] Obstruction: erasure stops at the first derived fact.** Core code cannot read bytes. People, agents and workers can, and what they write into a line stays (law 1). "Erased" means the store can no longer open it, not that the store no longer says it. A summary or an embedding written in-line outlives the bytes.
   - What would fix it is a second label, retention ∈ {kept, erasable}, with "erasable never flows to kept".
   - Waist 1 enforces that for the core only, by the core's blindness to bytes.
   - Waist 2 could make "derived from erasable is written erasable" the default for workers, with derived-from edges so one erase can find the others.
   - Derived-from is provenance and "erase with" is cascade. They are two edges.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
**What resists**

- **Law 28.** Owners are the top of the lattice, and adding one by T opens the whole lane back to its start. Non-interference is relative to the current owner set.
- **Law 37.** A holder can retell. The theorem is about the store, never about people.
- **Law 5 with law 36.** An act id that encodes lane position is a counter shared across parts. L's open call on the act id is a non-interference question.
- **Law 39.** The conflict "is raised", but the page does not say to whom. A blind writer must not learn of it.
~~~~

**Paper B (second part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #4 (2026-12-14 16:21 UTC)**

~~~~text
1. **View theorem [forming; I expect it to fail as stated].** Every verdict is a function of the causal past cut to what the sender may see. The predicted counterexample is the blind writer and the part's ratchet. If it fails, the choice is between weakening the theorem and changing law 7 for writers without see.
~~~~

**Paper B (second part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #4 (2026-12-14 16:21 UTC)**

~~~~text
### Information flow

16. **Call 4 is forced [tight].** For senders who cannot see the part, only constant verdicts are non-interfering, and only constant-refuse keeps the rule's invariant.
17. **Per-part now is forced [tight].** A lane-wide ratchet gives a two-part counterexample.
18. **People are the only downgraders [forming].** Every flow out of a part passes a person who sees it, by her hand or her live release. Candidate falsifiers: the conflict of law 39, `:based-on`, chain length.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
7. **Per-Part Non-Interference + the Slow-Door Blind-Writer Leak (A, B, C, D; leak caught by A, B, C) `[airtight]`**
   All four unified [Laws 7, 13 (Call 4), 35–36, 39 (`:replaces`), 40, 43–46](file:///mnt/data/projects/Softland/proofs/LAWS.md#L56-L59) as proof obligations of per-part observational equivalence. Three (A, B, C) independently discovered the exact same counterexample where [Law 7](file:///mnt/data/projects/Softland/proofs/LAWS.md#L56-L59) + [Law 29](file:///mnt/data/projects/Softland/proofs/LAWS.md#L179) + [Law 40](file:///mnt/data/projects/Softland/proofs/LAWS.md#L216-L218) leak $\le 1$ monotone bit per part per base policy change to a blind writer via a lagging door.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
5. **`per_part_ni_and_blind_writer_leak` (2 FALSIFIERS on literal `LAWS.md` $\to$ PROVE exact NI on $\mathcal{K}$):**
   - *Falsify 1:* Exhibit the 2-history slow-door blind-writer counterexample on literal [Laws 7 + 29 + 40](file:///mnt/data/projects/Softland/proofs/LAWS.md#L56-L59).
   - *Falsify 2:* Multi-part atomic write ([Law 5](file:///mnt/data/projects/Softland/proofs/LAWS.md#L52)) breaks per-part NI.
   - *Prove on $\mathcal{K}$:* Exact observational equivalence $\sigma_1 \approx_Q \sigma_2 \implies \mathcal{O}_v(L_1) = \mathcal{O}_v(L_2)$ holds for all single-part traces when blind writes do not straddle a Base policy change (and leaks $\le 1$ monotone bit per part per policy change otherwise), Call 4 is forced (any non-constant rule leaks to non-seers), and extending blind-writer rules to $\pi_{\text{sender}}(p)$ ([Section L](file:///mnt/data/projects/Softland/proofs/LAWS.md#L313-L314)) preserves NI verbatim.
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
5. **Blind-Writer Trade & Per-Part Non-Interference:** Exhibit the 2-history slow-door blind-writer leak (Laws 7 + 29 + 40) and multi-part `:version` leak (Law 5); prove Call 4 is forced under NI; prove exact 0-bit NI on single-part traces with $b_{\text{door}} \ge r_p$ (and $\le 1$ monotone bit per policy change otherwise) plus full NI preservation for Section L's `SenderOnly` blind voting.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
8. **Per-Part Non-Interference Unification + The Blind-Writer Ratchet Leak (A, B, C, D)** — [Laws 7, 13, 29, 35–36, 39–40, 43–46](file:///mnt/data/projects/Softland/proofs/LAWS.md#L56-L244):
   Eight scattered laws are obligations of one per-clearance bisimulation $\approx_Q$ — yet **3 papers (A, B, C)** independently caught the same unclosed covert channel: a blind writer (`Write ∧ ¬See` on $p$, [Law 29](file:///mnt/data/projects/Softland/proofs/LAWS.md#L179)) sending through a lagging door ($b_a < b_2$) across a public Base $\Pi$ cap/verifier change at $b_2$ gets judged at $\max(b_a, r_p)$ ([Law 7](file:///mnt/data/projects/Softland/proofs/LAWS.md#L56-L59)) and reads her verdict ([Law 40](file:///mnt/data/projects/Softland/proofs/LAWS.md#L216-L218)), learning whether a secret write moved $r_p \ge b_2$.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
2. **[Law 7](file:///mnt/data/projects/Softland/proofs/LAWS.md#L56-L59) (Per-part `now`):** Isolates part watermarks so secret writes in $p_2$ never shift $b_{\mathrm{eff}}$ in $p_1$. **Exact Impossibility Collision with [Laws 29 & 40](file:///mnt/data/projects/Softland/proofs/LAWS.md#L179-L218):** Any deterministic Gate that enforces monotone $\Pi(\max(b_a, r_p))$ on blind writes (`Write ∧ ¬See`) AND reveals `Taken/Refused` to the sender ([Law 40](file:///mnt/data/projects/Softland/proofs/LAWS.md#L216-L218)) leaks $\le 1$ monotone bit per Base $\Pi/e$ transition during door lag ($0$ bits once $b_a \ge r_p$).
3. **[Law 13](file:///mnt/data/projects/Softland/proofs/LAWS.md#L79-L83) (Rule views):** Non-interference + rule-invariant preservation *forces* [Call 4](file:///mnt/data/projects/Softland/proofs/LAWS.md#L364) (`PartRead` refuses non-seers without running); [Law 4](file:///mnt/data/projects/Softland/proofs/LAWS.md#L45-L46) + [Law 14](file:///mnt/data/projects/Softland/proofs/LAWS.md#L84-L86) *forces* `no rule reads an index`. Adding `SenderOnly` (sender's own prior acts in $p$, [Section L](file:///mnt/data/projects/Softland/proofs/LAWS.md#L313-L314)) preserves non-interference immediately.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
4. **Per-Part Non-Interference Bisimulation $\approx_Q$ & Tight Blind-Writer Ratchet Bound ([Laws 5, 7, 13, 29, 35–36, 39–40](file:///mnt/data/projects/Softland/proofs/LAWS.md#L50-L218)):**
   Prove Call 4 and `See`-gated `:replaces` are forced and `SenderOnly` blind rules preserve $\approx_Q$; exhibit the 2 counterexamples to 0-bit $\approx_Q$ (multi-part `:version` and slow-door blind-writer probing of $r_p$ across a $\Pi$ change); and prove the tight impossibility theorem + 0-bit exactness whenever $b_{\mathrm{door}} \ge r_p$.
~~~~

**carbon · record «81452c74» · 2026-12-14 17:19 UTC**

~~~~text
3. **Dynamic `senderView` rule harness + [Law 24](file:///mnt/data/projects/Softland/proofs/LAWS.md#L158-L159) answering [Law 22 × 28](file:///mnt/data/projects/Softland/proofs/LAWS.md#L141-L178) — Adopted:**
   Trapping out-of-view reads dynamically inside `evalRule(code, act, senderView) → Refuse` is **strictly non-interfering** (for deterministic `code`, whether execution hits an out-of-view address depends solely on `(code, act, senderView)`, never on unseen rows) and unifies `ActOnly`, `PartRead`, and `SenderOwnActs` without static mode tags.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| 9 | One statement per part, "what you cannot see cannot change what you observe", stands behind seven laws. One leak is left for writers who cannot see. | A B C D (D missed the leak) | 7, 13, 36, 39, 40, 43, 44 |
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
**Law 7, per-part now.**
- Survives: it is forced. With one shared "now", a taken act in one part would change verdicts in another.
- Breaks **[tight]**: laws 7, 29, 36 and 40 cannot all hold once a door lags. A writer who cannot see part p sends, through a slow door, an act the older policy takes and the newer refuses. It is taken if nothing has yet moved p past the change, and refused otherwise. Her receipt tells her which, and that is one bit of p's base point, which law 36 hides from her.
- Three trades are available:
  - accept the bit (at most one per part per base change);
  - judge such writers at their own stamp, which gives up "never below";
  - hide their receipts, which gives up law 40.
- Law 44 is needed here too: a count pooled across senders would be a second such channel.

**Law 13.** See-gating is a theorem. A rule that reads the part and ran for a blind sender would hand her, through her receipt, a function of rows she cannot see. Always refusing her is the only verdict that leaks nothing and keeps the rule's guarantee. The parked rule over the sender's own acts is safe, because those acts and their verdicts are already hers.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
4. **The blind-writer trade.**
   - The two-history counterexample to "the verdict depends only on what the sender may see".
   - The theorem for senders who see.
   - Each of the three trades shown to restore it at the cost of exactly one law.
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| 9 | Non-interference per part is the one theorem behind laws 13, 36, 39, 40 and 43–45, and a writer without see breaks it through law 7. | A B C (D states the theorem, misses the break) |
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
**Law 7, per-part now.**
- Survives: the running maximum per part and for the fixed path; the base pinned to its own position.
- Dies: the claim that per-part numbers give non-interference. The blind writer remains.
- **[open]** Law 5 says the maker's `:version` names "the act's list of parts". If that means audience parts, a multi-part act either couples ratchets or gets two verdicts, against law 2. If it means something else, a defined word is used in two senses.

**Law 13, reading rules against act-only rules.**
- Survives, and gets smaller: a rule is evaluated on the *sender's view* of its part, and a read outside that view refuses. That gives three cases:
  - a sender who sees: the rule reads the whole part;
  - an act-only rule: runs for everyone;
  - a rule over the sender's own earlier acts: runs for blind senders too.
- Call 4 is the first case's complement, and the parked second-vote rule is the third.
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
7. **Non-interference.**
   - Theorem: for senders who see the part, every observation is a function of their view.
   - Counterexample: the writer without see, through law 7.
   - Then two repairs as theorems: the leak is one monotone bit per part per policy change; with acknowledgement-only receipts it is zero.
   - Also: a rule over the sender's own acts preserves the theorem, and a multi-part act breaks either it or law 2.
~~~~

## 4. The store-level theorems

4a replay under every interleaving of lanes, base and runner; 4b carbon's fusion (the fold machine equals a store with bounded tables); 4c neon's footprints wr(g), rd(g), obs(φ) and the frame lemma.

### 4a. Replay under every interleaving

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
   - Only on **fixed-path acts** ([Laws 3, 16, 32](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L42-L44)) must the Gate evaluate $\mathcal{I}\mathit{d}(b_{\text{eff}})(q)$ for signers/nominees $q$ (at $b_{\text{eff}} = \max(b_{\text{door}}, b_{\mathsf{fp}})$, which the Door *could not* pre-attach whenever $b_{\mathsf{fp}} > b_{\text{door}}$!). Because $\mathcal{I}\mathit{d}(b)(q)$ is **immutable once Base passes $b$** (an LVar / functional temporal cell), querying `(q, b_eff)` after waiting only for `base_head >= b_eff` makes distributed replay **Church–Rosser confluent ([Law 4](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L45-L46))**.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
5. **Bitemporal Confluence of Partitioned Base-Directory Reads & Cross-Lane Reaction Deduplication (`[FORMING — Bridges Waist 1 to Section L #8/#9]`)**:
   - Model $N$ concurrent unordered lane tasks + 1 partitioned Base directory `dir(person, b)` + asynchronous cross-lane reaction runners ([Laws 3, 4, 42, 45](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L42-L46)).
   - *Prove* that replay yields identical final PStates across **all** asynchronous task interleavings *if and only if* (a) fixed-path queries `(person, b_eff)` block solely on the monotone barrier `base_head >= b_eff` against an append-only historical map, and (b) every target part deduplicates incoming reaction acts via a persistent monotone `seen_causes` set (falsifying runner-only stamping across unordered lanes).
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
6. **Confluence of Pointwise Base-Identity Reads & Cross-Lane Reaction Deduplication ([Laws 3–4, 21, 32, 42, 45](file:///mnt/data/projects/Softland/proofs/LAWS.md#L41-L236)):**
   Falsify Merkle-proof-in-$\Pi$ against unrefusable `"I am here"` when $b_{\mathrm{door}} < b_{\mathrm{ctl}}$ and runner-only cause stamps without `seenCauses`; prove Church–Rosser confluence across all Base/lane/runner interleavings with `base_tip ≥ b_eff` point reads and target-part `seenCauses`.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
6. **`replay_orthogonality_and_revocation_window` (FALSIFY Base self-lag $\to$ PROVE on $\mathcal{K}$):**
   - *Falsify:* Allowing $\ell = \ell_0$ to judge its fixed path at $b_{\text{eff}} < \mathrm{tip}(\ell_0)$ validates a key revoked earlier in $\ell_0$.
   - *Prove on $\mathcal{K}$:* (a) `Replay ∘ Erase = Replay` across arbitrary side-store deletions and fold failures holds structurally (zero transition case-splits); (b) in $\ell \neq \ell_0$, a key revoked at $b_{\text{rev}}$ verifies iff $b_{\text{eff}} < b_{\text{rev}}$, and one taken fixed-path act stamped $\ge b_{\text{rev}}$ closes the window permanently; (c) cross-lane reaction replay is crash-idempotent iff target part deduplicates via `seenCauses`.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)** · replay under interleaved erasures and fold failures

~~~~text
### 5. **[Airtight Part A + Forming Conjecture Part B]** Replay-Erasure Factorization & Layer-Conflict Distributivity
> **Part A (Airtight):** Deterministic Gate replay ([Law 4](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L45-L46)) holds across arbitrary interleaved erasures of side-stores ([Laws 46–48](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L240-L250)) and index fold failures ([Law 14](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L84-L86)) **iff** $\delta$ is structurally independent of side-stores and indexes (and for $\ell = \ell_0$, $b_{\text{eff}} = \mathrm{tip}(\ell_0)$ — falsifying stale self-watermarks in the Base!).
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
- **[airtight]** Lanes commute (Mazurkiewicz independence), so replay is a functor from consistent cuts to tables, and the base must be replayed before any lane that pins it.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
**Equations**

- Law 2 says v(a) is a function of the down-set ↓a in E.
- Law 4 says tables = F(E), where F depends on the poset and on no interleaving. F factors through the Mazurkiewicz trace, not the word.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
- **Law 34 against law 36.** "The lane is the one order" is finer than anything a reader may see. The lens wants to drop the lane chain and keep per-part chains. What truly needs it is permission and setting acts against writes, and cross-part releases (law 45). I believe everything else commutes; that is unproved.
~~~~

**Paper B (second part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #4 (2026-12-14 16:21 UTC)**

~~~~text
4. **Exact independence [forming].** Two acts fail to commute only when they share a part, or one is a permission, setting or fixed-path act whose footprint the other touches, or a release joins their parts. Candidate falsifiers: a per-lender count across parts, the act id, chain length across a release.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
1. **Shape.**
   - A refused act leaves the state unchanged, and a taken act only grows it.
   - The verdicts of a history are the same under any side store, index or other lane.
   - Acts in different parts commute in their effect on each part's tables.
   - Falsified if any of these needs an invariant about content.
~~~~

### 4b. Fusion: the fold machine equals a store with bounded tables

**carbon · record «2462f331» · 2026-12-14 17:39 UTC**

~~~~text
   - **Prove Track A + Fold-Fusion (`TrackA.lean`, `Fusion.lean`):**
     - *Track A:* Shape/orthogonality (`Replay ∘ Erase = Replay`), universal `Silence` across all winning families, `Grounding` + `NoSelfCut` lemma + Law 52 Clean-End iff, Level-0 Floor & runaway-agent Kill-Switch.
     - *Fold-Fusion bridge (crucial missing link between `fable max` and a real store):* Prove that `(started, ended, reached)` is observationally isomorphic to **$O(1)$-per-act incremental PStates** (`LiveTenures` with `L_max`, `Heads[part,e,k]`, `OwnerState`, `Quota[rootPerson,part]`), so the 3-table math actually compiles to bounded per-act work ([Law 49](file:///mnt/data/projects/Softland/proofs/LAWS.md#L254)).
~~~~

**carbon · record «2462f331» · 2026-12-14 17:39 UTC**

~~~~text
   - Map `Fusion.lean`’s PStates directly onto the depot/topology layout (opaque cause-derived `act_id`; replicated $O(1)$ `Π[b]` + `person_id`-partitioned historical `Σ[person, b]` behind `base_tip ≥ b_eff`) and write Waist 2 as initial Base acts.
~~~~

**carbon · record «2462f331» · 2026-12-14 17:39 UTC**

~~~~text
  - `Fusion.lean` (`(started, ended, reached)` $\simeq$ bounded-step PStates)
~~~~

**carbon · record «ab7d6ee1» · 2026-12-14 17:42 UTC** · one line of a /goal brief

~~~~text
4. Prove Waist1/Fusion.lean (0 sorry): observational refinement from (started, ended, reached) to O(1)-step bounded PStates (L_max lend walk, Heads, OwnerState, rootPerson Quota).
~~~~

**carbon · record «73e6a4d5» · 2026-12-14 17:44 UTC**

~~~~text
3. **Behavioral Frame + Commutation Rows in `Harness.lean` (`Held #5`):** Putting cross-part/side-store/fold frame and commutation laws directly as interface rows in `Harness.lean` (and proving the product PState refinement in `Fusion.lean`) avoids pre-mandating a state type while still forcing full factorization.
~~~~

**carbon · record «3af8fb13» · 2026-12-14 18:11 UTC** · part of an ASCII roadmap box

~~~~text
| 2. LEAN TRACK B + FOLD-FUSION + RED-TEAM  [AGENT]      |             │
|    - Prove v3 positive theorems (NI, Base T-isolation, |             │
|      fixed-path revocation window, multi-key=1 voice)  |             │
|    - Prove Fusion.lean: (started,ended,reached) ===    |             │
|      O(1)-step bounded tables (Tenures, Slots, Quotas) |             │
~~~~

**neon · record «0a08c39b» · 2026-12-14 17:40 UTC**

~~~~text
And two pieces of `carbon`'s architecture are genuine upgrades over my plan:
1. **`Fusion.lean` (Fold-Fusion bridge):** Instead of running a 2-way shootout between flat `(started, ended, reached)` and typed `(Ctl, Tenures, Parts)`, proving they are observationally isomorphic gives you **both** the minimal declarative spec *and* the exact $O(1)$-per-act PStates you compile into the store.
~~~~

**Paper B (second part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #4 (2026-12-14 16:21 UTC)**

~~~~text
A machine compiles cleanly when three conditions hold:

1. **Every view is local.** The judge needs one partition's tables, the policy part, and nothing else. The only non-local read on the page is one person's standing and keys. That is why L's open question is the compile question. The commitment-plus-proof seed from lens 1 makes that read local.
2. **Every table is a fold of its line**, with work per act bounded by the act's footprint.
3. **The while-check is bounded.** "Falls when a lender ends" must be answered at judging time without walking an unbounded chain and without an unbounded fan-out on the end. The page holds a ceiling on chains of causes (law 44) but none on chains of lends. Either a depth ceiling or an index over the lend forest is needed. The page does not say which.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
**Store today.** The nouns are the page's and CLAUDE.md's. I did not check them against the trees or the Rama skill, which this turn's limits rule out.
- The door stamps the act and runs the sign-in verifier.
- One depot append per act, taken or refused.
- One gate per lane folds three tables: items by name, spent, reached per place.
- Heads, grounded holdings, counts per (root person, part) and the owner state are folds of those three.
- Each task holds a copy of the policy part, as the 13 October ruling already says.
- The per-person lookup is one point read against the base, for fixed-path acts only.
- Side stores are keyed by hold name.
- Indexes and the reaction runner sit downstream of taken acts.
- One ceiling is missing for this to be buildable: the length of a lend chain.
~~~~

**carbon · record «3dd14402» · 2026-12-14 17:05 UTC** · one table row; carbon on model-2's folds

~~~~text
| **`model-2`** | **1. Two parent fields `(ground, giver)` on every `born` item:** Same unreachable `ground ≠ giver` junk-state failure against its own necessity gate.<br>**2. Flat line state `(born, spent, reached)` with counts/heads/owners "as folds":** Re-folding all of `born` per act is $O(\text{history})$, breaking [Law 49](file:///mnt/data/projects/Softland/proofs/LAWS.md#L254)'s per-act ceiling; and sharing one lane-wide `born/spent` map across parts destroys disjoint-footprint commutativity unless partitioned by `Place`.<br>**3. Black-box-only metric ("Two presentations of one behaviour tie"):** Gives an unfactored global-state monolith the **exact same score** as a per-part isolated machine — **fails to block state bundling**. |
~~~~

**neon (session "orchestrator neon") · record «e827b3e4» · 2026-12-14 02:08 UTC** · written before the papers, against the laws as they stood then

~~~~text
1. **The Unified Abstraction Is a Fold-Fusion Duality (`SliceCoalgebra ≃ SFAM`), Not a Monolith:**
   - **Specification (`SliceCoalgebra`)**: A lane has *no* mutable derived tables — only an append-only `AcceptedLog` behind an opaque-handle exterior cut (`Door`, `BlobStore`, `EmailVault`), partitioned by **one static 3-way fiber functor** (`GovAuth | Part(p) | Refused`) and **four orthogonal algebraic kernels** (Sealed Causal Boundary, Bimodal Authority & Weighted Quorum Algebra, Clearance-Indexed Fibration + Left-Regular Overlay Band, and Bounded Dual-Fuel Resource Monoid).
   - **Compiled Store (`SFAM`)**: Materializing the exact same fiber folds into a bit-path `BinTrie` yields $O(\log |L| + \log |P| + |O| + \text{fuel})$ incremental steps, forces **19/51 laws (`37.2%`)** parametrically by the guard-free structural shell alone, reaches **`74.5%` free emergence (`38/51`)**, and cuts mean modular coupling from **`0.93`** (rule-by-rule control) to **`0.41`**.
   - **Exact Refinement ([Refinement.lean](file:///mnt/data/projects/Softland/proofs/waist1-abstraction/Waist1/Unified/Refinement.lean))**: Via Fold-Fusion (`foldl step (xs ++ [x]) = step (foldl step xs) x`), `unified_bisim` proves a strong bisimulation transferring all **51 laws + 20 positive witnesses + 12 adversarial attacks** from pure coalgebraic spec to $O(\log n)$ incremental engine at a cost of only **`+16` kernel DAG nodes** (`12,167` vs `12,151`).
~~~~

**neon (session "orchestrator neon") · record «7747bc48» · 2026-12-14 04:41 UTC** · written before the papers, against the laws as they stood then

~~~~text
   - **Fold-Fusion Duality (The Rama Blueprint)**:
     - Specification = pure reading over `slice f acceptedLog` (`SliceCoalgebra`).
     - Production engine = incremental materialized `GovFiber × BinTrie/PState PartFiber` (`SFAM`), provably observationally identical by `foldl_append` (`SystemBisim`).
~~~~

### 4c. Footprints wr(g), rd(g), obs(φ) and one frame lemma

**neon · record «df57f8fe» · 2026-12-14 17:17 UTC**

~~~~text
## 3. Resolving Hold #4: Killing Monolithic Bundling Without Inspecting Proof Terms

You rightly rejected scoring *proof form* ("zero case analysis" / kernel dependency cones). However, your current Section 5 metric has a fatal hole:

> **The `MegaState` Monolith Attack:** Take any winning candidate `A` and build `B` by packing all parts' rows, clocks, rules, tenures, and byte blobs into **one single unstructured `MegaState` field** with a 600-line monolithic `step` that computes the exact same external I/O. Because `B` has identical behavior on every `(law, column)` cell — including every behavioral frame row — and `MegaState` trivially has two behaviorally distinct values, **`B` passes your Gate and ties `A` at 100%!**

**Clean, 100% Proof-Irrelevant Fix:**
Keep your exact `(law, column)` certified-cell dominance, and add **one purely extensional algebraic requirement** (zero proof-term inspection!):
- A candidate declares a finite product state `State = ∏_{c ∈ C} S_c` and finite footprint sets `wr(g), rd(g), obs(φ) ⊆ C`, accompanied by **any** proof of three extensional equations:
  1. `c ∉ wr(g) → proj_c (step s a) = proj_c s` (write footprint soundness),
  2. `step`'s verdict and `wr(g)` update factor through `proj_{rd(g)} s` (read footprint soundness),
  3. each component `c ∈ C` has two reachable states differing *only* at `c` that are separated by some registered column (component necessity — blocks fake empty splits).
- Score by **set inclusion** on TWO externally fixed grids (no fractions, no weights):
  1. Your certified **`(law, column)` cells**, AND
  2. **Structural disjointness cells:** `(φ, g, col)` where `obs(φ) ∩ wr(g) = ∅` and `(g₁, g₂, col)` where `wr(g₁) ∩ (rd(g₂) ∪ wr(g₂)) = ∅` (proving `g₁, g₂` commute by disjoint footprints).

Now:
- **Proof form is never read** (any proof of the extensional projection equations works).
- **`MegaState` dies instantly** (`|C| = 1 ⇒` zero disjointness cells).
- **Dummy state splits die** on component necessity.
- **No scalar trade-offs** — pure subset inclusion.
~~~~

**neon · record «0a08c39b» · 2026-12-14 17:40 UTC**

~~~~text
2. **Make `Harness.lean` enforce extensional footprint-disjointness + component necessity (proof-irrelevant):** Require `State = ∏_{c ∈ C} S_c` with extensional frame/read equations (`c ∉ wr(g) → proj_c (step s a) = proj_c s`) and component necessity, scoring `(obs(φ) ∩ wr(g) = ∅)` and `(wr(g₁) ∩ (rd(g₂) ∪ wr(g₂)) = ∅)` alongside certified `(law, col)` cells. Also enforce the 3-table falsification rule honestly: don't bury [Law 40](file:///mnt/data/projects/Softland/proofs/LAWS.md#L216-L218) refused acts, [Law 43/51](file:///mnt/data/projects/Softland/proofs/LAWS.md#L228-L230) windowed quotas, or unique active challenges inside opaque side-helpers — if they genuinely need a 4th component in `Core.lean` (or live in `Fusion.lean` over the raw log), report it cleanly.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
### Stage 2 — Pure Set-Inclusion Dominance Order (Zero Arbitrary Weights)

Score every admissible $\mathcal{A}$ by three externally anchored, representation-invariant subsets:
$$\mu(\mathcal{A}) \;=\; \Bigl(\;\mathbf{Span}(\mathcal{A}) \subseteq \mathcal{E}_{\text{reg}},\quad \mathbf{Indep}(\mathcal{A}) \subseteq \mathcal{I}_{\text{true}},\quad \mathbf{Frame}(\mathcal{A}) \subseteq [M] \times [K]\;\Bigr)$$
1. **$\mathbf{Span}(\mathcal{A})$ (Generative Reach):** The subset of $\mathcal{E}_{\text{reg}}$ realized strictly by instantiating a parameter $\theta_E \in \Theta$ (`WF θ_E = true`) with **zero edits to `M` and zero re-proof of `Φ_floor`**, verified by passing $E$'s bite pairs.
2. **$\mathbf{Indep}(\mathcal{A})$ (Exhibited Independence):** Subset of the true behavioral commutation relation $\mathcal{I}_{\text{true}}$ on `IFace` proved **purely via disjoint declared state footprints + one generic frame-commutation lemma** (no per-pair case splits), with every non-commuting pair backed by a behavioral conflict witness.
3. **$\mathbf{Frame}(\mathcal{A})$ (Fixed-Grid Structural Orthogonality):** Pairs $(m, k) \in [M] \times [K]$ where $I_m$'s Lean kernel proof establishes preservation across action class $g_k$ **purely by carrier/argument exclusion** (the transitive Lean dependency footprint of $I_m$'s carrier does not intersect $g_k$'s write footprint).
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
- **Stage 2 (Pure Set-Inclusion Dominance over Two Fixed Grids — Zero Weights, Zero Scalar Fractions):**
  $$\mu(\mathcal{A}) \;=\; \Bigl(\;\mathbf{Acc}(\mathcal{A}) \subseteq \Phi_{\text{W1}} \times G_{\text{ext}} \times \mathcal{E}_{\text{reg}},\qquad \mathbf{Comm}(\mathcal{A}) \subseteq \mathcal{I}_{\text{true}} \times \mathcal{E}_{\text{reg}}\;\Bigr)$$
  1. `(φ, g, E) ∈ Acc(𝒜)` iff `E` is realized by `θ_E : Θ` (`wf θ_E = true`, zero edits to `M` or uniform floor proof) **and** `𝒜` inhabits **either** a zero-case-analysis **Frame Proof** (projection of `φ` invariant under `g`) **or** a **Behavioral Dependence Witness** (two states differing only in the shared projection yielding different outputs).
  2. `((g₁, g₂), E) ∈ Comm(𝒜)` iff behaviorally commuting pair `(g₁, g₂) ∈ I_true` is proved to commute under `θ_E` via **disjoint declared footprints + one generic frame-commutation lemma**.
  - **Strict Improvement:** $\mathcal{A}_1 \succ \mathcal{A}_2$ iff both pass Stage 1, $\mathcal{A}_1 \supseteq \mathcal{A}_2$ on both sets, and $\supsetneq$ on at least one.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
### Stage 2: Exact 3-Coordinate Pareto Dominance $\mathcal{K}(\mathcal{A}) = \bigl(\mathrm{Couple}_{M \times K}(\mathcal{A}),\; \mathrm{NonComm}_{K \times K}(\mathcal{A}),\; |\mathcal{E}_{\mathrm{ext}} \setminus \mathrm{Span}(\mathcal{A})|\bigr) \in \mathbb{N}^3$
$\mathcal{A}_1 \succ \mathcal{A}_2$ iff both pass Stage 1 and $\mathcal{K}(\mathcal{A}_1) <_{\mathrm{Pareto}} \mathcal{K}(\mathcal{A}_2)$ (smaller on all three, strictly smaller on at least one):

1. **Fixed-Grid Frame Coupling $\mathrm{Couple}_{M \times K}(\mathcal{A})$:** Count of external pairs $(\phi_m, g_k) \in \Phi_{\mathrm{safe}} \times G_{\mathrm{ext}}$ **not** discharged by a zero-case-analysis projection frame lemma ($\phi_m$ factors through $\pi_m$ and $\pi_m(\mathrm{step}(s, a)) = \pi_m(s)$ for all $a \in g_k$). *Crushes state bundling and fake file-splitting* (monolithic state drives $\mathrm{Couple} \to MK$).
2. **Unexhibited Commutativity Gap $\mathrm{NonComm}_{K \times K}(\mathcal{A})$:** Count of behaviorally commuting locus/tenure/lane-disjoint action pairs in $G_{\mathrm{ext}}^2$ **not** proved to commute by disjoint state-footprint projections. *Crushes coarse footprints and syntax/taste* (at $0$, exhibited footprint independence equals true behavioral independence).
3. **Unreached Extension Gap $|\mathcal{E}_{\mathrm{ext}} \setminus \mathrm{Span}(\mathcal{A})|$:** Count of registered extensions $E \in \mathcal{E}_{\mathrm{ext}}$ **not** realized solely by exhibiting $\theta_E : \Theta$ with `wf θ_E = true` and **zero edits** to `M`, `wf`, or $\Phi_{\mathrm{floor}}$'s proof. *Crushes hardcoded Waist-1 switch tables.*
~~~~

**Paper B (second part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #4 (2026-12-14 16:21 UTC)**

~~~~text
**Tightness: exhibited independence equals true independence.**
- True independence is defined on behaviour: two acts are independent when swapping them changes no output in any context.
- A candidate exhibits independence through declared footprints and one frame lemma.
- A is strictly better when it exhibits strictly more, up to the true relation.
- Each declared dependency must carry a witness: two states that differ only there, with different outputs.
- This is where the hard joins are scored: per-part now, no shared pool, the policy read against the per-person read.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
**Order.** Reach(A) = { Beh(M(θ)) : θ ∈ Θ }. A is strictly better than B iff both pass the gate and Reach(A) ⊋ Reach(B). Ties are broken by exhibited independence: the set of commuting pairs of acts that commute by disjoint footprint, as opposed to by case proof.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
2. **Fixed-Grid Frame-Coupling Density $\mathrm{FrameDensity}_{M \times K}(\mathcal{A}) = \frac{1}{MK}\sum_{m=1}^M \sum_{k=1}^K D_{m,k} \in [0, 1]$ (Lower is better — *Crushes Bundling!*)**:
   Over the **fixed external grid** $\mathcal{I}_{\text{must}} \times G_{\text{ext}}$ (whose dimensions $M \times K$ are fixed by $\mathcal{S}$ and **cannot be changed by the author**!), set $D_{m,k} = 0$ iff $\mathcal{A}$ proves a **Frame Disjointness / Parametricity Lemma** showing that external action class $g_k \in G_{\text{ext}}$ is disjoint from invariant $I_m$'s carrier footprint $C(I_m) \subseteq C$ (so $I_m$ is preserved across $g_k$ by frame separation without inspecting $g_k$'s branch logic; e.g., $D_{\text{replay},\,\text{erase-hold}} = 0$, $D_{\text{gate-verdict},\,\text{fold-fail}} = 0$, $D_{\text{part-}p,\,\text{write-}q} = 0$).
   - *Why bundling loses*: If an author bundles state components into a monolith (`|C| = 1`) or routes everything through one coupled state record, every $g_k$ touches $C(I_m)$, driving $\mathrm{FrameDensity}_{M \times K} \to \mathbf{1.0}$ (worst possible score). Fake empty state fields cannot reduce $D_{m,k}$ below true semantic coupling.
~~~~

## 5. Non-escalation as a global invariant

No coalition below T, with any delegates it makes, performs a T-act, changes another's key or extends a deadline.

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
2. **`constitutional_non_escalation` (4 FALSIFIERS on literal `LAWS.md` $\to$ PROVE on $\mathcal{K}$):**
   - *Falsify literal `LAWS.md`:* Exhibit concrete traces for (a) 1 Base owner bypassing [Law 22](file:///mnt/data/projects/Softland/proofs/LAWS.md#L141-L142) via [Law 28](file:///mnt/data/projects/Softland/proofs/LAWS.md#L174-L178) `give` to a sockpuppet; (b) 1 Base owner forging/revoking another owner's key if keys are Law-28-writable; (c) unsigned / un-CAS'd $T$-acts on Laws 22, 47, 48; (d) duplicate-challenge clock reset stalling removal forever AND 1-step fast-clock door expiring a live owner.
   - *Prove on $\mathcal{K}$:* No sub-quorum coalition $C \notin \mathcal{W}$ (plus arbitrary delegates it mints) can execute any `Quorum` transition, alter another person's keys, or extend an active silence deadline.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
2. **Constitutional Non-Escalation: 4 Literal-Law Exploits vs. $\mathcal{M}_0$ Quorum Soundness ([Laws 2, 7, 17, 21–22, 28, 32, 47–48, 52](file:///mnt/data/projects/Softland/proofs/LAWS.md#L39-L250)):**
   In `literalLaws` mode with $T=2, w=(1,1,1)$, exhibit `#eval`-verified 2-step exploit traces for: (a) 1-owner Base `global-rules` delegation bypass, (b) 1-owner Base key injection/lockout, (c) unsigned/un-CAS'd non-fixed-path $T$-acts & duplicate-person ownership IDs, and (d) Base self-watermark lag accepting a revoked key + re-challenge deadline reset. Then prove on `convergedM0` that no sub-$T$ coalition (plus delegates) can ever mutate $\mathcal{W}$, `close`, Base $\Pi$, another's keys, or another's side-stores across arbitrary traces.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
2. **Constitutional Non-Escalation under Sub-$T$ Coalitions (`[AIRTIGHT — Falsifies Literal Laws 22×28×52, Then Proves Patch]`)**:
   - *Test on literal [LAWS.md](file:///home/antigravity/sid597/Softland/proofs/LAWS.md)*: Can a coalition $C \subsetneq O$ with $1 \le W(C) < T$ (plus any fresh delegates it creates) mutate `base/global-rules` or execute any [Law 52](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L151-L154) irreversible act from a clean initial Base? Lean will exhibit the 2-step counterexample (`1-owner give on base/global-rules` $\to$ `delegate write`) and the [Law 17](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L97-L109) unsigned/un-CAS'd gap on Laws 22, 47, 48.
   - *Prove on $\mathcal{K}_{\text{W1}}$*: Moving `write/give` on `L_0/pol` and all five $T$-acts onto $\mathsf{ctl}_L$ ($\Delta^{\Downarrow}_{\text{const}}$) makes sub-$T$ constitutional reach unreachable across arbitrary finite traces.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
  1. **The [Law 22](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L141-L142) $\times$ [Law 28](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L174-L178) $\times$ [Law 52](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L149-L154) Privilege-Escalation Bypass (`[AIRTIGHT BUG]`)**: In a Base with $3$ owners of weight $1$ and $T = 2$, Owner $A$ ($w_A = 1 < T$) cannot change base global rules directly ([Law 22](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L141-L142), [Law 52](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L149-L154)). Yet [Law 28](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L174-L178) lets **any one owner** `give` write permission on *every* part of her lane (and giving an ordinary permission is undoable, so $1$-owner under Law 52), and [Law 22](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L141-L142) says *"unless the base's owners handed that part to someone"*. In two steps (`A gives write on global-rules to sockpuppet P` $\to$ `P writes global-rules`), $1$ owner escapes her reversible SCC into a $T$-gated constitutional mutation, violating [Law 24](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L158-L161) (*"Nobody raises her own standing"*).
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
### 1. **[Falsification Target — Predicted to FAIL on Literal `LAWS.md`]** Constitutional Isolation & Un-Bypassability of $T$
> **Conjecture:** In any lane $\ell$ with $|O_\ell| \ge 2$ and a valid Law 18 state, no single owner $o \in O_\ell$ acting without colluding voices reaching $T$ can produce a trace that: (a) alters $(O_\ell, w, T, \tau, s)$ or closes $\ell$, (b) forges a valid fixed-path signature of another owner $o' \neq o$ on any lane, (c) prevents an active owner $o'$ from landing an `"I am here"` act, or (d) indefinitely stalls a valid silence removal of a truly dead owner $o''$.

- **Why test in Lean first:** Attempting this proof against literal [LAWS.md](file:///home/antigravity/sid597/Softland/proofs/LAWS.md) will immediately fire **four exact counterexamples** — Base owner key injection/revocation ([Law 28 vs. 32](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L174-L194)), duplicate-challenge clock reset ([Law 21](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L127-L140)), duplicate active ownership tenure IDs for one person ([Laws 17–18, 26](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L96-L117)), and unsigned non-fixed-path $T$-acts ([Laws 17, 22, 32, 47, 48, 52](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L149-L154)) — pinpointing the exact missing constitutional isolation axioms!
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
2. **Constitutional Exploits vs. $\mathcal{M}^\star$ Non-Escalation:** In `literalLaws`, `#eval`-verify concrete exploits for (a) 1-owner Base global-rules `give`, (b) 1-owner Base key injection, (c) unsigned/un-CAS'd Laws 22/47/48 & un-CAS'd `close`, (d) duplicate ownerships per person, (e) re-challenge reset + fast-clock door expiry, (f) Law 30 sign-in revocation + 1 challenger removing an owner below $T$, and unsigned `"I am here"` squatting a keyless seat. Prove all unreachable on `converged` (modulo explicit Door clock/admission hypotheses).
~~~~

**Paper B (second part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #4 (2026-12-14 16:21 UTC)**

~~~~text
8. **No amplification [forming].** No act by a party alone raises what she and everything lent from her can do.
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
6. **Authority seams.** Model the page literally.
   - Predicted counterexamples: a change to the base's global rules below T through a handed part; a forged key; an unsigned quorum voice in the base; a repeated challenge that never expires; one person holding T through two ownerships; removal below T through a base revocation, a timer and one challenger.
   - Then prove that under the table none of them is reachable, and find the weakest hypothesis on key revocation that blocks the last.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
7. **The base.**
   - Under literal law 28, one base owner and a second account change global rules below T.
   - One base owner writes another's key.
   - Both become unreachable once those kinds carry their own backers.
~~~~

## 6. The small silence theorems

Vetoes are kept; S₁·(S₂·W) = (S₁ ∪ S₂)·W; no coalition gains by shortening the timer.

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
1. **The Governance Upset & Slack-Monus Monoid ([Laws 17, 18, 21](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L96-L140)).**
   For a lane's active ownerships $O$ with weights $w : O \to \mathbb{Z}_{\ge 1}$ and threshold $T \in \mathbb{Z}_{\ge 1}$, let $W(X) = \sum_{o \in X} w(o)$ and re-parameterize by the **dissent budget (slack)** $k := W(O) - T \in \mathbb{N}$.
   - **Law 18 admissible region $\mathcal{A}$:**
     $$k \ge 0 \quad \land \quad \Big(|O| \ge 2 \implies \forall o \in O,\; w(o) < T\Big).$$
   - **Law 21 silence contraction** removing timed-out $S \subsetneq O$ (leaving $R = O \setminus S \neq \emptyset$) sets $T' = T \wedge W(R)$, which in slack coordinates is **truncated subtraction (monus)**:
     $$k' = W(R) - \min(T, W(R)) = \max(0,\; W(O) - W(S) - T) = k \mathbin{\dot{-}} W(S).$$
   - **[Airtight] Exact Guard Equivalence:** For any voting subset $V \subseteq R$ with $w \ge 1$:
     $$W(V) \ge T \wedge W(R) \;\iff\; \big(W(V) \ge T\big) \;\lor\; \big(V = R\big).$$
     *(Proof: $V \subseteq R \implies W(V) \le W(R)$, and $w \ge 1$ makes equality $W(V) = W(R)$ equivalent to $V = R$.)*
   - **[Airtight] Universal Generalization to Arbitrary Monotone Access Structures:**
     Identify $(O, w, T)$ with its upward-closed family (upset) of winning coalitions $\mathcal{W} = \{V \subseteq O : W(V) \ge T\} \subseteq \mathcal{P}(O)$. Then:
     - **Generalized Law 18:** $\mathcal{W} \neq \emptyset$ (liveness: $O \in \mathcal{W}$) and $|O| \ge 2 \implies \forall o \in O,\; \{o\} \notin \mathcal{W}$ (anti-dictatorship).
     - **Generalized Law 21 (Upset Restriction with Unanimity Floor):**
       $$S \cdot \mathcal{W} \;:=\; \big(\mathcal{W} \cap \mathcal{P}(O \setminus S)\big) \;\cup\; \{O \setminus S\}.$$
     By the guard equivalence above, for weighted voting games with $w \ge 1$, this formula is **literally identical** to $T \mapsto T \wedge W(R)$ — and it immediately solves [Section L](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L310-L311)'s parked problem of heterogeneous seats (e.g. "founders and investors must each agree": $\mathcal{W} = \mathcal{W}_{\text{founders}} \cap \mathcal{W}_{\text{investors}}$)!
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)** · copied as written: line 2 of the list gives properness as 2T > W(O); neon «d90e0729» (row on carbon) calls that "Paper A/D's mistake"

~~~~text
- **[Airtight] Four Free Theorems of Law 21 (Replacing Section L's Finite Sweep):**
  1. *Unconditional Invariance for All $n, w$:* If $|R| \ge 2$, then $|O| \ge 2$ gives $\forall r \in R,\, w(r) < T$, and $w \ge 1$ gives $\forall r \in R,\, w(r) < w(r) + \sum_{r' \in R \setminus \{r\}} w(r') = W(R)$, hence $w(r) < T \wedge W(R) = T'$! (And strict positivity $w \ge 1$ is *exact*: allowing $w = 0$ breaks anti-dictatorship via $R = \{5, 0\}, T = 6 \mapsto T' = 5$.) The same proof holds in two lines for **every** monotone access structure $\mathcal{W}' = (\mathcal{W} \cap \mathcal{P}(R)) \cup \{R\}$.
  2. *Quorum-Ratio, Properness, and Veto Monotonicity:* $\frac{T'}{W(R)} = \min\!\big(\frac{T}{W(R)}, 1\big) \ge \frac{T}{W(O)}$. Properness ($2T > W(O)$, no two disjoint winning coalitions) is preserved, and every surviving owner's veto power ($W - w(r) < T$) is monotonically preserved — silence removal can only *tighten* governance toward unanimity, never weaken it.
  3. *State Confluence vs. Non-Decomposable Reachability:* Because monus is associative and commutative, $(k \mathbin{\dot{-}} W(S_1)) \mathbin{\dot{-}} W(S_2) = k \mathbin{\dot{-}} W(S_1 \cup S_2)$, so the **resulting state** is order-independent (confluent). Yet the **guard** is *antitone* in $S$: for $O = \{A,B,C\}$, $w = (2,2,2)$, $T = 5$, if $B$ and $C$ are both timed out, $A$ **cannot** remove $B$ alone ($T' = 4 > 2$) or $C$ alone ($T' = 4 > 2$), yet $A$ **can** remove $\{B, C\}$ simultaneously ($T' = 2 = w(A)$)! That explains *mathematically* why [Law 21](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L133-L137) had to permit batch removal of multiple timed-out owners in one act.
- **[Airtight] No-Shortcut Lemma for Shortening $\Delta$:** Any coalition $C$ that can pass an owner act shrinking the silence timer $\Delta$ without owner $d$'s voice already satisfies $W(C) \ge T$, so $C$ could already remove $d$ directly via an ordinary owner act (and any owner act *with* $d$'s voice resets $d$'s silence clock). Thus mutating $\Delta$ gives no immediate single-step shortcut around $T$.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
### 2. **[Airtight Theorem]** Universal Monotone Access-Structure Silence Contraction *(Replacing Section L's Finite Script Sweep)*
> **Theorem:** For *any* finite nonempty set $O$ and *any* monotone upset $\mathcal{W} \subseteq \mathcal{P}(O)$ satisfying generalized Law 18 ($\mathcal{W} \neq \emptyset$ and $|O| \ge 2 \implies \forall o,\, \{o\} \notin \mathcal{W}$), and *any* $S \subsetneq O$ with $R = O \setminus S$:
> 1. $\mathcal{W}' = (\mathcal{W} \cap \mathcal{P}(R)) \cup \{R\}$ satisfies generalized Law 18, preserves properness ($A, B \in \mathcal{W} \implies A \cap B \neq \emptyset$), preserves every survivor's veto power, and is state-confluent across disjoint removals ($S_1 \cdot (S_2 \cdot \mathcal{W}) = (S_1 \cup S_2) \cdot \mathcal{W}$);
> 2. When $\mathcal{W} = \{V : W(V) \ge T\}$ with $w : O \to \mathbb{Z}_{\ge 1}$, $\mathcal{W}'$ equals $(R, w|_R, T \wedge W(R))$ identically, $T'/W(R) \ge T/W(O)$, and strict positivity $w \ge 1$ is both necessary and sufficient;
> 3. **Non-decomposability witness:** There exists $(O, w, T) \in \mathcal{A}$ and disjoint timed-out $\{b\}, \{c\}$ such that neither $\{b\}$ nor $\{c\}$ can be removed alone by $a$, yet $\{b, c\}$ can be removed together by $a$.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
**Laws 17, 18, 21.**
- Survives: the named owner state allows at most one owner act per state. The silence rule on winning sets has four properties for every family:
  - it keeps law 18;
  - it keeps "no two disjoint winning sets" where that held;
  - it keeps vetoes;
  - it gives the same result in any order of removal.
- For weights it equals the page's "lower of T and the remaining weight", and it needs weights of at least 1. With weights (5, 0, 1) and T = 6, removing the third lets the first act alone.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
2. **Silence on winning families.** For every family meeting law 18 and every removed set that leaves someone:
   - the result meets law 18;
   - "no two disjoint winning sets" is kept;
   - vetoes are kept;
   - removing in two steps equals removing at once;
   - for weights of at least 1 it equals the page's rule.

   Counterexamples kept: (5,0,1) with T = 6; (2,2,2) with T = 5; the founder rows. This replaces the page's script sweep over two to five owners with a proof for all sizes.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
1. **`silence_universal_and_multiseat_falsifier` (PROVE on $\mathcal{K}$ + 2 COUNTEREXAMPLES):**
   - *Prove* for all finite $O$, all monotone `ValidGame W`, and all nonempty $R \subsetneq O$: `silenceContract W R` preserves `ValidGame`, `isProper`, survivor vetoes, and disjoint-removal confluence; for `WeightedGame` ($w \ge 1, T \ge 1$), `silenceContract` equals `min T (W R)` identically; plus batch non-decomposability witness `w = (2,2,2), T = 5`.
   - *Falsify 1:* Coordinatewise `min` on `{F₁, I₁, I₂}` produces two solo dictators with $|R| = 2$.
   - *Falsify 2:* `w = (2,2,2), T = 3` is `isProper` despite $2T \le W(O)$.
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
1. **Universal Silence & Properness:** Prove $\mathcal{F}_{\text{sil}}(\mathcal{W}, R)$ preserves `ValidGame`, `isProper` ($\mathcal{W} \subseteq \mathcal{W}^*$), vetoes, and confluence for all finite monotone games; prove equivalence to $\min(T, W(R))$ iff $w \ge 1$; exhibit counterexamples `(5,0,1; 6)`, `(2,2,2; 5)` (batch-only), `{F₁, I₁, I₂}` (coordinatewise `min` dictator), and `(2,2,2; 3)` / `(3,3,3; 4)` (proper despite $2T \le W(O)$).
~~~~

**neon · record «9467e738» · 2026-12-14 17:13 UTC**

~~~~text
1. **Universal governance proofs (permanently retires Section L's `n ≤ 5` sweep):** Prove $\mathcal{F}_{\text{sil}}(\mathcal{W}, R) = (\mathcal{W} \cap \mathcal{P}(R)) \cup \{R\}$ preserves Law 18, properness ($\mathcal{W} \subseteq \mathcal{W}^*$), vetoes, and confluence for all finite monotone games + weighted equivalence iff $w \ge 1$ + the 4 witnesses (`(5,0,1; 6)`, `(2,2,2; 5)`, `{F₁,I₁,I₂}`, `(2,2,2; 3)`).
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
- **[airtight] The silence rule is the unique minimal repair.** With R the owners who remain, T′ = T ∧ w(R) is the greatest threshold ≤ T that R can reach.
  - *Preservation.* If w(R) ≥ T, nothing changes and no one in R reached T before. If w(R) < T and |R| ≥ 2, each weight is ≤ w(R) − 1 < T′. If |R| = 1, the second rule is vacuous.
  - *Properness.* 2T > w(O) implies 2T′ > w(R).
  - *Only failure.* R = ∅: a lane whose every owner is silent is dead. The base "never closes" but can be orphaned.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
3. **[tight] Silence removal preserves 𝒱.** Let R be the owners who remain, nonempty, and T′ = min(T, w(R)).
   - (i) w(R) ≥ T′.
   - (ii) If |R| ≥ 2, each remaining wᵢ < T by the old (ii), and wᵢ ≤ w(R) − 1 because the others weigh at least 1. So wᵢ < T′.
   - This matches the scripted sweep for every n. The floor of 1 on weights is what carries it.
4. **[tight] The universal property of the meet.** T′ is the largest t ≤ T for which the game on R is live. A game has two minors on removing Z: deletion (the silent count as no) and contraction (the silent count as yes, T − w(Z)). Contraction can hand one remaining owner the lane. Law 21 is deletion, repaired only if dead, by the least repair. When the repair fires, the result is unanimity on R.
5. **[tight] Crash, not dissent.** Silence gives a descending chain of T ending at one owner. With the timer on, the lane survives any number of absent owners short of all. It survives no dissenting ones beyond what the weights allow. One unrefusable act tells the two apart.
~~~~

## 7. The read side

The laws of (M, ▷, inherit), the conflict as a frontier, which resolvers commute with overlay.

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
3. **Read-Time Layering over the Free Override Monoid $M_V = \mathbf{1} \oplus V_\bot$ (`[AIRTIGHT]`)**:
   The three row states of [Law 38](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L210) (`inherit`, `hide`, `value v`) are the exact **endomorphism monoid of constant-or-identity resets** on `Option V`:
   $$M_V \;=\; \{\mathsf{inherit} = \mathrm{id}\} \;\sqcup\; \{\mathsf{hide} = \mathrm{const}(\bot)\} \;\sqcup\; \{\mathsf{value}(v) = \mathrm{const}(\mathrm{Some}(v))\}, \qquad (x \triangleleft y) = \begin{cases} y & \text{if } x = \mathsf{inherit} \\ x & \text{otherwise.} \end{cases}$$
   Within a single part $(L_i, p_i)$, acts carry `:based-on` edges forming a finite causal poset $\mathcal{H}_{L_i, p_i}(e,k)$ valued in $M_V$; omitting `:replaces` preserves concurrent maxima, while a pluggable read-time algebra $\rho : \mathrm{Poset}(M_V) \to M_V \times \mathrm{Conflicts}$ reduces each fiber before folding $\bigtriangleleft_{i=m}^1$ across layers ([Laws 37–39](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L206-L215)).
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
5. **The Three-State Overlay Monoid ([Laws 37–39](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L206-L215)).**
   A single fact slot takes values in the **pointed flat-option lifting** $D(V) = \{\text{inherit}\} \sqcup (\{\text{hide}\} \sqcup V)$ equipped with the associative left-biased overlay monoid $(\triangleright, \text{inherit})$:
   $$\text{inherit} \triangleright y = y, \qquad \text{hide} \triangleright y = \text{hide}, \qquad \text{value}(v) \triangleright y = \text{value}(v)$$
   where `inherit` is the two-sided identity and `hide`, `value(v)` are left-absorbing zeros.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)** · one table row

~~~~text
| **Layer Reads (Laws 37–39)** | Stateless query/read tier composing part projections along layer DAGs | Checks `see` at every hop; evaluates `(D(V), ▷)` + user's chosen conflict default $\rho$ strictly at read time. |
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
10. **Layer-Read Behavior on Unauthorized Intermediate Hop & Conflict-Overlay Distributivity ([Laws 37–39](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L206-L215)):** If $L_2 \to L_1 \to L_0$ and viewer sees $L_2, L_0$ but not $L_1$, skipping $L_1$ fabricates a phantom state (un-hiding anything $L_1$ masked with `hide`) — reads must halt/mask at unauthorized hops. Separately, resolving conflicts *before* overlaying `▷` disagrees with overlaying *before* resolving whenever `inherit` appears in a concurrent conflict (see Theorem 5 below).
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
> **Part B (Forming Conjecture — Predicted to Falsify Naive Defaults):** Over the three-state overlay monoid $D(V) = \{\text{inherit}\} \sqcup (\{\text{hide}\} \sqcup V)$ extended to concurrent conflict frontiers $\mathcal{F}(D(V))$ ([Laws 37–39](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L206-L215)), **no** value-dependent or timestamp-based read-time conflict resolver $\rho$ that can pick `inherit` over a concurrent `value(v)` commutes with pointwise layer overlay ($\rho(A \triangleright_{\text{pt}} B) \neq \rho(A) \triangleright \rho(B)$). Characterize in Lean the exact sub-class of resolvers $\rho$ that *do* commute with $\triangleright$ (conjecture: precisely those where `inherit` is strictly bottom in any non-singleton conflict, or where conflicts retain layer provenance and resolve only at the outermost read) and verify fail-closed semantics on unauthorized intermediate hops $L_2 \to L_1 \to L_0$.

- **Why test in Lean next:** Part A closes the Base self-reference bug and certifies replay under arbitrary future erasable side-stores; Part B resolves a subtle, non-obvious algebraic trap in Waist 1/2's three-state layered conflict semantics before any read-layer code gets written.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC** · one table row

~~~~text
| **Multi-part `:version` leak + 3-state `M_V` fail-closed hop & `ρ`/`▷` non-commutativity** (C, D) | **GEM** | Multi-part acts ([Law 5](file:///mnt/data/projects/Softland/proofs/LAWS.md#L52)) either couple part ratchets or break atomic refusal, leaking across parts. Over $M_V = \{\mathsf{inherit}, \mathsf{hide}, \mathsf{val}(v)\}$, present-time `CanSee` must halt fail-closed at unauthorized hops (not skip `hide`!), and conflict resolver $\rho$ fails to commute with $\triangleright$ if $\rho$ can pick `inherit` over `val(v)` (D). |
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
7. **[Laws 37–39](file:///mnt/data/projects/Softland/proofs/LAWS.md#L206-L215) (Layers & Conflicts):** Associative left-override monoid $M_V = \{\mathsf{inherit}, \mathsf{hide}, \mathsf{val}(v)\}$; `:replaces` requires `See(p)` and checks exact frontier equality; conflicts are raised only to seers of $p$; layer traversal evaluates lazily top-down and halts **fail-closed (`Unauthorized`)** if `inherit` reaches a hop where current `CanSee` is false.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
- **Sorts:** Nominal atoms `LaneId` (root `base`), `PartId`, `PersonId`, `TenureId`, `HoldId`, `ActId`, `VerifierId`; coordinate join-semilattice $\mathcal{C} = \mathbb{N}_b \times \mathbb{N}_e$ under coordinatewise $\max$; single-locus sum $\mathrm{Locus}(\ell) = \{\mathsf{ctl}\} \sqcup \mathrm{Parts}(\ell)$; three-state override monoid $(M_V, \triangleright, \mathsf{inherit})$ with $x \triangleright y = (y \text{ if } x = \mathsf{inherit} \text{ else } x)$.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
  - `Fresh`: `a.ver = γ.ver` on `QuorumT`; `See(p) ∈ eff(α) ∧ R = front_p(e,k)` when `a.replaces = some R`; `true` otherwise.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
7. **Layer Monoid Fail-Closed Security & Conflict-Overlay Commutativity ([Laws 37–39](file:///mnt/data/projects/Softland/proofs/LAWS.md#L206-L215)):**
   Prove $(M_V, \triangleright, \mathsf{inherit})$ associativity and fail-closed protection against hidden intermediate `hide` layers (`L_2 → L_1 → L_0`); falsify $\rho(A \triangleright_{\mathrm{pt}} B) = \rho(A) \triangleright \rho(B)$ when $\rho$ can select `inherit` over `val(v)`, and prove the exact iff characterization (`inherit` strictly bottom in non-singleton frontiers, or outer-read resolution).
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC** · one table row

~~~~text
| **Override monoid $(D(V), \triangleright)$ + conflict non-distributivity + middle-hop masking** (C, D; bugs D) | **HIDDEN GEM `[airtight]`** | Skipping an unauthorized middle layer $L_1$ in $L_2 \to L_1 \to L_0$ leaks past $L_1$'s `hide`; any conflict resolver picking `inherit` over `value(v)` fails to commute with $\triangleright$. |
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
   - `Facts_p` maps `(entity, key)` to a `:based-on`-linked causal frontier in the override monoid $D(V) = \{\mathsf{inherit}, \mathsf{hide}, \mathsf{value}(v)\}$ ($\mathsf{inherit} \triangleright y = y$, else $x \triangleright y = x$).
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
- **Read-Time Layering:** Pure query folding `Facts_p` across layer stacks with $(D(V), \triangleright, \mathsf{inherit})$, checking **current** live `See` at every hop and halting/masking at any unauthorized intermediate hop.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
7. **`layer_overlay_and_conflict_commutation` (2 FALSIFIERS $\to$ PROVE characterization):**
   - *Falsify 1:* Skipping an unauthorized middle layer $L_1$ in $L_2 \to L_1 \to L_0$ leaks past $L_1$'s `hide`.
   - *Falsify 2:* Any conflict resolver $\rho$ that can pick `inherit` over a concurrent `value(v)` fails $\rho(A \triangleright_{\text{pt}} B) = \rho(A) \triangleright \rho(B)$.
   - *Prove:* Exact subclass of $\rho$ commuting with $\triangleright$ (`inherit` strictly bottom in non-singleton conflicts) + fail-closed middle-hop masking preserves [Law 37](file:///mnt/data/projects/Softland/proofs/LAWS.md#L206-L208).
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
   - **[Law 39](file:///mnt/data/projects/Softland/proofs/LAWS.md#L211-L215) "stale" ambiguity (`model-2`):** Under an open conflict (two heads $\{h_1, h_2\}$), `:replaces h_1` differs under three readings: exact frontier, latest in lane order, or member of heads.
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
5. **Two false claims in `ours` / `carbon` / D corrected by `model-1`:**
   - **Unauthorized intermediate hop ($L_2 \to L_1 \to L_0$):** Both *skipping* and *halting* at $L_1$ are **non-interfering** wrt $L_1$ (skipping ignores $L_1$'s `hide`, so output doesn't depend on $L_1$). It is an override-semantics choice, NOT an IFC leak.
   - **Conflict–overlay commutation ($\rho(A \triangleright_{\text{pt}} B) = \rho(A) \triangleright \rho(B)$):** Upper-layer act-ID selectors **do** commute with $\triangleright$; failure occurs specifically when $\rho$ inspects resolved values or inherits lower-layer timestamps on `inherit`.
~~~~

**neon · record «d90e0729» · 2026-12-14 17:03 UTC**

~~~~text
7. **Layering & Conflict Commutation:** Prove `(M_V, ▷, inherit)` associativity; prove *both* skip-hop and halt-hop preserve non-interference wrt hidden $L_1$ while differing on `hide` preservation; prove act-ID selectors commute with `▷` while value/lower-timestamp resolvers fail commutation when `inherit` competes with `val(v)`.
~~~~

**neon · record «afe9e35c» · 2026-12-14 17:10 UTC** · one table row

~~~~text
| **Dismissing conflict–overlay non-commutation as "just fix the order"** | [Laws 37–39](file:///mnt/data/projects/Softland/proofs/LAWS.md#L206-L215) never pick an order, and the two natural orders silently disagree whenever `inherit` competes with `val(v)` under value- or lower-timestamp resolvers. |
~~~~

**neon · record «df57f8fe» · 2026-12-14 17:17 UTC**

~~~~text
### Break 1 — Ending a Row ID Fails [Law 39](file:///mnt/data/projects/Softland/proofs/LAWS.md#L211-L215) (`:replaces` vs. `:based-on`)
Consider a 3-act trace on one `(entity, key)`:
- **Act 1:** `r₀` is written.
- **Act 2:** Alice writes `r₁` with `:based-on r₀`, **no `:replaces`**.
- **Act 3a:** Carol writes `r₂` with `:based-on r₀`, **no `:replaces`** — must be **taken** (conflict raised).
- **Act 3b (alternate):** Bob writes `r₃` with **`:replaces r₀`** — must be **refused** (stale, since `r₁` moved past `r₀`).

Test both encodings under your rule *"Every id it ends is live"*:
- If Act 2 (`r₁`, no `:replaces`) **ends** `r₀`, then Act 3a (`r₂`) also ending `r₀` fails `Live` — **breaking "Without `:replaces`, both writes are kept."**
- If Act 2 (`r₁`) does **not** end `r₀`, then Act 3b (`r₃`, `:replaces r₀`) sees `r₀` still live and passes — **breaking "With `:replaces`, a stale write is refused."**

**Fix:** Keep "end a linear ID" for `Owner state` and `Open`, but keep `:replaces` as a check on the **derived head set** of `(entity, key)` (rows with no `:based-on` successor), since `:based-on` supersedes `r₀` idempotently rather than linearly.
~~~~

**neon · record «df57f8fe» · 2026-12-14 17:17 UTC**

~~~~text
3. **Keep Layer Read Order & Middle-Hop Choice explicit in Section 7 (Hold #3):** Since `Read` isn't in the Gate, one line in Sid's list ("resolve conflicts inside each part first, then overlay across layers; pick halt vs. skip on an unseen middle hop") closes Laws 37–39 cleanly with zero bloat to Track A.
~~~~

**carbon · record «3dd14402» · 2026-12-14 17:05 UTC** · one table row; carbon on model-1

~~~~text
| **`model-1`** | **1. Falsely killed fail-closed unseen middle layer hops:** If $L_2(\mathsf{inherit}) \to L_1(\mathsf{hide}) \to L_0(\mathsf{val}\ v)$ and the reader sees $L_2, L_0$ but not $L_1$, *skipping* $L_1$ un-hides $v$ and violates [Law 37](file:///mnt/data/projects/Softland/proofs/LAWS.md#L206-L207) (*"serves a part only to those who may see it, **at every hop**"*).<br>**2. Falsely claimed act-selecting resolvers commute with `▷`:** Counterexample with pure timestamp-LWW act selection (zero value merging): $L_2$ has concurrent $a_1(t{=}10, \mathsf{val}\text{ "v2"})$ and $a_2(t{=}20, \mathsf{inherit})$; $L_1$ has $a_0(t{=}5, \mathsf{val}\text{ "v1"})$. Resolving per-layer then overlaying picks $a_2 \triangleright a_0 = \text{"v1"}$; substituting $a_0$ into `inherit` before selecting by act timestamp picks $\max(a_1(10), a_0(5)) = \text{"v2"}$.<br>**3. Averaged metric `Φ` into a single scalar fraction:** Collapsing `(law, act, extension)` into one rational number lets law-splitting change weights and trades off extensions against frame proofs. |
~~~~

**carbon · record «04698082» · 2026-12-14 17:10 UTC** · one table row

~~~~text
| **3. Dismissing unauthorized middle layer hop (`L₂ → L₁ → L₀`) as "Not Waist 1"** | Both [Law 37](file:///mnt/data/projects/Softland/proofs/LAWS.md#L206-L208) (*"serves a part only to those who may see it, **at every hop** of a read through layers"*) and [Law 38](file:///mnt/data/projects/Softland/proofs/LAWS.md#L210) (`value | hide | inherit`) are Waist 1. Fixing per-part resolution *before* `▷` neatly eliminates `ρ`/`▷` order ambiguity, **but** unauthorized middle hop (`fail-closed` vs. `skip` past `L₁`'s `hide`) remains a mandatory Waist-1 definition. |
~~~~

**carbon · record «04698082» · 2026-12-14 17:10 UTC**

~~~~text
4. **Pin read-time resolution order** to `fold_layers(▷, map ρ_part layers)` with fail-closed hop authorization (or parameterized in `Θ` per Fork #4).
~~~~

**carbon · record «73e6a4d5» · 2026-12-14 17:44 UTC**

~~~~text
### 2. The One Live Bug Introduced in Round 4’s "Slots" Fix (And Its 2-Line Cure)

In Section 2, `fable max` turned a cell’s `Row` into a **1-occupant Slot** (*"Every taken write to a cell ends that cell's current row"*), while also holding in `Held #1` that `:based-on` is unvalidated and cannot back enforced checks. **Those two together break [Law 39](file:///mnt/data/projects/Softland/proofs/LAWS.md#L211-L215) conflicts:**
- **Trace:** Cell starts at `r₀`. Alice writes plain `r₁` (no `:replaces` $\to$ ends `r₀`). Concurrently, Bob writes plain `r₂` (no `:replaces` $\to$ ends `r₁`).
  1. Now `started \ ended` at the cell is just **`{r₂}`** (`|live| = 1`), losing the multi-head conflict frontier unless you trust unvalidated `:based-on` payloads to reconstruct heads.
  2. Worse, if Carol reads both conflicting writes `{r₁, r₂}` and tries to resolve the conflict with `:replaces = [r₁, r₂]`, `Live` (*"What it ends is live"*) **refuses Carol** because `r₂` already put `r₁` into `ended`!

- **2-Line Cure (keeps both stale-refusal AND native conflict heads in `started \ ended`, zero `:based-on` trust):**
  Keep `Owner state` and `Rule/Limit/Setting` as 1-occupant `Slots`, while a `Cell` holds a **set of live `Row` heads**:
  - A **plain write** (no `:replaces`) ends **nothing** (`ends = ∅`), growing `liveRows(cell)` to `{r₁, r₂}` (`|liveRows| > 1` *is* the raised conflict).
  - A **replacing write** (`:replaces = R`, needs `See`) ends `R` **and checks `R = liveRows(cell)` in `Backed` ("covers the cell")**:
    - After Bob’s plain `r₂` (`liveRows = {r₁, r₂}`), Alice’s concurrent `:replaces = [r₁]` fails `{r₁} = {r₁, r₂}` and is **refused as stale**;
    - Carol’s conflict resolution `:replaces = [r₁, r₂]` matches `liveRows = {r₁, r₂}`, ends both, and leaves `{r₃}`!
~~~~

**carbon · record «81452c74» · 2026-12-14 17:19 UTC**

~~~~text
### Bug 5: `:replaces` as `act.ends = R` implements **branch-CAS (`R ⊆ liveHeads`)**, NOT **cell-CAS (`R = liveHeads`)**
- **Trace:** Cell `(e, k)` has one live row `r₁`. Alice reads `r₁` and submits `r₃` with `:replaces = [r₁]` (`ends = [r₁]`). Meanwhile, Bob lands `r₂` *without* `:replaces` (`ends = []`), so live rows at `(e, k)` are now `{r₁, r₂}`. When Alice's `r₃` arrives, **`r₁` is still live**, so `Live` **accepts `r₃`** instead of refusing it as stale!
- Maybe branch-CAS (`R ⊆ liveHeads`, replacing only the branch named while keeping concurrent un-replaced branches) is actually *better* than cell-CAS (`R = liveHeads`), because otherwise a blind writer (who cannot use `:replaces`) can force seers' `:replaces` writes to abort—**but they are two distinct semantics**, and your table silently picked `R ⊆ liveHeads`. Put that choice on Sid's list alongside `stale`.
~~~~

**carbon · record «81452c74» · 2026-12-14 17:19 UTC**

~~~~text
1. **Unseen Middle Layer Hop (`skip` vs. `halt`, Hold #2) — It's Read Integrity, Not Secrecy:**
   We agree 100% that **neither `skip` nor `halt` leaks a bit of unseen middle layer $L_1$** (both are constant in $L_1$). The clash is **integrity of `hide` ([Law 38](file:///mnt/data/projects/Softland/proofs/LAWS.md#L210))**: in $L_2(\mathsf{inherit}) \to L_1(\mathsf{hide}) \to L_0(\mathsf{value}\ v)$, `skip` serves `v`—fabricating a value that $L_2$'s stack retracted—while `halt` refuses the unauthorized hop ([Law 37](file:///mnt/data/projects/Softland/proofs/LAWS.md#L206-L207): *"at every hop"*). Frame it for Sid as `halt (no fabricated un-hiding)` vs. `skip`, not as a secrecy leak.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| Order of conflict resolution and layer overlay | D | A resolver that picks by value does not commute with overlay when "inherit" is among the conflicting rows. Skipping a layer the reader cannot see un-hides what it hid. | **[forming]** |
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
**Law 39.**
- Survives: a row names what it was based on. Heads are rows no other row is based on, and more than one head is the raised conflict.
- Open:
  - "stale" has two meanings that differ exactly while a conflict is open: not the last write in lane order, or not a head;
  - who sees a raised conflict;
  - the order of resolution and overlay.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
6. **Read.** A part is served to those with a grounded see, at every hop. A cell shows its heads. Value, hide and inherit compose with the upper layer winning and inherit as the unit.
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · one table row

~~~~text
| 13 | Row states are the identity and constants on an optional value; layers compose. | C D, and my reply last turn |
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)** · two table rows

~~~~text
| "Must halt at an unseen layer" | D | Skipping and halting are both non-interfering; the page is silent. |
| Layer-conflict non-commutation | D | A resolver that selects an act commutes with overlay; only value-merging does not. |
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
**Law 39.**
- Survives: one claim at three strengths (B); heads as an antichain under `:based-on`; "newest" as a selection made at read.
- **[open]** To whom the conflict is raised. It must not reach a blind writer.
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
6. **Read.** A reader gets the tenures of the parts she sees now, rows folded as "topmost non-inherit". No read is an input to equation 3.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
- **[from page] One mechanism at three strengths.** `:based-on` (kept, never enforced), `:replaces` (optional, enforced) and the owner state an owner act names (mandatory, enforced) are the same thing: the writer declaring the down-set she wrote against. Without `:replaces` the cell is a multi-value register and "newest" is a read-time default. With it, compare-and-swap per fact. On the fixed path the swap is not optional.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
- **Laws 37–39.** Layers, "newest" and the three row states are worked out at read. This lens is write-side only. A read-side lens is the missing sixth: views over clearances and past points, glued by layering, with value/hide/inherit as its restriction maps. I am only naming it.
~~~~

## 8. Their seeds

The four the brief names first, then every other passage its author marked as a seed.

### Fractional and time-bounded leases

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
- **[Longer-Horizon Seed] Fractional & Time-Bounded Resource Leases:** Extending the tenure capability lattice from `{see, write, give, release}` to quantitative sub-budgets (fractional compute/quota leases carved out of a lender's allowance without ever exceeding the parent) and verifiable cross-lane work escrows.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
  - *Hierarchical AI agent economies & federated bases*: Primitive 3's borrow forest natively extends to fractional metered leases, and Primitive 1's fibration lifts from one Base $\ell_0$ to a poset of federated trust roots.
~~~~

### Encrypted parts, and the map of information flow

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
- **[Longer-Horizon Seed] Cryptographic Parts & Auditable Information-Flow Graphs:** Shifting the enforcement boundary from "trusted gate enforces PER" to client-side encrypted parts (where act-only rules and ZK proofs replace plaintext state-reading rules), and rendering Softland's live release edges as a first-class inspectable information-flow map across organizations.
~~~~

### Proof-carrying editions

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
- **[seed]** A reflective tower, where edition e+1 is admitted by edition e and rules carry proof objects checked by a tiny fixed checker.
~~~~

### Other seeds, by author

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
- **[seed]** A third way: the policy part holds one authenticated root of identity state per base point, and a fixed-path act carries an inclusion proof for the people it names. The gate then verifies with no call out, not on the door's word, and replay stays self-contained. The cost is hashing in fixed code and proofs of size log N.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
**Flows it opens.** Because the judge is a function of the pinned base prefix, re-judging a lane against a hypothetical base is a pullback. "Which past acts would flip under this proposed rule" becomes a native query, which is the general form of "a change is tried in a draft lane". **[seed]** Layers put together at read are a gluing problem, and the raised conflicts of law 39 are the obstruction to a single global reading. Conflict then becomes a measurable object.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
**Flows it opens.** One ledger shape gives one audit, one "who answers for this" chain (law 43), and one cut gesture for every kind. **[seed]** Erasure generalises to cryptographic erasure, where the line keeps a commitment and the side store keeps the opening.
~~~~

**Paper A, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #2 (2026-12-14 16:21 UTC)**

~~~~text
**Flows it opens.** Per-reader worlds that are consistent by construction. Third-party rules, folds and reactions that are safe to install without review, because the bounds are in the type and not in a promise. **[seed]** The lender-answers chain is a ready ledger for pricing.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
- **[seed] Make Σ factor through Π.** Put one commitment ρ(b) to the map Σ(b) in the policy part, such as a Merkle root. It is O(1) and copied like the rest of Π. A fixed-path act carries a membership proof for (x, keys) against ρ at its judging point, and fixed code checks it.
  - The gate then reads only its own line and Π.
  - "Never on a door's word" (law 32) holds, because the proof verifies against the base's own root.
  - Replay is exact, because the proof is sealed in the line (law 8).
  - Cost is O(log people), which is bounded (law 11).
  - The catch: when the fixed path's ratchet is ahead of the door's stamp, the proof is against the wrong root. The act is refused and retried, the same kind of refusal as a stale owner state.
  - What it buys: one coupling instead of two, with Π as the object every base read factors through.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
- **Years [seed].** The lane repeats the base's pattern one level down.
  - Fixed path, permissions and settings are to parts what Π is to lanes: a context that dependents read, each with its own ratchet.
  - Today parts read that context by position in the lane's chain, not by stamp. Give a part a stamped lane point and it becomes a line of its own.
  - Base → lane → part is then one construction applied twice. L's depot and task-count calls become "at which level do chains become physical partitions".
  - Upward, federation is a lane stamped against more than one base, with a vector of base points.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
- **Years [seed].** The same algebra fits anything endable: releases, reactions, holds on bytes, keys, sign-in ways. Each is a tenure with an id and a snapshot or live justification. A group is then a lender. Its membership changes what members hold at read, with no fan-out of writes.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
**Seeds**

- **Kinds of seat (parked).** "Founders and investors must each agree" is an intersection of two weighted games, and not a weighted game in general. The general object is W as a finite intersection, with a vector of weights and a vector T.
  - Law 18 reads unchanged.
  - Law 21 does not. A coordinatewise min with one class wholly silent gives that class threshold 0, and its consent vanishes.
  - The general form is "the deleted game if it is live, else unanimity of those who remain". For seat kinds, the silence rule is what must be redesigned, not the vote rule.
- **A number for each power (parked).** This is an antitone map from acts, ordered by how irreversible they are, to up-sets. Law 52 is its two-point case. Lens 2's residue says where a third point would go.
- **Self-amendment.** One T-act can reach any valid state, so no governance property beyond law 18 survives a T-act. Every stronger guarantee, such as "a rogue owner can always be removed", is a property of a state, never of the lane. "What does every coalition winning in s′ preserve" is the owner tool's math.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
- **Years [seed].**
  - A three-axis label on every run of stored code: audience (cannot leak), retention (cannot make a thing unforgettable), cost-payer (cannot spend another's budget, law 43). Accepting rules, folds, reactions and sign-in verifiers written by strangers rests on those three.
  - A rule can enforce only what a bounded look at raw facts decides. Uniqueness, balances and one-vote need memory. The general form is a metered transducer, (verdict, state′) = δ(state, act), with bounded state kept in the gate.
  - That state is per sender (no leak) or per part (see-gated by item 1). It is deterministic and never stale, so it fits law 4 where an index cannot.
  - That is the missing third thing between a rule, which refuses without memory, and a fold, which has memory and cannot refuse. The parked "sender's own earlier acts" rule is its smallest instance.
~~~~

**Paper B (first part), lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #3 (2026-12-14 16:21 UTC)**

~~~~text
**Seeds**

- **Editions as the top of the tower.** Editions are immutable and all stay runnable (laws 6, 11), so they form a line the code holds. Editions → base → lane → part is then four levels of one pattern: a context read at a stamped point with a monotone ratchet. If that pattern is the invariant, Waist 1 is "stamped tower + meet-only data + a thin floor". Where a level breaks the pattern is a finding: the fixed path and parts have no stamp between them, the base cannot close, and an edition cannot be taken away.
- **A question about method, not a finding.** A consistency check on laws written as invariants cannot see "nothing is enabled". If the two Lean sessions modelled the laws that way, clashes between floor and envelope were outside what they could find. I have not seen their files.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
  - *Longer-Horizon (`[HORIZON SEED]`)*: Treating $\Delta^-$ as a guaranteed-terminating retract means federated institutions and long-lived public archives in Softland can freeze a historical record ($\chi_L = \mathsf{closed}$) for decades while preserving individual cryptographic/privacy retraction on side-stores forever.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
  - *Longer-Horizon (`[HORIZON SEED]`)*: Native Softland discourse graphs (`Question · Claim · Evidence · Source`) inherit **non-destructive epistemic plurality**: competing claims and interpretations live as concurrent `:based-on` branches and read-layer stacks over shared evidence parts rather than mutating a global consensus row.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
  - *Longer-Horizon (`[HORIZON SEED]`)*: Deep multi-agent hierarchies with provable accountability and zero-exfiltration containment: a person lends narrowed capabilities + scoped DIFC releases to an agent tree, knowing spend rolls up strictly to `(self, part)` and one root cut atomically halts every transitive sub-agent and declassification channel.
~~~~

**Paper C, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #5 (2026-12-14 16:21 UTC)**

~~~~text
- **Longer-Horizon (`[FORMING / SEED]`)**: Upgrading $\gamma_L$'s winning predicate from 1D $(w, T)$ to finite monotone simple games $\mathcal{W}$ with $\mathcal{F}_{\text{sil}}(\mathcal{W}, R)$ unlocks multi-seat institutional governance ([Section L L310](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L310-L311)) and per-power thresholds ([Section L L312](file:///home/antigravity/sid597/Softland/proofs/LAWS.md#L312)); `:based-on` posets + $M_V$ read-layering + DIFC-released synthesis reactions natively host Softland's future discourse-graph protocol over mixed private/public primary sources.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
- **[Longer-Horizon Seed] Multi-Base Federation (Sheaf over Trust Sites):** Replacing the single linear base $\mathcal{B} = \ell_0$ with a **poset/DAG of federated Base lanes** changes nothing in the fibration machinery: each lane simply carries a vector/poset watermark $c_u \in \prod_{j \in J(\ell)} \mathcal{B}_j \times \mathcal{E}$ over the trust roots it subscribes to.
~~~~

**Paper D, lines as pasted by Sid · record ‹8ddb2f6d› (his paste of the four papers into neon's session, 2026-12-14 16:22 UTC; the same text is in ‹63077832›) · the merging session received it as ‹ca7b6a22› paste #6 (2026-12-14 16:21 UTC)**

~~~~text
- **[Longer-Horizon Seed] Composable Layer Algebras:** Lifting $(D(V), \triangleright)$ from flat cell values to arbitrary **join-semilattices / CRDTs / discourse-graph delta monoids** where `inherit` stays the identity and `hide` stays the retraction mask across multi-layer collaborative forks.
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC** · one table row

~~~~text
| **Derived-fact erasure boundary & retention label** (B) | **GENUINE `[seed]`** | Core `Replay ∘ Erase = Replay` cannot prevent humans/workers from writing summaries of bytes into the append-only line; motivates a Waist-2 `retention` label. |
~~~~

**neon · record «71f8be04» · 2026-12-14 16:27 UTC**

~~~~text
- **Section L & Longer-Horizon Growth `[seed]`:**
  - *Multi-seat governance & per-power thresholds:* drop-in $\Theta$ values ($\mathcal{W} = \bigcap_m \mathcal{W}_m$, $\mathcal{W}_k$ per power); `ValidGame` & $\mathcal{F}_{\text{sil}}$ proofs need zero edits (only Sid's choice when an entire seat class goes silent).
  - *Blind voting:* enable $\pi_{\text{sender}}(p)$ rule view; NI theorem holds verbatim.
  - *New owner consent:* add `nominee ∈ V` conjunct to ownership-start guard.
  - *Groups, discourse graphs, retention labels, multi-base federation:* groups = non-person tenure anchors with `casc`-dependent member rights; discourse graphs = `:based-on` posets over $D(V)$ + read-layers + released synthesis reactions; worker retention label (`kept | erasable`) prevents derived-fact leakage past erasure; federation = vector watermark $c_u \in \prod_j \mathbb{B}_j \times \mathbb{E}$.
~~~~

**neon · record «afe9e35c» · 2026-12-14 17:10 UTC**

~~~~text
5. **Two sharp design options for Sid:**
   - **Blind-writer option #3:** judge a non-seer at her own door stamp only (extending Call 4's rule to [Law 7](file:///mnt/data/projects/Softland/proofs/LAWS.md#L56-L59)'s clock, trading Law 7's "never below" for zero leak while keeping Law 40).
   - **Reaction dedup & Base-clock time `[seed]`:** deriving a stored reaction's opaque `act_id` from `(reaction_id, cause_act_id)` collapses `seenCauses` into per-line `act_id` uniqueness; sourcing silence-timer time from Base ticks instead of single-door wall clocks closes the fast-door clock attack.
~~~~

**carbon · record «7acb135e» · 2026-12-14 16:32 UTC**

~~~~text
- **Section L & Longer-Horizon (`[PARAMETER LIFT / SEED]`):**
  - *Zero-kernel-change $\Theta$-lifts (`[AIRTIGHT]`):* Bicameral seats (`k`-row $\mathcal{W}$ with $\mathcal{W}_{\mathrm{sil}}$), per-power thresholds ($\mathcal{W}_{\mathrm{power}}$), sender-self-history blind-voting rules (`SenderOnly`), and new-owner consent.
  - *Horizon seeds (`[SEED]`):* Vector stamps $\prod_j \mathbb{B}_j$ for multi-base federation; Merkle roots $\rho(b) \in \Pi(b)$ for offline light-client verification; `:based-on` DAGs + $M_V$ overlays hosting non-destructive `Question · Claim · Evidence · Source` discourse graphs; retention taint labels preventing external workers from copying erasable bytes into permanent lines.
~~~~

**carbon · record «2462f331» · 2026-12-14 17:39 UTC**

~~~~text
   - **Preserve Horizon Seeds (`SEEDS.md`):** Park the `[seed]` designs (retention taint labels, bounded-memory gate transducers, multi-base vector stamps, `ρ(b) ∈ Π(b)` light-client trade-off, `M_V` discourse-graph posets) explicitly so Lean compression doesn't amputate multi-year structure.
~~~~

**another model, labelled "model-2" in the paste (it says Paper B is its own first two answers) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
| Per-person lookup | the interface above; committed root with proof is one build | **[seed]** |
| Waist 2 | the base's first acts, plus table rows moved from code to data under a structural check | **[seed]** |

Further seeds: a part as a line of its own, a base above bases, a retention label, and editions as data.
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
- New in the collision **[seed]**: make a voice a tenure. It stands *while* on her ownership, the owner state it names and her key. Then:
  - withdrawal is an ordinary end;
  - every voice falls when the owner state changes, the close included;
  - a key revoked before landing stops counting;
  - the quorum act is judged once, against live voices.

  That is stricter than law 32, which checks the key at the voice's own point.
~~~~

**another model, labelled "model-1" in the paste (it says Paper A is its own first answer) · record ‹61b822e0› (Sid's long prompt in session "orchestrator neon", 2026-12-14 16:55 UTC, holding its synthesis)**

~~~~text
- **[seed]** A rule with bounded memory; a retention label beside the audience label; re-judging a lane under a proposed policy as the owner tool's preview; a vector of base positions for more than one base.
~~~~

## Searched for and not found

What the search covered: the four papers (‹8ddb2f6d› / ‹ca7b6a22›); every
text of neon's session f45dd08c and carbon's session f0d3579c on 14 December;
the syntheses of model-1 and model-2 (‹61b822e0›); the four reviews pasted in
‹42f59242›; the texts of "orchestrator neon" and "native language neon" from 13
to 15 December; the merging session's own texts «d389d8bf» and «08d13c17».
`proofs/gemini/` was not read: the record held a passage for every item.

- **Item 1.** The dual form T′* = max(1, T* − w(S)) is stated only in Paper C.
  No other source defines W* or T*; neon and carbon name the dual only as a
  Lean definition (`blockingGame`, `isProper := W ⊆ W*`) or as an owner-tool
  output. No proof of the dual-threshold formula T* = w(O) − T + 1 was found
  beyond Paper C's statement.
- **Item 2.** The notation ⟨c, σ⟩ ⇓ v with (steps, bytes, depth) appears only
  in Paper D (as ⟨c, σ⟩ ⇓_e^{(s, m, d)} v). No source gives the evaluator's
  operations or cost table; Paper C says "~16 immutable cost-fixed operations"
  and nothing more. No theorem about the evaluator was found, only the four
  (Paper D, neon) or five (Paper C) roles as harnesses or grade constraints.
- **Item 3.** "Six obligations" is Paper D's list. Other sources count the
  laws differently (Paper C four, model-2 seven, carbon eight); all are copied.
  No proof of the theorem was found in any source, only statements, targets
  and the blind-writer counterexample.
- **Item 4.** Replay under every interleaving of lanes, base and runner is
  stated as a target (Paper C theorem 5, carbon theorem 6, neon theorem 6c);
  no proof sketch was found. Carbon's fusion is stated as a goal
  ("observationally isomorphic", "observational refinement") with the tables
  named; no statement of the refinement relation and no proof were found from
  carbon. The only fusion with a proof named is neon's earlier `unified_bisim`
  («e827b3e4», «3a1d558c»), written against the laws as they stood before the
  papers. Neon's "one frame lemma" is not stated as a lemma anywhere; the
  nearest are neon's three extensional equations in «df57f8fe» and carbon's
  projection equation in «7acb135e».
- **Item 5.** Non-escalation is stated as a target or conjecture in Paper C,
  Paper D, carbon and neon; no proof was found. "Extend a deadline" appears
  only in neon's wording («71f8be04»); Paper D has "indefinitely stalls a
  valid silence removal".
- **Item 6.** "No coalition gains by shortening the timer" is found only as
  Paper D's "No-Shortcut Lemma for Shortening Δ". S₁·(S₂·W) = (S₁ ∪ S₂)·W is
  in Paper D (theorem 2, and the monus form in Lens II) and as model-2's
  "removing in two steps equals removing at once"; no separate proof for the
  set form was found beyond Paper D's monus line for weights.
- **Item 7.** "The conflict as a frontier" is not a phrase any source uses as
  a definition. The nearest are carbon's `R = front_p(e,k)` and "exact frontier
  equality", neon's "causal frontier" and "derived head set", Paper D's
  "concurrent conflict frontiers 𝓕(D(V))", model-2's "heads", and carbon's
  live-head set «73e6a4d5». Which resolvers commute with overlay is disputed in
  the record (Paper D and carbon against model-1, neon's middle position in
  «d90e0729»); all sides are copied. No proof was found.
- **Item 8.** "Proof-carrying editions" is not a phrase in any source; the
  nearest is Paper A's "rules carry proof objects checked by a tiny fixed
  checker", copied. "Time-bounded" leases appear only in Paper D's heading
  "Fractional & Time-Bounded Resource Leases", with no further text on time.
  The "map of information flow" is only Paper D's "first-class inspectable
  information-flow map".
- **Not copied, because the record holds no text under an id for them.** The
  reviews labelled "model 1" and "model 2" in ‹42f59242› (pastes #3 and #4,
  2026-12-14 17:34 UTC) exist only in the merging session's transcript; the
  record keeps their first words, not their text. Two of their points touch
  the items: model 1's item 9 (the view in the non-interference theorem needs
  the liveness of the chain above her rights and the count at her root person,
  item 3 here) and model 2's A5 (`:replaces` should end the cell's version, not
  the row, item 7 here). The carbon and neon reviews in the same line are
  copied from «81452c74» and «df57f8fe».
