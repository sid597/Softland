# RH3 — Adversarial Review of Brief H, Part H3 (`b19682b1`, Read Path & Index)

Reviewed `git diff 1ddb670f..b19682b1` on a clean archive at `/mnt/data/projects/research/softland/reviews/rh3/` (no edits to `/mnt/data/projects/Softland` or `/mnt/data/projects/Softland-path2-module`).

Runnable repro scripts kept in `/mnt/data/projects/research/softland/reviews/rh3/`:
- `rh3_attack_pure.clj` — pure Clojure attacks (no cluster)
- `rh3_attack_ipc.clj` — Rama `InProcessCluster` attacks (run under `cluster.lock`)

---

## 1. Verdict

**`merge after named changes`**

The core live-read fence math (`live.clj`), Rama proxy sharing/teardown (`read_path.clj`), single-turn lane-task reads (`lane_reads.clj`), and byte-for-byte preservation of `archive-2026-12-20:src-store/README.md`'s "Decisions of …" sections all held under hard adversarial testing. However, H3 introduces **4 P0 breaks**, **6 P1 breaks**, and **4 P2 breaks** — including a Law 14 / Law 4 / Law 6 violation where `index-writes` flips a taken act's durable verdict to `:refused`, a permanent blinding DoS + Law 36 existence leak via `:too-many-permissions`, a multi-tenant live-read kill switch where 25 co-readers kill an owner's live read, and a `page-of-cells` `chars` bypass that returns >52 MiB in a single `read-once` (>1.1 s task stall) and bypasses `fits?`. All P0 and P1 items below should land in `H4` (`H-mend`) and be re-verified against `rh3_attack_pure.clj` and `rh3_attack_ipc.clj` before merge.

---

## 2. Breaks Ranked Worst First

### P0 — Must fix before merge / Act 1

#### P0-1. `[run]` Law 14 / Law 4 / Law 6 violation: `index-writes` extra reads flip a lawfully taken act to `[:refused :code]`
- **Where:** `src-store/softland/store/gate/seam.clj:586-594` (`next-fold`), `seam.clj:365-374` (`rights-point`), `seam.clj:435-448` (`index-writes`).
- **Mechanism:** `next-fold` merges `index-writes`'s missing reads (`wants`, which includes `[:entry [:rights-point pl]]` and `[:entry [:rights-point :owners]]` — keys that `writes` NEVER reads) into `missing` (line 588) and checks `(over-a-ceiling? state missing)` (line 593). When an act's judge + verdict folds sit at `8,191`–`8,192` reads (just inside `seam/ceilings :reads 8192`), `index-writes`'s 2 extra reads push the total past `8,192` and `next-fold` calls `(refuse {:why :reads-over-a-ceiling})`, **flipping the durable verdict from `:taken` to `[:refused :code]`**. Worse, changing or adding an index fold on a second run (Law 4 / Law 6) changes durable verdicts of already-judged acts.
- **Repro (`[run]`):** `rh3_attack_pure.clj` Attack 1, run via `clojure -M:store -e '(load-file "rh3_attack_pure.clj")'` at the **real** `8,192` ceiling (zero redefs on `seam/ceilings`):
  ```text
  REAL default seam/ceilings (8192) EXACT HIT:
    {:k 908, :nrows 6,
     :no-idx-ans   [:judged :taken],          :no-idx-reads 8191,
     :with-idx-ans [:judged [:refused :code]], :with-idx-why :reads-over-a-ceiling, :with-idx-reads 8182}
  ```
- **Why this violates Law 14:** Law 14 states *"An index fold never refuses or delays a write: a write never waits for a fold and never fails because of one. A fold that fails marks only its own index stale."* If `index-writes` exceeds its own read budget or throws, it must emit `stale-index` and NEVER refuse the act or alter `:reads` accounted against the verdict.

#### P0-2. `[run]` Permanent reader blinding (`:too-many-permissions` DoS) + Law 36 existence leak (including beneath unseen layers)
- **Where:** `src-store/softland/store/gate/seam.clj:337-351` (`holding-writes`), `src-store/softland/store/gate/sight.clj:24-35, 81-101` (`sees`), `src-store/softland/store/read_path.clj:153` (`facts-once`), `src-store/softland/store/read_path.clj:339-341` (`looked-at!`).
- **Mechanism:** Four compounding defects:
  1. **Dead lends & narrowed-off permissions stay in `[:sees holder pl]` forever:** `holding-writes` removes a permission from `[:sees]` only when ended by name; a lend whose parent ended stays in `[:sees]`, and a permission narrowed to `{:see false}` or `:exact` stays in `[:sees]`. `sight/sees` reads only the latest `permissions-read` (`256`) entries. Any collaborator `p3` with `:give` on part `P` can lend 1 self-parent, lend 256 permissions from it to victim `p4` in one act, and end the parent — permanently pushing `p4`'s valid standing permission past entry #256 and blinding `p4` (`{:sees :too-many-permissions}`) on both `read-once` and `read-live`.
  2. **`:anyone` and `:anyone-signed-in` share one run `[:sees :everyone pl]`:** 256 `:anyone-signed-in` gives on part `P` push an older `:anyone` give past #256, blinding `:not-signed-in` (`{:sees :too-many-permissions}`) on a public part.
  3. **Law 36 part-existence leak to strangers:** If `:everyone` has 256 narrowed-off permissions on part `P` (or a stranger `p5` was spammed with 256 dead lends), `p5` and `:not-signed-in` get `{:could-not :too-many-permissions}` on existing part `P` vs `:not-shown` on non-existent `:ghost`, directly breaking *"Where she may not see a part, the answer is the same as for one that does not exist"* (`MODEL.md`, Law 36).
  4. **Beneath-unseen-layer leak in multi-layer `read-once` AND `read-live`:** In `facts-once` (`read_path.clj:153`), `:too-many-permissions` is checked across ALL layers BEFORE `answer/reached` stops at layer 0 (`:not-shown`) when `:past-what-is-not-shown false`. Likewise in `read-live` (`read_path.clj:339-341`), layer 1 returning `:too-many-permissions` OR `fits = false` kills the live read with `{:could-not :too-many-permissions :lane L2 :part P2}` or `{:could-not :serve-a-read-that-large :lane L2 :part P2}` even when layer 0 is `:not-shown` and layer 1 should be `:beneath-one-not-shown`.
