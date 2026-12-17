# The road to the first kept act

Written 15 December 2026, updated as each sitting and run landed. Every
line is a session's but for Sid's words, which are quoted. **Read the
newest dated section first — it supersedes the older sections below.**

## 18 December: all four reviews done, final parallel wave before act 1

`R5/ACT-1-CUT.md` is the canonical live checklist for Act 1. Everything
below summarizes where the road stands as of 18 December 2026:

- **Completed (16–18 December):**
  - **Brief A + door (`path2/act-door`):** `A2a`, `A2b`, `RA2`, `A2c` done and merged onto `path2/store`.
  - **Store (`path2/module` at `03a31dad`):** `H1`–`H3`, `H4a`, `H4m` done; reviewed by `RH1`, `RH2`, `RH3`, `RH4a` (`RH4a`: 0 before Act 1); all 11 pure proofs, `step-conform` (3 modes), and all 4 cluster proofs passed locally (`/mnt/data/projects/research/softland/path2-module/h4m-check/`). Only 1 act per door ceiling on a real node remains (inside `D2`).
  - **Callers (`path2/callers` at `1636ff6f`):** `C1`, `C1b`, `C2a`, `C2b` done (Sentences 1–7 passed, Auth IPC 200 histories + all 9 harness modes passed, 7/10 runtime proofs moved & passed, 2 moved for `D2`, 1 waiting after Act 1); reviewed by `RC1`, `RC1b`, `RC2a` (4.5 items left after `C2b`).
  - **Deploy (`path2/deploy` at `0ad2aef9`):** `D1`, `RD1`, `D1m` done (all 6 `RD1` items red → green, bare `ubuntu:24.04` cold walk at `nofile=65536`, 2.4 GiB 160×16 MiB copy/restore).
  - **Outer-boundary attack (`ROB`, Claude Fable 5.2):** done — **all 4 reviews before Act 1 are finished.** Sign-in, cookies, CSRF, Origin, CSWSH, and JWT all held; 5 small DoS fixes go to `C2m`, deploy-perimeter checks go to `D2`.
  - **Sid's decisions locked (17 Dec):** B8 (`run end` ends run lends), 1 node + daily off-machine backups, Day-1 root-only/USB Ed25519 key + offline spare → WebAuthn Passkeys after Act 1, Act-1 cut five tests (`R5/ACT-1-CUT.md`), 1,024-byte UTF-8 keyword ceiling (`yes`), agent `lane new` after Act 1.
- **Final parallel wave before Act 1 (prompts on disk in `run-5/`, zero reviews after):**
  1. **`launch C2m`** (`R5/C2m-callers-mend-act-1.md`, `path2/callers`, unblocked now): mends the 4.5 `RC2a` + 5 `ROB` code items in one pass.
  2. **`launch D2`** (`R5/D2-rehearsal-full.md`, `path2/deploy`, after Sid merges `path2/module` + `path2/callers` into `path2/deploy`): full Store + Auth + Runtime bare-Ubuntu rehearsal, Auth overrides & backup, RocksDB/swap/RAM sizing for Sid's VM pick, `H4m` ceiling acts, `C2b` live kill proofs, and `ROB`'s firewall/proxy runbook.
- **Then → Act 1:** Sid merges `C2m`, picks/rents the VM sized by `D2`, follows `R5/deploy-steps.md` → **first kept act**.
- **After Act 1 (parked cleanly in `R5/ACT-1-CUT.md` & `R5/later.md`, none blocks Act 1):**
  - Early: WebAuthn Passkeys (retire Day-1 keyfile), act readback (`raised` / `:based-on`), shift back to building Softland's medium/UI on the live store.
  - Before 2nd person (or public part / un-firewalling): rules edition 2 + index rebuild (`RH2`/`RH3`/`RH4a`), callers/deploy polish (pacing, `RD1 #6`, `make_lane_proof`, agent `lane new`), Lean core edition 5 (`run-5/next-edition.md`) + fusion proof, scale to 3 nodes/3 copies.

