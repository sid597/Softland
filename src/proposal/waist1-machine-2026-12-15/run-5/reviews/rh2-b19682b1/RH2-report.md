# RH2 · Adversarial Break Report — Brief H, Part H2 at `b19682b1`

- **Archive tested:** `git archive b19682b1` extracted fresh into `/mnt/data/projects/research/softland/reviews/rh2-b19682b1/`
- **Attack scripts kept in:**
  - `/mnt/data/projects/research/softland/reviews/rh2-b19682b1/rh2_pure_attack.clj`
  - `/mnt/data/projects/research/softland/reviews/rh2-b19682b1/rh2_cluster_attack.clj`
- **Repo untouched:** `/mnt/data/projects/Softland` and `/mnt/data/projects/Softland-path2-module` were never edited.
- **Known `RH1` / 17 Dec issues excluded** (not re-reported): `[:narrowed id]` multi-narrowing/exact/part, 2-start silence in closed lane, `:dies-with-state false` across states, `arrive` fallback word, `step_conform` blind spots, pre-vault `[:came-in]`, base key-lockout guard, `:chain-ceiling 8` -> `16` (except where its restoration triggers a **new** P0 lockout in `join/needs`, Break #2 below), `RH1 #9` form faults holding no ID.

---

## 1. Verdict

**`merge after named changes`**

The Rama backbone itself held under cluster attack: single-event walk atomicity, `microbatch_gate`'s `|all` copies and `never`-future rollback + `update-module!` recovery, `hop? = true` second runs (including `nil`-lane strays), `keys.clj` canonical collision-free keys, and `door-read` atomicity all survived. However, **14 newly found breaks (6 P0, 5 P1, 3 P2)** hit Law 14, Law 19, Law 51, Sentence 20's `<3 s` and `<10 ms` bounds, Rama/Nippy keyword serialization, waiting-lane fairness/liveness, and gate crash/storage boundaries. The P0 and P1 items must land in `H4` before merge.

---

## 2. Breaks Ranked Worst First

### P0 — Law / Correctness / Hard-Limit / Crash Breaks

#### 1. `[run]` Law 14 violation: `index-writes` alone (and `:folds` `cell-writes`) flips a lawful `:taken` act to `[:refused :code]`
- **Where:** `src-store/softland/store/gate/seam.clj:705-719` (`next-fold`), `seam.clj:442-461` (`index-writes`), `seam.clj:376-383` (`rights-point`)
- **Mechanism:** `next-fold` pools the missing reads of `index-writes` (`wants`) together with `writes`'s missing reads (`(concat (second got) wants)`) and checks the shared 8,192-read / 32-round ceiling against the union (`(over-a-ceiling? state missing)` -> `(refuse {:why :reads-over-a-ceiling})`). `index-writes` reads `[:entry [:rights-point place]]` and `[:entry [:rights-point :owners]]`, which neither `join/needs` nor `writes` ever reads. When a lawful act finishes `:judge` + `writes` at 8,191–8,192 reads, `index-writes`'s 2 extra reads push the total to 8,193–8,194 and **refuse the entire write** — directly violating Law 14 ("An index fold never refuses or delays a write: a write never waits for a fold and never fails because of one. A fold that fails marks only its own index stale"). Separately, `cell-writes` during `:folds` requests up to 1,024 `[:cell place slot]` reads (not read during `:judge` for non-replacing rows), so a lawful act judged `:taken` at 7,450 reads flips to `[:refused :code]` during `:folds`.
- **Repro:** `cd /mnt/data/projects/research/softland/reviews/rh2-b19682b1 && clojure -Sdeps '{:aliases {:atk {:extra-paths ["."]}}}' -M:store:atk -m rh2-pure-attack` (section `P1`).
- **Observed:**
  - `340*depth7 + 6*depth0` + 1 row write: **real = `[:judged [:refused :code]]` (`why=:reads-over-a-ceiling`, `reads=8188`)** vs **with `index-writes` stubbed = `[:judged :taken]` (`reads=8192`)**.
  - `310*depth7` + 1,024 rows: `:judge` returned `:taken` (`reads=7450`), then `:folds` flipped outcome to `[:judged [:refused :code]]` (`why=:reads-over-a-ceiling`).

#### 2. `[run]` Law 19 violation: Level-0 revokes unconditionally scan `[:counted]` (256 lend chains), refusing lawful revokes — and permanently locking out even 1-item revokes once `:chain-ceiling 16` lands
- **Where:** `src-store/softland/store/gate/join.clj:219-226` (`needs`), `join.clj:112` (`ids-to-read`)
- **Mechanism:** Whenever an act's place is a part (`part?`) and any limit or base cap is set, `join/needs` **unconditionally** reads `[:person-count place root]` and `[:last [:counted place root] 256]`, and `ids-to-read` climbs every ancestor chain of all 256 lends (3 reads per ancestor: `:started`, `:ended`, `:narrowed`) — **even for a level-0 revoke (`{:facts [] :ends [...]}`)** to which Law 19 forbids limits from applying ("nothing can refuse an act that only takes away").
  - On `b19682b1` (depth 7): a **1-item level-0 revoke** burns **6,162 reads**, and ending 750 of her own permissions in one lawful act hits `> 8,192` reads and is refused `[:refused :code]` (`:reads-over-a-ceiling`).
  - With the approved `H4` restoration of `:chain-ceiling 16` (`H-design-note.md`, 17 Dec) and policy `:longest-chain-of-lends 12` (depth-11 chains): **even a 1-item level-0 revoke (`{:facts [] :ends [g1]}`) hits `> 8,192` reads and is permanently refused**. The user can neither write nor end any single permission in that part ever again.
- **Repro:** `rh2_pure_attack.clj` (section `P2`, `P2a`).
- **Observed:**
  - `P2a (depth 7, b19682b1): 1-item level-0 revoke burned 6162 reads (answer=[:judged :taken])!`
  - `P2a (depth 7, b19682b1): 750-item level-0 revoke -> answer=[:judged [:refused :code]] why=:reads-over-a-ceiling reads=8152`
  - `P2a (depth 11, with approved :chain-ceiling 16): 1-ITEM level-0 revoke -> answer=[:judged [:refused :code]] why=:reads-over-a-ceiling reads=7441`

#### 3. `[run]` Sentence 20 broken (`>3,000 ms` on every warm steady-state run on 32-task `Store`) by O(N²) `stands/context` + `names-why` + `narrowed` scans
- **Where:** `src-store/softland/store/gate/join.clj:640,643,645,667` (`start-backed?`, `end-backed?`), `src-store/softland/store/gate/stands.clj:207-216` (`context`), `stands.clj:290-314` (`narrowed`, `right-now`), `stands.clj:654-715` (`may-start`, `may-end`)
- **Mechanism:** `join/view` builds `b-ctx` once, but `start-backed?` and `end-backed?` pass raw `seen` to `stands/may-start` (up to 1,024×) and `stands/may-end` (up to 1,024×). Every single call rebuilds `:idx` over all `~5,100` items in `seen`, re-runs `names-why` over all 1,024 `:stands-on` IDs (calling `climb` up depth-7 chains each time), and calls `right-now` -> `narrowed`, which **linearly scans all `~5,100` items in `(:started ctx)`** for every link in the chain. One 100% legal act (passes `declaration/check`, 7,717 reads `< 8,192`, `:judged :taken`) blows past Sentence 20's `<3,000 ms` limit on **every warm run** on 32-task `Store` (3.8× slower than H3's reported 905 ms; on cold SSD, 7,717 seeks would add another 2.3–3.9 s and breach Rama's 5 s stream batch timeout).
- **Repro:** `cd /mnt/data/projects/research/softland/reviews/rh2-b19682b1 && flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock clojure -Sdeps '{:aliases {:atk {:extra-paths ["."]}}}' -M:store-module:atk -m rh2-cluster-attack c8` (section `C7a-warm`), plus `rh2_pure_attack.clj` (`10b`: `2674.5–2802.8 ms` pure memory, 0 RocksDB I/O).
- **Observed (32-task `Store`, warm tables):**
  - Round 0: `event-ms=3410.7 ms | reads=7717 | answer=[:judged :taken]`
  - Round 1: `event-ms=3421.1 ms | reads=7717 | answer=[:judged :taken]`
  - Round 2: `event-ms=3489.1 ms | reads=7717 | answer=[:judged :taken]`

#### 4. `[run]` Rama/Nippy serializer crashes on 100%-door-approved keywords `>= 32,768` UTF-8 bytes (half of `:token-text = 65,536`, and 10,923 3-byte UTF-8 chars)
- **Where:** `src-store/softland/store/door/ceilings.clj:102,232-239` (`:token-text 65536`, `keyword-fault`), `test-store/softland/store/weight_proof.clj:135-139`
- **Mechanism:** `ceilings.clj` caps value keywords at `65,536` **UTF-16 characters**, not UTF-8 bytes. Rama 1.6.0's Nippy serializer (`taoensso.nippy$write_kw`, `nippy.clj:662`) encodes keyword UTF-8 byte length as a **signed 16-bit `short` (max `32,767` UTF-8 bytes)** and throws `ExceptionInfo: Keyword too long` at `32,768` UTF-8 bytes (`weight_proof.clj:136` wrongly states `65,535` bytes). Any valid act carrying an ASCII keyword of `32,768–65,535` chars or a multi-byte UTF-8 keyword like `25,000` `'あ'` (`25,001` chars, `75,000` UTF-8 bytes) passes `act/readable-keyword?`, `ceilings/over`, `additions/prepared`, and `declaration/check`, then blows up inside Netty/Nippy on `foreign-append!`, leaving `door/send-act` returning `{:could-not :append-cleanly, :appended :not-known}` instead of `:fit-the-ceilings`.
- **Repro:** `rh2_cluster_attack.clj c7` (section `C7c`) and `rh2_pure_attack.clj` (`10d`).
- **Observed:**
  - `ASCII 32,767 chars (32,767 B)` -> `could-not=nil ack=:gate-ran`
  - `ASCII 32,768 chars (32,768 B)` -> `could-not=:append-cleanly threw="rpl.rama.distributed.exceptions.CallbackException"` (`taoensso.nippy$write_kw: Keyword too long`)
  - `UTF-8 25,000 'あ' (75,000 B)` -> `readable-keyword?=true`, `door prepared?=true`, `declaration/check ok?=true` -> `could-not=:append-cleanly` (`Keyword too long`)

#### 5. `[run]` Law 51 / Law 43 permanent quota destruction on `>256` fallen lends (and diverges from Lean)
- **Where:** `src-store/softland/store/gate/join.clj:714-723` (`held-in-part`), `src-store/softland/store/gate/seam.clj:296-324` (`count-writes`), `src-store/softland/store/gate/seam.clj:245-251` (`policy-writes` `:makers`)
- **Mechanism:** Because nothing is written below an ended parent permission, lends that **fall** when their parent ends remain permanently counted in `[:person-count part p] :lent` and stay in `[:counted part p]`. `held-in-part` reads only the latest `lends-counted = 256` entries and unconditionally adds `(max 0 (- lent (count looked)))` as if every un-inspected lend stood. If `p3` lent 260 permissions from `L0` to `p4` and `L0` then ends, `p3` holds **0 live items**, yet `held-in-part` computes `260 - 256 = 4` forever and refuses `p3`'s writes under a limit of 4 (creating a lifetime total violating Law 51 and disagreeing with Lean's `countFor`). Worse, `p3` **cannot even end her own fallen lends** by name to recover quota because `L0` has ended (`names-hers?` refuses with `[:refused :live]`).
  - **Same pattern in `[:policy [:makers agent]]`** (`seam.clj:245-251`, `P8`): 256 fallen `:right-to-make-lanes` lends remain in `[:policy [:makers ag2]]` after `p2` ends `M1`, permanently blocking `p2` from lending a fresh `M2` to `ag2` with `:a-list-of-the-policy-over-its-ceiling`, while `p2` is refused `[:refused :live]` trying to end her own fallen lends.
