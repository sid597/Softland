Written on 17 December 2026. Cross-model adversarial review of `H2`'s module, gates, waiting, tables, and folds, archived at **`b19682b1`** (`H3 done:` on `path2/module`, so `seam.clj`, `record/keys.clj`, and `record/tables.clj` are tested at the live branch tip rather than stale `1ddb670f`).

Run on a **different model/vendor than `opus`** (single session, 0 subagents; never `fable` in a fan-out loop). Work ONLY in a scratch archive at `/mnt/data/projects/research/softland/reviews/rh2/` made with `git archive b19682b1`. Do **NOT** edit `/mnt/data/projects/Softland` or `/mnt/data/projects/Softland-path2-module`.

# RH2 · Adversarial Break of Brief H, Part H2 (Gates, Waiting & Folds, at `b19682b1`)

## The goal

Try to **break** `H2`'s surfaces (`git diff b3d37448..1ddb670f` as they stand at `b19682b1`): the Rama module, the two gates, the 15 tables, `waiting.clj`, `walk.clj`, `door_reads.clj`, the resumable `seam.clj` + `folded` `ILookup` + `cell-writes` / `count-writes` / `over-long-list?`, `rules.clj` + `pins_proof`, and the cluster proofs (`gates_proof`, `second_run_proof`, `weight_proof`). (`RH3` separately breaks H3's read path and `gate/sight.clj` at `b19682b1`.)

A review's job is to **break the change, not confirm it** (`.claude/skills/staff-product-architect.md`, `.agents/skills/rama-pitfalls/SKILL.md`, `.agents/skills/design-pitfalls/SKILL.md`). Load `rama` and `rama-pitfalls` skills before judging any Rama code.

Keep all runnable attack scripts in `/mnt/data/projects/research/softland/reviews/rh2/` (e.g. `rh2_attack.clj`) so post-mend re-verification is fast and reproducible.

## Already-known open issues (do NOT waste time re-finding these)