## 16 December: sitting 3 answered, and the road now *(historical — see 18 December above)*

Every line of this section is a session's but for his words, which are
in `run-5/sitting-3-answers.md`. It stands where the sections below
differ from it.

**What he answered.** The base's first owner sends its first acts
herself, at deploy (road (b)). 32 tasks. The readers' copy of the base
is built later. Yes to brief H's design, with `run-5/H-design-note.md`.
The writer of bytes an agent uploads is the person whose agent it is.
Seven lines were put to him with no pick, and he let each stand: the
lend rule comes out; `:based-on` holds pairs of an id and a whole number;
the code's ceilings are set for about 100 ms a thing; an act's own items
are named by their place inside what a voice agrees to; a lane's size
numbers come later; a closed lane takes any voice; and his option b on
giving to everyone stands. `proofs/LAWS.md` is at its sixth pass.

**What holds act 1.** `run-5/faults-before-act-1.md`: seven rows, each a
sentence of brief H or a change of A2's second part. Everything else of
run 4's faults stands before the second person.

**What is later, and when.** `run-5/later.md`: each line with what it
waits on and when it is due. None is on the road below.

**What to start.** Each is started by `run-5/launch <name>`; `--print`
after it shows the command and starts nothing.

| What | Prompt | Start | Waits on |
|---|---|---|---|
| A2b: the act and its door, part 2 | [A2](../run-5/A2-act-door-changes.md) | `launch A2b` (opus, xhigh) | `run-5/sitting-3-answers.md` on `main` |
| RA2: A2's diff read by another model, before his merges | [RA2](../run-5/RA2-read-act-door-diff.md) | `launch RA2 --wait` (fable, xhigh) | A2's second part done. Its page, `run-5/A2-read.md`, gives a verdict (merge; merge after named changes; do not merge) and A2's numbers as measured again |
| M1, then M2: the core's fourth edition | [M](../run-5/M-edition-4.md) | `launch M1`, then `launch M2 --wait` (opus, high) | M1: nothing. M2: M1's freeze. **Ran 16 Dec, frozen at `28c5f962`; the machine's line and the harness's do not hold (92 proved, 12 false, 21 stuck of 125; sentences 8 and 9 fail); page for Sid: [`run-5/M-MORNING.md`](../run-5/M-MORNING.md)** |
| H1, H2, H3: brief H built | [S](../run-5/S-brief-H.md) | `launch H1`, then `launch H2 --wait`, `launch H3 --wait` | H1: A2's second part, and his merges onto `path2/store`. Each next part: the part before |
| C1, then C2: the callers | [C](../run-5/C-callers.md) | `launch C1`, then `launch C2 --wait` (opus, xhigh) | C1: A2's second part, and his merges onto `path2/store`. C2: C1 and H2 |

**His merges** go onto one branch for the store, `path2/store`, made from
`main` (his word after the table of answers): `fix/auth-before-first-act`,
`fix/store-confirmed-bugs`, `path2/act-door` once A2's second part is
done and read (`run-5/A2-read.md`), and builds B to G (`path2/stands`, `path2/voices`,
`path2/line-editions`, `path2/read-cover-fence`, `path2/allowed-intents`,
`path2/conformance`). `main` stays as it is until the last merge before
the deploy. The launcher starts H1 and C1 only when each of the nine is
an ancestor of `path2/store`. The core's fourth edition runs with a
workflow of up to 60 agents, on his word.

Not ready, each a draft under `run-5/drafts/`: `L` (the second list of
fields, designed; it can start after A2's second part), `D` (the deploy
rehearsed; after H and the callers report), `W` (the fusion and the
rest of the red team; before the second person).

## 16 December: the gate cut in two