- **Repro:** `rh2_pure_attack.clj` (sections `P2b` and `P8`).
- **Observed:**
  - `P2b`: `p3 :person-count={:held 0, :lent 260}`, live standing items = `0`, limit = `4` -> `p3` writes 1 row -> `[:judged [:refused :limit]]`; `p3` tries to end fallen lend -> `[:judged [:refused :live]]`.
  - `P8`: `[:policy [:makers ag2]]` count = `256` (all fallen after `M1` ended) -> lending fresh `M2` -> `[:judged [:refused :code]] :a-list-of-the-policy-over-its-ceiling`; `p2` tries to end fallen lend -> `[:judged [:refused :live]]`.

#### 6. `[run]` Complete starvation of all later waiting lanes in `waiting/wake` when one lane takes `>200 ms` per tick (plus `~113 ms/tick` CPU burn re-parsing parked acts)
- **Where:** `src-store/softland/store/module/waiting.clj:86,98-135` (`judge-first`, `looked-to`, `wake`)
- **Mechanism:**
  1. **Starvation (`waiting.clj:122-135`):** When `L0` (lexicographically first on the task) finishes judging an act after `look-for-ms` (`200 ms`) has elapsed, `judge-first` returns `*more? = true`, the inner loop exits with `*lane-done? = (not *on?) = false`, the outer loop emits `*not-looked-at = *left` with `L0` still at the head, and `looked-to` sees `(= (count lanes) (count left))` and keeps the cursor stuck at `after` (`""`). On the next tick `wake` starts at `L0` again — starving `L1..Ln` until `L0` is 100% drained (or **indefinitely** if `L0` receives `>=2` acts/sec >200 ms or `>400` fast acts/sec while waiting).
  2. **CPU amplification (`waiting.clj:86`):** `judge-first` calls `(walk/begun *rules false *thing)` on **every 500 ms tick** for every parked act, re-running full `declaration/check` + `with-texts` on up to 18 MiB / 65,536 parts forever while a lane waits.
