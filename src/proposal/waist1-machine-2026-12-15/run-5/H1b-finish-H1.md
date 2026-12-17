Written on 17 December 2026 to finish part H1 of `R5/S-brief-H.md` after H1's clean checkpoint commit `32e444b9` ("H1 not done: …").

Model opus, effort xhigh. Started by `launch H1b`. Works in the existing worktree `/mnt/data/projects/Softland-path2-module` on branch `path2/module` (currently at `32e444b9`).

# Run 5 · H1b: Finish H1 (Sentence 15 to 0 Differences)

## The goal

Finish part H1 of `R5/S-brief-H.md` so that sentence 15 passes with **0 differing histories** against the Lean core and `H2` can start.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are `src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What H1 already finished (at `32e444b9`)

Read these before changing any code:
- `R5/S-brief-H.md` (your brief and rules).
- `R4/builds/H-report.md` (H1's full section on `path2/module`).
- `/mnt/data/projects/research/softland/path2-module/h1/sentence-15.txt` and `diffs-8.txt` (every remaining diff from H1's last run).
- `proofs/Machine/Core.lean` (read-only: the judge for edition 1's order and behaviour).

Already built and passing at `32e444b9` (keep all of these passing):
- `src-store/softland/store/gate/seam.clj`, `join.clj`, `join_forms.clj`, `record/in_memory.clj`.
- `test-store/softland/store/seam_proof.clj`: 12 of 12 PASSED, each shown red.
- Sentence 11 (act door at A's last commit `decf56db`): PASSED, 0 of 10,698 acts differ.
- All store pure proofs that passed before H1 (`act`, `door`, `stands`, `voices`, `editions`, `allowed`, `intents`, `cover-fence`).

Keep untouched (H2/H3 replace these): `module/*`, `gate/walk.clj`, `record/rows.clj`, `gate/decision.clj`, `gate/first_act.clj`, and the four old proofs that failed to compile before H1 (`pure-proof`, `mends-proof`, `permission-proof`, `read-path-pure-proof`).

## What is left to fix (the 49 differing histories in `step_conform.clj`)

Close all five groups listed in H1's report (`diffs-8.txt` and `sentence-15.txt`, seed `20261215`):

1. **Law 21 silence clock (7 diffs):** `capture-10`, `clock-end-remove-5`, `revoked-recW`, `timed-0-100`, `timed-100-110`, `g-f002Twin`, `g-f002Twin-2`. Wire the seam/join clock so it records and reads taken fixed-path acts with their kind as `proofs/Machine/Core.lean` judges Law 21 timers and removal by silence. Add a seam proof check (shown red once) covering Law 21 clock removal by silence.
2. **A's door words vs Lean's `Backed` order (8 diffs):** `b132`, `b142`, `e3-k276Guard`, `e3-readFable1Red-3`, `e4b-roadB5Guard-2`, `g-f006Red`, `key-in-lane`, `key-in-unmade-lane`.
   - Keep **form, ceiling, and stray checks first at the door** (malformed inputs and strays must still be refused before reading state or taking an id).
   - For A's **rule-checks** (such as `:empty-act`, `:place-only-in-the-base`), inspect `proofs/Machine/Core.lean` and run them inside edition 1 in Lean's order (after `Backed` where Lean checks `Backed` first) so both the code and Lean agree without weakening the door's form/stray barrier.
   - If any of the 8 is a genuine form fault (not a rule-check) where Lean still answers `backed`, verify that in `Core.lean`, do NOT weaken the door's form check, and report that exact case explicitly in `H-report.md`.
3. **Taken by Lean, refused by join (14 diffs):** `e4v5-readNeon5_d6_giverFromEveryoneCannotEnd` and `-2`, `e4v5-readFable1LendTwin` and `-2`, `g-f014RedOwn`, `e3-k309Red`, `e4-readFable4Twin`, `e4v5-readNeon7Twin`, `e3-readFable1Red`, `-4`, `e3-readFable1Twin-2`, `e4b-roadB4Twin-2`, `e4b-roadB4Red-2`, `-3`. Trace each against `Core.lean` and fix in `join.clj`, `join_forms.clj`, `seam.clj`, or `in_memory.clj`.
4. **Refused by Lean, taken by join (6 diffs):** `g-f027Red`, `g-f027Red-2`, `e3-readFable3Red`, `signed-voice-after-here`, `drop-rec1`, `g-f021Red-3`. Trace each against `Core.lean` and fix.
5. **Refused by both, in other words (3 diffs):** `f-aWriteNeedsTheRightToWrite`, `e4v5-readNeon5_d6_agentGiveFromEveryone`, `e4v5-readNeon5_d6_agentWritesOnEveryone`. Match Lean's refusal precedence (`live` vs `backed`) in `join.clj`.
6. **Drawn histories inside the store's form:** Also close the 11 diffs in sentence 9's drawn histories and H1's drawn set. Tighten H1's drawn generator in `step_conform.clj` so it draws histories inside the store's expressible form (not discarding 87% of drawn histories as unexpressible), and run at least 500 expressible drawn histories at seed `20261215` with **0 differences**.

## What done is

- `clojure -M:store -m softland.store.seam-proof`: all checks PASSED (including Law 21 clock check, each new check shown red once).
- Sentence 11 (act door at `decf56db`): PASSED (0 differences).
- Sentence 15 (`clojure -M:store -m softland.store.step-conform` at seed `20261215`): **PASSED — 0 differing histories** across all four sets, and **shown red once** by breaking one rule in `join.clj` or `seam.clj` (then restored and re-run green). Keep outputs under `/mnt/data/projects/research/softland/path2-module/h1b/`.
- Every store pure proof that passed at `32e444b9` (`act`, `door`, `stands`, `voices`, `editions`, `allowed`, `intents`, `cover-fence`) still passes.
- Append an `### H1b: closing sentence 15 (17 December 2026)` subsection to `R4/builds/H-report.md` documenting: every group fixed, the exact sentence 15 table and counts (red and green), any choice made for someone who uses Softland, and any change beyond the brief.
- Commit on `path2/module` with a message beginning **`H1 done:`** (this unblocks `H2 --wait`). If anything genuinely blocks 0 differences, commit beginning `H1 not done:` and state the exact remaining failure.
- Your last reply: done or not, sentence counts, red checks, and note that a fresh session of another model should review H1's diff before act 1 — in at most 15 lines.

## What not to touch

Same rules as `R5/S-brief-H.md`:
- Do not touch `path2/act-door`, `path2/callers`, builds B to G's worktrees, `proofs/Machine/`, `proofs/LAWS.md`, `proofs/PASS-3.md`, or any "Decisions of …" section of `src-store/README.md`.
- Do not touch `main` or any other branch; commit only on `path2/module` in `/mnt/data/projects/Softland-path2-module`, using explicit paths (`git add -- <paths> && git commit -m "…" -- <paths>`). No push, no merge, no attribution line of any kind.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`, `git clean`, `git branch -d` or `-D`, `git stash drop` or `clear`. Leave or overwrite scratch files; keep nothing needed under `/tmp`.
- Shell is zsh; never read `src/app/server/env.clj` or `.env` files.