Every line of this section is a session's but for his words. It stands
where the rest of the page differs from it; the drawing below is as it
stood on the evening of 15 December.

**His words** (16 December, to a session's proposal put to him in chat):
"ok and can't both be done parallely?? so i accept your proposal lets go".

**What he was shown.** What stands before act 1 is what cannot be mended
after it. What a later rules edition or a rebuild can mend stands before
the second person.

```
   CANNOT BE MENDED AFTER ACT 1            CAN BE MENDED AFTER ACT 1
   ─────────────────────────────           ───────────────────────────────────
   the act's form, ids, digests            the judge's rules (the statements)
   the base's first acts                   the tables (rebuilt from the depots)
   the door's ceilings                     the read path
   the number of tasks                     the fusion proof

   = BEFORE ACT 1                          = BEFORE THE SECOND PERSON
```

He was also shown what it costs: an act wrongly taken under the first
rules edition stays taken, and until a second person arrives those acts
are only his; the faults that one person reaches and that wrongly take an
act are still mended before act 1; and the cut rests on law 6 (every
shipped edition stays runnable), which `run-4/H-design.md` says is held by
a check and not by a proof.

**What this changes on the drawing** (a session's reading of his yes):

- Gate 2's machine line ("no statement proved false of the core"), the
  fusion and most of the final red team stand before the second person
  (he was shown "most of the red team"). The machine's track (the core's
  fourth edition) runs beside the store's and holds nothing on act 1's
  road.
- What of the red team stays before act 1 (a session's line, his to
  turn): each part of brief H's build is read by a fresh session of
  another model; and what lets someone other than him send an act is
  attacked from the frame in, the sign-in, the door and its ceilings.
  The cut rests on the acts before a second person being only his, and
  a ceiling cannot be lowered after act 1.
- Gate 2's forms line stays before act 1: that the stored act keeps
  every field the judge reads is what lets a later edition mend the
  judge.
- The question open since run 3, whether a fault found after the freeze
  holds act 1: only if one person and her agents reach it and it wrongly
  takes an act or touches a stored form. Which of run 4's rows meet that
  is not yet listed.

**The road to act 1 now.**

1. [DONE, 16 December] Sitting 3, on the stored form: the review's questions
   (`run-4/night/act-door-review.md`, "What comes to Sid"), the base's
   first owner (`run-4/shapes.md`, F1), H's design with the number of
   tasks and the readers' copy (`run-4/H-design.md`), the lend rule of
   `fix/store-confirmed-bugs`, a voice in a closed lane (law 20: the
   review says take it, ledger row K341 says refuse it), and K318 (whose
   bytes an agent's upload on a lend erases; the core's fourth edition
   waits on it and on the first owner).
2. [DONE, 16 December] His answers written down: `run-5/sitting-3-answers.md`, the laws'
   sixth pass, `run-4/shapes.md`, and a dated note on H's design.
3. The review's changes to the act and its door (`run-5/A2`, in two
   parts) and build C's two checks (`run-5/V`). A2's first part and V
   wait on nothing.
4. [YOU] The merges: `fix/auth-before-first-act`,
   `fix/store-confirmed-bugs`, builds B to F, and A.
5. Run 5: brief H built (`run-4/builds/H.md`), and the callers (the
   runtime, the wire, the command line and Auth brought to the new act).
   Their prompts: `run-5/S-brief-H.md` and `run-5/C-callers.md`.
6. The store against the machine through the module's own step, and a
   second run of the gates giving the same tables (both are sentences of
   brief H).
7. The deploy, rehearsed on a cluster that is thrown away; then [YOU]
   the deploy, and act 1.

**What ran since the drawing.**

- The store track's four sessions (15 December): `run-4/shapes.md`,
  `run-4/review-fix-branches.md`, brief A built on `path2/act-door`,
  `run-4/H-design.md` with its probes and `run-4/builds/H-tasks.md`.
