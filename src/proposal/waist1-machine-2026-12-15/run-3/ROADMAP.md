# The road to the first kept act, as it stands after run 2

Written 15 December 2026 by the main session of run 2, at Sid's word. He
pasted a road map drawn before run 2 had returned and asked for it to be
made true. Every line is a session's.

**What was wrong in the one he pasted.**

- It marked the laws as "verified line by line" against his words. They were
  checked, and five failed.
- It marked gate 1 "done" with "statements + pairs + proofs". 93 of 99 are
  proved, 6 are false, and the check by neon reports most of the sentences
  too weak.
- It marked the five builds "all proofs green" and the harness "done". Each
  build passes its own sentences; the harness that compares them with the
  Lean is red. Build F is no longer the outbox.
- It gave the second sitting ten to fifteen minutes. About 120 points wait
  for him in twelve files.
- It went from the sitting straight to briefs A and H. Between them stands a
  mend: of the core, of the statements, of the builds. That mend is run 3
  now, and A and H are run 4.

```
============================================================================================
  SOFTLAND WAIST-1 ROADMAP   (as it stands on 15 December, after RUN 2)
  [DONE] finished   [RED] ran, and its answer is "not yet"   [YOU] yours   [NEXT] not started
============================================================================================

╔══════════════════════════════════════════════════════════════════════════════════════════╗
║ RUN 1  >>  DONE                                                                          ║
╠══════════════════════════════════════════════════════════════════════════════════════════╣
║ [2] LEAN TRACK A + 3 HOLE MENDS            [3] READ-ONLY AUDITS                          ║
║   [DONE] 57 statements proved, on the        [DONE] audit-act-door.md                    ║
║          laws BEFORE the third pass          [DONE] audit-module-rama.md                 ║
║          (now 75, on the laws after it)                                                  ║
║ [4] AUTH A9, B3a (side track)                                                            ║
║   [DONE] branch fix/auth-before-first-act: not merged, not run again in run 2            ║
╚══════════════════════════════════════════════════════════════════════════════════════════╝
                                             |
                                             v
+------------------------------------------------------------------------------------------+
| [DONE] SITTING #1: fifteen answers given (commit a1bb6a51)                               |
| [RED]  Not all of them are locked. Held against the record of what was put to you,       |
|        laws 21, 52, 55, 57 and 58 and five lines of sections K and L say more or less    |
|        than you were asked. LAWS.md is unchanged until you turn or keep each.            |
+------------------------------------------------------------------------------------------+
                                             |
                                             v
╔══════════════════════════════════════════════════════════════════════════════════════════╗
║ RUN 2  >>  RAN TO ITS END (7 h 48 min). The Lean is green; the checks came back red.     ║
╠══════════════════════════════════════════════════════════════════════════════════════════╣
║ [DONE] [5] check-laws-v3.md: the laws held against your words. Result: 5 laws FAIL       ║
║ [DONE]     MACHINE.md + "In symbols"; Core.lean on LAWS v3; 75 statements, all proved    ║
║ [DONE] [6] Build spec reconciled; briefs A-H written again; shapes.md                    ║
║            (11 stored forms are OPEN, 2 of them one-way doors)                           ║
║                                                                                          ║
║   LEAN                                        STORE (5 pure Clojure pieces, 5 branches)  ║
║ [DONE] GATE 1: 99 statements, one or          [DONE] B stands      C voices              ║
║        more for each law                             D line + editions                   ║
║ [DONE] Proofs: 93 proved, 6 FALSE, 0 stuck           E cover + fence                     ║
║ [RED]  The machine breaks laws 19, 23,               F allowed + intents                 ║
║        43/44 and leaks across a part                 (F is no longer "outbox")           ║
║ [RED]  Neon: 95 of 138 statements broken      Each passes its OWN sentences only.        ║
║        (too weak, empty, off their law)       None is merged.                            ║
║ [DONE] Carbon: fusion + replay proved,                                                   ║
║        16,322 lines, green.                                                              ║
║        READ BY NOBODY but carbon.                                                        ║
║                                                                                          ║
║ [RED]  [9] Harness G: built, and it catches differences. It is RED on 7 of 10:           ║
║            the five pieces and the Lean machine do not agree yet.                        ║
║ [DONE] MORNING.md: 540 lines. It is not a ten-minute read.                               ║
╚══════════════════════════════════════════════════════════════════════════════════════════╝
                                             |
                                             v
+------------------------------------------------------------------------------------------+
| [NEXT] SITTING PACKET (one session, about 30 min; prompt: run-3/sitting-packet.md)       |
|        Every "for Sid" list of run 2 (about 120 points in 12 files) becomes one page:    |
|        each question once, in the order to take them. Faults go to the mend, not to you. |
|                                                                                          |
| [YOU]  SITTING #2  <<< YOU ARE HERE. A real sitting, not coffee.                         |
|    1. The 5 laws that failed: turn or keep each                                          |
|    2. P18: what an act stands on          (blocks the core and builds B and C)           |
|    3. P15 keys, P16 the timer's margin, P17 a release across lanes                       |
|    4. Where two laws clash   (36/56/57/32;  52 against 22/56;  55 against 57;  3/45)     |
|    5. Stored shapes: 11 open forms. One-way: the bytes of an act id, the task count      |
+------------------------------------------------------------------------------------------+
                                             |
                                             v
╔══════════════════════════════════════════════════════════════════════════════════════════╗
║ RUN 3  >>  MEND TO GREEN  (unattended; prompt: run-3/OPENER.md)                          ║
╠══════════════════════════════════════════════════════════════════════════════════════════╣
║ [NEXT] [10] Core, edition 2: the four broken laws, neon's checked holes, your answers.   ║
║             A red pair first, then the mend. Then FROZEN: one commit.                    ║
║ [NEXT] [11] Statements, section by section: mend -> break -> mend -> prove.              ║
║             Break BEFORE prove: opus breaks each section, neon-xhigh once at the end.    ║
║ [NEXT] [12] Builds B-F mended against the harness, which each builder runs itself        ║
║ [NEXT] [13] Fusion read by a second session; proved again only if little broke.          ║
║             NO CARBON: Gemini's week is at 8% until 17 Dec, 15:01 IST.                   ║
╚══════════════════════════════════════════════════════════════════════════════════════════╝
                                             |
                                             v
=== GATE 2 : lake build green + statements survive the breaker + harness GREEN =============
===          + stored shapes frozen on your word ===========================================
                                             |
                                             v
╔══════════════════════════════════════════════════════════════════════════════════════════╗
║ RUN 4  >>  BUILD THE STORE  (was drawn as RUN 3; it cannot start before gate 2)          ║
╠══════════════════════════════════════════════════════════════════════════════════════════╣
║ [NEXT] [14] Brief A : act + door  (the act's form, the door's stamps, the ceilings)      ║
║ [NEXT] [15] Brief H : the module on Rama  (2 depots, people's keys on each task)         ║
║ [NEXT] [16] Final red team  (fresh models against the built store)                       ║
╚══════════════════════════════════════════════════════════════════════════════════════════╝
                                             |
                                             v
*********************************  PERMISSIONS WORK DONE  **********************************
                                             |
                                             v
+------------------------------------------------------------------------------------------+
| [NEXT] [17] PRE-LAUNCH AND DEPLOY                                                        |
|    * You approve the number of Rama tasks (brief H measures first), B8, backups          |
|    * You merge the branches and set SOFTLAND_EMAIL_KEY                                   |
|    * git push + deploy  --->  ACT 1                                                      |
+------------------------------------------------------------------------------------------+
```

**What each next step is.**

- **The sitting packet** is a session of its own, to run now:
  [sitting-packet.md](sitting-packet.md).
- **Sitting #2** is Sid's, with the packet in front of him.
- **Run 3** is [OPENER.md](OPENER.md). It can start before the sitting: then
  it mends only what a clear law decides and leaves the rest marked. It
  costs less after the sitting, because the core is then mended once and
  not twice.
- **Run 4** has no prompt yet. It needs the shapes frozen and gate 2 green.
