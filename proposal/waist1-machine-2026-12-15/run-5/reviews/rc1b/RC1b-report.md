# RC1b Review Report — C1b (`39c24bbb..216d9454`)

## 1. Verdict

**Merge after named changes** (specifically Breaks 1, 2, 3, and 4 below — carry them into `C2` before merging `path2/callers` or exposing the wire to untrusted senders).

`C1b` cleanly closed every numeric/`#_`/ratio scan bypass from `RC1`, fixed `write e k nil`, closed the 5 `RC1` journal bugs and verified real `fsync` durability, fixed `send-all-now`'s mixed-`:who` and victim `:signed-in` guard, removed the stale `:gave` print, and fixed Auth's `->EnterEvent` arity. However, adversarial testing broke three of the four areas (`frame.clj`, `command/main.clj`, and `seam.clj`) with reproducible exploits.

---

## 2. Breaks (worst first)

### Break 1 `[run]` — `#:` namespaced-map amplification bypasses `frame/token-fault`: O(N²) CPU in `carried-whole?`, 1,692× `frame/write` expansion, and 131,073-char keywords over `max-token-chars`

- **Where:** `src-wire/softland/wire/frame.clj:193-196` (`scan` skips `#:`), `293-310` (`carried-whole?`), `345-356` (`write`).
- **How it works:**
  1. `scan` allows `#:` with a namespace token up to `max-token-chars` (65,536). `EdnReader$NamespaceMapReader` attaches that single `ns` `String` reference to every unqualified keyword or symbol key in the map in O(keys) time, and then `carried-whole?` calls `(act/well-formed-string? (namespace x))` **once per key** (`frame.clj:305`). Total work is `O(len(ns) * num_keys) = O(bytes²)` with **zero hash collisions**.
  2. An unauthenticated visitor frame (`64,764` bytes, strictly `<= max-visitor-frame-bytes = 65,536`) passes `token-fault` in `3.85 ms` and holds a thread for **`88.86 ms` warm** (`73.94 ms` in `carried-whole?`, `3.07 ms` in `edn/read`) — ~9× the `10 ms` bar.
  3. A signed-in frame at just **5.22%** of `max-frame-bytes` (`1.32 MB`, 200,000 short symbol keys with a 65,535-char namespace) passes `token-fault` and takes **`8,382 ms` (8.38 s)** in `frame/read-one`. At full `max-frame-bytes` (`25.3 MB`, ~3.5M short keys), linear extrapolation in key count is **~150 seconds** on one thread.
  4. Because `frame/write` binds `*print-namespace-maps* false`, a `75.7 KiB` `#:` map (2,000 keys × 65,535-char ns) expands to **`125.0 MiB`** (`1,692×` expansion) in `frame/write` (e.g. inside CLI `keep-sent!`, risking OOM on a ~1.5 MB `acts.edn`).
  5. `#:` + 65,536 `a`s + `{:` + 65,535 `b`s + ` 1}` passes `token-fault` (both tokens `<= 65,536`) and returns `[:ok ...]` from `frame/read-one` containing a keyword whose printed length is **131,073 chars** (`2× max-token-chars`), which `frame/read-one` then refuses when written back (`[:no :a-token-too-long]`).