- The night of 16 December, `run-4/night/`: a review of brief A's build
  (ready after eight named changes; six questions for him); the sign-in
  in the harness's whole step (sentence 8 passes; one history of
  sentence 9 is left, build C's); the number of tasks on two nodes with
  two copies (32 stands; the deploy must set
  `worker.max.direct.memory.size`).

**His three answers** (15 December, to three questions a session put to
him with the road drawn in two tracks): "1. yes 2. hold 2nd person 3. yes
workflow up to 60 agents", and "I agree with what you proposed so we can
and should reflect this by updating in written in roadmap and elsewhere".

1. Gate 2 is the line before act 1 is kept. It was drawn as the line
   before the store is built. The store is now built beside the machine's
   mend, not after it.
2. The breaker's number (the share of statements a breaker finds weak)
   holds the second person, not act 1.
3. Run 4's statements run as a workflow of up to 60 agents.

**Why two tracks.** Runs 2 and 3 each moved the store's build one run
later, and in the store that runs nothing has changed since 9 December.

- What cannot be undone at act 1 is the act's form, its ids, digest,
  signature and stamps, and the number of tasks. He has answered every one
  but the number of tasks, which brief H measures.
- The tables can change: a second run of the gates over the depots gives
  the same tables (law 4).
- The judge's rules keep moving, but they sit in pure functions, and the
  harness holds those against each edition of the machine.
- Brief H has long work that waits on no proof: the Rama audit's verdict,
  the open questions about Rama, the measurement of the number of tasks.

**What changed against the page as it stood before run 3.**

- Run 3 was drawn as "mend to green". The build is green and the core is
  not: 39 of the laws' 120 statements are proved false of the frozen core,
  8 are stuck, and 34 faults of the core are listed.
- So the machine needs a third edition, which is run 4.
- His two decisions of run 3 are answered and `LAWS.md` is at its fifth
  pass.
- The fusion has been read by a second session. The fusion proper holds,
  and nine of its 24 main theorems say less than they claim. It does not
  build on the frozen core, and it is not proved again on each edition: it
  is proved once, on the edition the store is built from.

**Where run 3's closing summary differs from the run's files.**

- It says E's 563 and F's 80 differences wait on a question of his. The
  ledger says neither is his and neither needs to wait. Which row a read
  shows as newest is a read's default, the line's order, and the harness is
  to compare a cell's rows as a set (K226, K254). What a limit counts is a
  lane's, as data, with the default "items started" (K218, K228, K258).
  Both are mends that run 3 did not make; run 4's stage 5 makes them.
- It says gate 2 holds in three of four parts. That is the opener's gate,
  in which a part holds once every failure is listed and counted. One name
  was on two gates.

