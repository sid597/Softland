Written on 17 December 2026 after `H3 done:` (`b19682b1`) and Sid's 17 December calls (`R5/H-design-note.md` addendum). First half of the store mend (`H4a`: judge, seam, voices, stands, and red-first conformance harness). `H4b` will follow after `RH2` and `RH3` report back (covering review findings + H3 read-path additions).

Model opus, effort xhigh. Started by `launch H4a`. Works in `/mnt/data/projects/Softland-path2-module` on branch `path2/module` (currently at `b19682b1`). Safe to run in parallel with `C1b` (on `path2/callers`) and `RH2`/`RH3` (on scratch archives of `b19682b1`).

# Run 5 · H4a: Store Mend Part 1 (Red-First Harness + Known Judge & Seam Fixes)

## The goal

1. **First (RED FIRST):** Close the blind spots in `test-store/softland/store/step_conform.clj` and `step_draw.clj` so the conformance harness draws and compares the excluded shapes, and prove the harness catches the live bugs **red** before changing any store source.
2. **Second:** Fix every still-live `RH1` bug in the judge/seam/voices/stands, restore `:chain-ceiling` to `16`, and add Sid's two `join/deployed` rules (base key-lockout invariant + pre-vault signed-in rule).
3. **Third:** Prove every fix green — including `step_conform` at 0 differences on `as-the-lean`, isolated `step_conform` runs for each deployed-only rule, re-running `RH1`'s attack scripts, and every store proof green.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are `src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What to read first

- `R5/H-design-note.md` (especially the Addendum of 17 December 2026 on `main`).
- `R4/builds/H-report.md` (H1b, H2, H3 sections on `path2/module`).
- `proofs/LAWS.md` (sixth pass) and `proofs/Machine/Core.lean` (read-only: `Covers.meet`, `Right.meet`, `bySilence`, `tBacked`, `judge`).
- `RH1`'s kept attack scripts (read-only): `/mnt/data/projects/research/softland/reviews/rh1/rh1_attack.clj` and `rh1_attack2.clj`, and `/mnt/data/projects/research/softland/reviews/rh1-at-h2/out-attack1.txt` / `out-attack2.txt`.
- `src-store/softland/store/gate/{seam,join,join_forms,stands,voices,sight}.clj` and `test-store/softland/store/{step_conform,step_draw,seam_proof}.clj`.

Keep all outputs under `/mnt/data/projects/research/softland/path2-module/h4a/`.

## Step 1 · Red-First Harness (`step_conform.clj` & `step_draw.clj`) — DO THIS BEFORE FIXING STORE CODE

