Written on 17 December 2026. Cross-model adversarial review of `H3` (commit `b19682b1` on `path2/module`, diff `1ddb670f..b19682b1`).

Run on a **different model/vendor than `opus`** (single session, 0 subagents; never `fable` in a fan-out loop). Work ONLY in a scratch archive at `/mnt/data/projects/research/softland/reviews/rh3/` made with `git archive b19682b1`. Do **NOT** edit `/mnt/data/projects/Softland` or `/mnt/data/projects/Softland-path2-module`.

# RH3 · Adversarial Break of Brief H, Part H3 (`b19682b1`, Read Path & Index)

## The goal

Try to **break** `H3` (`git diff 1ddb670f..b19682b1`): the read path (`read_path.clj`, `read_path/{live,lanes,query,answer,words}.clj`), `gate/sight.clj`, `module/lane_reads.clj`, `record/rows.clj`, the index/holding/rights-point/refused-index additions in `gate/seam.clj`, `record/{tables,keys,in_memory}.clj`, `module/walk.clj`, and the read-path proofs (`read_path_proof.clj`, `read_path_pure_proof.clj`).

A review's job is to **break the change, not confirm it** (`.claude/skills/staff-product-architect.md`, `.agents/skills/rama-pitfalls/SKILL.md`, `.agents/skills/design-pitfalls/SKILL.md`). Load `rama` and `rama-pitfalls` skills before judging any Rama code.

Keep all runnable attack scripts in `/mnt/data/projects/research/softland/reviews/rh3/` (e.g. `rh3_attack.clj`) so post-mend re-verification is fast and reproducible.

## Already-known open issues (do NOT waste time re-finding these)

- `RH1` #2/#6/#7: `[:narrowed id]` drops `:exact`, ignores `:part`, and overwrites when two narrowings of the same permission sit in one act (note: `gate/sight.clj` reads `[:narrowed id]`, so check whether `sight.clj` has *additional* narrowing/right bugs beyond `seam.clj`'s already-known fold bug!).
- `RH1` #8, #12, #13.2, #14; pre-vault `[:came-in]`; base key-lockout guard; `:chain-ceiling 8` -> `16`; `RH1` #9 (accepted).
- Already flagged from `H3`'s report for Sid: reading back `:based-on` / `:thing` (Law 39), listing all who see a part, reading base policy / live sign-in ways (needed by `C2` `serve`!), the 4 unfollowed settings, and the word "layer" in `MODEL.md`.

## Setup (scratch copy only)

```bash
mkdir -p /mnt/data/projects/research/softland/reviews/rh3
git -C /mnt/data/projects/Softland archive b19682b1 | tar -x -C /mnt/data/projects/research/softland/reviews/rh3
```

Read before attacking:
- `git -C /mnt/data/projects/Softland diff --stat 1ddb670f..b19682b1`
- `R4/builds/H-report.md` (H3 section, at `b19682b1`)
- `R4/H-design.md` (section 8) and `proofs/LAWS.md` (laws 14, 24–29, 34–40, 59–60)
- `src-store/softland/store/gate/{sight,seam,rules}.clj`, `module/lane_reads.clj`, `record/{rows,tables,keys,in_memory}.clj`, `read_path.clj`, `read_path/{live,lanes,query,answer,words}.clj`
- `test-store/softland/store/{read_path_proof,read_path_pure_proof}.clj`

## Surfaces to attack hard

### 1. Security & Sight (`gate/sight.clj`, `seam.clj` `holding-writes` / `rights-moved`, Laws 24–29, 34–37, 40)
- **Agents / runs / `:not-signed-in` vs `:everyone` (`:anyone` / `:anyone-signed-in`):**
  - Check `sight.clj:22` vs `sight.clj:63-95` vs `stands/held-by?`! `sight.clj`'s docstring claims *"To whoever signed in, an agent too, a give to either word for everyone reaches"*, while `stands/held-by?` only reaches `:person` (Law 25: agents/runs only borrow). Check what actually happens when an **agent**, a **run**, a **person**, and **`:not-signed-in`** read a part given to `:anyone` vs `:anyone-signed-in`, and check against `proofs/LAWS.md` + `Core.lean` (`maySee`)!
  - Check `:not-signed-in`: can `:not-signed-in` see `:anyone-signed-in` via a lend chain, or see `:held` / `:refused` / `:lane` / `:act` info it shouldn't?