- **Repro:** `rh2_cluster_attack.clj c12` (section `C1`) and `rh2_cluster_attack.clj c8` (section `C1b`).
- **Observed:**
  - `C1`: With 6 ready 230 ms acts in `L0` and 1 instant act in `L1`, `L0` ran **6 of 6** consecutive ticks (`[[:l0 445] [:l0 945] [:l0 1447] [:l0 1947] [:l0 2447] [:l0 2948] [:l1 3218]]`); `L1` got **0 turns** until `L0` emptied at `3,218 ms`.
  - `C1b`: 1 parked legal 15.8 MiB act ran full `seam/begin` 6 times in 2.7 s at `[113.2 115.1 98.4 116.1 107.4 111.2] ms/call` (~22% of the task thread permanently burned per parked act).

---

### P1 — Security / Integrity / Contract / Uncaught-Crash Breaks

#### 7. `[run]` `waiting/arrive` + `keeps-its-turn?` lets a form-refused act cut ahead of a waiting valid act with the same `act-id`, returning a false terminal `:not-mine`
- **Where:** `src-store/softland/store/module/waiting.clj:64-72`, `src-store/softland/store/gate/seam.clj:587-590,614-619`, `src-store/softland/store/module/door_reads.clj:49-53,77-86`
- **Mechanism:** Valid `act1` (with `act-id = A1`, stamped ahead of copy) parks in `$$waiting[L]` with no entry in `$$streaming-ids`. A form-refused thing `bad1` with the same `act-id = A1` (`:facts 7`) has `keeps-its-turn? = false`, cuts ahead of `act1`, and writes `[:entry L [:form A1] {:word :malformed :digest D_bad ...}]`. Calling `door/answer-of` for valid `act1` immediately gets `{:answer :not-mine}` (terminal; stops polling!), even though `act1` is still in `$$waiting[L]` and becomes `{:answer :accepted}` once the base point arrives. Separately (`P6`), a second malformed thing with the same `act-id` overwrites the first's `[:form A1]` digest, and malformed things still write unbounded `[:form act-id]` entries into `$$streaming-entries` even after `act-id` is already held in `$$ids`.
- **Repro:** `rh2_cluster_attack.clj c12` (section `C2`) and `rh2_pure_attack.clj` (section `P6`).
- **Observed:**
  - `C2`: `valid-a parked -> {:answer :nothing-yet}` -> `bad-a` sent via door -> `answer-of(valid-a)` WHILE STILL WAITING = **`{:answer :not-mine}`** -> after base point arrives, `answer-of(valid-a)` = **`{:answer :accepted, :stamp {:base 4, :edition 1}, :time 10}`**.
  - `P6`: `bad2` clobbered `bad1`'s digest in `[:form id]`; sending `bad1` after `good` was taken still wrote `[:form id]`.