- **Repro (`[run]`):**
  - `rh3_attack_pure.clj` Attack 2a/2b/2c:
    ```text
    2a. Victim p4 BEFORE attacker p3's dead-lend spam: :yes rows= 1
    2a. Victim p4 AFTER  attacker p3's 256 dead lends: {:sees :too-many-permissions}
    2b. :not-signed-in on public :anyone part BEFORE 256 :anyone-signed-in gives: :yes
    2b. :not-signed-in on public :anyone part AFTER  256 :anyone-signed-in gives: {:sees :too-many-permissions}
    2c. stranger p5 on existing part P: {:sees :too-many-permissions} | on non-existent :ghost: {:sees :no}
        :not-signed-in on existing P:   {:sees :too-many-permissions} | on non-existent :ghost: {:sees :no}
    ```
  - `rh3_attack_ipc.clj` IPC-1 (under `cluster.lock`):
    ```text
    1a. read-once beneath unseen layer (target exists w/ 256 narrowed): {:part ..., :lane ..., :could-not :too-many-permissions}
        read-once beneath unseen layer (target :ghost):                {:left-out [{... :why :not-shown} {... :why :beneath-one-not-shown}], :places {}}
    1b. read-live beneath unseen layer (target :too-many-permissions): {:part ..., :lane ..., :could-not :too-many-permissions}
    1c. read-live beneath unseen layer (layer 1 > :rows-of-one-live-read 5): {:part ..., :lane ..., :most 5, :could-not :serve-a-read-that-large}
    ```