- **Exact-cover permissions & `sees-all-of-a-part?` (`seam.clj:337`, `sight.clj:89`):**
  - Law 29/35: an `:exact` cover must NOT grant see of the part! Verify `sees-all-of-a-part?` excludes `:exact`, AND check what happens when a part-wide permission is narrowed to `:exact` or stripped of `:see`: does `[:sees holder part]` still contain it (making `first-look` 16 / `permissions-read` 256 fill up with stripped permissions and causing false `:too-many-permissions` DoS)?
- **DoS on `sees` / `held` (`first-look 16`, `permissions-read 256`):**
  - An attacker (or revoked lender) lends 256 dead-parent permissions to victim `p2` on part `P` (remember: permissions that fell because their parent ended stay in `[:sees]` and `[:holds]`!). Now `p2`'s valid older permission #257 is pushed past `permissions-read 256` — **can an attacker blind `p2` (force `:too-many-permissions` / false deny) on a part `p2` lawfully sees?!**
- **Information leaks (Law 36 & Law 40):**
  - Does ANY query (`:place`, `:entity`, `:range`, `:said`, `:held`, `:act`, `:refused`, `:lane`) distinguish "part does not exist" from "you may not see this part", or leak a count/position/existence of hidden rows, hidden permissions, hidden refusals, or another party's acts?
  - Check `held` (`sight.clj:121-145`): does `stands/sees-item?` enforce Law 28 properly (giver while source stands, lender above while lend stands, holder, owner — and nobody else)? Check `:more` leak!
  - Check `refused` / `act` (`lanes.clj:197-240`): Law 40 + E's D12 (a stored reaction's or a **run's** refusal must NOT be read by the root of its lend — only an **agent's** person reads its refusals!). Does `person-of` / `receipt-for` uphold D12? Does an owner reading `[:act id]` learn hidden info or get blocked when she shouldn't?
- **Past-point reads (`[lane part at]`):** Law 35/37 requires **current** see right (not past see right!) to read a past point. Can a reader whose permission was revoked still read `[lane part 1]`? And does a past-point read accurately reconstruct replaced/hidden/inherited rows and conflicts at `at`?

### 2. Live-Read Fence & Race Safety (`read_path/live.clj`, `read_path.clj`, `seam.clj` `rights-point`, Sentence 10)
- **Every way rights can end without moving `rights-point`!**
  - Check `seam/rights-moved` (`seam.clj:358-368`)!
  - **CRITICAL ATTACK:** Suppose `p1` owns lane `L`, lends `g1` on part `P` to `p2`, and `p2` lends `g2` on part `P` to `p3` — OR `p1` gives `g1` (part `P`) to `p2`, `p2` lends `g2` (part `P`) to `p3` (with `g1` ended while `g2` sits in `[:part P]`). Wait: what if `p1` gives `g1` on `:part P` in an act at `:fixed-path` or another place, or ends an **ancestor lend in a chain**? Does `rights-moved` move `[:rights-point [:part P]]`?
  - **CRITICAL ATTACK 2:** What if `p1`'s **ownership** is ended by an owner act (or `p1` is removed by silence), and `p2` held a **lend from `p1`'s ownership** on part `P`? `rights-moved` moves `:owners` — does `live.clj` subscribe to BOTH part rights-point AND `:owners` rights-point, and does `rights-point` take `(max part-rp owners-rp)`? Check whether a row pushed with `owners-rp` vs `part-rp` can slip past the fence!
  - **CRITICAL ATTACK 3:** What if a **narrowing** of an **ancestor** permission `g1` (e.g., narrowing `g1` to remove `:see`) sits in an act at `:fixed-path` or another part? Does `rights-moved` look up `(:src narrowing)`'s part properly?
  - **CRITICAL ATTACK 4:** What if a **base-level** change revokes something? (Wait: does a base change — e.g. revoking a sign-in way, ending an agent record — affect `may-see`? Law 30 says revoking a sign-in way does NOT end permissions; check if any base change affects sight!)
