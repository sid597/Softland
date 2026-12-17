Written on 17 December 2026 after RC1's cross-model review of C1 (`39c24bbb`), on Sid's approval to split H3-independent caller mends off from C2 so `C1b` runs in parallel before `C2`.

Model opus, effort xhigh. Started by `launch C1b`. Works in the existing worktree `/mnt/data/projects/Softland-path2-callers` on branch `path2/callers` (currently at `39c24bbb`).

# Run 5 · C1b: Callers Mend (H3-Independent RC1 Breaks + Complete Wire DoS Guard)

## The goal

Fix every break RC1 found in `C1` (`39c24bbb`) that does **not** depend on brief H's store module or read path, plus complete the pre-EDN wire DoS guard in `src-wire/softland/wire/frame.clj`. Leave all H3/store-integrated caller work to `C2`.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are `src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What exists

- Branch `path2/callers` at `39c24bbb` (`C1 done:`), worktree `/mnt/data/projects/Softland-path2-callers`.
- `R5/callers-report.md` on `path2/callers`.
- `proofs/LAWS.md` (sixth pass: especially Laws 38, 49, 54, 55).
- Pure proofs that must pass at the end:
  - `clojure -M:wire -m softland.wire.pure-proof`
  - `clojure -M:runtime -m softland.runtime.command-pure-proof`
  - `clojure -M:auth -m softland.auth.reference-proof 7`
  - `clojure -M:auth -m softland.auth.module-check`
  - `clojure -M:auth -m softland.auth.module-harness reruns`
  - `clojure -M:auth -m softland.auth.module-harness unfit-records` (pure or cluster behind the one lock — check how `module-harness` runs `unfit-records` before invoking; if it launches a cluster, run behind the lock!)

## The work (show each fix red first, then green)

### 1. Wire scanner (`src-wire/softland/wire/frame.clj`, `words.clj`, `test-wire/softland/wire/pure_proof.clj`)
RC1 broke `frame.clj` with `#_` discard bypasses (`[#_7000...000M 1]`, `[1#_36rzzz...]`, `[1#_32764/32764]`), 65k-digit `BigDecimal` with 0 trailing zeros (`9999...9M`, 43 ms each / 15.5 s per frame), radix/hex/octal integers (`36r` + 65k `z`s = 119 ms in a 64 KiB unauthenticated visitor frame / 42 s per signed-in frame), ratios (`32764/32764` = 155 ms / 51 s per frame), and 12.6M 1-digit ints (~4 s before `ceilings/over` runs).

Replace the fragile per-kind guessing with one clean pre-reader rule in `frame.clj`'s single scan:
- **Split runs at `#`:** `#` is an EDN reader macro (`EdnReader.isMacro` is true for `#` and no other non-delimiter ASCII char). Splitting runs at `#` stops `#_7000...000M`, `1#_36r...`, and `1#_32764/32764` from hiding numbers behind `#` or `#_`. (Check that valid EDN tags like `#uuid "..."` and `#inst "..."` and `#_` on valid small tokens still pass cleanly!)
- **Keep `decimal-zeros` (> 64 trailing zeros -> `:a-decimal-with-too-many-zeros`)** for S-1 / door parity.
- **One length cap on any number-like token** (any run outside strings/comments starting with a digit, or `+`/`-` followed by a digit): cap at **300 characters** (a 256-bit integer in base 2 `2r...` is 259 chars; anything over 300 chars cannot pass the door's `:number-bits` 256 ceiling except padded zeros, and rejecting >300 chars in O(1) kills huge `BigInt`, huge `BigDecimal` with 0 trailing zeros, huge `36r`/`0x`/octal ints, and huge `0000...1M` padding in one rule without re-implementing `EdnReader`'s grammar).
- **Reject `/` inside any number-like token** (ratios like `a/b` are always `:malformed` at the door; rejecting them in the scan prevents any ratio parsing cost).
- **Bound total tokens/parts during the same scan** against the door's `:parts` ceiling (`65,536` in `ceilings.clj`, with reasonable headroom for keys/syntax or exact container/token count so a 12.6M-int 25.3 MiB frame is refused in <10 ms warm without breaking valid ceiling-sized acts in `words_proof` / `pure_proof`). Verify `words` ceiling tests still pass!
- **Show red first (timed)** on all of RC1's attack frames (64 KiB visitor frames + 50-token frames of `#_7000...0M`, `9999...9M`, `36r`+65k `z`, `0x`+65k `f`, octal `0777...`, `32764/32764`, `1#_32764/32764`, 1M 1-digit ints), then **under 10 ms warm** for every one of them.
- **Update `src-wire/softland/wire/words.clj:389`** (`:read-the-frame` docstring) to list `:a-decimal-with-too-many-zeros` and any new frame refusal word(s).
- **Fix false test + add real unit tests in `test-wire/softland/wire/pure_proof.clj`:**
  - Fix lines 140–146 (`pure_proof.clj` passed `[[uuid an-act]]` and claimed old `{:act ... :act-id ...}` series entries were rejected, when `(words/check {:word :send-all :acts [{:act an-act :act-id uuid}]})` actually returned `{:ok ...}`!). Make `words/check` genuinely reject `:act-id` / `{:act ... :act-id ...}` entries on `:send-all`, and test the map form!
  - Add boundary unit tests for `decimal-zeros` (64 vs 65, signed, sci-notation, `0.000M`, inside strings/comments, `#_` bypasses), the 300-char numeric cap, ratios (`1/2`, `32764/32764`), token/part bound, and `softland.wire.acts` (validating each built act through `act/parse` + `additions/prepared` + `declaration/check`, as `test-wire/softland/wire/README.md:11` already claims). Remove unused `ids` require if not used, or use it in the new tests.

