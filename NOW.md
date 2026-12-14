# Softland — NOW (Canonical Live Tracker)

> **Updated:** 2026-12-13 · **`origin/main`:** `95a166a0` · **Local `main`:** ahead (`689d6b11` + Path 2 confirmation, unpushed) · **`src-store` last commit:** `f12eebfb` (2026-12-09) · **No act kept for good yet.**
> **Badges:** `[Sid decided]` = short form of Sid's ruling (not the full list; `src-store/README.md`'s 17 decision sections and Packet A are the authority — sessions do not edit this table) · `[Session pick — Sid's to turn]` = handed to session by Sid · `[Session proposal — awaiting Sid]` = proposed on disk/chat, unapproved · `[Reverses Sid decision]` = conflicts with a prior `[Sid decided]` ruling.

> **Laws of Waist 1 — 14 Dec 2026:** [`proofs/LAWS.md`](proofs/LAWS.md) holds the laws from Sid's eleven decisions of 13–14 Dec, changed on 14 Dec in a second pass after two Lean sessions tested them (eight calls of his and one list he approved whole; law 10 removed, law 52 added; the page's last section lists them). They answer Path-2 calls **#2** (its `pass` state is law 38's "inherit", `proofs/PATH2-BUILD-SPEC.md:41`), **#3, #4, #5, #6, #7** and the base-copy half of **#9** in the table below; that table's rows are not yet rewritten to match. Still open: **#1** (act id), **#8** (task count) and the depot half of **#9**. Waist 2 is deferred. `proofs/PATH2-BUILD-SPEC.md` and Briefs B–H predate these laws (weights, parts in the key, two door stamps) and are not yet reconciled with them.

> **Machine under the laws — 14 Dec 2026** `[Session proposal — awaiting Sid]`: [`proofs/MACHINE.md`](proofs/MACHINE.md) states one machine under `LAWS.md` (three things the judge reads, three verdict functions, a chain of four levels, one table of kinds), merged from five sessions' readings and three review rounds. [`proofs/PASS-3.md`](proofs/PASS-3.md) holds what it needs from Sid: 13 choices (6 marked `[shape]`, on the road to the first kept act) and a list of 18 lines. **Nothing in either is proved or run**, and neither changes `LAWS.md`. Committed on local `main`, not pushed. Next: Sid's Pass 3; a Lean build of `MACHINE.md` §16 Track A, which waits on nothing; then `PATH2-BUILD-SPEC.md` and Briefs A–H reconciled with the answers.