- **Live-read state machine (`read_path/live.clj`, `read_path.clj`):**
  - Check ordering of initial snapshot vs live pushes: can a row written *between* initial read and proxy registration be lost (gap) or leak past a concurrent revoke?
  - Check multi-layer live reads (`:through [[L1 P1] [L2 P2]]`): when layer 1's right is revoked while layer 2 is still readable, does the fence cut off cleanly (stopping or passing through per `:past-what-is-not-shown`) without leaking layer 1's rows or leaving stale rows from layer 1 visible?
  - Check **proxy leak / teardown (`read_path.clj`)**: if opening proxy 2 of 3 fails or throws, or `leave` is called while a proxy callback is mid-flight or still opening, or Rama drops a proxy, are ALL proxies closed and `open-count` guaranteed to return to `0`? Can a callback hang or deadlock the proxy thread?
  - Check **bounded memory (`:rows-of-one-live-read 4096`)**: can a live read exceed its bound via rapid updates, `:conflict` arrays, or large values?

### 3. Index Writes & Performance (`seam.clj` `index-writes`, `cell-writes`, `record/rows.clj`, `module/lane_reads.clj`)
- **Law 14 ("index failure refuses nothing"):** Verify `seam.clj` truly isolates `index-writes` from verdict writes (`:taken` is NEVER flipped to `:refused` if `index-writes` throws or hits read ceilings — wait: what happens if `index-writes` DOES throw? Does the index silently drift from the line permanently?!).
- **`cell-writes` `:live` & `:beside` + `rows.clj`:**
  - Check `:at` (`at-of` uses `[:count pl]`!). Wait: in H2, `[:count pl]` stored **`position`** (the lane-wide line position of the last taken act in the part, `seam.clj:352`!), NOT a counter of how many row-writing acts the part had!!
  - **CHECK THAT RIGHT NOW!** Did H3 change `[:count pl]` to a counter, or does `at-of` (`inc (or [:count pl] 0)`) collide with `seam/writes` setting `[:count pl] position`?! Test multiple acts in a part and across two parts!
  - Check Law 38 (`:is :hide` and `:is :inherit`) through multi-layer `:through [[L1 P1] [L2 P2]]` reads — both live and once, both with and without conflicts and past points!
  - Check `:range` ordering (`[entity]` / `[entity key]` / `:first` / `:last`) with strings, keywords, UUIDs, vectors, unicode, pagination (`:next`), and `:apart` (>65,536-char texts).
- **Task blocking / DoS (`lane_reads.clj`, `lanes.clj`):**
  - H3 measured a single read holding a lane's task for **234 ms** (`texts-of-one-answer` = 16 MiB, `most-rounds` = 200, `most-reads` = 8,192). Can an unauthenticated (`:not-signed-in`) or low-privilege reader craft a query that stalls a lane's task for >1 s (blocking writes on that task!) or blows up JVM heap?
  - Check poison queries (`query/check`, malformed `:asks`, huge `:through` > 65, huge `:most`, bad UUIDs/tuples, deep nested entity/key).

### 4. Superseded Cleanup & Proof Quality
- Verify `read_path_proof.clj` and `read_path_pure_proof.clj` don't have weak assertions or untested branches.
- Verify H3 did not silently break any `gates_proof`, `second_run_proof`, `weight_proof`, or `seam_proof` invariant (note H3 changed Sentence 7 of `seam-proof` and `gates-proof` and rewrote `edition_1.edn` pin!).
- Check whether `src-store/README.md`'s "Decisions of …" sections were truly untouched byte-for-byte.

## Rules & deliverable

- Mark every break **`[run]`** (with exact command + script path in `/mnt/data/projects/research/softland/reviews/rh3/` + observed output) or **`[read]`** (exact file + line).
- Any cluster run MUST use the lock: `flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock …`
- Do **NOT** edit anything in `/mnt/data/projects/Softland` or `/mnt/data/projects/Softland-path2-module`. Never read `src/app/server/env.clj` or `.env`.
- Return in your final response (and save a copy to `/mnt/data/projects/research/softland/reviews/rh3/RH3-report.md`):
  1. **Verdict:** `merge` / `merge after named changes` / `do not merge`
  2. **Breaks ranked worst first** (P0/P1/P2, `[run]`/`[read]`, exact file:line, mechanism, repro)
  3. **What held** across the 4 surfaces
  4. **Exact items to add to `H4` (`H-mend`)**
  5. **What was run, checked, and not checked**