#### 8. `[run]` `standing-of-hers?` 128× storage-quota bypass (attacker with zero standing keeps up to 32 MiB per refused act in `$$things`)
- **Where:** `src-store/softland/store/gate/seam.clj:631-637,650-651`
- **Mechanism:** `standing-of-hers?` only checks `(and it (= who (:holder it)) (nil? (get have [:entry [:ended id]])))` — it checks neither `:kind` nor whether the item actually stands (parent chain not ended, latest of slot, non-empty narrowed rights). An attacker with **zero standing** in the lane can name any of: (a) an old `:row` she once wrote, (b) a fallen `:lent` whose parent was ended, (c) a replaced `:limit`/`:setting`, or (d) a permission narrowed to `{:see false :write false :give false}`, raising her refused-act retention bound in `$$things` from 256 KiB (`:none`) to **32 MiB** (`:standing`).
- **Repro:** `rh2_pure_attack.clj` (section `P3`, 400 KiB payload).
- **Observed:** Control (`stands-on []`) -> `kept-in-things?=null not-kept=:too-heavy`; old row ID, fallen lend ID, and narrowed-to-none permission -> all 3 gave **`kept-in-things?=true not-kept=null`**.

#### 9. `[run]` Early `:thing-bytes` ceiling refusal takes `24.95–27.31 ms` median (worst `48.25 ms`) on 32-task `Store`, breaking Sentence 20's `<10 ms` bound
- **Where:** `src-store/softland/store/door/ceilings.clj:211` (`scalar-bytes`), `src-store/softland/store/door/text.clj:492-517` (`quoted-count` / `utf8-count*`), `test-store/softland/store/weight_proof.clj:132-133`
- **Mechanism:** `weight_proof.clj` only tested `:thing-bytes` strings whose `.length` alone exceeded `25,165,824`, triggering the O(1) `(> (.length s) left)` shortcut at `ceilings.clj:211`. A string with `.length <= 25,165,824` whose escaped/UTF-8 byte length exceeds `25,165,824` (e.g., `24.5M 'a' + 0.5M '"'` or `9M '€'`) bypasses the shortcut and forces `text/quoted-count` to scan the entire string without an early-exit `left` bound!
- **Repro:** `rh2_cluster_attack.clj c7` (section `C7b`) and `rh2_pure_attack.clj` (`10a`).
- **Observed (32-task `Store`, 11 warm rounds):**
  - `24.5M 'a' + 0.5M quotes`: **median `24.95–27.31 ms`, worst `48.25 ms`** (limit `<10 ms`).
  - `9M '€'` (`27M` UTF-8 bytes): **median `14.38–21.67 ms`, worst `22.30 ms`** (limit `<10 ms`).

#### 10. `[run]` Uncaught exceptions escape `seam` (crashing Rama workers) from unguarded `(:copies edition)` and unguarded `(long n)` in `read-over?` / `keys/address`
- **Where:** `src-store/softland/store/gate/seam.clj:675-676` (`settled`), `seam.clj:118-122` (`read-over?`), `seam.clj:697,718` (`over-a-ceiling?`), `src-store/softland/store/record/keys.clj:50` (`address`)
- **Mechanism:** Despite `seam.clj`'s contract ("An edition or a fold that throws on an act refuses it in the code's name"), (a) `((:copies edition) ctx have effects)` inside `settled` is **not** wrapped in `guarded`, and (b) `read-over?` calls `(long n)` **outside** `guarded` (throwing NPE on `[:first k nil]`), while `[:at-or-below k nil]` passes `read-over?` completely and throws NPE on `(long n)` inside `keys/address` during `walk/decide` (note: in-memory `mem/at-or-below` checks `(some? n)` and masks this difference!).
- **Repro:** `rh2_pure_attack.clj` (section `P4` & `P4b`).
- **Observed:**
  - Throwing `(:copies edition)` -> uncaught `clojure.lang.ExceptionInfo: copies-boom` escaped `seam/step`.
  - `[:first [:x] nil]` -> uncaught `java.lang.NullPointerException` escaped `seam/step`.
  - `[:at-or-below [:x] nil]` -> `[read]` passes `seam/read-over?` and throws NPE in `keys/address:50` on Rama.