```
============================================================================================
  SOFTLAND WAIST-1 ROADMAP   (16 December, after RUN 4, the cut and SITTING 3)
  [DONE] finished  [RED] ran, and its answer is "not yet"  [YOU] yours  [NEXT] not started
============================================================================================

╔══════════════════════════════════════════════════════════════════════════════════════════╗
║ RUN 1  >>  DONE                                                                          ║
╠══════════════════════════════════════════════════════════════════════════════════════════╣
║ [DONE] 57 statements proved, on the laws BEFORE the third pass; two read-only audits     ║
║ [DONE] AUTH A9, B3a: branch fix/auth-before-first-act, not merged, not run again since   ║
╚══════════════════════════════════════════════════════════════════════════════════════════╝
                                             |
                                             v
+------------------------------------------------------------------------------------------+
| [DONE] SITTING #1: fifteen answers (commit a1bb6a51). The five laws and five lines that  |
|        said more or less than you were asked were taken up in sitting 2 (Q2 to Q4, Q8).  |
+------------------------------------------------------------------------------------------+
                                             |
                                             v
╔══════════════════════════════════════════════════════════════════════════════════════════╗
║ RUN 2  >>  RAN TO ITS END (7 h 48 min). The Lean was green; the checks came back red.    ║
╠══════════════════════════════════════════════════════════════════════════════════════════╣
║ [DONE] Core.lean on LAWS v3, 75 statements proved; GATE 1: 99 more, 93 proved, 6 FALSE   ║
║ [RED]  The machine broke laws 19, 23, 43/44; neon broke 95 of 138 statements             ║
║ [DONE] Five pure Clojure pieces of the store, B to F, each on its own branch             ║
║ [RED]  Harness G: RED on 7 of 10. The pieces and the machine did not agree.              ║
║ [DONE] Carbon: fusion + replay proved, green, read by nobody but carbon                  ║
╚══════════════════════════════════════════════════════════════════════════════════════════╝
                                             |
                                             v
+------------------------------------------------------------------------------------------+
| [DONE] SITTING #2: 248 points in one ledger; fifteen questions answered. An act names    |
|        what it stands on (law 59). LAWS.md at its fourth pass: laws 59 and 60 added.     |
+------------------------------------------------------------------------------------------+
                                             |
                                             v
╔══════════════════════════════════════════════════════════════════════════════════════════╗
║ RUN 3  >>  RAN TO ITS END (13:52 to 16:49). The build is green; the core is not.         ║
╠══════════════════════════════════════════════════════════════════════════════════════════╣
║ [DONE] Core, edition 2: FROZEN at d7a609cc. All 69 guards pass.                          ║
║ [DONE] Statements, 13 sections: broken by fable (49%), then neon (68%), mended, proved   ║
║ [RED]  The laws' statements, 120: 73 proved, 39 PROVED FALSE of the core, 8 stuck.       ║
║        The older statements, 75: 64 proved, 11 stuck or false (75 held in run 2).        ║
║ [RED]  34 faults of the core are listed. No breaker has read the statements since neon.  ║
║ [DONE] Builds B, C, D: 0 differences from the machine.                                   ║
║ [RED]  E: 563 differ. F: 80 differ. The ledger gives each a default; neither was made.   ║
║ [RED]  The whole step: 12 of the 222 pair histories differ, 375 of 906 generated.        ║
║ [DONE] Fusion read by a second session: the fusion proper holds; 9 of 24 theorems broken ║
║ [RED]  lake build Fusion on edition 2: 65 errors. It stays proved of run 2's core only.  ║
╚══════════════════════════════════════════════════════════════════════════════════════════╝
                                             |
                                             v
+------------------------------------------------------------------------------------------+
| [DONE] YOUR TWO DECISIONS OF RUN 3 (replies-after-run-3.md); LAWS.md at its fifth pass   |
|    K253  An agent's id is one 16-byte hash of its person and her pick. One person per    |
|          agent by construction; a second person's claim is refused.                      |
|    K283  An item's id is one opaque 16-byte hash of the act's id and its index. The      |
|          refusals for "not yours" and "not found" read the same.                         |
| [DONE] YOUR THREE ANSWERS ON THE ROAD                                                    |
|    1  Gate 2 is the line before act 1 is KEPT. The store is built beside the machine.    |
|    2  The breaker's number holds the SECOND PERSON, not act 1.                           |
|    3  Run 4's statements run as a workflow, up to 60 agents.                             |
+------------------------------------------------------------------------------------------+
                    |                                              |
                    v                                              v
+------------------------------------------------------------------------------------------+
| [DONE] RUN 4: the core's edition 3, FROZEN af839ec6. Statements, 121: 95 proved,         |
|        10 PROVED FALSE, 16 stuck. Harness: B to E and the act door pass; F on its table. |
| [DONE] THE STORE'S FOUR SESSIONS (15 Dec) and THE NIGHT'S THREE (16 Dec): the stored     |
|        forms, brief A built and reviewed, brief H designed, 32 tasks on two nodes        |
| [DONE] THE GATE CUT IN TWO (16 Dec): what cannot be mended after act 1 stands before     |
|        it; what a later rules edition or a rebuild can mend, before the second person    |
| [DONE] SITTING #3 (16 Dec): road (b) for the base's first owner; 32 tasks; yes to H's    |
|        design; seven lines; LAWS.md at its sixth pass                                    |
+------------------------------------------------------------------------------------------+
                    |                                              |
                    v                                              v
╔══════════════════════════════════════════╗  ╔════════════════════════════════════════════╗
║ BESIDE: holds nothing on act 1's road    ║  ║ THE ROAD TO ACT 1                          ║
╠══════════════════════════════════════════╣  ╠════════════════════════════════════════════╣
║ [DONE] M1, M2: the core's edition 4      ║  ║ [DONE] A2a: three changes to the door      ║
║        run-5/M-MORNING.md: gate 2 not met║  ║ [DONE] V: build C's two checks             ║
║ [NEXT] L: the second list of fields,     ║  ║ [NEXT] A2b: the act and its door, part 2,  ║
║        designed (run-5/later.md)         ║  ║        from your answers                   ║
║ [NEXT] W: the fusion proved on the       ║  ║ [YOU]  the merges onto path2/store: the    ║
║        edition the store is built from;  ║  ║        two fix branches, builds A to G     ║
║        the rest of the red team          ║  ║ [NEXT] H1 -> H2 -> H3    beside            ║
║                                          ║  ║        C1 -> (after H2) C2                 ║
║                                          ║  ║ [NEXT] each part of H read by another      ║
║                                          ║  ║        model; what lets someone else send  ║
║                                          ║  ║        an act attacked from the frame in   ║
║                                          ║  ║ [NEXT] D: the deploy rehearsed, and        ║
║                                          ║  ║        thrown away                         ║
║                                          ║  ║ [YOU]  B8, backups, the last merge, the    ║
║                                          ║  ║        key, push, deploy                   ║
╚══════════════════════════════════════════╝  ╚════════════════════════════════════════════╝
                    |                                              |
                    v                                              v
=== BEFORE THE SECOND PERSON ================   === BEFORE ACT 1 ============================
   machine   no statement proved false          forms     the stored act keeps every field
   fusion    proved on the built edition                  the judge reads  (run-5/A2, part 2)
   breaker   weak at the last round: under 20%  faults    the seven rows of
   later     every line of run-5/later.md                 run-5/faults-before-act-1.md
   and       S34, S50, S73, S74 on the built    harness   the module's own step against the
             gate; auth B1, B2, B3b                       machine; a second run, same tables
                                                           |
                                                           v
                                                         ACT 1
```