Close the blind spots `RH1` (#14) found in `step_conform.clj` and `step_draw.clj`, run `step_conform` against the **unfixed** `b19682b1` store, and save the **RED** output (`h4a/before-red.txt`):

1. **Un-exclude exact covers (`:a-cover-of-one-exact-act` in `step_conform.clj:126-128,329`):** Translate exact covers (on `:given`, `:lent`, AND `:narrowing`) into the store's form instead of discarding 100% of exact-cover histories, and draw them in `step_draw.clj` (including narrowing a part-wide permission to `:exact D`, narrowing to a second `:exact D2`, and narrowing back to `:part P`).
2. **Draw multi-narrowings in one act & wrong-part narrowings (`step_draw.clj`):** Draw acts carrying 2 narrowings of the same permission (e.g. first strips rights, second widens/keeps rights), and narrowings whose `:covers` names a different part than the permission's part.
3. **Draw 2-start silence removals (`step_draw.clj`):** Draw `[owner-state, i-am-here]` and `[i-am-here, owner-state]` removal-by-silence attempts (in open AND closed lanes).
4. **Stop hardcoding owner-state voice/stop-clock defaults (`step_conform.clj:196-197`):** Translate the Lean case's actual `:voice` (`:dies-with-state`, `:taken-back`, `:lent`) and `:stops-clock` instead of silently overwriting them, and draw `:dies-with-state false` cases in `step_draw.clj` (including a voice cast under replaced state `s1` by an owner newly seated in `s2`).
5. **Tighten `twin-voice?` (`step_conform.clj:470-490,530`):** Ensure a bug that collides digests of two distinct expressible acts is not silently swallowed as inexpressible (only exclude genuinely unrepresentable Lean shapes where two distinct Lean contents map to identical store-form acts).

**Gate before Step 2:** Verify `step_conform` prints **FAILED** on `b19682b1` catching the exact-cover narrowing break, multi-narrowing break, wrong-part narrowing break, 2-start silence break, and `:dies-with-state false` voice break. Record the failure counts in `h4a/before-red.txt`.

## Step 2 · Fix All Known Judge / Seam / Voices / Stands Bugs (on `path2/module`)

Edit files in `/mnt/data/projects/Softland-path2-module` only (do NOT touch the separate historical worktrees `Softland-path2-stands` / `Softland-path2-voices`).

### 1. Narrowing fold — `RH1` #2 (P0, worsened at H2), #6 (P1), #7 (P1)
- **Where:** `gate/seam.clj` (`b-right`, `narrower`, `writes` narrowing fold), `gate/stands.clj` (`rights`, `meet-rights`, `narrowed`), and verify `gate/sight.clj` (`as-told`, `sees`).
- **Fix:**
  - Preserve `:exact` in `seam/b-right` and `[:narrowed id]`.
  - Match Lean `Covers.meet` / `Right.meet` (`Core.lean:272-292`) in BOTH `seam/narrower` and `stands/meet-rights`:
    - If two rights name **different `:part`s**, their cover intersection is empty → `{:see false :write false :give #{}}` (never `(and part1 part2)` returning `part2`!).
    - If two rights name **different `:exact` digests** (`D1 != D2`), their cover intersection is empty → `{:see false :write false :give #{}}`.
    - Intersecting `:part P` with `:exact D` (on part `P`) keeps `:exact D` (never drops `:exact` back to part-wide!).
    - Note: once a permission's folded `[:narrowed id]` reaches empty cover / no rights (`:void true` or `{:see false :write false :give #{}}`), no later narrowing can ever restore rights!
  - **Multiple narrowings of the same permission in one act (`RH1` #6):** In `seam/writes`, group narrowings by `(:src it)` and fold them sequentially with `reduce` in fact order — starting from `(or prev-narrowed (b-right-of-src-item))` (asking `have` for `[:entry [:started (:src it)]]` if `prev` is nil, via `folded`'s `ILookup`!). That way even the 1st narrowing against a permission on `part1` with `:covers [:part part2]` immediately intersects against `part1` and strips all rights!
  - Verify `gate/sight.clj` (`sees`, `held`, `as-told`) respects the fixed `[:narrowed id]` (including `:exact` stripping part-wide `:see`!).

### 2. Two-start removal by silence — `RH1` #8 (P1)
- **Where:** `gate/join.clj` (`c-acts`, `t-backed?`, `f-given`), `gate/voices.clj` (`proposed`, `removal-by-silence?`).
- **Fix:** Match Lean `Core.lean:1218` (`bySilence`): removal by silence strictly requires `(= 1 (count (:starts act)))` (and no ends other than the removed seats, per Lean) on the **whole** act — NEVER strip `:here` / `:challenge` / other starts out before checking `removal-by-silence?` or `owner-act-backed?`, and verdict must be completely independent of fact order (`[owner-state, i-am-here]` and `[i-am-here, owner-state]` both refused `:backed` in open and closed lanes).

### 3. Voice with `:dies-with-state false` under replaced state `s1` by owner seated in `s2` — `RH1` #12 (P2)
- **Where:** `gate/voices.clj:230-237` (`speaks-for`), called via `gate/join.clj`.
- **Fix:** Match Lean `Core.lean:1264` (`tBacked`): when `voice-dies-with-its-state?` is `false`, check the voice's `:src` ownership against the **current** owner state's seats (`now`), not `under`'s seats (`s1`). Keep `voices-proof` passing and add a regression check.

### 4. `seam/arrive` broken `act/rules` + `with-texts` ceiling fallback — `RH1` #13.2 (P2)
- **Where:** `gate/seam.clj:401-414` (`arrive`).
- **Fix:** When `declaration/check` returns an `act/rules` refusal word and `declaration/with-texts` fails with a text-size ceiling refusal (`:value-too-large-for-the-store` or `:act-too-large-for-the-store`), return `with-texts`'s ceiling refusal (`{:refuse :value-too-large-for-the-store}` / `{:refuse :act-too-large-for-the-store}`) instead of falling back to `checked` (`{:refuse :cell-named-twice}`) — so `walked-whole?` sees the ceiling refusal and does NOT hash the oversized value!

### 5. Restore `:chain-ceiling` to `16` (Sid 17 Dec, `R4/H-design.md` §7)
- **Where:** `gate/join.clj` (`b-opts`, currently `:chain-ceiling 8`).
- **Fix:** Change `:chain-ceiling` to `16` (keeping base policy default `8` when `:maxlends` is unset, so a base owner setting `:maxlends` up to `16` actually works; add a check in `seam_proof.clj` with `:maxlends 10` succeeding and `17` refused). Keep `as-the-lean` at `8` if Lean's `maxChain` ceiling is 8 (verify in `Core.lean`).

### 6. Base key-lockout invariant (`join/deployed`, Sid 17 Dec, `R5/H-design-note.md`)
- **Rule:** After any taken act in the base (whether ending a signing key OR changing the base's owner state via an owner act), the base's resulting current owners who hold at least one live signing key must have total weight `>= T`. Any base act that would violate this invariant is refused (`:code`).
  - Covers BOTH: (a) the base's only owner revoking her only key (`T = 1` → remaining key-holding weight `0 < 1`), AND (b) multi-owner lockout via an owner act (e.g. A, B, C weight 1, `T = 2`; C ends her key; then A+B try to remove A, leaving B+C where only B holds a key → remaining key-holding weight `1 < 2`, refused!).
  - Make sure `join/needs` reads `[:keys-of p]` for every person in the resulting base owner state (not only newly seated owners!) when judging a base key end or a base owner act!
- **Placement:** Guarded by a boolean in `join/deployed` (e.g. `:keep-base-signed-T? true` in `deployed`, `false` in `as-the-lean`).

### 7. Pre-vault "has signed in" rule (`join/deployed` + `seam.clj`, Sid 17 Dec, `R5/H-design-note.md`)
- **Rule:** Until the email vault is built:
  1. In `join.clj` (`deployed`: e.g. `:live-way-counts-as-signed-in? true`, `false` in `as-the-lean`): when `(:who a)` just passed `(signed-in? ctx have line policy a)` via a live non-`:deploy` sign-in way, treat `(:who a)` as signed-in for seating herself / making her own lane (`code-refusal` and `f-inputs` `:signed-in?`). (Seating *another* person `q != (:who a)` still requires `[:signed-in q]` or `[:came-in q]`.)
  2. In `seam.clj` (`writes`, around `:came-in`): also record `[:entry lane [:policy [:came-in sender]] true]` when the first owner's deploy key lands in `[:rec sender]` (so the first owner counts as signed-in in the base's copy immediately after Road (b) deploy, even before sending a second base act).
- **Check:** Re-run `rh1_attack.clj`'s `1f` scenario (real Road (b) deploy `k1 -> firstSeat -> voice -> way1`, then `p1` makes her own lane via `way1`, AND a brand-new keyless `p3` makes her own lane via `way1`) — BOTH must be `[:judged :taken]`!

## Step 3 · Verification & Proofs (ALL required)

1. **`step_conform` on `as-the-lean` (Sentence 15):** Run at seed `20261215` (10,000 acts) AND at least **8 seeds of 40,000 acts** → **0 differences**, and show red once. Save output to `h4a/sentence-15-green.txt`.
2. **Deployed-only rule Lean diff isolation (Sid 17 Dec, `R5/H-design-note.md`):**
   - For **each** deployed-only rule (`:keep-base-signed-T?`, `:live-way-counts-as-signed-in?`):
     - Add dedicated proof(s) in `seam_proof.clj`, each shown **red** then **green** (including: 1-owner last-key revoke refused; 3-owner `A,B,C` `T=2` C-ends-key-then-A+B-remove-A refused; 1-owner with 2 keys revoking 1st key taken; Road (b) deploy → `p1` making lane taken; keyless `p3` making lane via live way taken; seating keyless `p4` by `p1` still refused).
     - Run `step_conform` (seed `20261215`, 10,000 acts) with **ONLY that one rule switched on** (`assoc join/as-the-lean ...`), and assert/verify that **every differing history contains that rule's exact trigger** (0 unexplained differences). Save outputs to `h4a/deployed-key-lockout-diff.txt` and `h4a/deployed-live-way-diff.txt`.
3. **Re-run `RH1`'s attack scripts (`rh1_attack.clj`, `rh1_attack2.clj`)** against the fixed code (in a scratch copy or via `-Sdeps` extra-paths pointing at `/mnt/data/projects/research/softland/reviews/rh1`, without editing those scripts): verify 4a, 4a-2, 4a-3, 4b, 4c, 3d, 3d-2, 4g, 2c, 1f all pass. Save output to `h4a/rh1-rerun.txt`.
4. **All store proofs pass:**
   - Pure: `act`, `door`, `stands`, `voices`, `editions`, `allowed`, `intents`, `cover-fence`, `seam`, `pins` (update `test-store/softland/store/editions/edition_1.edn` if the fixed folds changed its digest and explain exactly why in `H-report.md`), `read-path-pure`.
   - Cluster (behind `flock src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`): `gates-proof`, `second-run-proof`, `weight-proof`, `read-path-proof`.

## Explicitly leave for H4b (do NOT do these in H4a)
- `H3` read-path additions (`:act` `:based-on` readback, `door-read` live `:ways`, renaming `"layer"` to `"part"` in `MODEL.md` / `query.clj`).
- Anything `RH2` and `RH3` report (handled in `H4b`).

## What done is
- Commits on `path2/module` in `/mnt/data/projects/Softland-path2-module`, by concern, ending with a commit whose message begins **`H4a done:`**.
- Append a `## H4a: judge, seam, voices, stands and red-first harness mend (17 December 2026)` section to `R4/builds/H-report.md` with: before-red harness counts, every fix, deployed-only Lean diff counts (all triggered), `RH1` rerun results, all proof counts, any `edition_1.edn` pin update, and `git diff --stat b19682b1..HEAD`.
- Your last reply: done or not, red/green counts, deployed-only diff isolation counts, and note that a fresh session of another model should review `H4a` (or `H4a+H4b`) before Act 1, in at most 15 lines.

## What not to touch
- `path2/act-door`, `path2/callers`, `main`, the separate old worktrees of builds B–G, `proofs/Machine/`, `proofs/LAWS.md`, `proofs/PASS-3.md`, "Decisions of …" sections in `src-store/README.md`, or `/mnt/data/projects/research/softland/reviews/rh1/`.
- No push, no merge, no attribution lines; commit only explicit paths on `path2/module`.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`, `git clean`, `git branch -d/-D`, `git stash drop/clear`.
- Shell is zsh; run cluster proofs behind `flock src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`. Never read `src/app/server/env.clj` or `.env`.