The following items from `RH1` (and Sid's 17 Dec review) are **already known and scheduled for the store mend (`H4`)**:
- `RH1` #2/#6/#7: `[:narrowed id]` drops `:exact`, ignores `:part`, and overwrites when two narrowings of the same permission sit in one act (already confirmed worse at `1ddb670f`).
- `RH1` #8: 2-start removal by silence `[owner-state, i-am-here]` taken even in a closed lane, order-dependent.
- `RH1` #12: voice with `:dies-with-state false` under `s1` by owner seated in `s2` refused.
- `RH1` #13.2: `arrive` falls back to `act/rules` refusal word when `with-texts` refuses a text ceiling.
- `RH1` #14: `step_conform` / `step_draw` blind spots (exact covers, multi-narrowing, wrong-part narrowing, 2-start silence, non-default voice flags).
- Pre-vault `[:came-in]` Act-1 blocker (first owner at `:deploy` and keyless Google users refused `:code` on `her-making`).
- Base key-lockout guard (refuse base key revocation leaving key-holding base owners `< T`).
- `:chain-ceiling 8` in `join.clj` (already approved to restore to `16` with policy default `8`).
- `RH1` #9 (door-refused form faults / lend-to-`:system` holding no ID): accepted as declared for Act 1.

## Setup (scratch copy only)

```bash
mkdir -p /mnt/data/projects/research/softland/reviews/rh2
git -C /mnt/data/projects/Softland archive b19682b1 | tar -x -C /mnt/data/projects/research/softland/reviews/rh2
```

Read before attacking:
- `git -C /mnt/data/projects/Softland diff --stat b3d37448..1ddb670f` (and `1ddb670f..b19682b1` on `seam.clj`, `keys.clj`, `tables.clj`, `walk.clj`)
- `R4/builds/H-report.md` (H2 section, at `b19682b1`)
- `R4/H-design.md` and `R5/H-design-note.md` (including the 17 Dec addendum on `main`)
- `proofs/LAWS.md` (sixth pass)
- `src-store/softland/store/module/{waiting,streaming_gate,microbatch_gate,walk,door_reads}.clj`, `module.clj`, `record/{tables,keys,in_memory}.clj`, `gate/{seam,join,rules}.clj`
- `test-store/softland/store/{gates_proof,second_run_proof,weight_proof,pins_proof,seam_proof}.clj`

## Surfaces to attack hard

### 1. `waiting.clj` & `streaming_gate.clj` (Rama ordering, livelock, races, crashes, DoS)
- **Order under concurrent `arrive` and `wake` with `(yield-if-overtime)`:** Can `arrive` jump ahead of a waiting act when `wake` drains the last item or yields mid-lane? Can a lane's waiting queue duplicate entries, leave orphan entries in `$$waiting-lanes`, skip an act, or starve lanes past `lanes-in-a-look = 256` (`looked-to` cursor wrap/edge cases when lanes are deleted during iteration)?
- **Repeated replays / worker crash mid-`arrive` or mid-`wake`:** What happens if a worker crashes after `put-last` before depot checkpoint, or inside `judge-first`? Can `keeps-its-turn?` let a malformed/stray act cut ahead of waiting acts in a way that corrupts `:form` or `:refused-unheld`?
- **Starvation / unbounded growth / memory DoS:** What happens with 500 waiting lanes on one task (cursor > 256), or a lane with 10,000 waiting acts? Does `look-for-ms 200` + `wake-every-ms 500` ever hit Rama's 5 s stream batch timeout if one waiting act takes 0.9 s?
- **Second run (`hop? = true`, microbatch):** Look closely at `streaming_gate.clj:55-64` and `waiting/wake` calling `(now-ms)` (`System/nanoTime`) inside a **microbatch** topology! Does `wake` on `*waiting-tick` in microbatch mode preserve determinism / retry safety / `|all` semantics? What happens if a microbatch fails halfway through draining a lane?

### 2. `microbatch_gate.clj` (base gate, `|all` copies, `never` future)
- **`(completable-future> (never *settled) :> *never)`** (`microbatch_gate.clj:74`): When an unheld edition hits the base gate, does waiting on an incomplete `CompletableFuture` actually fail and retry cleanly without leaking futures/threads, stalling unrelated tasks, or breaking `hop? = true`?
- **Multi-act batch on base:** If ONE microbatch contains 2 base acts that both modify the policy (`point N` and `point N+1`), does `|all` + `ops/explode` write both points cleanly in order on every task, or can point ordering / `$$copy` writes collide or lose updates?
- **Strays / non-base lanes on `*microbatch-depot`:** What happens on `hop? = true` when `(seam/lane-of *thing)` is `nil` (`(|hash nil)`)?

### 3. `seam/folded` (`ILookup`), `cell-writes`, `count-writes`, `over-long-list?`, `kept-weight`
- **`folded` (`seam.clj:376-389`):** Look for reads inside `writes` that are conditional on nil vs non-nil, or multi-step reads that silently return a wrong fallback on round 1, or interactions where `have` caches `nil` vs `::not-read`. Can an act hit the 32-round or 8,192-read ceiling *during `:folds`* after the judge already said `:taken`? (If so, it flips `:taken` to `:refused :code` — can an attacker or normal user trigger this on a lawful act?)
- **`cell-writes` & `count-writes` (`seam.clj:260-310`):**
  - Can `:person-count` drift out of sync with live rows/gives/lends (Law 19, 43, 50, 51)? Test: writing multiple rows without `:replaces`, replacing a cell written by multiple people, replacing a cell written by >256 people, replacing a cell in the same act as ending permissions, ending the same permission twice in `:ends`, ending an already-ended permission, ending a permission whose `:to` is nil, agent/run writes counted to root person, `counted-to` changing when an agent's lend chain ends or has multiple records!
  - Check **level-0 revokes / level-1 limits in a limited part when a user has >256 lends** (`lends-counted = 256`): can a user still end her own permission when she has 256 lends of depth 8 AND names many `:stands-on`?
- **`over-long-list?` (`seam.clj:550`):** Does `(coll? v)` accidentally match a map/non-list policy entry (like `:distances` or `:pace` or a map with >256 keys), or miss a growing list? Can an attacker lock a victim out of adding a key or maker right via the 256 cap?
- **`kept-weight` & `standing-of-hers?` (`seam.clj:86,506-520`):** Check if `standing-of-hers?` can be tricked (e.g., naming a replaced slot item, an `:everyone` item, or a fallen lend whose parent ended), or if `digest/weighed` is ever called *before* ceiling checks or on an over-ceiling act.

### 4. `record/keys.clj`, `record/tables.clj`, `module/walk.clj`, `module/door_reads.clj`
- **Key collisions & serialization (`keys.clj`):** Can ANY two distinct judge keys, lane IDs, stray keys, copy keys, or `[:form act-id]` keys collide in `under-lane` / `act-key` / `copy-key` / `stray-key`? Check `text/text` determinism for all key shapes (`Long` vs `Integer`, keywords, UUIDs, vectors, `[:cell ...]` with arbitrary entity/key values including strings with spaces/newlines!).
- **`walk.clj` (`read-at`, `put-at`, `decide`):** Check every branch of `<<cond`! Specifically check the `(default>)` branch of `read-at` (`:whole`) and `put-at` (`:stray`), nil-deletion (`NONE>`), and whether `decide` can ever leave partial writes if anything throws.
- **`door_reads.clj` (`door-read`, `depot-of-lane`, `answer-by-act-id`):**
  - Check `door-read` when `$$copy` is empty vs populated, when `*lane` is non-UUID/nil, and whether `(:base-point ...)` + `(:pace-of-making-lanes ...)` + `(:door-distances ...)` are always from the exact same base point on the lane's own task.
  - Check `answer-by-act-id`: can `:form` ever shadow `:ids`, can `:form` grow unboundedly in `$$streaming-entries`, or can a non-sender read a `:form` refusal?
- **`gate/rules.clj` & `pins_proof.clj`:** Can an edition table with gaps, duplicate numbers, non-contiguous versions, or mutated edition code slip past `rules/checked` or `pins_proof`?

### 5. Proof quality & performance (`gates_proof`, `second_run_proof`, `weight_proof`)
- Audit the 3 cluster proofs for weak assertions, tautologies, or unexercised failure modes (like `RH1` #14 found in `step_conform`).
- Check `weight_proof` against Law 49 (~100 ms ceilings, 3 s phase limit): can you construct a legal act or a door-refused act that blows past 3 s (or >10 ms for an early ceiling refusal) on `1ddb670f`?
- Note any Rama direct-memory / Nippy serialization hazard (e.g. arbitrary values in `$$things`, `$$entries`, `$$waiting`).

## Rules & deliverable

- Mark every break **`[run]`** (with exact command + script path in `/mnt/data/projects/research/softland/reviews/rh2/` + observed output) or **`[read]`** (exact file + line).
- Any cluster run MUST use the lock: `flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock …`
- Do **NOT** edit anything in `/mnt/data/projects/Softland` or `/mnt/data/projects/Softland-path2-module`. Never read `src/app/server/env.clj` or `.env`.
- Return in your final response (and save a copy to `/mnt/data/projects/research/softland/reviews/rh2/RH2-report.md`):
  1. **Verdict:** `merge` / `merge after named changes` / `do not merge`
  2. **Breaks ranked worst first** (P0/P1/P2, `[run]`/`[read]`, exact file:line, mechanism, repro)
  3. **What held** across the 5 surfaces
  4. **Exact items to add to `H4` (`H-mend`)**
  5. **What was run, checked, and not checked**