- **How to see it:**
  - Scripts: `/mnt/data/projects/research/softland/reviews/rc1b/review-scripts/break_ns_amp.clj` and `break_wire_scan.clj`
  - Commands:
    ```bash
    cd /mnt/data/projects/research/softland/reviews/rc1b
    clojure -Sdeps '{:paths ["src-store" "src-wire" "review-scripts"]}' -M:wire -m break-ns-amp
    clojure -Sdeps '{:paths ["src-store" "src-wire" "review-scripts"]}' -M:wire -m break-wire-scan
    ```
  - Printed:
    ```
    vis-sym bytes=64764 (<= 65536), vis-kw bytes=64964 (<= 65536)
    visitor #: sym 32k ns x 5800 keys (token-fault)           3.85 ms (warm) -> null
    visitor #: sym 32k ns x 5800 keys (read-one)             88.86 ms (warm) -> :ok
    visitor #: kw  32k ns x 5000 keys (read-one)             72.68 ms (warm) -> :ok
    visitor #: sym 32k ns x 5800 keys (edn/read only)         3.07 ms (warm) -> :ok
    visitor #: sym 32k ns x 5800 keys (carried-whole?)       73.94 ms (warm) -> true
    n=10000 keys, bytes=122731 (0.49% of max-frame-bytes 25296896)
      signed-in #: 65k ns x 10000 keys (read-one)           452.45 ms (warm) -> :ok
    n=50000 keys, bytes=362731 (1.43% of max-frame-bytes 25296896)
      signed-in #: 65k ns x 50000 keys (read-one)          2272.75 ms (1st)  -> :ok
    n=100000 keys, bytes=662731 (2.62% of max-frame-bytes 25296896)
      signed-in #: 65k ns x 100000 keys (read-one)         4172.19 ms (1st)  -> :ok
    n=200000 keys, bytes=1319367 (5.22% of max-frame-bytes 25296896)
      signed-in #: 65k ns x 200000 keys (read-one)         8382.25 ms (1st)  -> :ok
    input bytes = 77487 (75.7 KiB) -> frame/write output = 131085948 bytes (125.0 MiB, 1692x expansion) in 119.46 ms
    Overlong keyword via #: -> read-one=:ok, key printed len=131073, re-read=[:no :a-token-too-long]
    ```
- **Fix direction:** Either refuse `#:` on the wire (note `frame/write` already sets `*print-namespace-maps* false` so Softland never emits `#:`), or bound `#:` namespace length in `scan` (e.g. `<= 256`, or check `carried-whole?` with identity-deduped namespace strings AND enforce a total expanded-keyword budget). Refusing `#:` (or replacing `clojure.edn` with a thin Softland EDN reader) also eliminates Break 2's root trigger on the wire.

---

### Break 2 `[run]` — `send-file!` journal silently mutates values on write/read-back and sends duplicate accepted acts on crash-resend

- **Where:** `src-command/softland/command/main.clj:606-615` (`keep-sent!`).
- **How it works:**
  `keep-sent!` writes `{:sent sent}` and calls `(frame/read-one (frame/write {:sent sent}))`, but **only checks `(= :no outcome)`** — it never checks `(= {:sent sent} got)`.
  Through EDN's `NamespaceMapReader` (`#:`), `:_/` and `_/` strip namespace `"_"` unconditionally, creating Clojure keywords and symbols whose printed forms read back as **different** values:
  - `#:a{:_/a/b 1}` reads as `{(keyword nil "a/b") 1}` → prints as `{:a/b 1}` → reads back as `{(keyword "a" "b") 1}` (`:ok`, `not=`).
  - `#:a{_/nil 1}`, `#:a{_/true 1}`, `#:a{_/false 1}`, `#:a{_/-1 1}`, `#:a{_/+1 1}`, `#:a{_/-1.5M 1}`, `#:a{_/-0.0 1}` read as maps keyed by `Symbol` (`'nil`, `'true`, `'-1`, `'-1.5M`, etc.) → print as `{nil 1}`, `{true 1}`, `{-1 1}`, `{-1.5M 1}` → read back as `null`, `Boolean`, `Long`, `BigDecimal`, `Double` (`:ok`, `not=`).
  End-to-end consequence on an unedited `acts.edn`:
  1. Run 1: `acts-of-file` reads the original map; `keep-sent!` gets `[:ok mutated]` and writes the mutated form into `<file>.sent.edn`; `client/say` serializes the act over the wire via `frame/write`, so the runtime receives the mutated — and **100% lawful** — store act (`{:a/b 1}`, `{nil 1}`, `{-1 1}`, etc.), which passes `act/parse`, `additions/prepared`, and `declaration/check` and is **accepted** (`:taken-as 1`).
  2. Crash and resend of the exact same unedited `acts.edn`: `acts-of-file` reads the original value, `sent-before` reads the mutated value from `<file>.sent.edn`, `journal-of` fails `(get free [who act])`, mints a **fresh random pick**, overwrites the journal, and sends a **second distinct act** which the store **also accepts (`:taken-as 2`)**!