**What to start, and how.** Each session has a launcher, which starts it
with settings for it alone and sends its first line; `--print` shows the
command and starts nothing. The settings refuse a question nobody answers
(`denyInsteadOfPrompting`) and add the folders the session works in: run 3
lost about 40 minutes to one approval that nobody saw. Run 4, S1, S3 and
S4 wait on nothing and can run at once. Paths are from this folder's
parent.

| What | Prompt | Start | Waits on |
|---|---|---|---|
| Run 4: the core's third edition | [run-4/OPENER.md](../run-4/OPENER.md) | `run-4/launch` (opus, high) | nothing |
| S1: the stored forms, brief A again | [S1](../run-4/track-s/S1-shapes-and-brief-A.md) | `run-4/track-s/launch S1` (opus, high) | nothing |
| S2: brief A built | [S2](../run-4/track-s/S2-build-A.md) | `run-4/track-s/launch S2 --wait` (opus, xhigh; makes its worktree) | S1 and S4: with `--wait` it can be started now, and waits in its terminal, with no session open, until their pages are on `main` |
| S3: brief H's design, probes, number of tasks | [S3](../run-4/track-s/S3-brief-H-design.md) | `run-4/track-s/launch S3` (fable, xhigh; makes its worktree) | nothing |
| S4: two branches reviewed | [S4](../run-4/track-s/S4-review-fix-branches.md) | `run-4/track-s/launch S4` (opus, xhigh) | nothing |