#### P0-3. `[run]` Multi-tenant live-read kill switch: 25 co-readers kill an owner's live read on any rights move
- **Where:** `src-store/softland/store/read_path.clj:335-355` (`looked-at!`, `look-at-rights!`), `src-store/softland/store/read_path/query.clj:64` (`:askers-of-one-check 32`), `src-store/softland/store/read_path/lanes.clj:150-157, 265-267` (`sees-answer`, `most-reads 8192`).
- **Mechanism:** When a part's rights-point moves, `look-at-rights!` batches up to `32` askers into ONE `ask-a-lane {:ask :sees}` query that shares one `most-reads` (`8,192`) budget across all 32 askers. Each asker's `first-look` reads up to `16` permissions, and each depth-6 lend chain takes `7 × 3 = 21` reads (`16 × 21 = 336` reads/asker; at depth 8, `432` reads/asker; with H4's planned `:chain-ceiling 16`, `816` reads/asker). With just 25 co-readers (<= 32) plus the lane owner (26 total), the shared `:sees` batch exceeds `8,192` reads, returns `{:threw "more reads than a question may take"}`, and `looked-at!` (line 338) calls `end-read!` on **every reader in the batch — terminating the lane owner's live read** with `:because :a-check-failed`. Note `read_path_pure_proof.clj:424` explicitly claims *"one asker's many permissions do not make another's check dear"*, which this falsifies.
- **Repro (`[run]`):**
  - `rh3_attack_pure.clj` Attack 3:
    ```text
    Solo owner :sees -> {:point 175, :at 0, :stale false, :sees #{:person.2}, :too-many #{}, :ask-alone #{}}
    Batch of 26 (<= 32) legitimate readers + owner :sees -> {:threw "more reads than a question may take"}
    ```
  - `rh3_attack_ipc.clj` IPC-2 (end-to-end on Rama IPC):
    ```text
    Opened owner + 25 live reads -> open-count: {:live-reads 26, :pushes 3} owner opened?: true
    After 1 harmless permission grant on part A:
      OWNER live read ended? -> {:lane ..., :threw "more reads than a question may take", :because :a-check-failed, :could-not :keep-the-read-live}
      Victims ended: 25 of 25
    ```

#### P0-4. `[run]` `page-of-cells` ignores `chars` limit when `(< (count some) n)` — enables >52 MiB single-answer task stalls (>1.1 s) AND bypasses live-read `fits?`
- **Where:** `src-store/softland/store/read_path/lanes.clj:81-91` (`page-of-cells`), `lanes.clj:146-148` (`fits?`), `src-store/softland/store/read_path.clj:131-135, 144-160` (`chars-of-a-layer`, `facts-once`).
- **Mechanism:** In `page-of-cells`:
  ```clojure
  (cond (< (count some) n) {:entries got}
        (and (<= (count got) (long most)) (not (neg? left))) (recur ...)
        :else ...)
  ```
  Line 87 checks `(< (count some) n)` **before** checking `(neg? left)`! Whenever the final step returns fewer than `a-step` (`128`) rows, `page-of-cells` returns ALL accumulated rows with `:next nil` regardless of how negative `left` is:
  - A single part with `50` rows × `50k` chars (`2.5 MiB`) queried with `:chars 10000` returns all `2.5 MiB` (`:next nil`).
  - A single part with `340` rows × `55k` chars (`18.7 MiB > 16 MiB` `texts-of-one-answer`) returns all `18.7 MiB` in `read-once` AND causes `fits?` to return **`true`**, so `read-live` opens a Rama proxy and streams all `18.7 MiB` over the wire before `on-callback` aborts it!
  - Multi-layer amplification: `chars-of-a-layer` sets a floor of `1 MiB` per layer, and each layer with `120` rows × `55k` chars (`6.6 MiB`) bypasses its `chars` budget via `(< 120 128)`. Just **8 layers** on one lane returned **52.8 MiB** in a single `read-once` and stalled the lane's single-threaded task for **1,136.8 ms** (scales to >400 MiB and >8 s at `max-layers-of-one-read 65`, even for `:not-signed-in` if the parts are given to `:anyone`).
- **Repro (`[run]`):**
  - `rh3_attack_pure.clj` Attack 7:
    ```text
    50 rows x 50k chars with :chars 10,000 -> returned 50 rows, 2500100 chars, :next= nil
    340 rows x 55k chars (18.7 MB > 16 MiB cap) ->
      read-once :rows returned: 340 rows, 18700680 chars, :next= nil
      live-read :sees :fits -> true (TRUE even though 18.7 MB > 16,777,216!)
    ```
  - `rh3_attack_ipc.clj` IPC-3 & IPC-7b:
    ```text
    Part has 340 x 55k = 18.7 MiB (> 16 MiB limit):
      read-live opened :rows proxy (bypassing fits?)? -> true
      read-live result: {:part ..., :lane ..., :most 4096, :could-not :serve-a-read-that-large}
    8-layer read-once (8 x 120 x 55k = 52.8 MiB > 16 MiB cap!): 1136.8 ms, places=960, total-chars=52800000, :next=nil
    ```

---

### P1 — High priority breaks (fix in `H4`)

#### P1-1. `[run]` Law 23 & Law 25 violation + contradiction inside `stands.clj`: `:system`, `:agent.*`, and `:run.*` all get `:see` on `:anyone-signed-in` and `:anyone`
- **Where:** `src-store/softland/store/gate/sight.clj:22, 60-66, 90-95`, `src-store/softland/store/gate/stands.clj:99-103, 396-403, 413`, `src-store/softland/store/read_path/query.clj:114`.
- **Mechanism:** `query/shapes` allows `:author-party` as `:asker`, which includes `:system`, `:agent.<uuid>`, and `:run.<uuid>`. `sight/line-for` strips `:anyone-signed-in` only when `(= :not-signed-in asker)`, and `stands/may-see-part?` checks `(or (= who (:holder %)) (everyone? (:holder %)))` instead of `held-by?` (which restricts `:everyone` to `:person`, Law 25: *"Agents, runs and stored reactions only borrow"*). As a result:
  - **`:system`** (Law 23: *"owns nothing and holds nothing"*) is allowed as `:asker` and gets `:sees :yes` on BOTH `:anyone-signed-in` AND `:anyone` parts, plus sees `:anyone-signed-in` permissions in `[:held :anyone-signed-in]`.
  - **`:agent.<uuid>` and `:run.<uuid>`** get `:sees :yes` on BOTH `:anyone-signed-in` AND `:anyone` parts without any lend, and see `:anyone-signed-in` permissions in `[:held :anyone-signed-in]`.
  - Inside `stands.clj` itself, `(stands/holds seen agent part)` returns `{:see false}` while `(#'stands/may-see-part? ctx agent [:part part])` returns `true` — a direct internal contradiction. (Origin: `Core.lean:1056` `maySee` still uses `it.holder == .everyone` whereas `Core.lean:1003` `Item.heldBy` and `Core.lean:2859` `Line.rightsSeenBy` were updated by neon B6/B7 to require `who.isPerson`.)
- **Repro (`[run]`):** `rh3_attack_pure.clj` Attack 4:
  ```text
  :person.4      | query/check=true | :anyone-signed-in sees=:yes | :anyone sees=:yes | [:held :anyone-signed-in]=1 | stands/holds :see=true
  :agent.d265... | query/check=true | :anyone-signed-in sees=:yes | :anyone sees=:yes | [:held :anyone-signed-in]=1 | stands/holds :see=false
  :run.d8b1...   | query/check=true | :anyone-signed-in sees=:yes | :anyone sees=:yes | [:held :anyone-signed-in]=1 | stands/holds :see=false
  :system        | query/check=true | :anyone-signed-in sees=:yes | :anyone sees=:yes | [:held :anyone-signed-in]=1 | stands/holds :see=false
  :not-signed-in | query/check=true | :anyone-signed-in sees=:no  | :anyone sees=:yes | [:held :anyone-signed-in]=0 | stands/holds :see=nil
  ```
- **Note for Sid / machine track:** If an agent/run SHOULD see `:anyone` (public) or `:anyone-signed-in`, that needs an explicit ruling and alignment with `Core.lean` `Item.heldBy` / `Line.rightsSeenBy` / `stands/holds`; `:system` reading `:anyone-signed-in` is flatly wrong under Law 23 either way.

#### P1-2. `[run]` Key-range ordering corruption in `record/rows.clj`: closing `]` (ASCII 93) sorts `:user/a`, `:user-1`, `:user1`, `:userA` BEFORE `:user`
- **Where:** `src-store/softland/store/record/rows.clj:55, 67-76` (`cell-text`, `start-of`, `after`), `src-store/softland/store/read_path/query.clj:21, 173`.
- **Mechanism:** `cell-text` formats `[e k]` as `"[e k]"`. Between `e` and `k` is `' '` (ASCII 32, below every keyword char), so entity `:user` sorts before `:user/a` and `:user-1`. After `k`, however, is `']'` (ASCII **93**), which sorts **after** `'-'` (45), `'/'` (47), `'0'-'9'` (48–57), and `'A'-'Z'` (65–90), and before `'_'` (95) and `'a'-'z'` (97–122). Therefore:
  - Keys sort in broken order: `[:user-1 :user/a :user1 :userA :user :user_ :usera]` (contradicting `query.clj:21`'s claim *"the one text of the entity, then that of the key"*).
  - `[:range [:e :user] [:e :user/a]]`, `[:range [:e :user] [:e :user-1]]`, `[:range [:e :user] [:e :user1]]`, and `[:range [:e :user] [:e :userA]]` are all **refused as `:range-ends-out-of-order`**!
  - `[:range [:e :user] [:e]]` **silently omits** `:user/a`, `:user-1`, `:user1`, `:userA`, while `[:range [:e] [:e :user]]` **falsely includes** them.
- **Repro (`[run]`):** `rh3_attack_pure.clj` Attack 6:
  ```text
  Index order of keys under :e -> [:user-1 :user/a :user1 :userA :user :user_ :usera]
  Expected text/text order     -> [:user :user-1 :user/a :user1 :userA :user_ :usera]
    query/check [:range [:e :user] [:e :user/a]] -> :range-ends-out-of-order
    [:range [:e :user] [:e]]  returns keys: [:user :user_ :usera]
    [:range [:e] [:e :user]]  returns keys: [:user-1 :user/a :user1 :userA :user]
  ```
- **Why this happens (`design-pitfalls` Q1/Q2):** Using EDN vector text `"[e k]"` conflates EDN parsing with lexicographic sort order. Using a delimiter below ASCII 33 (e.g. ` (str (text/text e) " " (text/text k))` with `" "` + `at-text`, no `[` / `]`, or `\u0000` / space separator — remembering UUIDs contain one space in `#uuid "..."` so `" "` after `e` needs a fixed separator or `\u0001`/`\t`) fixes key order permanently.

#### P1-3. `[run]` `[:held]` leaks `:more true` on `:anyone-signed-in` to `:not-signed-in`, permanently hides permissions past 255 (no `:next` cursor), and omits base `:right-to-make-lanes` (`:maker`)
- **Where:** `src-store/softland/store/gate/sight.clj:121-141` (`held`), `src-store/softland/store/gate/seam.clj:332, 350` (`holding-writes`), `src-store/softland/store/read_path/query.clj:106`.
- **Mechanism:**
  1. **`:more` info leak (`sight.clj:140`):** `[:holds :everyone]` mixes `:anyone` and `:anyone-signed-in`. When there are 2 `:anyone-signed-in` permissions and 0 `:anyone` permissions, `:not-signed-in` asking `{:asks [:held :anyone-signed-in] :most 1}` OR `{:asks [:held :anyone] :most 1}` gets `{:held [], :more true}` — leaking the existence/count of `:anyone-signed-in` permissions to an unauthenticated caller (and giving a false `:more true` to signed-in callers asking `[:held :anyone]`).
  2. **Permanent hiding with no cursor:** `:held` has no `:next` pagination cursor (`query.clj:106`) and is capped at `:held-of-one-read 255`. Spamming 255 dead lends onto `p4` permanently hides `p4`'s valid standing permission from `p4` AND from the lane's owners (`{:held [], :more true}` with no way to read entry #256).
  3. **Missing base `:maker` rights (`seam.clj:332, 350`):** A person's `:right-to-make-lanes` (`:kind :maker`) is stored in `[:held-by holder :maker]`, NOT `[:holds holder]`, whereas a lent `:right-to-make-lanes` to an agent (`:kind :lent`) IS stored in `[:holds holder]`. Result: `[:held person]` in the base returns `[]` while `[:held agent]` returns `{:kind :lent ... :to-make-lanes true}` (and `[:held]` also misses `:hand` on policy pieces).
- **Repro (`[run]`):** `rh3_attack_pure.clj` Attack 5a/5b/5c:
  ```text
  5a. :not-signed-in asking [:held :anyone-signed-in] -> {:held [], :more true}
      :not-signed-in asking [:held :anyone]           -> {:held [], :more true}
  5b. Owner asking [:held p4] at max :most 255 (p4 has valid g-good): {:held [], :more true}
  5c. [:held p3]  in base -> {:held [], :more false}
      [:held ag3] in base -> {:held [{:id ..., :kind :lent, :holder :agent...., :lent-from ..., :to-make-lanes true}], :more false}
  ```

#### P1-4. `[run]` Open live reads NEVER notify callers when a part becomes `:stale` (`:not-whole`, Law 14)
- **Where:** `src-store/softland/store/read_path/live.clj:146-160` (`told`).
- **Mechanism:** `told` only emits `{:anew ...}` when `(which-are-read before) != (which-are-read after)`, and only emits `{:changed ...}` when `(:given layer)`'s `:version` changed. When an index fold throws on a part and a subsequent `:sees` check returns `:stale true` on an open live read, `which-are-read` and `:given` are both unchanged, so `told` returns **`nil`** — the live reader is never told `:not-whole` even though `(live/whole after)` now has `:not-whole [[lane part]]`. (Also, because `index-writes` throwing writes only `[:stale part]` and no `:rights-point` change, unless a rights change also occurs, open live reads aren't even triggered to check `:stale`.)
- **Repro (`[run]`):** `rh3_attack_pure.clj` Attack 8a:
  ```text
  8a. live/whole s1 :not-whole -> nil
      live/whole s2 :not-whole -> [[#uuid "bfc2..." #uuid "9d6d..."]]
      live/told s1 s2          -> nil
  ```

#### P1-5. `[run]` Direct `ask-a-lane` has zero task-side validation or read-size caps (falsifies `H-report.md` Rama-pitfalls #14)
- **Where:** `src-store/softland/store/module/lane_reads.clj:23-75`, `src-store/softland/store/read_path/lanes.clj:262-279` (`looked-at`, `begin`).
- **Mechanism:** `H-report.md` (Rama-pitfalls #14) claims *"A question is checked at the caller and again on the task"*. In reality, `lanes/begin` performs **no validation** on `question` and `lanes/looked-at` has **no `read-over?` bound** (unlike `seam/read-over?`). Direct `ask-a-lane` calls:
  - Accept `:most 100000000` on `:held` and `:refused`, passing `100,000,001` straight to `sorted-map-range-to-end` / `sorted-map-range-from` with no cap!
  - Accept `:most -5` on `:held`, passing `-4` to `sorted-map-range-to-end` and returning `{:held [ownership], :more true}` (`(< -5 0)` is true!).
  - Accept `:from nil` or non-String `:from 12345` on `:rows`, scanning from the start of the run.
- **Repro (`[run]`):** `rh3_attack_pure.clj` Attack 8b & `rh3_attack_ipc.clj` IPC-5:
  ```text
  ask-a-lane {:ask :held :most -5}    -> {:returned {:held [...], :more true}}
  ask-a-lane {:ask :rows :from nil}   -> {:returned {:sees :yes, ..., :rows [...]}}
  ask-a-lane {:ask :held :most 100M}  -> {:held 1, :more false} (passed 100000001 to local-select>)
  ask-a-lane {:ask :rows :from 12345} -> {:returned {:sees :yes, ..., :rows [...]}}
  ```

#### P1-6. `[run]` `read-live` returns a dead handle (`{:now ... :leave-with read}`) and calls `f` twice when initial `{:anew}` callback throws
- **Where:** `src-store/softland/store/read_path.clj:419-424` (`opened-within`).
- **Mechanism:** When `settled?` becomes true, `opened-within` sets `opened` to `true`, invokes `(called? (.-tell read) {:anew answer})`, and when `f` throws, calls `(end-read! read :its-function-threw ...)` (which sees `@opened` is true and invokes `f` a **second time** with `{:ended ...}` before `read-live` has even returned, then tears down the read), and **still returns `{:now answer :leave-with read}`** instead of a `:could-not` word! Immediately calling `(read-path/leave rp (:leave-with res))` returns `:not-open`.
- **Repro (`[run]`):** `rh3_attack_ipc.clj` IPC-4:
  ```text
  Callback invocations BEFORE read-live returned: [(:anew) (:ended)]
  read-live returned keys: (:now :leave-with) (has :leave-with?: true has :could-not?: false)
  Immediate (leave rp (:leave-with res)) -> :not-open
  open-count: {:live-reads 0, :pushes 0}
  ```

---

### P2 — Medium / hygiene / latent breaks

#### P2-1. `[run]` `[:act id]` reports the *current* base `:cap` instead of the cap at `:judged-at :base`, and wastes hundreds of reads on unused `sight/sees`
- **Where:** `src-store/softland/store/read_path/lanes.clj:212-218` (`act-answer`), `src-store/softland/store/gate/seam.clj:550`.
- **Mechanism:**
  1. `act-answer` reads `[:copy [:cap] Long/MAX_VALUE]` instead of `[:copy [:cap] (:base (:judged-at receipt))]`, even though `$$copy` already stores the exact cap by base point (and `$$ids` even stores `:limit` on limit refusals!). When an act is refused with `:limit` under cap `1` at base point `10` and the base later raises cap to `500`, `[:act id]` reports `:word :limit, :judged-at {:base 10}, :judged-by {:limits nil, :base {:cap 500}}`.
  2. `act-answer` calls `((:sees sight) rd part reader)` inside `cover/told-to-writer` even though `:rules` is hardcoded to `[]`. For a writer with 256 dead lends, `[:act id]` wastes **784 reads** (and with deep chains + `:chain-ceiling 16` can even fail `[:act id]` with `most-reads`, violating Law 36).
- **Repro (`[run]`):** `rh3_attack_pure.clj` Attack 9a & 9b:
  ```text
  9a. Stored in $$ids: {:verdict [:refused :limit], :point {:base 10, :edition 1}, :limit 1}
      [:act id] after base raises cap to 500 -> ... :judged-by {:limits nil, :rules [], :judged-at {:base 10, :edition 1}, :base {:cap 500, :global-rules []}}
  9b. [:act id] on p4's own refused act with 256 dead lends spent 784 reads (on unused sight/sees!) -> true
  ```

#### P2-2. `[run]` `query/check` walks and normalizes arbitrarily large bogus `:asks` values before checking if `:asks` is a known query word
- **Where:** `src-store/softland/store/read_path/query.clj:113, 198-206`.
- **Mechanism:** `:query` declares `[:asks :value ...]`, so `act/as-shape` runs full `act/value-fault` + `act/normal-value` (copying the entire data structure) before checking whether `:asks` is a vector starting with a known word in `words`.
- **Repro (`[run]`):** `rh3_attack_pure.clj` Attack 10: a 500,000-element bogus `:asks` vector allocates/copies all 500k items (~43 ms) before returning `{:refuse :asks-no-word-known}`.

#### P2-3. `[read]` Wasted task reads on early rounds of `sight/held`, `lanes/refused-answer`, and `sight/sees` (plus O(N²) round replay in `page-of-cells` & `sight/held`)
- **Where:** `src-store/softland/store/gate/sight.clj:46-57, 89-95, 134-136`, `src-store/softland/store/read_path/lanes.clj:81-91, 223-231`.
- **Mechanism:**
  - `sight/held` line 135 passes `(concat [id (:src it)] own)` when `it` is `nil` on round 2, emitting a useless `[:entry [:started nil]]` read into `have`.
  - `refused-answer` line 224 evaluates `(when-not owner? asker)` on round 1 while `[:owners]` is not yet loaded (`owner?` is transiently `false`), reading `[:refused owner]` before round 3 discovers `owner?` is `true` and switches to `[:refused]`.
  - `sight/held` (`most = 255`) with 255 depth-6 lends already takes ~50–97 ms warm in memory (`IPC-7`); with H4's `:chain-ceiling 16`, `255 × 17 × 3 = 13,005 > 8,192` will crash `[:held]` against `most-reads`.
  - `query/numbers` (`query.clj:71`) only caps `:held-of-one-read` in `greatest`, leaving `:rows-of-one-read`, `:rows-of-one-live-read`, `:acts-of-one-read`, and `:askers-of-one-check` uncapped if an opener passes large numbers.

#### P2-4. `[read]` Proof gaps in `read_path_proof.clj` and `read_path_pure_proof.clj`
- **Where:** `test-store/softland/store/read_path_proof.clj:236`, `test-store/softland/store/read_path_pure_proof.clj:424, 435, 502`.
- **Details:**
  - `read_path_proof.clj:236` silently skips `:place` live reads (`:when (not= :place (first asks))`), and `read_path_pure_proof.clj` never tests `:place` live reads either.
  - Neither proof tests: dead-lend spam blinding a victim with a standing permission, `:too-many-permissions` / `fits = false` beneath an unseen layer, batch `:sees` with deep chains hitting `most-reads`, `:range` with prefix-related keys (`:user` vs `:user/a`), `page-of-cells` exceeding `chars`, `:stale` transition during an open live read, `:run` refusal isolation (D12), or `index-writes` hitting `seam/ceilings :reads`.
  - `read_path_pure_proof.clj:502` has a typo in its red case (`sight/edition-1 nil` before `assoc sight/edition-1`), which passes only by accident because `s-nothing-of-what-is-not-hers` doesn't call `:owner?`/`:held`/`:limit`.
  - Note on `:apart` live reads (`read_path/README.md:76` vs `read_path_proof.clj:252`): `read-live` on a >65,536-char value returns `{:holds :value :apart N}` whereas `read-once` on `:place` returns `{:holds :value :value "..."}` (`IPC-6b`). This is documented in `read_path/README.md:76`, so not counted as a bug, but callers assuming `read-live` matches `read-once` on `:place` should be aware.

---

## 3. What Held Across the 4 Surfaces

1. **Security & Sight (what held):**
   - **D12 (`:run` refusal isolation):** `[run]` (`rh3_attack_pure.clj`) — a `:run.<uuid>`'s refusal is readable by the run itself and the lane's owners, and NOT by the person at the root of its lend (`p3` gets `{}` on `[:act]` and `[]` on `[:refused run3]`).
   - **Law 29/35 (`:exact` cover):** `[run]` (`rh3_attack_pure.clj`) — a `:given`/`:lent` with `:covers [:exact part digest]` and `:see true` is excluded from `[:sees]` by `sees-all-of-a-part?` and grants no part-wide `:see`. *(Note: RH1 #2 already tracks that `[:narrowed id]` drops `:exact`, which means narrowing a part-wide `:see` down to `:exact` will still grant part-wide `:see` until RH1 #2 is fixed.)*
   - **Law 37 (past-point requires current `:see`):** `[run]` (`rh3_attack_pure.clj`) — revoking `p3`'s permission immediately blocks `p3` from reading past point `[L P 1]`.
   - **Law 36/40 on `:act` / `:refused`:** `[read]` & `[run]` — no lane-wide position leaks in receipts, `:not-signed-in` sees no refusals or taken acts, and a non-owner cannot probe another party's refusal via `:after` cursor.
2. **Live-Read Fence & Proxy Lifecycle (what held):**
   - **Fence under 4 hard race scenarios (25 ms `rights-late` delay):** `[run]` (`rh3_attack_ipc.clj` IPC-6c) —
     - 10/10 races dropping a 2nd owner whose ownership roots a 2-hop lend chain (`owner2 -> p4 -> p5`): 13 late writes, **0 leaked**.
     - 10/10 races narrowing root `g1` of a 2-hop lend chain (`g1 -> l1 -> l2` to `p5`) to `:see false`: 31 late writes, **0 leaked**.
     - 12/12 multi-layer revoke races (`[[L1 A] [L2 A]]`, both `:past-what-is-not-shown false` and `true`): 38 late writes, **0 leaked**, all 12 settled cleanly to `:beneath-one-not-shown` (when false) or layer 2's rows (when true).
   - **`:place` live reads (normal values):** `[run]` (`rh3_attack_ipc.clj` IPC-6a) — initial value and live updates deliver accurately.
   - **Proxy teardown & accounting:** `[run]` (`rh3_attack_ipc.clj`) — `open-count` returned to `{:live-reads 0 :pushes 0}` after every single test (kills, throws, limit rejections, multi-layer failures, and races); `join!`/`let-go!`/`close-when-open!` handle concurrent `leave` and shared `:owners` pushes across multiple parts of one lane without leaking proxies.
3. **Index Writes (`[:count pl]` & Law 38/39):**
   - **H2 `[:count pl]` vs `at-of` collision check:** `[read]` (`seam.clj:298-322, 398, 435-448`) — H3 cleanly converted `[:count pl]` from lane position to per-part row-act counter `(at-of have pl)`, so `cell-writes`, `writes`, and `index-writes` stay in exact sync for both replacing and conflicting writes (`rows-of-a-cell 16` eviction matches `cell-writes`).
   - **Law 38 (`:hide` / `:inherit`) & past-point `at = 0`:** `[read]` & `[run]` — `read-path-pure-proof` passes all 15 sentences (each shown red), `seam-proof` passes all 27 sentences (each shown red), `pins-proof` passes.
4. **Superseded Cleanup & `archive-2026-12-20:src-store/README.md`:**
   - `[run]` `diff` confirms `archive-2026-12-20:src-store/README.md` from `## Decisions of 6 October 2026` to EOF is **byte-for-byte identical** between `1ddb670f` and `b19682b1`.
   - `[read]` Superseded files were moved (not deleted) to `run-5/superseded/` with an accurate mapping `README.md`.

---

## 4. Exact Items to Add to `H4` (`H-mend`)

1. **[P0 — Law 14] Isolate `index-writes` reads from verdict ceilings (`seam.clj:582-594`):**
   - Separate verdict folding (`writes`) from index folding (`index-writes`) in `next-fold` (e.g., resolve `writes` first and settle the verdict; run `index-writes` under its own separate read budget, and if `index-writes` throws OR exceeds its read budget, emit `stale-index` and STILL commit the `:taken` verdict).
   - Add a `seam-proof` red/green sentence verifying an act at `8,191` verdict reads stays `:taken` even with `index-writes`.
2. **[P0 — DoS & Law 36] Fix `:sees` / `:holds` blinding, `:everyone` conflation, and beneath-unseen-layer leaks (`seam.clj`, `sight.clj`, `read_path.clj`):**
   - Split `[:sees :anyone pl]` vs `[:sees :anyone-signed-in pl]` and `[:holds :anyone]` vs `[:holds :anyone-signed-in]` so `:anyone` and `:anyone-signed-in` never collide or leak `:more` across each other.
   - Remove a permission from `[:sees]` when a narrowing removes `:see` or adds `:exact` (alongside fixing RH1 #2 on `[:narrowed]`).
   - Design a mitigation for dead-lend spam pushing valid permissions past `permissions-read` (e.g., paginate/scan `[:sees]` in chunks up to `most-reads`, or separate gives from lends in `[:sees]`, or compact/cap permissions per `(holder, part)` per `H-design.md` §7's "A holder's permissions on one part: 256 / default 32"!).
   - Never leak `:too-many-permissions` to a caller who holds 0 permissions (when caused by `:everyone`) or from any layer beneath a `:not-shown` layer: in `facts-once` (`read_path.clj:153`) check `:too-many-permissions` ONLY on layers up to the first `:not-shown` layer (when `:past-what-is-not-shown false`), and in `read-live` (`read_path.clj:339-341` / `watched`) do not fail or open `:rows` proxies on layers beneath a `:not-shown` layer when `:past-what-is-not-shown false`.
3. **[P0 — Multi-tenant Kill Switch] Bound per-asker reads in batched `:sees` checks or fall back on overflow (`read_path.clj:335-355`, `lanes.clj:150-157`):**
   - Either enforce a per-asker read budget inside `sees-answer` (putting askers that exceed their slice into `:ask-alone` rather than throwing `most-reads` for the entire 32-asker batch), AND/OR if a batched `:sees` query hits `most-reads` with `> 1` asker, automatically split and retry askers individually (or in halves) instead of killing all 32 live reads!
   - Also check `ownerships-of` FIRST in `sight/sees` (short-circuit owners before reading `[:sees]`).
4. **[P0 — Memory & Task-Stall Bound] Fix `page-of-cells` `chars` check order (`lanes.clj:87-90`) and cap aggregate multi-layer chars (`read_path.clj:133`):**
   - In `page-of-cells`, check `(or (> (count got) (long most)) (neg? left))` BEFORE accepting `(< (count some) n)` — and trim/split on whole cells when `left < 0` so neither `read-once` nor `fits?` can bypass `chars`.
   - Cap `chars-of-a-layer` so `layers × chars-per-layer` stays bounded (e.g., remove the `max 1048576` floor for multi-cell `:range`/`:entity` queries, keeping the 1 MiB floor only for single-cell `:place` queries).
5. **[P1 — Law 23/25] Fix `:system` / `:agent` / `:run` sight on `:everyone` (`query.clj`, `sight.clj`, `stands.clj`):**
   - Reject `:system` as `:asker` in `query/shapes` (or ensure `:system` never matches `:everyone` / `:anyone-signed-in` in `sight/sees` & `sight/held`).
   - Reconcile `:agent` and `:run` sight on `:anyone` / `:anyone-signed-in` between `sight.clj`, `stands/may-see-part?`, `stands/holds`, and `Core.lean` (`maySee` vs `Item.heldBy` / `Line.rightsSeenBy`); flag to Sid if changing `:agent`/`:run` reading `:anyone-signed-in` is a product call.
6. **[P1 — Key Order] Fix `record/rows.clj` sort key format (`rows.clj:55-80`):**
   - Remove the closing `]` (ASCII 93) from between `k` and `at` in index keys so keys sort strictly by `(text/text e)` then `(text/text k)` (matching `query.clj:21` and fixing `[:range [:e :user] [:e :user/a]]`, `[:e :user-1]`, etc.). Update `rows/ends-of`, `cell-of-key`, `place-of-cell`, and add prefix-key range tests (`:user`, `:user/a`, `:user-1`, `:user1`, `:userA`, `:user_`, `:usera`).
7. **[P1 — `[:held]`] Fix `[:held]` pagination, `:more` leak, and base `:maker` visibility (`sight.clj`, `seam.clj`, `query.clj`):**
   - Fix `:more` when `holder` is `:anyone` / `:anyone-signed-in` (split the runs per item 2 above, and never return `:more true` to `:not-signed-in` for `:anyone-signed-in`).
   - Add a cursor (`:next`) to `[:held]` so permissions beyond `most` (and past dead lends) are reachable.
   - Include `:maker` (and `:hand`, per law 22) in `[:holds holder]` (or read them in `sight/held`) so a person's `:right-to-make-lanes` is visible in `[:held person]`.
8. **[P1 — Live `:stale` Notification] Emit `{:anew ...}` when `:stale` changes in `live/told` (`live.clj:146-160`):**
   - Include each reached layer's `:stale` flag in the `which-are-read` (or layer-status) comparison in `live/told` so an open live read notifies the caller with `:not-whole` when a part becomes stale.
9. **[P1 — Task-Side Query Guard] Validate `question` & bound `:last`/`:index-from`/`:index-back` counts inside `lanes/begin` / `lanes/looked-at` (`lanes.clj:262-279`):**
   - Validate `:ask`, positive bounded `:most`, String `:from`/`:to`, and reject over-ceiling run counts (`read-over?`) inside `lanes.clj`, matching `H-report.md` Rama-pitfalls #14.
   - Also cap `:rows-of-one-read`, `:rows-of-one-live-read`, `:acts-of-one-read`, and `:askers-of-one-check` in `query/greatest`.
10. **[P1 — `read-live` Initial Callback Throw] Return a `:could-not` word and do not double-invoke `f` (`read_path.clj:419-424`):**
    - In `opened-within`, invoke `(called? (.-tell read) {:anew answer})` BEFORE setting `opened` to `true`; if `called?` returns `false`, call `(end-read! read :its-function-threw ...)` (which will NOT invoke `f` again with `{:ended}`) and return the `:could-not` word instead of `{:now answer :leave-with read}`.
11. **[P2 — `act-answer` & `query/check` & Cleanup]:**
    - In `lanes/act-answer`, read `[:copy [:cap] (:base (:judged-at receipt))]` instead of `Long/MAX_VALUE` (and consider surfacing `(:limit held)`), and skip calling `sight/sees` when `:rules` is empty.
    - In `query/check`, check that `:asks` is a vector of length 1–3 starting with a known word BEFORE running `act/value-fault` / `act/normal-value`.
    - Fix `sight/held` `[:started nil]` wasted read, `refused-answer` round-1 owner check, and `read_path_pure_proof.clj:502` `sight/edition-1 nil` typo; re-enable `:place` live-read coverage in `read_path_proof.clj:236` and add regression tests for all items above.

---

## 5. What Was Run, Checked, and Not Checked

### `rama-pitfalls` Summary for H3 (`1ddb670f..b19682b1`)
- **1. Event Boundary & Hop Retry:** PASS on `ask-a-lane` (`lane_reads.clj:69-75`) and write/index co-event (`walk.clj:104`); **FAIL** on Law 14 decoupling (`seam.clj:588,593` — P0-1).
- **2. Side-Effect Retry Trace:** N/A (read-only).
- **3. PState & Module Ownership:** PASS (`tables.clj`, `lane_reads.clj`).
- **4. Back-Arrow Check:** PASS.
- **5. Retry Idempotence of IDs:** PASS.
- **6. Ack & Read-After-Write:** PASS.
- **7. Stream vs Microbatch:** PASS (`lane_reads.clj:71`).
- **8. ProxyState Path Shape:** PASS on per-lane paths & teardown (`read_path.clj:189, 207, 252`); **FAIL** on pre-proxy `fits?` guard (`IPC-3`, P0-4).
- **9. Subindexing & Bounds:** **FAIL** (`page-of-cells` `chars` bypass P0-4; dead-lend/narrowed accumulation in `[:sees]`/`[:holds]` P0-2/P1-3; 32-asker shared `most-reads` kill switch P0-3; uncapped direct `ask-a-lane` `:most` P1-5).
- **10. Hash Determinism & Locality:** PASS (base read concentration accepted by Sid sitting 3 c2).
- **11. TaskGlobal Handoff:** N/A.
- **12. Policy & Durable Outcomes:** **FAIL** (P0-1, P0-2, P1-1, P1-3).
- **13. Lifecycle & Duplicate IDs:** **FAIL** (P1-4, P1-6).
- **14. Untrusted Obs & Poison Records:** **FAIL** (P1-5).
- **15. Runtime Probe & Test Bar:** **PARTIAL FAIL** (P2-4).
- **OVERALL:** `NEEDS-REVISION`.

### What was run (`[run]`)
- `clojure -M:store -e '(load-file "rh3_attack_pure.clj")'` — Attacks 1–10 + D12 / Law 29 / Law 37 held checks (in `/mnt/data/projects/research/softland/reviews/rh3/`).
- `flock .../cluster.lock clojure -M:store-module -e '(load-file "rh3_attack_ipc.clj")'` — IPC-1 through IPC-7b on Rama 1.6.0 `InProcessCluster` (4 tasks, 4 threads, 1 worker).
- `clojure -M:store -m softland.store.read-path-pure-proof` — 15/15 PASSED, each shown red.
- `clojure -M:store -m softland.store.seam-proof` — 27/27 PASSED, each shown red.
- `clojure -M:store -m softland.store.pins-proof` — PASSED, shown red.
- `diff` of `archive-2026-12-20:src-store/README.md` from `## Decisions of 6 October 2026` to EOF (`1ddb670f` vs `b19682b1`) — byte-for-byte identical.

### What was checked by reading (`[read]`)
- `git diff --stat 1ddb670f..b19682b1`, `R4/builds/H-report.md`, `R4/H-design.md`, `proofs/LAWS.md`, `proofs/Machine/Core.lean` (`Item.heldBy`, `maySee`, `seesItem`, `namesSee`, `Line.rightsSeenBy`).
- Full read of `gate/{sight,rules,seam,stands,join,join_forms}.clj`, `module/{lane_reads,walk,door_reads,streaming_gate,microbatch_gate}.clj`, `module.clj`, `record/{rows,tables,keys,in_memory}.clj`, `read_path.clj`, `read_path/{live,lanes,query,answer,words,cover}.clj`, `act.clj`, `door/{declaration,text}.clj`, `MODEL.md`, `read_path/README.md`, `gate/README.md`, `record/README.md`, `module/README.md`, `superseded/README.md`, `test-store/softland/store/{read_path_proof,read_path_pure_proof}.clj`, and diffs of `{gates,seam,second_run}_proof.clj`, `cluster_hand.clj`, `hand.clj`, `edition_1.edn`.

### What was NOT checked
- Real multi-node Rama cluster, cold RocksDB disk latency, or task migration/failover during open live reads.
- Re-running `gates-proof`, `second-run-proof`, `weight-proof`, and `read-path-proof` in full (H3 reported them green at `b19682b1`, and our IPC suite launched `Store` directly with the real door and read path; `gates-proof` was already running in a sibling session).
- Removal-by-silence (Law 21) live-read race on IPC (covered statically via `rights-moved` emitting `:owners` for `:ownerstate` and exercised in IPC-6c-A via owner-act removal).