- **How to see it:**
  - Scripts: `/mnt/data/projects/research/softland/reviews/rc1b/review-scripts/break_journal_e2e.clj` and `break_more.clj`
  - Command:
    ```bash
    cd /mnt/data/projects/research/softland/reviews/rc1b
    clojure -Sdeps '{:paths ["src-store" "src-wire" "src-command" "review-scripts"]}' -M:command -m break-journal-e2e
    ```
  - Printed:
    ```
    #:a{:_/a/b 1} (keyword)
      run1: {:answer :accepted, :taken-as 1}
      run2: {:answer :accepted, :taken-as 2}
      DISTINCT ACTS ACCEPTED IN STORE: 2
    #:a{_/nil 1} (symbol->nil)
      run1: {:answer :accepted, :taken-as 1}
      run2: {:answer :accepted, :taken-as 2}
      DISTINCT ACTS ACCEPTED IN STORE: 2
    #:a{_/true 1} (symbol->true)
      run1: {:answer :accepted, :taken-as 1}
      run2: {:answer :accepted, :taken-as 2}
      DISTINCT ACTS ACCEPTED IN STORE: 2
    #:a{_/-1 1} (symbol->Long)
      run1: {:answer :accepted, :taken-as 1}
      run2: {:answer :accepted, :taken-as 2}
      DISTINCT ACTS ACCEPTED IN STORE: 2
    #:a{_/-1.5M 1} (symbol->BigDec)
      run1: {:answer :accepted, :taken-as 1}
      run2: {:answer :accepted, :taken-as 2}
      DISTINCT ACTS ACCEPTED IN STORE: 2
    ```
- **Fix direction:** In `keep-sent!`, refuse with nothing written whenever `(or (= :no outcome) (not= {:sent sent} got))` (and compare canonical `door/text/text` as well — see Break 4).

---

### Break 3 `[run]` — `seam/send-her-making` accepts Clojure `=`-equal non-canonical acts, enabling depot refusal or digest mismatch (bricking her frozen `:own-lane-pick`)

- **Where:** `src-runtime/softland/runtime/seam.clj:993-1009` (`send-her-making`).
- **How it works:**
  `send-her-making` checks `(= act (acts/making {:maker who :person who :pick pick :stands-on []}))` and then passes the caller-supplied `act` (not the canonical act it just built) to `(sent seam act ...)`.
  In Clojure, `=` equates types that `act/parse` and `door/digest` (`softland.store.door.text`) keep strictly apart:
  1. **Refused by `act/parse`, permanently claiming her `act-id`:** `:place '(:fixed-path)`, `:T 1N`, and `:weight 1N` all satisfy `(= act expected)` (`true`), get appended to her lane's depot under her real `act-id` with a different digest, and are refused by the gate (`:place-not-one-of-four` / `:payload-not-of-its-kind`). A subsequent retry with the canonical `acts/making` under the same `pick` then gets **`:not-mine`**.
  2. **Accepted by `act/parse`, but with a different digest:** `:version 1N`, `:stands-on '()`, `:facts (sequence ...)`, and `:seats (sequence ...)` satisfy `(= act expected)` and `act/parse` (`:ok`), yet `door/digest` produces a **different hex digest** (`"1N"` vs `"1"`, `"(...)"` vs `"[...]"`). Any subsequent canonical retry gets **`:not-mine`**.
  3. **`java.util.HashMap`:** `(= (HashMap. canon) canon)` is `true` in Clojure (`APersistentMap.mapEquals`), so `send-her-making` passes the guard, calls `(outcome-of seam who)`, and returns the door's `:read-the-act` instead of `:send-as-another`.