### 2. CLI `write e k nil` retract (`src-command/softland/command/main.clj`)
- **Break (Law 38):** `write!` (`main.clj:585-593`) emits `{:e e :k k :v nil}` when `v` is `nil`, which `act/parse` unconditionally refuses with `{:refuse :row-says-no-state}`.
- **Fix:** When `v` is `nil`, emit `{:e e :k k :is :hide}` (and add `--inherit` flag if appropriate or keep `nil` -> `:is :hide` matching the command docstring *"a retract is typed with the value nil"*). Prove in `command_pure_proof.clj` that the act built by `write e k nil` passes `act/parse` (`:ok`)!

### 3. CLI `send-file!` journal bugs (`src-command/softland/command/main.clj`)
Fix all five RC1 journal bugs (`main.clj:137-159`, `:524-580`):
1. **Legacy journal overwrite:** Reject ANY existing journal file on disk whose parsed value is not a map containing `:sent` with valid `{:pick <uuid>}` entries (including legacy `{:uuids [...] :session s}` maps, which currently fail `(contains? held-map :sent)` and get silently overwritten!).
2. **Self-poisoning on `edn/read` vs `frame/read-one` mismatch:** Validate/read `acts.edn` with `frame/read-one` (not raw `clojure.edn/read`) **before** writing `<file>.sent.edn`, so a bad act (e.g. >64 trailing zeros, unpaired surrogate, oversized number) fails cleanly without poisoning the journal on disk.
3. **Malformed non-UUID `:pick`:** If an act in `acts.edn` explicitly carries a `:pick` key whose value is NOT a UUID, refuse it cleanly instead of silently replacing `:pick` with a random UUID (`main.clj:528-529`). (Only generate a pick when `:pick` is absent.) Also reject non-map entries in `acts.edn`.
4. **Empty `acts.edn` wipes existing entries:** Reject an empty `acts.edn` (no acts) **before** touching `<file>.sent.edn`, so existing journal entries for `who` are never wiped.
5. **Durability (`fsync`):** In `keep!` (`main.clj:137-159`), `FileChannel.force(true)` on the temp file before atomic `Files/move`, and `FileChannel.force(true)` on the parent directory after the move (best-effort if platform forbids dir fsync, catching `IOException` only on the dir channel or handling cleanly on Linux ext4/xfs).
- Add tests for all 5 cases in `test-runtime/softland/runtime/command_pure_proof.clj`.