#### 11. `[run]` `rules/faults` accepts malformed edition tables (`0`, `-5`, `0.5`, missing `:needs`/`:judge`) and `pins_proof/moved` silently passes editions with no fixture file or broken `:sight`
- **Where:** `src-store/softland/store/gate/rules.clj:27-37` (`newest`, `faults`), `test-store/softland/store/pins_proof.clj:40-44,97-104` (`digest-of`, `moved`)
- **Mechanism:**
  - `rules/faults` checks `(range 1 (inc (newest table)))` so extra keys `<= 0` (`0`, `-5`) or non-integer keys `< newest` (`0.5`) return `[]` (valid!). It never validates `fn?` on `:needs`/`:judge`/`:sight` (`{1 {:edition 1 :sight true}}` returns `[]` and deploys broken!). Non-numeric keys (`:foo`) throw `ClassCastException` inside `reduce max`.
  - `pins_proof/moved`: when `(file-of n)` does not exist, `kept` is `nil`, so `(not= (:digest nil) (when nil ...))` evaluates `(not= nil nil)` -> **`false`**, silently passing an unpinned edition (directly contradicting its docstring "those with no fixture among them").
  - `pins_proof/digest-of` never exercises `(:sight edition)`: replacing `sight/edition-1` with `(constantly {:may-see? true})` leaves edition 1's pin 100% green.
- **Repro:** `rh2_pure_attack.clj` (section `P5`).
- **Observed:** `rules/faults` returned `[]` for `0`, `-5`, `0.5`, and `{1 {:edition 1 :sight true}}`, and threw `ClassCastException` on `:foo`; `pins/moved` returned `[]` for `{1 ed1 2 ed2}` (no `edition_2.edn`) and for broken `:sight`.

---

### P2 — Griefing / Edge Cases / Proof Gaps

#### 12. `[run]` Single attacker with `:give` + 256 unrecorded agents permanently leaks Victim's `:person-count` via `persons-of-a-cell = 256`
- **Where:** `src-store/softland/store/gate/seam.clj:261-266,291` (`persons-of-a-cell`, `cell-writes`), `src-store/softland/store/gate/allowed.clj:220` (`count-root`)
- **Mechanism:** Unrecorded agent UUIDs count against themselves under `count-root`, so one attacker with `:give` can create 256 unrecorded agents, lend to them, and fill `(:held cell)` on a shared cell to 256. Each subsequent un-replaced write by Victim into that cell increments Victim's `:person-count` without being recorded in `(:held cell)`; when the cell is later replaced, Victim's row is gone (`0` live rows) yet Victim's `:person-count` never decrements, locking Victim out of the entire part (even fresh cells!) under any limit. (Note: conservative overcount past 256 was accepted in the 17 Dec addendum, so ranked P2, but the single-attacker amplification via unrecorded agents makes it trivial to weaponize.)
- **Repro:** `rh2_pure_attack.clj` (section `P7`).
- **Observed:** After 3 rounds, Victim has `0` live rows anywhere in Part A (`limit=3`), writes to a fresh cell -> `[:judged [:refused :limit]] {:limit 3}`.

#### 13. `[read]` `waiting/wake` minor operational hazards: overlapping ticks via yield, orphan `$$waiting-lanes` entry, and `%tick` accumulation on `hop? = true`
- **Where:** `src-store/softland/store/module/waiting.clj:80-91,113-135`, `src-store/softland/store/module/streaming_gate.clj:55-64`
- **Mechanism:**
  1. When `judge-first` pops the last act of a lane just as `200 ms` expires (`*on? = true`, `time-left? = false`), `$$waiting[L]` is empty `{}` while `$$waiting-lanes["lanes"][L]` remains `true` until the next tick (and if count is a multiple of 256, the wrap tick does 0 work).
  2. If a `wake` yields at `(yield-if-overtime)` and another event runs `>500 ms` so a second `wake` runs and advances `looked-to`, the first `wake` resumes and clobbers `looked-to` back to an earlier value.
  3. On `hop? = true` (microbatch), `*waiting-tick` accumulates multiple ticks during slow catch-up batches, invoking `wake` N times back-to-back in one microbatch on every task (`|all`), with wall-clock `System/nanoTime` gating how many acts drain per microbatch.
  4. In `arrive`, duplicates of already-judged acts arriving while a lane waits bypass `$$ids` and append duplicate copies into `$$waiting[L]`.