- **How to see it:**
  - Script: `/mnt/data/projects/research/softland/reviews/rc1b/review-scripts/break_runtime_sends.clj`
  - Command:
    ```bash
    cd /mnt/data/projects/research/softland/reviews/rc1b
    clojure -Sdeps '{:aliases {:runtime {:replace-paths ["/mnt/data/projects/research/softland/reviews/rc1b-store/src-store" "src-auth" "src-wire" "src-runtime" "src-command" "test-wire" "test-runtime" "review-scripts"] :replace-deps {org.clojure/clojure {:mvn/version "1.12.4"} com.rpl/rama {:mvn/version "1.6.0"} missionary/missionary {:mvn/version "b.46"} ring/ring-core {:mvn/version "1.11.0"} ring/ring-jetty-adapter {:mvn/version "1.11.0"} org.clojure/data.json {:mvn/version "2.4.0"}} :jvm-opts ["-Xss16m" "-Xmx4g"]}}}' -M:runtime -m break-runtime-sends
    ```
  - Printed:
    ```
    :version 1N (BigInt)         eq=true  parse=:ok            same-dig=false appended=1 ... res=:accepted
    :T 1N (BigInt)               eq=true  parse=:payload-not-of-its-kind same-dig=false appended=1 ... res=:refused
    :weight 1N (BigInt)          eq=true  parse=:payload-not-of-its-kind same-dig=false appended=1 ... res=:refused
    :place list '(:fixed-path)   eq=true  parse=:place-not-one-of-four same-dig=false appended=1 ... res=:refused
    :stands-on list '()          eq=true  parse=:ok            same-dig=false appended=1 ... res=:accepted
    :facts list                  eq=true  parse=:ok            same-dig=false appended=1 ... res=:accepted
    :seats list                  eq=true  parse=:ok            same-dig=false appended=1 ... res=:accepted
    java.util.HashMap            eq=true  parse=:malformed     same-dig=false appended=0 ... res=:read-the-act

    --- Concrete bricking sequence through send-her-making ---
    1st call (bad :place list): {:act-id #uuid "88e5dffa-...", :digest cb9c7e43..., :answer {:answer :refused, :reason :place-not-one-of-four, ...}}
    2nd call (real canonical):  {:act-id #uuid "88e5dffa-...", :digest 786d902e..., :answer {:answer :not-mine}}
    ```
- **Fix direction:** Require `(plain-map? act)` and exact canonical text equality `(= (door-text/text act) (door-text/text expected))` (alongside `(= act expected)`), and send `expected` rather than `act` (or check exact types for every nested collection/integer).

---

### Break 4 `[run]` — `journal-of` keys acts by Clojure `=`, conflating distinct store digests (`1` vs `1N`, `[1 2]` vs `(1 2)`)

- **Where:** `src-command/softland/command/main.clj:550-556` (`journal-of`).
- **How it works:**
  `journal-of` groups kept entries with `(group-by (juxt :who :act) entries)`. Because Clojure `=` equates `1` with `1N` and `[1 2]` with `(1 2)` while `softland.store.door.text` hashes them to different digests (`"1"` vs `"1N"`, `"[1 2]"` vs `"(1 2)"`), editing an act in `acts.edn` from `1` to `1N` (or `[1 2]` to `(1 2)`) matches the old journal entry, reuses the old pick, and sends a different digest under the same `act-id` — producing `:not-mine` (exit 1) instead of sending the new act under a fresh pick.
- **How to see it:**
  - Script: `/mnt/data/projects/research/softland/reviews/rc1b/review-scripts/break_command_journal.clj`
  - Command:
    ```bash
    cd /mnt/data/projects/research/softland/reviews/rc1b
    clojure -Sdeps '{:paths ["src-store" "src-wire" "src-command" "review-scripts"]}' -M:command -m break-command-journal
    ```
  - Printed:
    ```
    1 vs 1N:        (= a1 a1n) = true | digest same? = false
    [1 2] vs (1 2): (= av al)  = true | digest same? = false
    Edit 1 -> 1N resend: SAME PICK? true | SAME DIGEST? false
    ```
- **Fix direction:** Key `journal-of` on `[who (door-text/text act)]` (canonical text matching `door/digest`) instead of `[who act]`.

---

### Break 5 `[run]` `[read]` — `max-number-chars` is hardcoded to `300` (can drift from `ceilings`) and refuses zero-padded / un-scientific lawful values