> **Lean core of the machine — 15 Dec 2026** `[Session proposal — awaiting Sid]`: `proofs/Machine/` (a library of its own: `lake build Machine`) holds `MACHINE.md` §3–§9 as computable Lean (`Core.lean`), 46 statements for §16 items 1–8 (`Statements.lean`), and a test pair for each, 138 checks by evaluation (`Pairs.lean`). `MACHINE.md` was changed in the same commit where a definition had to differ from it (§3–§6, §8, §9, §14, §16). For Sid to read once: [`statements.md`](src/proposal/waist1-machine-2026-12-15/statements.md). What differed, what was found by running it, and what could not be stated on the machine (L18's "an act id is used once", laws 44 and 45): [`core-report.md`](src/proposal/waist1-machine-2026-12-15/core-report.md). **All 46 are proved** (15 Dec, `proofs/Machine/Proofs/`; the build fails if one loses its proof), with one change to `Core.lean`: [`proofs-report.md`](src/proposal/waist1-machine-2026-12-15/proofs-report.md) holds the change, the laws that clash with the history of each, four statements that say less than their plain words, and three holes in the core that no statement covered. **The three holes are mended and eleven statements added** (same day, all 57 proved): report, section 9; the new rows of `statements.md` are marked "new, unread". Made against the laws of `4f2c7972`. Open for Sid (section 9): the third pass's law 17 puts every T-act on the fixed path, which this mend does not; and its law 58 does not bound how late a door's time may be, which lets one owner capture a timer lane.

---

## 1. Direction & Heuristic

- **Path 2 — build `src-store` from the unified core math** (`proofs/PATH2-BUILD-SPEC.md`), not shelving the math. **`[Sid decided]`** (13 Dec 2026, direct yes — Briefs B–G unblocked; stored-shape & reversal Calls **#1–#9 remain explicitly open** until after Sid watches the decision video).
- **Proposed architecture** `[Session proposal — awaiting Sid; Reverses Sid decision of 7 Oct, 13 Oct #4–#5, 28 Nov #3]`: 1 depot (`*acts`, hash-by `:lane`), 1 Rama 1.6.0 topology owning 9 lane-keyed PStates, 0 partitioner hops in gate. *(Spec caveat: `PATH2-BUILD-SPEC.md:12-14` did not read `.clj` bodies, and its `$$says` (`lane → key`, `:101`) drops `:e` locked on 6 Oct — reconcile before Brief H.)*
- **Proposed math-driven invariants** `[Proposed — not built; theorems hold on small models only]`: `stands?` & tallies (`|voters ∩ holders| ≥ k`) as readings; 2-term live-read fence `c′·(v′−v)+(c′−c)·v`; committed-only `$$outbox`; `:rules-edition` alone frees gate rules after Act #1 (`proofs/MATH-ARC.md:332-336`), while `:door-base-point` waits for the first judging setting in `:base`.
- **Reversibility boundary:** Act form is `[Sid decided]` (2 Dec #1, logs kept forever); gate-rule freeze is `[Session pick — Sid's to turn]` (2 Dec #6); PState tables rebuild from depots (`src-store/MODEL.md:282`).

---

## 2. Locked by Sid vs. Waiting on Sid

### Locked `[Sid decided]` *(short form of 9 of 17 `src-store/README.md` decision sections + Packet A D2/D3; `README` is authoritative — e.g. 14 Oct order never uses time `:1051`, 8 Dec only `:system` writes limits `:2024`; sessions do not edit this table)*

| Date | Source | Locked Ruling (short form) |
|---|---|---|
| 6 Oct 2026 | `src-store/README.md` | Fact slots `{:e :k :v :replaces}` (`:replaces` optional fact id). |
| 7 Oct & 13 Oct #4–#5 | `src-store/README.md:236,253,256,967,979-981` | **Two depots** (`*microbatch-depot` for `:base`, `*streaming-depot` default for others); **members set a layer's speed class**; **`:base` rows copied on every task**; answer & batch-clock depots removed; identical rebuild from depots. |
| 12 Oct #5, #7 | `src-store/README.md:819,844` | Refused acts written to depot log & then refused (over kept-bound stays in depot alone, `src-store/MODEL.md:266-280`); three machines, three copies & Rama backups when real data is kept. |
| 19 Nov 2026 | `src-store/softland/store/README.md:255-264`, `src/proposal/first-act-2026-11-18/PROGRESS.md:7-14` | No act signature checked by gate (go to session answer; not yet a `Decisions of` entry). |
| 25–28 Nov 2026 | `src-store/README.md:1205,1301-1306,1469-1474`, `src/proposal/OPEN-FOR-SID.md` | Lane = one gate's order; Layer = Sid's word; **give to a person stands on its own unless lent** (agent/run always lent & falls with lender); **lane speed controllable after creation** (`4c`); runs are parties; **bidirectional** refs (`OPEN-FOR-SID C2`; multi-ref is register's, form open); conflicting writes both kept & raised (`OPEN-FOR-SID C3`, stored form open); review fixes before Pieces 5–8 (`OPEN-FOR-SID C6`, scope open). |
| 2 Dec 2026 | `src-store/README.md` #1–#5 (`:1268-1269,1571`) | Experiment logs kept forever in live depot (#1); a run is the `:who` of its own acts (`:run.<id>`, alongside `:person.<id>`, `:agent.<id>`, `:system`), `:session` & `:because-of` removed → 6-part act (#2–#3); agent draft lanes, takeover later (#4–#5). *(2 Dec #6 — `:version` parts-only + gate-rule freeze — is `[Session pick — Sid's to turn]`.)* |
| 8 Dec 2026 | `src-store/README.md:2110,2139-2143` | Every **taken** act is kept whole (`:too-heavy-to-keep` refused if over bound). |
| 11 Dec 2026 | `proofs/pages/packets/A.md`, `A-answers.md` (D2+D3) | **A1–A7 + 59 must-holds (of 76) & F1–F5:** A1 base extendable + held inside + software decides by base data; A2 `:system` is software's write name only; A3 base always has inside maintainer; A4 handing a lane to `:system`/closing is wrong **as a side effect and by one owner alone**, while **closing on purpose stays a choice of its holders** (`A.md:30-31`, `A-answers.md:63`); A5 nothing lent ends source; A6 follow base by default or stay at point, judging settings reach all; A7 **only maintainers change base**, never left without inside maintainer, old act keeps answer on code change (`A.md:45-47`, S66). |
| 13 Dec 2026 | Direct Sid confirmation (20:34 IST) | **Path 2 direction confirmed** (build from unified core; Briefs B–G unblocked). Calls **#1–#9** (including reversals #5 and #9) stay explicitly open until after Sid watches the decision video. |

### Waiting on Sid — Path 2 Blocking Calls (`proofs/PATH2-BUILD-SPEC.md §4`) `[Session proposal — awaiting Sid]`

| # | Call (blocks) | Path 2 Default | Alternative(s) / Conflicts | Cross-Refs (`DECK` / `MATH-ARC` / `Packet B` / `OPEN-FOR-SID`) |
|---|---|---|---|---|
| **1** | Act ID (`A`) | Content digest of 6 parts | Writer-chosen UUID (`src-runtime/softland/runtime/seam.clj:625-632`) + `:digest`. **Conflict w/ `choices.md [54]`:** digest swallows `x=1→2→1` (no `:replaces`/`:based-on`) as a repeat. | `DECK D1.3` · `MATH-ARC C3/R4` · `choices.md [54]` |
| **2** | Fact state `pass` (`A`) | In now (`:version 2`) | Defer to later version | `OVERVIEW.html` ("Act & record") |
| **3** | `because-of` (`A`) | Reserved `:facts` key (1 act id; narrower than register's multi-ref in `OPEN-FOR-SID C2`) | 7th act part (**`[Reverses Sid decision]`** 2 Dec #3, `README:1610`) | `src/proposal/OPEN-FOR-SID.md` `C2` (`refer`) |
| **4** | Base point & rules edition (`A`, `H`) | Stamp both at door into depot (13 Oct stands) | Gate judged-row only (retires 13 Oct) or seal both (`DECK D1.1` A) | `DECK D1.1–D1.2` · `MATH-ARC C1–C2/R2–R3` · `Packet B: B3, B6` · `OPEN-FOR-SID A5` |
| **5** | Give when giver ends (`H`) | Falls like lend (**`[Reverses Sid decision]`** `README:1301-1306`) | Stands on its own unless lent (`[Sid decided]` 26–28 Nov #4) | `DECK D5.2` · `Packet B: B7` *(`Ground.fall` covers lends only)* |
| **6** | Default owner quorum (`H`) | Strict majority (`n<2k`); 2 owners → neither | `k=2` (M1 d5); opt-in clock for vanished co-owner | `DECK D4` · `MATH-ARC C5–C6` · `Packet B: B1` · `Two-waist Call 8` |
| **7** | Gate-rule freeze (`H`) | Lift 2 Dec #6 `[Session pick]` once `:rules-edition` lands | Keep freeze | `src-store/README.md` 2 Dec #6 · `OPEN-FOR-SID A5` |
| **8** | Day-1 Rama tasks (`H`) | 1 task (base local) | Multi-task w/ base copy (`main`'s `bin/land:35` has `--tasks 8`; unmerged deploy branch sets `--tasks 4` for `Store`+`Auth`; fixed at launch) | `src-store/OPEN-QUESTIONS-rama.md #14` |
| **9** | Depots, base copy & lane speed (`H`) | 1 depot / 1 topology / no per-task base copy (**`[Reverses Sid decision]`** 7 Oct, 13 Oct #4–#5, 28 Nov #3) | Keep 2 depots (microbatch `:base` + streaming), per-task base copy & the ruling for controllable lane speed (not yet built, `src-store/README.md:1470`) | `src-store/README.md:236,253,256,967,979-981,1469-1474` |

### Waiting on Sid — Pre-Launch Gates & Broader Open Calls `[Session proposal — awaiting Sid]`

- **Strictly due before Act #1:** **Rules-edition mark** (Path 2 #4 / `MATH-ARC.md:332-333`) + M1 d5 Lean proof **R3** (deploy adding kinds keeps old answers, `MATH-ARC.md:348,620`); Auth **`OPEN-FOR-SID A9`** (`:making-session` at first enter, `src-runtime/softland/runtime/sign_in.clj:142`) & **`B3a`** (plain SHA-256 email hash at setup/sign-in, `sign_in.clj:139,413`); **`OPEN-FOR-SID B8`** (`run end`/run lends); whether **3 machines / 3 copies / backups** (`src-store/README.md:819,1772-1775`) applies to Experiment 1. *(**R2** base-point proof waits for first judging setting in `:base`, `MATH-ARC.md:335-336,620`; **`MATH-ARC C4`/R7** lane parts defaults to one lane per audience, `:336-337`.)*
- **Due before 2nd person:** `S34`, `S50`, `S73`, `S74` on the built gate (`MATH-ARC.md:359-369`); Auth `OPEN-FOR-SID B1, B2, B3b` (`docs/deploy-readiness.md:120-126`).
- **Other open calls:** Core narrow vs. evaluator (`DECK D3` · `MATH-ARC C10` · `Two-waist Calls 1–2`); `Two-waist` (`proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md`) **Calls 4, 7, 10** (Call 4: A-rulings in core; Call 7: whether two-waist turns Packet B's 13 into base defaults; Call 10: watcher funding/rebuild); `DECK D2` (19 Nov gateway vs. signed acts, vault vs. hash, outbox); `DECK D5.1/D5.3` (grant vs. party for X138, charter vs. `:base`); `DECK D6` (CAS vs. siblings/glue, `Packet B: B12`/`OPEN-FOR-SID B6b`, hide lane stamp); remaining `Packet B` (`B2, B4, B5`/`MATH-ARC C7`, `B8–B11, B13` + **41** remaining in `choices.md`, since B1–B13 cover 16 of 57); `src/proposal/OPEN-FOR-SID.md` (`A3–A4, A6, A8, B4–B8, C1, C3` stored form, `C4–C5, C6` scope); 18 chat-only laws (`OVERVIEW.html`).

---

## 3. Verified State on Disk

### Lean Proofs (`proofs/`, Lean `v4.36.0` · **0 `sorry`**, **0 custom axioms**)

> **Scope warning:** Every file in `proofs/sketch-2026-12-13/` proves properties of its own small/toy model ONLY. **Nothing** in `sketch-2026-12-13/` is proved of `M1 d5` (21 act kinds) or `src-store`.

| Tree / File | Lines | Thms | Git | Verified Model Scope & Key Theorems |
|---|---:|---:|---|---|
| `Softland/*.lean` (8 files) | 2,923 | 63 | tracked | Abstract machine (`lake build` 64/64 jobs green): `Lanes.lanes_commute`, `reading_another_lane_breaks_order`, `Standing.circle_stands_nowhere`. |
| `Softland/M0/` (9 files) | 3,970 | 32 | tracked | Store-as-built gate model; agreed w/ real gate on 21M pairs; 42/76 M0-vs-Theory breaks (session run, "nothing here judges the store", `6-m0-against-the-theory.md:3-8` — incl. breaks resting on M0 omissions/docs). |
| `Softland/M1/` (14 files, excl. `Scratch.lean`) | 4,934 | 125 | tracked | Mended design d5 (21 kinds). **8/72 proved ∀ histories** (`Foundations.lean`: `recordGrows`, `everyActKept`, `namesOnlyEarlier`, `onlyWithStanding`, `pointsKeep`, `refusedChangesNothing`, `actsChangeOnlyTheirLayer`; `Design.lean`: `ownIsOnesOwn`), plus `deploy` (`d0`→`d1`) & 10 walks (`Runs.runs`). Other 64/72: **62 searched** (1 empty in 18 worlds, stands in 19th `numberDown`) + **2 by witness** (`CanBeMadeToDecideBy`, `DecidesAtThePoint`). |
| `sketch-2026-12-13/SoftlandCore.lean` | 2,328 | 138 | `689d6b11` | Unified 1-line 6-kind model (`root/lend/stop/voice/say/bringUp`): gate=reading, ratchet, naming, `stands`, `Wins`, guarded `square`, `gated_change`; **hand-written** 59-statement ledger (`:2215-2303`, `#eval`/`decide` tallies only: `14/12/1/3/29`). |
| `sketch-2026-12-13/Road.lean` | 1,230 | 86 | `95a166a0` | Self-contained 1-line Ground+Check copies + asks/pass-down/3 replies: `can_always_ask`, `passing_down_ends`, `pointing_never_widens`, `snap_back`. |
| `sketch-2026-12-13/Core.lean` | 927 | 57 | `689d6b11` | 1-line 4-kind model (`voice/issue/spend/bringUp`): `gate_is_reading`, `replay_gate`, `ratchet`, `content_names_never_rival`, `enough_can_end`, `snap_back`, `voucher_spent_at_most_once`. |
| `sketch-2026-12-13/GameRange.lean` | 765 | 35 | `95a166a0` | Copies Check/Core + adversarial `Wins` range: `any_narrowing_preserves_wins`, `enough_can_end_under_any_narrowing`. |
| `sketch-2026-12-13/Emergence.lean` | 440 | 26 | `689d6b11` | `keep_eval_stratified`, `fundamental_zero_cache_streaming`, `glue_comm`, `override_eq_glue_iff_compatible`, `promote_zero_authority` (`⟨rfl,rfl⟩`), `saddle_point_safety_and_liveness`. *Warn L214; `ForcesGoal`/`GameWmax` vacuous (`Check.noop_blocks`).* |
| `sketch-2026-12-13/Math.lean` | 437 | 35 | `689d6b11` | `Wmax_lawful`, `any_narrowing_is_lawful`, `keep_eval`, `S34`, `not_breaks_the_square`, `two_owners`, `even_equal_owners`, `odd_equal_owners`, `gated_change`, `retry_safe`. *(Warn L37.)* |
| `sketch-2026-12-13/Ground.lean` | 419 | 32 | `689d6b11` | 5-kind down-only `Stands`: `narrow`, `no_cut_above`, `fall`, `rooted`, `nothing_floats`, `whole`, `taint`, `any_two_fails_at_five`. |
| `sketch-2026-12-13/Algebra.lean` | 311 | 14 | `689d6b11` | Residuated monoid `LawAlg`: `parts`, `gate_is_grounds`, `two_laws`, `any_order`. |
| `sketch-2026-12-13/Check.lean` | 305 | 18 | `689d6b11` | `noop_blocks` (falsifies `ForcesGoal`), `Wins`/`rank_wins`, guarded `square`, `glue_assoc`. |
| `sketch-2026-12-13/Keepers.lean` | 218 | 15 | `689d6b11` | `least_restrictive_iff_splits`, `shared_count_has_none`, `state_is_what_remains`, `silence_is_not_kept`, `no_whole`/`chain_glues`. |
| `sketch-2026-12-13/SwapTable.lean` + `swap-table-ground.txt` | 251 + 53 | 0 | `689d6b11` | Runnable M1 `ground` depth-2 pair sweep (384 states, 1,510,626 pairs, 15/21 active kinds): 290 Rivals in 4 cells (`leave×leave`, `endMay×endMay`, `give×endMay`, `lend×endMay`), 195,482 arrival-order id artifacts. |
| `proofs/gemini/` | 164 files | — | untracked | ~10 MB excl. `.lake`/`.cpcache`; 4 unmerged overnight Lean trees + clean-room chain; unreconciled. |

*All 11 `.lean` files in `proofs/sketch-2026-12-13/` (7,631 lines, 456 theorem decls incl. verbatim copies across self-contained files) verified via `lake env lean` (exit 0, 0 `sorry`, 0 custom axioms). `Road.lean`, `GameRange.lean`, `SoftlandCore.lean` are on disk (newer than `MATH-ARC.md` and `PATH2-BUILD-SPEC.md` notes).*

### Codebase & Worktrees Real Status

| Area / Worktree | Real Status on Disk | Evidence / Findings |
|---|---|---|
| **`src-store`** (`main` `f12eebfb`, 9 Dec) | 6-part act; `:act-id` is `[lane uuid]` w/ **writer-chosen UUID** over wire (`src-runtime/softland/runtime/seam.clj:625-632`; door random UUID otherwise, `src-store/softland/store/door.clj:256`); **both gates live** (`src-store/softland/store/module.clj:83-84`). | **Gate-shown & Sid-ruled wrong:** Packet A `A3`/`A4`/`A5` takeovers. **Gate-shown, open:** **X44** (another makes your lane first, refusing your sign-in act; lane-id guessability unshown, `proofs/pages/findings/histories.md:104-115`). **Measured (8 Dec):** 1 act w/ 2,383 decimals of 10,000 zeros = **47 s check + 48 s weighing**; 1 65,533-zero strip = **0.89 s** (`README:2190-2194,2253-2255`). **Ran (model 10/6,000 & cluster), no `main` repro test:** live-push-after-end (`OPEN-FOR-SID A4`). **Read-in-code on `main`:** stranger fills someone's 32 permission slots; `OPEN-FOR-SID B7a` (act on wrong gate writes under same answer key). **Rama:** 14 open questions (`src-store/OPEN-QUESTIONS-rama.md`: 3 retired, 11 open — #14 fixed task count). |
| **`src-auth` & `src-runtime`** (`main` `1fa41485` / `a6fd0a0a`) | Auth reference proof green (238 checks, 13 Dec; holds `OPEN-FOR-SID B2`/`B3b` as session contracts). | **Hit at FIRST sign-in/setup:** `OPEN-FOR-SID A9` (`:making-session`, `src-runtime/softland/runtime/sign_in.clj:142`) & `B3a` (plain SHA-256 email hash, `sign_in.clj:139,413`). **Wait for browser client / 2nd person:** `OPEN-FOR-SID B1, B2, B3b` (`docs/deploy-readiness.md:120-126`). |
| **`fix/auth-and-deploy-readiness`** (`/mnt/data/projects/Softland-fix-auth-and-deploy-readiness`, `fcffdef8`) | Clean, **local only (not on `origin`)**, 2 commits ahead of `48d33ebc`, 1 behind `origin/main`. Adds `docs/deploy-readiness.md`, `softland-modules-jar`, `bin/land deploy` (`--tasks 4 --threads 2 --workers 1`), `bin/softland-node`. | In-process `try` ran; real cluster `setup`/`serve` not run; real sign-in needs Google client ID + HTTPS origin (`docs/deploy-readiness.md:82-88`). **Risk:** deploying it can create Act #1 on *today's* store before Path 2 lands. |
| **`fix/store-confirmed-bugs`** (`/mnt/data/projects/Softland-fix-store-confirmed-bugs`, `e2aec3b8`) | Clean, **local only (not on `origin`)**, 1 commit ahead of `48d33ebc`, 1 behind `origin/main` (25 files changed, unreviewed). | **4 mends** (`src-store/README.md` "Mends of 13 Dec 2026" — 3 session rules for Sid to turn): (1) `max-number-bits`+`stripped` BigDecimal fix, (2) author standing checked before `:replaces` staleness, (3) `holder-run-key` + `:lend-through-everyone-gives-nothing-more`, (4) wrong-gate stray (`other-gates-stray`, `B7a`). **Reported green** (not re-run here): all 9 store proofs, 4,126 pass / 0 fail incl. 22 new `mends-proof` checks. **Still open:** Clojure BigDecimal hash on map keys/sets (runs before store code) & permission-change check order. |

---

## 4. Parallel Build Queue (`proofs/PATH2-BUILD-SPEC.md §5`)

> **Governance:** Sid confirmed Path 2 on 13 Dec 2026. **Briefs B–G and both Step 0s are UNBLOCKED NOW** (new pure files, conformance harness, read-only audits; no stored shapes touched). **Calls #1–#9 remain open** until after Sid watches the video, so **A** (`#1–#4`) and **H** (`#4–#9`) remain blocked.

| Brief | Branch | Status | Exact File Ownership |
|---|---|---|---|
| **B** | `path2/stands` | **UNBLOCKED NOW** | New: `src-store/softland/store/gate/stands.clj`, `test-store/softland/store/stands_proof.clj` |
| **C** | `path2/voices` | **UNBLOCKED NOW** | New: `src-store/softland/store/gate/voices.clj`, `test-store/softland/store/voices_proof.clj` |
| **D** | `path2/line-editions` | **UNBLOCKED NOW** | New: `src-store/softland/store/record/judged.clj`, `gate/editions.clj`, `test-store/softland/store/editions_proof.clj` |
| **E** | `path2/read-cover-fence` | **UNBLOCKED NOW** | New: `src-store/softland/store/read_path/cover.clj`, `read_path/fence.clj`, `test-store/softland/store/cover_fence_proof.clj` |
| **F** | `path2/outbox` | **UNBLOCKED NOW** | New: `src-store/softland/store/outbox.clj`, `test-store/softland/store/outbox_proof.clj` |
| **G** | `path2/conformance` | **UNBLOCKED NOW** | `proofs/compare/**` (harness M0/gate → M1 → `Path2/Exe.lean` `core`; needs L1/L2) |
| **A (Step 0)** | read-only | **DONE** (15 Dec 2026) | Audit `:act-id`, digest, and `:version` gating in `act.clj` + `door/*` (changes nothing): [`audit-act-door.md`](src/proposal/waist1-machine-2026-12-15/audit-act-door.md) |
| **H (Step 0)** | read-only | **DONE** (15 Dec 2026) | `rama-pitfalls` inventory of `module/*` (both `streaming_gate` & `microbatch_gate` are live today, `src-store/softland/store/module.clj:83-84`); verdict `NEEDS-REVISION`: [`audit-module-rama.md`](src/proposal/waist1-machine-2026-12-15/audit-module-rama.md) |
| **A** | `path2/act-door` | **BLOCKED (Sid #1–#4)** | `src-store/softland/store/{act.clj,door.clj,door/*}` (10 src files: `act.clj`, `door.clj`, 8 in `door/`), `test-store/softland/store/{act,door}_proof.clj` |
| **H** | `path2/module` | **BLOCKED (Sid #4–#9 + `$$says` `:e` + A–F on `main`)** | `src-store/softland/store/{module.clj,module/*,gate/{chain,decision,first_act,stamp,walk}.clj,record/{in_memory,rows,tables}.clj,read_path.clj,read_path/{acts,answer,lanes,query,sources,words}.clj}` + READMEs + remaining `test-store/softland/store/` |

*Gaps to note: **A3/A4/A5 takeovers are fixed only in H** (`PATH2-BUILD-SPEC.md:257`), whereas `DECISIONS-DECK.html:944` marks A3/A5 refusals ready today. **`proofs/Softland/Path2/` Lean L1–L8 (`Shape.lean`..`pages/8-count-path2.md`) have no owner / not started**, though G & H depend on L1–L2. Cluster lock exists: `src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.*

---

## 5. Primary Reading & Video Links

- **3 Primary Docs:**
  1. [`proofs/MATH-ARC.md`](proofs/MATH-ARC.md) — 9–13 Dec arc, T1–T15, Tier 1/2/3 triage, 59-statement audit, swap table *(predates `Road`/`GameRange`/`SoftlandCore`)*.
  2. [`proofs/PATH2-BUILD-SPEC.md`](proofs/PATH2-BUILD-SPEC.md) — Record shape, Rama 1.6.0 topology, 21 traps, Path 2 Lean L1–L8, 9 Sid calls, Briefs A–H.
  3. [`proofs/DECISIONS-DECK.html`](proofs/DECISIONS-DECK.html) — Provenance-badged interactive deck for Decisions 1–6 *(beside [`proofs/OVERVIEW.html`](proofs/OVERVIEW.html), [`proofs/pages/packets/B.md`](proofs/pages/packets/B.md), [`src/proposal/OPEN-FOR-SID.md`](src/proposal/OPEN-FOR-SID.md), [`proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md`](proofs/gemini/swarm-304934cf/00-WAIST-1-AND-WAIST-2.md))*.
- **Rendered Decision Videos (`/mnt/data/projects/dg-demo-videos/output/motion/softland-decisions/`):**
  - Narrated Gemini cut (1080p, 6:36.25, AAC): `narrated/softland-decisions-gemini.mp4` (333 MB) · `narrated/softland-decisions-gemini-share.mp4` (76 MB)
  - Narrated full cut (1080p, 6:48.55, AAC): `narrated/softland-decisions-full.mp4` (341 MB) · `narrated/softland-decisions-full-share.mp4` (77 MB)
  - Narrated Part 1 (1080p, 67.3s, AAC): `narrated/softland-decisions-part1.mp4` (61 MB) · `narrated/softland-decisions-part1-share.mp4` (19 MB)
  - Silent renders: `softland-decisions-1080p.mp4` (323 MB, 6:36.25) · `softland-decisions-2160p.mp4` (94 MB, 67.3s) · `softland-decisions-preview.mp4` (16 MB, 67.3s) · `beats.md`

---

## 6. Git / Push Queue *(Sid pushes & merges)*

- **`main` vs `origin/main`:** `origin/main` is at `95a166a0`. Local `main` is ahead with commit `689d6b11` (the 17 Opus-verified files: `NOW.md`, `CLAUDE.md`, `proofs/.gitignore`, `proofs/{MATH-ARC,PATH2-BUILD-SPEC}.md`, `proofs/{OVERVIEW,DECISIONS-DECK}.html`, `proofs/sketch-2026-12-13/*`) plus this Path 2 confirmation update — ready for Sid to `git push` when desired.
- **`proofs/.gitignore` (committed in `689d6b11`):** unanchored `.lake` + `.cpcache` (covers symlinks too; ignores all 531 MB across 10 dirs, leaving 164 files / ~10 MB in `proofs/gemini/`).
- **Still untracked on `main` (193 files — NEVER `git add -A` or `git add proofs/`; needs Sid word before commit/delete):** `proofs/Softland/M1/Scratch.lean` (5L); `proofs/{sid.md,sid-math-meta.md,third-run-for-sid.md}`; `proofs/softland-decisions/` (280 KB, 25 files); `proofs/gemini/` (164 files, ~10 MB).
- **Branches/worktrees (Sid pushes & merges):** `fix/auth-and-deploy-readiness` (`fcffdef8`, **not on `origin`** — waits on Sid's go; reconcile `--tasks 4` vs. #8 and avoid unintended Act #1 on today's store); `fix/store-confirmed-bugs` (`e2aec3b8`, clean, **not on `origin`**, 1 behind `origin/main` — unreviewed, 3 session rules for Sid to turn; reconcile w/ Briefs A/H before merge).