#### 14. `[read]` Cluster proof blind spots (`gates_proof`, `second_run_proof`, `weight_proof`)
- **Where:**
  - `test-store/softland/store/gates_proof.clj:447`: `all-refused?` drops the return value of its first check `(#{:refused-unheld :judged} ...)` (not wrapped in `and`), so even `[:waits ...]` or `nil` passes; red checks for Sentences 11 & 13 run only in memory, not on the cluster; `Uneven` never tests starvation or `[:form]` cut-ahead; `hostile` never tests unheld `:rules-edition` or non-plain maps.
  - `test-store/softland/store/second_run_proof.clj`: zero strays/hostile records on `hop? = true` and zero unheld editions on `*microbatch-depot`.
  - `test-store/softland/store/weight_proof.clj:79-91,132-139`: tests only depth-0 gives / depth-1 lends with 0 narrowings (missed Break #3); tests `:thing-bytes` only via `.length > 25,165,824` (missed Break #9); documents wrong Nippy keyword limit `65,535` instead of `32,767` (missed Break #4).

---

## 3. What Held Across the 5 Surfaces

1. **`waiting.clj` & `streaming_gate.clj`:**
   - **Act ordering under concurrent `arrive` + `wake` with `(yield-if-overtime)` (`[read]`/`[run]`):** `judge-first` is a `deframafn` (cannot yield), so reading the head of `$$waiting[L]`, judging via `walk/decide`, and deleting `n` happen atomically in one event; `arrive` cannot jump ahead of a valid waiting act.
   - **Worker crash / replay deduplication (`[read]`):** Replayed acts put into `$$waiting` twice are harmlessly deduped via `$$ids` when drained.
   - **`hop? = true` nil-lane strays (`[run]`, `C3`):** `(|hash nil)` in Rama 1.6.0 routes cleanly without throwing; `SecondHopAtk` (4 tasks) processed 6 nil-lane strays on both depots, counted `{"strays no-lane" 6}` on each, and matched `FirstAtk` with `0` non-stray diffs.
2. **`microbatch_gate.clj`:**
   - **`(completable-future> (never *settled) :> *never)` (`[run]`, `C4` & `C4b`):** Held cleanly! While `microbatch-gate` blocked on unheld `:rules-edition 99`, `streaming-gate` stayed live (`:accepted`), an `ed1` policy change batched *before* `ed99` rolled back cleanly with **zero** `$$copy` leakage on all 4 tasks, and `rtest/update-module!` to an edition-99-capable module recovered cleanly (after waiting ~29.4 s for the in-flight microbatch phase timeout) and committed both acts in order (bumping the trailing `ed1` act to edition 99 per Law 7).
   - **Multi-act base batch (`[run]`, `C5`):** Rapid burst of 20 base acts (10 policy points modifying `:cap`) produced identical `$$copy` on all 4 tasks matching the pure step.
3. **`seam.clj` folds & `digest/weighed`:**
   - `digest/weighed` is never called on over-ceiling acts (only in `to-the-judge` after `declaration/check` passes) (`[read]`).
   - 1-for-1 key rotation at 256 keys passes `over-long-list?` (`[read]`); non-list fixed policy maps (`:pace`, `:distances`, `:key`) cannot exceed 256 keys (`[read]`).
   - `dissoc stamp-parts` before `ceilings/over` is not exploitable via oversized stamps because `as-shape` checks scalar/small shapes on `stamp-parts` without walking arbitrary collections and `what-was-sent` strips `beside-parts` (`[read]`).
   - Replacing a cell with `>16` (`rows-of-a-cell`) un-replaced rows decrements all live rows tracked in `:held` and evicts the 16 live index entries cleanly (`[read]`).
4. **`record/keys.clj`, `record/tables.clj`, `module/walk.clj`, `module/door_reads.clj`:**
   - **Key collisions & canonicalization (`[run]`, `P9`):** 0 collisions across 82 distinct key shapes (and across 2 lanes), canonical equality across `int`/`long`/`short`/`byte`, 0 `stray-key` clashes, and 0 `rows/ends-of` boundary bugs across special keyword characters (`!`, `'`, `#`, etc.).
   - **`walk/read-at` with `n = 0` (`[run]`, `C6`):** `[:first k 0]` and `[:last k 0]` work cleanly on Rama 1.6.0 without throwing.
   - **`door-read` / `depot-of-lane` / `answer-by-act-id` (`[run]`, `C5`/`C6`):** Handle empty `$$copy`, populated `:pace`/`:distances` atomically at the exact base point, and `nil`/non-UUID arguments cleanly without throwing.
5. **Rama serialization control (`[run]`, `C7d`):**
   - A 1 MiB String (max legal `:value-bytes`) sends via `door/send-act` and commits cleanly on 32-task `Store` in `22.7–24.8 ms` (unlike keywords, strings are not capped at 32 KiB in Nippy).

### `rama-pitfalls` & `design-pitfalls` summary on H2 (`b19682b1`)
- **`rama-pitfalls`:** Items 1–8, 10–11, 13 mostly PASS (event boundaries, ownership, back-arrow, ID determinism, ack semantics, stream/microbatch split, `|hash` locality); **FAIL** on Item 9 (unbounded `[:form act-id]` top-level entries in `$$entries` + un-deduped `$$waiting` duplicates), Item 12 (`index-writes` refusing writes; `standing-of-hers?` granting 32 MiB retention without standing; `[:form]` cut-ahead), Item 14 (unguarded `(:copies edition)` and `read-over?`/`keys/address` NPEs; Nippy 32,767 B keyword throw), and Item 15 (weak test coverage on `weight_proof`, `gates_proof`, `second_run_proof`, `pins_proof`).
- **`design-pitfalls`:** Conflations found: (1) `seam/next-fold` conflates verdict-required folds (`writes`) with advisory read-only index folds (`index-writes`) under one read ceiling (Break #1, Law 14); (2) `join/needs` conflates "act sits in a part" with "act is subject to a limit" (Break #2, Law 19); (3) `standing-of-hers?` conflates "any un-ended item with `:holder = who`" with "actually standing permission" (Break #8); (4) `ceilings.clj` conflates UTF-16 char count with Nippy's UTF-8 byte serialization limit (Break #4).

---

## 4. Exact Items to Add to `H4` (`H-mend`)

1. **Decouple `index-writes` from the verdict's read/round ceiling (`seam.clj:705-719`)** [Break #1, P0]:
   - Run `writes` to completion first; never let `index-writes`'s reads count toward refusing the act. If `index-writes` needs reads beyond the budget or exceeds its own small read cap (or throws), emit `(stale-index lane (:starts effects))` and still take the act (Law 14).
   - Also reserve/account for `writes` (`cell-writes`) reads or give `:folds` its own bounded budget separate from `:judge` so a `:taken` verdict with 1,024 non-replacing rows cannot be flipped to `[:refused :code]` after `:judge` passes.
2. **Do not load `[:person-count]` / `[:counted]` for level-0/level-1 acts — and short-circuit when `held + lent + starting <= limit` (`join.clj:219-226`)** [Break #2, P0]:
   - Only read `[:person-count]` when the act actually starts at least one counted kind (`:row`, `:given`, `:lent`, `:release`) — never for revokes (`:ends`-only) or controls (`:limit`, `:setting`, `:narrowing`).
   - Only read `[:last [:counted place root] lends-counted]` when `(< limit-in-force (+ held lent starting))`, so acts cleanly below the limit pay 0 lend-chain reads.
3. **Eliminate O(N²) rebuilds in `stands` / `join` (`join.clj:640-667`, `stands.clj:207-216,290-314,654-715`)** [Break #3, P0]:
   - Index narrowings by `:from` once in `stands/context` (`:narrowings-by-from`) so `narrowed` is O(1) instead of O(|started|).
   - Expose/use prebuilt `b-ctx` (and check `names-why` once per act, not once per start/end!) across all `start-backed?` and `end-backed?` calls in `join/standing`.
   - Re-verify `C7a-warm` drops from `3,489 ms` to `<500 ms` on 32-task `Store`, and add this act shape to `weight_proof.clj`.
4. **Cap keyword UTF-8 bytes at `<= 32,767` in `ceilings.clj` / `declaration.clj` (`ceilings.clj:102,232-239`)** [Break #4, P0]:
   - Check keyword UTF-8 byte length (name + `/` + ns) against `<= 32,767` (or lower `:token-text` and enforce UTF-8 bytes, not just UTF-16 chars) so `door/send-act` rejects Nippy-unserializable keywords with `:fit-the-ceilings` instead of crashing `foreign-append!`. Fix `weight_proof.clj:136` comment & test 32,768 B ASCII and 25,000-`'あ'` UTF-8 keywords.
5. **Fix fallen-lend quota drift (`>256` fallen lends) & fallen `:makers` lockout (`seam.clj:245-251,296-324`, `join.clj:714-723`)** [Break #5, P0]:
   - For `[:policy [:makers h]]`: filter out fallen lends (whose `from` is no longer in `[:policy [:makers pp]]`) during `policy-writes` before checking `over-long-list?` (or prune on parent `:maker` end since the base holds all `:makers` entries in policy).
   - For `[:counted part root]` / `:person-count`: either allow a sender/giver to prune/gc fallen entries (or lazily prune dead entries from `[:counted]` / decrement `:lent` when `held-in-part` discovers fallen lends, or reconcile the 256 window with Law 51 / Lean `countFor` explicitly — if a ceiling on live+unpruned lends per person per part is kept as a deliberate floor, put it to Sid as a decision rather than silently diverging from Lean).
6. **Fix `waiting/wake` starvation & `walk/begun` CPU burn (`waiting.clj:86,98-135`)** [Break #6, P0]:
   - Advance `looked-to` past `(first *left)` whenever at least 1 act was judged in that lane and `time-left?` expired (round-robin fairness across waiting lanes instead of sticking at `after`), and delete empty `$$waiting[L]` / `$$waiting-lanes["lanes"][L]` immediately after popping the last item in `judge-first` instead of waiting for a second empty iteration.
   - Do not re-run full `declaration/check` + `with-texts` on every 500 ms tick for already-validated waiting acts: either check the lane's head `:base-point` / `:rules-edition` against `$$copy` / `rules` before calling `walk/begun`, or store the minimal wake-check metadata beside the parked thing.
7. **Fix `keeps-its-turn?` / `[:form act-id]` cut-ahead & overwrite (`waiting.clj:64-72`, `seam.clj:587-590`)** [Break #7, P1]:
   - Do not overwrite an existing `[:form act-id]` entry (first arrival wins, or read `[:held act-id]` + `[:form act-id]` before writing `[:form act-id]`, and never write `[:form act-id]` if `act-id` is already held in `$$ids` or waiting in `$$waiting[L]`). Consider bounding/pruning `[:form act-id]` (or not keeping unbounded `[:form]` entries in `$$entries` permanently).
8. **Tighten `standing-of-hers?` (`seam.clj:631-637`)** [Break #8, P1]:
   - Require `it` to be a permission/ownership/hand (`#{:ownership :given :lent :hand}`), actually standing up its lend chain (`(:stands? line)` / not fallen), and holding at least one right (not narrowed to all-false, not a row or replaced slot item).
9. **Bound `text/quoted-count` with `left` early-exit (`door/text.clj:512-517`, `door/ceilings.clj:211`)** [Break #9, P1]:
   - Pass `left` into `quoted-count` / `utf8-count*` so scanning stops as soon as `total > left` (and check `(* 2 (.length s))` or scan chunks with early abort). Add `24.5M 'a' + 0.5M '"'` and `9M '€'` to `weight_proof.clj` and confirm `<10 ms`.
10. **Guard `(:copies edition)` and validate read shapes inside `guarded` (`seam.clj:118-122,675-676,693-719`)** [Break #10, P1]:
    - Wrap `((:copies edition) ctx have effects)` in `guarded` (or compute copies inside `next-fold` before `settled` so a throw refuses the act cleanly as `:a-fold-threw` instead of crashing the worker).
    - Check `(int? n)` in `read-over?` for `:first`, `:last`, `:at-or-below`, and wrap `over-a-ceiling?` / `read-over?` safely so malformed edition read specs never throw out of `seam`.
11. **Harden `rules/faults` and fix `pins_proof/moved` + pin `:sight` (`rules.clj:27-37`, `pins_proof.clj:40-44,97-104`)** [Break #11, P1]:
    - In `rules/faults`: reject non-integer or `< 1` keys (`(not (and (int? n) (pos? n)))`), reject editions missing `fn?` `:needs` / `:judge` / `:sight`, and guard `newest` against non-numeric keys.
    - In `pins_proof/moved`: fix `:when (or (nil? kept) (not= (:digest kept) (digest-of editions kept)))` so a missing fixture fails red as documented, and include `(:sight edition)` checks in `digest-of`.
12. **Close proof gaps (`gates_proof.clj:447`, `second_run_proof.clj`, `weight_proof.clj`)** [Break #14, P2]:
    - Wrap both assertions in `gates_proof/all-refused?` inside `(and ...)`; add nil-lane strays to `second_run_proof.clj` (`hop? = true`); add the unheld-edition rollback/update check; add `C1`, `C2`, `C7a-warm`, `C7b`, `C7c` regressions to the proofs.

---

## 5. What Was Run, Checked, and Not Checked

### Run (all inside `/mnt/data/projects/research/softland/reviews/rh2-b19682b1/`)
- **Pure Clojure attack suite (`rh2_pure_attack.clj`):**
  `clojure -Sdeps '{:aliases {:atk {:extra-paths ["."]}}}' -M:store:atk -m rh2-pure-attack`
  - Exercised P1 (`index-writes` Law 14 & `:folds` ceiling), P2a (depth-7 and approved depth-11 level-0 revokes), P2b (>256 fallen lends), P3 (`standing-of-hers?` bypasses), P4/P4b (unguarded `:copies` & malformed read shapes), P5 (`rules/faults` & `pins_proof/moved`), P6 (`[:form]` clobber/pollution), P7 (256 unrecorded agents + `persons-of-a-cell`), P8 (256 fallen `:makers` lockout), P9 (82-key collision fuzzing + `rows/ends-of`), P10a/b/c/d (pure timing + UTF-8 keyword).
- **Rama 1.6.0 IPC cluster attack suite (`rh2_cluster_attack.clj`), all run under `flock /mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`:**
  - `c12 c3`: `UnevenAtk` (`C1` starvation, `C2` `[:form]` cut-ahead race) and `FirstAtk` + `SecondHopAtk` (`C3` `hop? = true` with 6 nil-lane strays on both depots).
  - `c4 c56`: `NeverTestV1` -> `NeverTestV2` (`C4` unheld edition 99 `never`-future + `update-module!` recovery), `ZeroReadMod` (`C5` `door-read` empty/populated/nil + 20-act base burst; `C6` `[:first/:last k 0]` on Rama 1.6.0).
  - `c7`: 32-task `Store` (`C7a` O(N²) legal act, `C7b` early `:thing-bytes` refusals over 12 rounds, `C7c` Nippy `write_kw` 32,767 vs 32,768 vs 65,535 vs 75,000 B, `C7d` 1 MiB String control).
  - `c8`: `NeverTestV1` (`C4b` `ed1` before `ed99` rollback in one microbatch), `Store` (`C1b` `wake` CPU burn on 1 parked 15.8 MiB act), 32-task `Store` (`C7a-warm` 3 warm rounds all `>3.4 s`).

### Read & Audited
- `git diff --stat b3d37448..1ddb670f` and `1ddb670f..b19682b1`; `H-report.md` (H1, H1b, H2, H3); `H-design.md`; `H-design-note.md` (incl. 17 Dec addendum on `main`); `proofs/LAWS.md` (sixth pass).
- Full source reads of `module.clj`, `module/{waiting,streaming_gate,microbatch_gate,walk,door_reads,lane_reads}.clj`, `record/{tables,keys,in_memory,rows}.clj`, `gate/{seam,join,join_forms,rules,stands,allowed,live}.clj`, `door/{declaration,digest,ceilings,text,weight,ids,additions,words}.clj`, `door.clj`, `act.clj`.
- Full proof reads of `gates_proof.clj`, `second_run_proof.clj`, `weight_proof.clj`, `pins_proof.clj`, `seam_proof.clj`, `hand.clj`, `cluster_hand.clj`.

### Not Checked
- Real multi-node Rama cluster (two-node replication, `worker.max.direct.memory.size` sizing for 15 PStates on 32 tasks, cold-SSD RocksDB latency).
- Worker thread stack exhaustion at `-Xss1m` (default Linux JVM thread stack) vs `-Xss16m` (`deps.edn` test alias) on depth-256 collections.
- H3 read-path surfaces (`read_path/*`, `gate/sight.clj` internals), which are separately covered by `RH3`.
- Re-running the existing unmodified store test suites (`gates_proof`, `second_run_proof`, `weight_proof`, `pins_proof`, `seam_proof`) — focused exclusively on adversarial break runs.