- **Where:** `src-wire/softland/wire/frame.clj:66-77, 265`.
- **How it works:**
  1. `[read]` Unlike `max-decimal-zeros`, which reads `(:trailing-zeros ceilings/ceilings)`, `max-number-chars` is hardcoded `300`. Law 49 and `ceilings.clj:58-63` anticipate raising `:number-bits` (up to `act/max-number-bits = 217,706`) in a later release; if `:number-bits` is raised past ~296, `frame.clj` will silently refuse lawful numbers the door accepts.
  2. `[run]` Even at `:number-bits = 256`, lawful numbers that pass both `ceilings/over` and `act/parse` are refused by `frame/read-one` when not in normal/scientific form: `0.000…(297 zeros)…1M` (`1E-298M`), `0.000…(298 zeros)…M` (`0E-298M`), `Double/MIN_VALUE` written without scientific notation (327 chars), `000…(300 zeros)…1`, `1e-000…001M`, and whole-number ratios `4/2` / `0/1` (`frame.clj:73, 285` documents zero-padding and `4/2` as deliberate tradeoffs; `break_wire_scan.clj` section 2 confirms no non-padded 256-bit integer in any radix 2..36 or `frame/write`-printed decimal/double is refused).
- **How to see it:** `break_wire_scan.clj` section 2 (`LAWFUL REFUSED:` lines).
- **Fix direction:** Derive `max-number-chars` from `(:number-bits ceilings/ceilings)` (e.g. `(+ (long (:number-bits ceilings/ceilings)) 44)`) so the wire cannot drift from the door.

---

### Break 6 `[run]` `[read]` — `sent-before` accepts `:who nil` and extra top-level journal keys; `hold-names!` swallows all `IOException`s

- **Where:** `src-command/softland/command/main.clj:161-169` (`hold-names!`), `598-604` (`sent-before`).
- **How it works:**
  1. `[run]` `sent-before` checks `(contains? e :who)` instead of `(keyword? (:who e))` (or `act/author-party?`), so `{:sent [{:who nil :act {} :pick <uuid>}]}` is accepted as a valid journal. It also accepts `{:sent [] :uuids [...] :session ...}` (ignoring extra top-level keys on the map instead of checking `(= #{:sent} (set (keys held)))`), silently discarding those extra keys on the next rewrite.
  2. `[read]` `hold-names!` wraps both `FileChannel/open` and `(.force channel true)` in `(catch IOException _ nil)`, silently swallowing genuine `EIO` disk errors on Linux `fsync` rather than ignoring only directory-open unsupported errors (`AccessDeniedException` / `UnsupportedOperationException` on `FileChannel/open`).
- **How to see it:** `break_command_journal.clj` section 2:
  ```
  journal has {:who nil}: [:ok [{:who nil, :act {}, :pick #uuid "..."}]]
  journal has {:sent [] :uuids [...] :session ...}: [:ok []]
  ```

---

### Break 7 `[run]` `[read]` — Proof gaps (`kept-on-disk-checks`, 3,000 random scan trials, `acts-checks`)

- **Where:** `test-runtime/softland/runtime/command_pure_proof.clj:554-581`, `test-wire/softland/wire/pure_proof.clj:338-355, 526-530, 620-628`.
- **How it works:**
  1. `[read]` `kept-on-disk-checks` (`command_pure_proof.clj:554-581`) wraps `write-through!` and `hold-names!` to assert call order around `Files/move`, **but never verifies `.force(true)` is called**: deleting `(.force channel true)` from both functions leaves the test green. Its reported "red" on `39c24bbb` only occurred because those two private vars did not exist yet (`(when (and write names) ...)` skipped the call). *(Note: our `strace` run independently confirmed `fsync` is genuinely called on both the temp file and the parent directory on Linux.)*
  2. `[run]` In `test-wire/softland/wire/pure_proof.clj`'s 3,000 random `scanned-as-read?` trials (`break_more.clj` section 3): **441 (14.7%)** read 0 tokens in `EdnReader` (vacuous pass), **2,356 (78.5%)** throw before EOF (leaving the tail unchecked), and only **126 (4.2%)** are valid 1-form EDN. Its generator `texts-at-random` never generates tokens `> 120` chars (never exercising `max-number-chars` or `max-token-chars` or multi-key `#:`), control/non-ASCII whitespace besides `\u2028`, `#^` (except ~1/1700 chance adjacency), `#<`, `#:`/`##` followed by whitespace or `#_`, non-ASCII letters `>= 256` after `#`, surrogate pairs, or uppercase letters besides `N`/`M`.
  3. `[read]` `acts-checks` (`pure_proof.clj:622, 627-628`) builds `{:e :chair-7 :k :name :v nil :is :hide}` through `acts/rows` and then manually patches it with `(dissoc fact :v)` before checking `act/parse`.