The launchers were run only with `--print`; no session has been started
with one. Run 4's first step checks its own launch and stops if it is
wrong.

**What each next step is.**

- **Run 4 ran to its end on 15 December (19:07 to 23:48); its page is
  [run-4/MORNING.md](../run-4/MORNING.md).** Edition 3 is frozen at
  `af839ec6`; gate 2 is not met (the machine: 95 of 121 statements proved,
  10 false, 16 stuck; the harness: F fails on its table alone, K217); the
  forms line is a list for his yes. Next on the machine's track are
  `run-4/next-edition.md` (27 lines) and the stuck statements. As the run
  was written:
  **Run 4** mends the core by cause, reads it before the freeze, proves
  the statements through one definition of a reached state and one set of
  lemmas on the judge, and counts the breaks in two kinds. Its opener holds
  what run 3's costs asked for. Its generated cases gain agents, draft
  lanes and narrowings, and its last stage holds every field the frozen
  core reads of an act against the act form of S1's page (gate 2's forms
  line).
- **S1 and S4, then S2.** Brief A builds on `fix/store-confirmed-bugs`,
  which changes four of A's files and is not merged; `main` has no commit
  under the store since that branch left it. S4 reviews that branch, so S2
  waits for its verdict: a break in a file A changes is fixed, on his word,
  before A builds on it.
- **S3** does brief H's steps 0 and 1 and writes brief H again. Its build
  is run 5.
- **S4** breaks the two branches that stand before act 1, so that he can
  merge or turn each.
- **Run 5** has no prompt. It starts when he has approved H's design, A to
  F are on `main` and the third edition is frozen. It does not wait on
  gate 2.

**Open, and his.**

- A fault of the core that a breaker finds after the freeze: does it hold
  act 1? By gate 2's first line it does, since its statement is then
  proved false. Run 4's page ([MORNING.md](../run-4/MORNING.md), section 4)
  lists each such fault with whether one person and her agents can reach
  it, for him to say. Also his, from run 4: K318 (whose bytes an agent's
  upload on a lend erases).
- The three session rules of `fix/store-confirmed-bugs`. S4 brings them.
- The number of tasks. S3 brings it.

**One change from the drawing he agreed to.** There gate 2 stood above
run 5. Here it stands below it, before the pre-launch: it is the line
before act 1 is kept (his answer 1), and run 5 builds the store, which no
longer waits on the gate.

**Changed after a review of the prompts** (15 December, on his word,
before any was started). Each store-track session starts from a launcher
with settings for it alone. Commits on `main` name their paths in the
commit itself. S2 waits on S4's verdict as well as on S1. Run 4's
generated cases gain agents, draft lanes and narrowings, and its last
stage holds the core's act fields against S1's act form. S3 holds law 6 at
the seam. Run 4's pilot is one step of one section, and its workflow's
agents are counted before it starts.

**Where the counts are from** (all in this folder but the last two).

- [gate-2.md](gate-2.md), [lawscheck-report.md](lawscheck-report.md),
  [older-report.md](older-report.md): the build and the statements.
- [harness.md](harness.md): the builds against the machine.
- [ledger.md](ledger.md), "Run 3's rows", and rows K218, K226 and K228: the
  marks.
- [next-edition.md](next-edition.md): the 37 lines of changes.
- [check-fusion.md](check-fusion.md), [fusion-mend.md](fusion-mend.md): the
  fusion.
- [costs.md](costs.md), `costs-agy.txt`: the costs and Gemini's week.
- [replies-after-run-3.md](replies-after-run-3.md): his replies.
- `proofs/LAWS.md`, "The fifth pass"; the pages before this one are in git
  (`9a586257`, `e6f4d5fa`).