### 4. Runtime `seam/send-her-making` and `seam/send-all-now` (`src-runtime/softland/runtime/seam.clj`)
1. **`send-her-making` (`seam.clj:975-991`):** Tighten the guard to require exact canonical equality with `(acts/making {:maker who :person who :pick pick :stands-on []})` AND verify `who` is a valid `:person.<uuid>` (`act/party-kind` = `:person` + valid UUID suffix via `ids/party-uuid`), so no hijacked ownership, `:ends`, or extra `:softland.store/setting` can pass `send-her-making`.
2. **`send-all-now` (`seam.clj:722-750`):**
   - Match its own docstring: validate ALL acts in the series for mixed `:who` (or check mixed `:who` upfront before sending anything!) so a mixed-`:who` series (e.g. `[act(:who :person.a), act(:who :run.<sess>)]`, both owned by caller) sends **nothing** (`door/send-acts` not called with partial `[act0]`) and returns `:send-as-another`.
   - Guard `(when (seq held) ...)` before calling `(outcome-of seam who)` and `door/send-acts`, so an attacker sending an unauthorized act 0 (`{:who :person.victim ...}`) can NEVER trigger `(outcome-of seam :person.victim)`.
   - Add tests for BOTH cases (mixed `[person, own-run]` sends 0 acts; unauthorized act 0 does not invoke `:signed-in`) to `test-runtime/softland/runtime/pure_proof.clj` (run via the same scratch stand-in or against H3's `src-store` read-only if needed — wait: note in `pure_proof.clj` if `pure_proof` still needs scratch stand-ins on `path2/callers` until `C2`).

### 5. Auth harness arity bug & stale runtime print
1. **`test-auth/softland/auth/module_harness.clj:615-617`:** Fix the 10-arg `s/->EnterEvent` call (drop the removed `making-uuid` arg so it passes the 9 fields of `EnterEvent`). Run `module-harness` `unfit-records` (behind the cluster lock if it starts an `InProcessCluster`) and `reruns` — both green!
2. **`src-runtime/softland/runtime/main.clj:244`:** Remove/fix the stale `(pr-str (:gave done))` print (`setup!` dropped `:gave`).

## Explicitly leave for C2 (do NOT do these in C1b)
- `based-on-of` (`raised`), `allowing` / `stands-on-for` / `http.clj` `:held` reading, `--part` on reads, `give!` `:give`/`:permission`, `sign-in/born?` (all depend on H3's read path).
- `:signed-in` verifier context, Auth `:own-lane-pick` rotation on refusal, Law 60 `/yes` + `make-agent-now`, Road (b) `setup!` + `--key-out` + `serve` lock, B8 `run end`, cluster runtime proofs.

## What done is
- Commits on `path2/callers`, in `/mnt/data/projects/Softland-path2-callers`, by concern, ending with a commit whose message begins **`C1b done:`**.
- Every fix shown red first and green after:
  - `clojure -M:wire -m softland.wire.pure-proof` PASSED (including all new DoS, `#_`, ratio, parts, `decimal-zeros`, `acts`, and `:send-all` old-entry tests; all attack frames < 10 ms warm).
  - `clojure -M:runtime -m softland.runtime.command-pure-proof` PASSED (including `write e k nil` through `act/parse` and all 5 `send-file!` journal cases).
  - `clojure -M:auth -m softland.auth.reference-proof 7` PASSED.
  - `clojure -M:auth -m softland.auth.module-check` PASSED.
  - `clojure -M:auth -m softland.auth.module-harness reruns` AND `unfit-records` PASSED (behind cluster lock if cluster-backed).
  - `softland.runtime.pure-proof` PASSED (including the new `send-her-making` hijack rejection + `send-all-now` mixed-`:who` zero-send + victim `:signed-in` guard tests; note clearly if run over scratch stand-ins as in C1).
- Append a `## C1b: mend of H3-independent RC1 breaks (17 December 2026)` section to `R5/callers-report.md` on `path2/callers` with exact timings, counts, red proofs, and `git diff --stat 39c24bbb..HEAD`.
- Your last reply: done or not, proof counts, warm timings for the wire DoS cases, and note that a fresh session should review `C1b` (or `C1b+C2`), in at most 10 lines.

## What not to touch
- `src-store/` and `test-store/`, `path2/act-door`, `path2/module`, `main`, `proofs/LAWS.md`, `proofs/PASS-3.md`, "Decisions of …" sections.
- No push, no merge, no attribution lines; commit only explicit paths on `path2/callers`.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`, `git clean`, `git branch -d/-D`, `git stash drop/clear`.
- Shell is zsh; run any cluster proof behind `flock src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`. Never read `src/app/server/env.clj` or `.env`.