---

### Position on the open hash-collision issue (one paragraph)

A bound on hash-colliding sets and maps belongs **primarily in the wire reader (`softland.wire.frame`)**, with a matching defense-in-depth ceiling in **`softland.store.door.ceilings/over`**. `frame/scan` alone cannot detect `hasheq` collisions without re-implementing string escapes, `#:`, number normalization, and nested collection hashing; conversely, letting `clojure.edn/read` build colliding `PersistentHashMap`/`PersistentHashSet` instances burns O(n²) CPU before `words/check` or `door` ever runs, and any colliding map/set that reaches a depot via a non-wire caller would burn O(n²) CPU again on every Rama Nippy thaw during gate replay (Law 49). Replacing `clojure.edn/read` inside `frame.clj` with a small Softland-owned EDN reader (~200 lines for Softland's restricted EDN subset) that tracks `hasheq` bucket multiplicity per map/set and refuses any bucket over a small constant ceiling (e.g. 16 or 32 — probability `< 10^-25` for random 32-bit hashes at 65,536 parts) closes hash-collision DoS, `#:` amplification (Break 1), and stack-depth limits in one place before allocation, while a matching per-collection `hasheq`-bucket check in `ceilings/over` protects depot replay forever.

---

## 3. What held

- **`frame/scan` vs `EdnReader` token boundaries** (`break_wire_scan.clj` + `javap` of Clojure 1.12.4 `EdnReader`): **0 mismatches** across all 128 ASCII chars in 11 syntactic contexts (`#<c>`, `\<c>`, `1<c>`, `+<c>`, `-<c>`, `a<c>`, `:a<c>`, etc.) plus 60+ crafted edge cases (`#^`, `#<`, `#:` + space/comment/`#_`, `##` + `#_`, `#é`, `#α`, `#uuid"..."`, nested `#_`, comments with `\r`/`\n`, Unicode digits/whitespace, character literals `\\`, `\"`, `\;`, `\#`, `\u0041`, `\o377`, keywords `:a#1/b`, `:-1/2`, `:a'b#1/2`).
- **Numeric / `#_` / ratio DoS fixes and max-frame scan speed** (`break_wire_dos.clj`, `break_wire_scan.clj`): all `RC1` numeric/ratio/`#_` attack frames are refused in `< 2 ms` warm; `token-fault` on a full `25.3 MB` frame runs in `13.7 ms` (single string), `22.3 ms` (comment), `36.6 ms` (385 × 65k keywords), `178 ms` (350k × 64-zero decimals), `186 ms` (12.6M `1`s). Packed 300-char `36r`/hex/`BigDecimal` frames, huge `#inst`/`#uuid` strings (20 MB), `BigDecimal` extreme exponents (`1E±2147483647M`), and `-Xss16m` deep nesting (`200k` / `25M` `[`, `200k` `#_`, `200k` `^:a`) all stay linear or fail fast (`20–63 ms` for `StackOverflowError`).
- **Lawful 256-bit numbers and ids** (`break_wire_scan.clj`): every non-padded 256-bit integer in every radix `2..36` (with `+`/`-`/`N`), hex, octal, 64-trailing-zero decimals, `1.M`, `100.M`, `1.e+1000000M`, `##Inf`, keywords with `#`, `/`, `'`, digits, non-ASCII letters, and nested `#_` + comments all pass `frame/read-one`.
- **CLI `write e k nil` retract** (`break_command_journal.clj`): `write e k nil` and `#_1 nil` emit `{:e :chair :k :colour :is :hide}` and pass `act/parse`, `additions/prepared`, and `declaration/check`; `"nil"`, `false`, `""` (both EDN `"\"\""` and empty argv `""`), `"   "`, `0`, `[]`, `{}` all emit `{:v ...}` and pass; `1/2` and unclosed `{:a 1` are refused as `:value-does-not-read`.
- **CLI `keep!` durability** (`strace` on `keep!`): verified exact OS syscall order `openat(.softland-*.tmp, 0600)` → `write` → `fsync(tmpfd) = 0` → `rename(tmp, target) = 0` → `openat(dir, O_RDONLY)` → `fsync(dirfd) = 0`. Crash points between create, write, force, move, and dir-force all preserve either the previous journal whole or the new journal whole before `client/say` runs.
- **`words/check` on `:send-all`** (`break_runtime_sends.clj`): refuses `{:act a :act-id u}`, `{:act nil}`, `{:act-id nil}` at `:acts` (`:part-not-known`), rejects empty/over-1024 series, and passes lawful acts (including `:act`/`:act-id` keys inside `:facts` and 1,024-act series). *(Asymmetry noted, not a break: singular `:send` still leaves `:act-id` to the door's `:add-its-parts`.)*
- **`seam/send-all-now`** (`break_runtime_sends.clj`): empty `[]`, `nil`, non-map elements `[7]`/`[a1 7]`, missing `:who`, mixed `:who`, and victim act 0 all append 0 acts and make 0 `:signed-in` calls; repeated acts `[a1 a1]` get two `:accepted`, same-pick different-body `[a1 a1']` gets `[:accepted :not-mine]`; door refusal in the middle (`:fit-the-ceilings`, `:take-its-based-on`, `:add-its-parts`) appends only the preceding act, stops, and returns `[receipt0, word]` truly.
- **Auth `module_harness.clj` & runtime `main.clj`**: `->EnterEvent` has 9 args at all call sites (`client.clj:490`, `module_harness.clj:615, 1016`); `unfit-record` (2/2), `reruns` (14/14), `reference-proof 7` (239/239), and `module-check` (51/51) all pass; stale `:gave` print is gone.

---

## 4. Lines to add to `C2`'s prompt

- **Close `#:` namespaced-map amplification in `softland.wire.frame` (`RC1b` Break 1):** Refuse `#:` on the wire (or cap `#:` namespace length + deduplicate namespace checks in `carried-whole?` + enforce `max-token-chars` on expanded keywords), and prove `< 10 ms` warm on `break_ns_amp.clj`'s 64 KiB visitor frame (`#:` + 32k ns + 5,800 keys) and 1.3 MB signed-in frame (`#:` + 65k ns + 200k keys), plus rejection of 131k-char expanded keywords. Derive `frame/max-number-chars` from `(:number-bits ceilings/ceilings)` (`RC1b` Break 5).
- **Check exact round-trip equality and canonical digest keys in `command/main.clj` (`RC1b` Breaks 2, 4, 6):**
  - In `keep-sent!`, refuse with journal untouched unless `(= :ok outcome)` **and** `(= {:sent sent} got)` (closing `#:a{:_/a/b 1}` and `#:a{_/nil 1}` / `#:a{_/-1 1}` silent mutation and duplicate accepted acts on crash-resend).
  - Key `journal-of` by `[who (door-text/text act)]` instead of `[who act]` so Clojure `=` does not conflate acts with different digests (`1` vs `1N`, `[1 2]` vs `(1 2)`).
  - Tighten `sent-before` to require `(keyword? (:who e))` and `(= #{:sent} (set (keys held)))`, and in `hold-names!` catch only directory-open exceptions (`AccessDeniedException` / `UnsupportedOperationException` / `FileSystemException`) rather than swallowing `IOException` from `.force`.
- **Tighten `seam/send-her-making` beyond Clojure `=` (`RC1b` Break 3):** Require `(plain-map? act)`, exact equality with `expected`, and `(= (door-text/text act) (door-text/text expected))` — and pass `expected` to `sent` — so `:place '(:fixed-path)`, `:T 1N`, `:weight 1N`, `:version 1N`, `:stands-on '()`, `:facts '(...)`, and `java.util.HashMap` return `:send-as-another` with 0 appends and 0 `:signed-in` calls. Add tests for these in `test-runtime/softland/runtime/pure_proof.clj`.
- **Tighten `C1b` proofs (`RC1b` Break 7):** Add tests for `write e k "\"nil\""` and empty argv `""`; fix `acts-checks` (`test-wire/softland/wire/pure_proof.clj:622, 627-628`) not to patch `acts/rows` output before `act/parse`; and either verify `FileChannel.force` directly in `kept-on-disk-checks` or note its scope in its docstring.
- **Note for before 2nd person / untrusted sign-ins:** Plan the custom Softland EDN reader + `ceilings/over` `hasheq`-bucket cap to close hash-collision DoS alongside `#:` amplification.

---

## 5. What was run, read, and not checked

- **Ran** (all in scratch copy `/mnt/data/projects/research/softland/reviews/rc1b`, with `b19682b1`'s `src-store` in `rc1b-store`, leaving `/mnt/data/projects/Softland` untouched):
  - Baseline proofs: `softland.wire.pure-proof` (66/0, slowest attack 1.60 ms), `softland.runtime.command-pure-proof` (59/0), `softland.runtime.pure-proof` over `rc1b-store` (44/0), `softland.auth.reference-proof 7` (239/0), `softland.auth.module-check` (51/0), `softland.auth.module-harness reruns` (14/0), `softland.auth.module-harness unfit-record` behind `cluster.lock` (2/0).
  - Bytecode inspection: `javap -p -c` on `clojure.lang.EdnReader` and its 7 inner reader classes (`ednreader.javap`).
  - Kept break scripts under `/mnt/data/projects/research/softland/reviews/rc1b/review-scripts/`:
    - `break_wire_dos.clj` (`#:`, `#inst`/`#uuid`, `BigDecimal` exponents, 300-char numbers, `^`, `#_`, deep nesting, 25.3 MB scan)
    - `break_wire_scan.clj` (exhaustive 128-ASCII × 11-context + Unicode/special-case oracle check against `EdnReader`, lawful-value sweep across radices 2..36, `#:` timing split and 131k-char keyword)
    - `break_ns_amp.clj` (strict `<= 65,536` visitor `#:` timings, signed-in scaling 10k–200k keys, `frame/write` 1,692× output amplification)
    - `break_command_journal.clj` (journal round-trips, `1` vs `1N` / `[1 2]` vs `(1 2)` digest conflict, `sent-before` edge cases, `write` retract matrix, direct Linux dir `FileChannel.force`)
    - `break_journal_e2e.clj` (E2E crash-resend duplicate accepted store acts for `#:a{:_/a/b 1}` and `#:a{_/nil|true|-1|-1.5M 1}`)
    - `break_more.clj` (symbol/keyword `#:` round-trip sweep + 3,000-trial `texts-at-random` vacuity analysis)
    - `break_runtime_sends.clj` (`send-her-making` Clojure `=` bypasses + concrete bricking sequence, `send-all-now` edge cases, `words/check` `:send-all`/`:send` edge cases)
  - `-Xss16m` stack-overflow timing (`200k`/`25M` `[`, `200k` `#_`, `200k` `^:a`) and `strace` syscall verification of `command/main.clj`'s `keep!`.
- **Read:** full `git diff 39c24bbb..216d9454`, `R5/callers-report.md`, `R5/C1b-callers-mend.md`, `R5/C-callers.md`, `proofs/LAWS.md` (laws 38, 49, 54 and surrounding), `src-wire/softland/wire/{frame,words,acts}.clj`, `src-command/softland/command/main.clj`, `src-runtime/softland/runtime/{seam,main,sign_in}.clj`, `src-store/softland/store/{act,door,door/ceilings,door/ids,door/additions,door/text}.clj`, `src-auth/softland/auth/schema.clj`, `test-auth/softland/auth/module_harness.clj`, `test-wire/softland/wire/pure_proof.clj`, `test-runtime/softland/runtime/{command_pure_proof,pure_proof}.clj`.
- **Did not check:** `src-server` (known not to compile on this branch), real power-loss / filesystem crash testing of `keep!`, HTTP/line face integration and cluster runtime proofs (left for `C2`), Auth 200-history cluster equivalence run (only ran `unfit-record` on cluster and pure Auth proofs), or `C2`-scoped items listed in `RC1b-review-C1b.md` ("Already known").
