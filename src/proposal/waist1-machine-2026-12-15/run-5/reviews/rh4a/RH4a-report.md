Model: Gemini (Antigravity)

# RH4a · Adversarial Review of `H4a` (`b19682b1..1546126a`)

## Step 0 — Cloud environment

1. Clone at `/home/antigravity/sid597/Softland` (`main` at `98c2cd76505198a8711c17967b5e69b9cbd427b1`); fetched `origin path2/module` (`b19682b1d996f3122dee77ddb20a28ee21761005..1546126a6b26933c2cb4d071d9af922be984fe73`) and extracted clean scratch archive of `1546126a` into `../scratch/rh4a/`.
2. `java` runs (`openjdk 21.0.13.0.3`, preinstalled); `clojure` (`1.12.8.1686`) installed under `$HOME/.local/bin` and runs cleanly.
3. `lake` (`leanprover/lean4:v4.36.0`) installed via `elan` and built `../scratch/rh4a/proofs/.lake/build/bin/machine` cleanly (50/50 jobs).

- **Scripts kept under:** `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/` (`rh4a_store_attack.clj`, `rh4a_harness_attack.clj`).
- **Existing files modified:** none (all code execution ran in `../scratch/rh4a/`).

---

## 1. Verdict

**`merge after named changes`**

Both deployed-only rules (`:keep-base-signed-T?` and `:live-way-counts-as-signed-in?` + deploy `:came-in`) hold against functional bypasses and lawful-act regressions (1-act key rotation, T-revokes, raising T, reweighting, base `:signatures false`, revoked-way judging point, non-persons via live way, post-lock `:deploy`), and the targeted `RH1` breaks are closed.

However, `H4a` ships **8 concrete breaks (2 P0, 5 P1, 1 P2)** that should be fixed before merge or rolled into `H4b`:
- **P0 #1:** Restoring `:chain-ceiling 16` without fixing `RH2 #2` turns the theoretical depth-11 1-item level-0 revoke lockout into a **live permanent lockout on deployed `1546126a`**.
- **P0 #2:** `:keep-base-signed-T?` introduces a **541× zero-standing read amplification DoS** (`8,115` vs `15` reads from a single unrecorded, unsigned act on the single base microbatch task) and an **$O(M_{\text{owners}})$ read tax** on every non-owner key revocation and unsigned ended-key spam.
- **P1 #3:** `stands/used-by` destroys `:write false` (including `:give true` and read-only) and narrowed-to-empty exact-cover permissions, violating Law 29, killing hung lends, and exposing stale `:exact` digests via `sight/held`.
- **P1 #4:** Three expressible Lean-vs-Store divergences on `:voice :src` (both directions: store takes where Lean refuses, and store refuses where Lean takes), plus `voices/speaks-for` skipping holder verification whenever `:src` is set.
- **P1 #5:** `step_conform/about-the-rule` never inspects `(:build first)` or `(:what first)`, so wrong refusal words (`:backed`) and uncaught judge exceptions (`:what :threw`) both print **`PASSED`**.
- **P1 #6:** `step_conform/came-in-and-seats-herself?` conflates all `:code` refusals with `:not-signed-in`: **stock `1546126a` fails `step_conform 20261216 40000 live-way-counts-as-signed-in?`** with 4 false `:missed` acts, and a buggy store taking an unlawful `T = 99` owner state passes as `:explained`.
- **P1 #7:** `step_conform/row-beside-another-right?` over-broadly drops histories where no other right can write (silently hiding unauthorized-write bugs) and masked Break #3.
- **P2 #8:** Coverage gaps in `H4a`'s proofs and `edition_1.edn` (`0/126` `:owner-state` acts under `:keep-base-signed-T?` across 40,000 acts; `0` coverage of `:keep-base-signed-T?` and `:chain-ceiling 16` in `edition_1.edn`).

---

## 2. Breaks (worst first)

### P0 — Law Violation / Lockout / Single-Task DoS

#### Break 1 `[run]` — `H4a` worsens `RH2 #2` into a live permanent 1-item level-0 revoke lockout by raising `:chain-ceiling` from `8` to `16`

- **Where:** `src-store/softland/store/gate/join.clj:72` (`:chain-ceiling 16`), `join.clj:255-262` (`needs` unconditionally reading `[:last [:counted place root] 256]`), `join.clj:143` (`ids-to-read` walking all ancestor chains).
- **How it works:** `RH2 #2` warned that unconditional `[:counted]` scanning in `join/needs` (even on level-0 revokes, to which Law 19 forbids limits from applying) would permanently lock out even a 1-item level-0 revoke once `:chain-ceiling` was raised from `8` to `16`. `H4a` landed `:chain-ceiling 16` at `join.clj:72` without fixing `join/needs:255-262`. On deployed `1546126a`, setting `:longest-chain-of-lends 12` and creating 256 disjoint depth-11 lend chains rooted at `p3` (now accepted under `:chain-ceiling 16`; refused before `H4a` at depth 9) causes `p3`'s **1-item level-0 revoke** (`{:facts [] :ends [g-own]}`) to hit the 8,192-read ceiling and fail permanently with `[:judged [:refused :code]] {:why :reads-over-a-ceiling}`.
- **How to see it:**
  - Script: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/rh4a_store_attack.clj` (section `D1`)
  - Command (from a clean archive of `1546126a`, with `$REVIEWS` pointing to `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a`):
    ```bash
    clojure -Sdeps "{:aliases {:atk {:extra-paths [\"$REVIEWS\"]}}}" -M:store:atk -m rh4a-store-attack
    ```
  - Printed output:
    ```text
    === D1. H4a :chain-ceiling 16 triggers LIVE 1-item level-0 revoke lockout (RH2 #2 worsened) ===
      256 disjoint depth-11 lend chains setup (deployed :chain-ceiling 16): all 14 acts TAKEN
      1-ITEM level-0 revoke ({:facts [] :ends [g-own]}) on deployed 1546126a:
        answer= [:judged [:refused :code]] why= :reads-over-a-ceiling reads= 7441 rounds= 14
      pre-H4a (:chain-ceiling 8) chain setup answers: {[:judged :taken] 11, [:judged [:refused :backed]] 1, [:judged [:refused :live]] 2}
    ```

#### Break 2 `[run]` — `:keep-base-signed-T?` causes a 541× zero-standing read amplification DoS and an $O(M_{\text{owners}})$ read tax on every non-owner key revocation and unsigned ended-key spam

- **Where:** `src-store/softland/store/gate/join.clj:198-207` (`owners-after`), `join.clj:242` (`needs`).
- **How it works:** `join/needs` runs **before** `judge` (before checking `signed?`, standing, `lawful-state?`, or whether an ended key is live or belongs to a base owner):
  1. **Zero-standing 541× read amplification on the single base microbatch task:** `:seats` in `:softland.store/owner-state` has no count ceiling in `act/shapes` or `ceilings` (bounded only by `:parts 65536`). An unrecorded person with zero standing and **no signature** can send `{:place [:fixed-path] :facts [{:softland.store/owner-state {:seats [8,100 entries reusing 1 fake :ownership UUID and 8,100 distinct :person IDs] :T 1 ...}}]}`. It passes `declaration/check` cleanly; `named-ids` deduplicates the 1 UUID, so with `:keep-base-signed-T? false` the act performs only **`15` reads**. With `:keep-base-signed-T? true`, line 242 issues **`8,100` distinct `[:entry [:policy [:keys-of p]]]` reads** (`8,115` total, **541× amplification**) on the single base microbatch task before `judge` immediately rejects it as unsigned/unbacked. With distinct ownership UUIDs, it also raises per-owner reads on legitimate base owner acts from 2 to 3 (`4,000` seats jumps from `8,013` reads to `:reads-over-a-ceiling`), cutting the maximum base owner count by ~33%.
  2. **$O(M_{\text{owners}})$ tax on every non-owner key revocation and unsigned ended-key spam:** `owners-after` (`join.clj:206-207`) triggers whenever *any* ID in `(:ends act)` has `:kind :key` in `[:started id]` — without checking whether the key is live, whether its holder is a base owner, or whether the act is signed. On a base with $M$ owners, every lawful key revocation by any ordinary non-owner — and every unsigned spam act attempting to end any already-ended key ID — performs $+M$ `[:policy [:keys-of p]]` reads on the single base microbatch task (`520` / `516` reads at $M = 500$ vs `20` / `16` with the flag off).
- **How to see it:**
  - Script: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/rh4a_store_attack.clj` (sections `A1` and `A2`)
  - Command: same as Break 1.
  - Printed output:
    ```text
    === A1. :keep-base-signed-T? zero-standing read amplification on base task ===
      fake seats=1000 reuse-oid=false | decl-ok?=true | deployed: ans=[:judged [:refused :backed]] why=nil reads=3013 rounds=3 | flag-off: ans=[:judged [:refused :backed]] reads=2013 rounds=3
      fake seats=4000 reuse-oid=false | decl-ok?=true | deployed: ans=[:judged [:refused :code]] why=:reads-over-a-ceiling reads=0 rounds=0 | flag-off: ans=[:judged [:refused :backed]] reads=8013 rounds=3
      fake seats=8100 reuse-oid=true  | decl-ok?=true | deployed: ans=[:judged [:refused :backed]] why=nil reads=8115 rounds=3 | flag-off: ans=[:judged [:refused :backed]] reads=15 rounds=3
      fake seats=8180 reuse-oid=true  | decl-ok?=true | deployed: ans=[:judged [:refused :code]] why=:reads-over-a-ceiling reads=8192 rounds=2 | flag-off: ans=[:judged [:refused :backed]] reads=15 rounds=3

    === A2. :keep-base-signed-T? O(M_owners) read tax on non-owner key revoke & unsigned ended-key spam ===
      M=  1 base owners:
        lawful non-owner revoke | deployed: ans=[:judged :taken] reads=21 rounds=4 | flag-off: ans=[:judged :taken] reads=20 rounds=4
        unsigned ended-key spam | deployed: ans=[:judged [:refused :live]] reads=17 rounds=3 | flag-off: ans=[:judged [:refused :live]] reads=16 rounds=3
      M= 50 base owners:
        lawful non-owner revoke | deployed: ans=[:judged :taken] reads=70 rounds=4 | flag-off: ans=[:judged :taken] reads=20 rounds=4
        unsigned ended-key spam | deployed: ans=[:judged [:refused :live]] reads=66 rounds=3 | flag-off: ans=[:judged [:refused :live]] reads=16 rounds=3
      M=200 base owners:
        lawful non-owner revoke | deployed: ans=[:judged :taken] reads=220 rounds=4 | flag-off: ans=[:judged :taken] reads=20 rounds=4
        unsigned ended-key spam | deployed: ans=[:judged [:refused :live]] reads=216 rounds=3 | flag-off: ans=[:judged [:refused :live]] reads=16 rounds=3
      M=500 base owners:
        lawful non-owner revoke | deployed: ans=[:judged :taken] reads=520 rounds=4 | flag-off: ans=[:judged :taken] reads=20 rounds=4
        unsigned ended-key spam | deployed: ans=[:judged [:refused :live]] reads=516 rounds=3 | flag-off: ans=[:judged [:refused :live]] reads=16 rounds=3
    ```

---

### P1 — Law 29 / Conformance / Harness Integrity Breaks

#### Break 3 `[run]` — `stands/used-by` destroys `:write false` (`:give true`, read-only) and narrowed-to-empty exact-cover permissions, killing hung lends and leaking stale `:exact` in `sight/held`

- **Where:** `src-store/softland/store/gate/stands.clj:439-449` (`used-by`), `stands.clj:148-157` (`meet-rights`), `src-store/softland/store/gate/seam.clj:170-175` (`narrower`), `src-store/softland/store/gate/join.clj:878-885` (`used-up`), `src-store/softland/store/gate/sight.clj:103-105` (`as-told`).
- **How it works:**
  1. Because a store row names no `:src`, `join/used-up` (`join.clj:884`) passes **every ID in `(:stands a)`** as `:srcs` to `stands/used-by`.
  2. `stands/used-by` (`stands.clj:443`) marks a permission used whenever `(and (some? (:exact r)) (reaches? r (:digest act)))` — **without checking `(:write r)`**!
  3. Meanwhile, both `seam/narrower` (`seam.clj:172`) and `stands/meet-rights` (`stands.clj:153`) preserve the stale `:exact` digest on an emptied right (`(assoc r1 :see false :write false :give #{})`) when two covers do not meet (e.g., `:exact D1` narrowed to `:exact D2` or another part).
  4. Consequently, when `p2` writes act `D1` under a part-wide write permission `gw` while also standing on `gg` where `gg` is:
     - **(1A)** `{:covers [:exact part D1] :see false :write false :give true}` (cannot write `D1`; used only to lend `l1` to `p3`), `stands/used-by` **destroys `gg`**, violating Law 29 (*"a lend, a give or a narrowing made from it is not its use"*) and **instantly killing `p3`'s hung lend `l1`** (which Lean keeps alive; confirmed against the Lean `machine` in `H3b`);
     - **(1B)** narrowed to `:exact D1` and then narrowed to `:exact D2` (emptied to `:write false`), `stands/used-by` **destroys `gn`** — and before `D1`, `sight/held` (`sight.clj:104-105`) reports the stale `:exact D1` digest on the emptied permission;
     - **(1C)** a read-only exact cover `{:covers [:exact part D1] :see true :write false :give false}`, `stands/used-by` **destroys `gro`**.
- **How to see it:**
  - Scripts: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/rh4a_store_attack.clj` (`C1`) and `rh4a_harness_attack.clj` (`H3b`).
  - Commands:
    ```bash
    clojure -Sdeps "{:aliases {:atk {:extra-paths [\"$REVIEWS\"]}}}" -M:store:atk -m rh4a-store-attack
    clojure -Sdeps "{:aliases {:cmp {:extra-paths [\"proofs/compare/src\" \"$REVIEWS\"]}}}" -M:store:cmp -m rh4a-harness-attack
    ```
  - Printed output (`C1`):
    ```text
    === C1. stands/used-by destroys :write false / :give true / emptied exact-cover permissions ===
      Case 1A (:write false :give true exact cover + hung lend l1):
        gg ended before D1= nil | D1 answer= [:judged :taken] | gg ended AFTER D1= 4
        p3 acting on hung lend l1 after D1 -> [:judged [:refused :live]] (expected :taken, killed because gg was wrongly ended!)
      Case 1B (exact D1 then narrowed to exact D2 -> empty right):
        stored [:narrowed gn] :right= {:part #uuid "9d6d5006-fdc9-3c05-9698-11cb297a24f1", :see false, :write false, :give #{}, :exact "b6dd49876e508215370bbf53d316e8a8e90046b10488e00b6d2859eb5d002df2"}
        sight/held for gn= {:see false, :write false, :give false, :exact "b6dd49876e508215370bbf53d316e8a8e90046b10488e00b6d2859eb5d002df2"}
        d1b answer= [:judged :taken] | emptied gn ended AFTER d1b= 7
      Case 1C (read-only exact cover {:see true :write false :give false}):
        d1c answer= [:judged :taken] | read-only gro ended AFTER d1c= 5
    ```
  - Printed output (`H3b` against Lean `machine`):
    ```text
      H3b (exact-cover :write false :give true permission destroyed by stands/used-by):
        Lean answers:                    act1= judged.taken | started=1,2,3,10,11,20 ended=- reached=part5@0.0.1 | act2= judged.taken | started=1,2,3,10,11,20,21 ended=- reached=part5@0.0.2
        compare-history (as shipped):     {:inexpressible :a-right-beside-the-one-its-row-is-written-under}
        compare-history (exclusion off): first= {:n 1, :what :state, :lean "judged.taken", :build "judged.taken", :lean-digest "started=1,2,3,10,11,20 ended=- reached=part5@0.0.-", :build-digest "started=1,2,3,10,11,20 ended=11 reached=part5@0.0.-"} | step2= {:n 2, :lean "judged.taken", :build "judged.refused.live"}
    ```

#### Break 4 `[run]` — Expressible Lean-vs-Store divergences on `:voice :src` in both directions, plus `voices/speaks-for` skipping holder verification when `:src` is set

- **Where:** `src-store/softland/store/gate/join_forms.clj:126-129` (`core-start` `:voice`), `src-store/softland/store/gate/voices.clj:212-218` (`speaks-for`), `test-store/softland/store/step_conform.clj:248` (`fact` `:voice`).
- **How it works:**
  1. **Store TAKES where Lean REFUSES (`v1a`, `v1b`):** `step_conform.clj:248` only excludes a Lean voice when `:src` is neither `nil`, nor in `:stands`, nor in `(:items model)`. When a Lean voice carries `src = nil` (`v1a`) or `src = 10` (a live `:given` in `items`, `v1b`) while the act stands on `p1`'s live ownership `2`, Lean refuses `judged.refused.backed` (`Core.lean`: `st.src` must be the ownership it hangs on). `join_forms.clj:128` ignores `st.src` and unconditionally fills `:src 2` from `:stands-on`, so the store **takes** the act (`judged.taken`) and `step_conform/compare-history` fails directly.
  2. **Store REFUSES where Lean TAKES (`v2`):** When an initial state holds two live ownerships for `p1` (`10` unseated, `2` seated in state `3`) and `p1` casts a voice with `stands = [10 2]` and `src = 2`, `join_forms.clj:128` picks the *first* matching ownership in `:stands-on` (`10`, unseated!) instead of a seated one. Act 1 is taken by both sides, storing `src = 10` in the store vs `src = 2` in Lean; in Act 2 (closing the lane using that voice), Lean takes it (`judged.taken`) while `voices/speaks-for` checks `(silence/seat now 10)` -> `nil` and the store refuses `judged.refused.backed`.
  3. **Build C `voices/speaks-for` skips holder/borrowing checks when `:src` is set:** At `voices.clj:217`, `(when-let [o (or (:src voice) (counts-for opts under voice))] (when (silence/seat now o) o))` bypasses `counts-for` completely whenever `:src` is present. Calling `voices/speaks-for` directly with a voice held by non-owner `:person.99` and `{:src :oa}` (with `:voice-can-be-lent? false`) returns `:oa`.
- **How to see it:**
  - Scripts: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/rh4a_harness_attack.clj` (`H4`) and `rh4a_store_attack.clj` (`C2`).
  - Printed output (`H4` against Lean `machine`):
    ```text
    === H4. Expressible Lean vs Store divergences on :voice :src (join_forms.clj:128 + step_conform.clj:248) ===
      v1a-voice-src-nil        | lean=["judged.refused.backed"] | compare={:n 1, :what :answer, :lean "judged.refused.backed", :build "judged.taken"}
      v1b-voice-src-given      | lean=["judged.refused.backed"] | compare={:n 1, :what :answer, :lean "judged.refused.backed", :build "judged.taken"}
      v2-unseated-own-first    | lean=["judged.taken" "judged.taken"] | compare={:n 2, :what :answer, :lean "judged.taken", :build "judged.refused.backed"}
    ```
  - Printed output (`C2` direct `voices/speaks-for`):
    ```text
      direct voices/speaks-for bogus :src (p99->oa):  :oa
    ```

#### Break 5 `[run]` — `step_conform/about-the-rule` never checks `(:build first)` or `(:what first)`: wrong refusal words and uncaught judge exceptions both print `PASSED`

- **Where:** `test-store/softland/store/step_conform.clj:879-890` (`about-the-rule`), `step_conform.clj:990-993` (`run-all` pass predicate).
- **How it works:** When testing a deployed-only rule (`keep-base-signed-T?` or `live-way-counts-as-signed-in?`), `about-the-rule` classifies a history's first difference as `:explained` using only `(and (= machine (:lean s)) (about s))`. It never checks `(:what first)` (so `:what :threw` and `:what :state` pass!) and never checks `(:build first)` (so under `:keep-base-signed-T?`, returning `judged.refused.backed` instead of `judged.refused.code` passes!).
  - Injecting `[:refused :backed]` instead of `[:refused :code]` on `:keep-base-signed-T?` yields **`21 :explained, 0 :unexplained, 0 :missed` -> `pass-pred=true`**.
  - Injecting `(throw (RuntimeException. ...))` inside `locks-the-base?` (`:what :threw`) yields **`21 :explained, 0 :unexplained, 0 :missed` -> `pass-pred=true`**.
  - Injecting `(throw (RuntimeException. ...))` inside `with-her-who-came` on `pairs/make-not-signed-in` (`:what :threw`) yields **`1 :explained, 0 :unexplained, 0 :missed` -> `pass-pred=true`**.
- **How to see it:**
  - Script: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/rh4a_harness_attack.clj` (`H1`).
  - Printed output:
    ```text
    === H1. about-the-rule blind spot: wrong refusal word AND judge throws count as :explained (PASSED) ===
      keep-base-signed-T? (unmodified)           | explained=21 unexplained=0 missed=0 | pass-pred=true | sample=["b18" :answer :lean "judged.taken" :build "judged.refused.code" :notes {}]
      keep-base-signed-T? (WRONG :backed!)       | explained=21 unexplained=0 missed=0 | pass-pred=true | sample=["b18" :answer :lean "judged.taken" :build "judged.refused.backed" :notes {}]
      keep-base-signed-T? (THROWS crash!)        | explained=21 unexplained=0 missed=0 | pass-pred=true | sample=["b18" :threw :lean "judged.taken" :build "judged.refused.code" :notes {:why :the-judge-threw, :threw "java.lang.RuntimeException"}]
      live-way-counts (THROWS crash on pair!)    | explained= 1 unexplained=0 missed=0 | pass-pred=true | sample=["pairs/make-not-signed-in" :threw :lean "judged.refused.code" :build "judged.refused.code" :notes {:why :the-judge-threw, :threw "java.lang.RuntimeException"}]
    ```

#### Break 6 `[run]` — `step_conform/came-in-and-seats-herself?` conflates all `:code` refusals with `:not-signed-in`: fails stock `1546126a` on seed `20261216 40000` and passes a buggy store taking unlawful `T = 99`

- **Where:** `test-store/softland/store/step_conform.clj:724-735` (`came-in-and-seats-herself?`), `step_conform.clj:740-741` (`triggers`).
- **How it works:** `came-in-and-seats-herself?` matches any act where an unrecorded person via a live way starts `:open` or self-`:ownership`, and `triggers` pairs it with `(= "judged.refused.code" (:lean s))`. Because `judged.refused.code` covers *all* code refusals (wrong place, unlawful owner state, stray act-id, missing key, act size > 16, seating a second unrecorded person), any act that fails for an independent `:code` reason is misclassified:
  1. **Real failure on stock `1546126a`:** Running `step_conform 20261216 40000 live-way-counts-as-signed-in?` **FAILS** with 4 false `:missed` acts (`m404` act 4: `:stray :act-id-not-made-from-the-act`; `m604` act 1: wrong place `:policy`; `m1604` act 1: unlawful `T = 99`; `m2894` act 2: wrong place `[:part 5]`), even though the store rightly refused all 4 with `:code`.
  2. **Inverted oracle:** On a synthetic making act with unlawful `T = 99` sent by an unrecorded person via a live way, the **correct store** (refusing `:code`) fails as `:missed`, whereas a **buggy store** with `join/lawful-state?` stubbed to `(constantly true)` that **takes `T = 99`** is marked `:explained` with `0 :missed` (**PASSES**).
- **How to see it:**
  - Command 1 (stock `step_conform` on archive of `1546126a`):
    ```bash
    clojure -Sdeps '{:aliases {:cmp {:extra-paths ["proofs/compare/src"]}}}' -M:store:cmp -m softland.store.step-conform 20261216 40000 live-way-counts-as-signed-in?
    ```
  - Printed output (stock `step_conform`):
    ```text
    with :live-way-counts-as-signed-in? alone beside the machine's inputs: 60 histories differ, 60 of them first at an act that the rule is about, 0 at another; 4 acts that the rule is about were answered as the machine answers them
       missed [["m404" 4] ["m604" 1] ["m1604" 1] ["m2894" 2]]
    FAILED 15, with :live-way-counts-as-signed-in? alone: the step differs from the Lean at the acts that the rule is about, and at no other.
    ```
  - Command 2 & Script: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/rh4a_harness_attack.clj` (`H2`).
  - Printed output (`H2`):
    ```text
    === H2. came-in-and-seats-herself? false :missed (20261216 40000) & false :explained ===
      Exact 4 :missed histories from `step_conform 20261216 40000 live-way-counts-as-signed-in?`:
        m404 act 4 | who=:person.3 place=:fixed id=[:picked :person.3 5001 3] | lean=judged.refused.code build=judged.refused.code | notes={:stray :act-id-not-made-from-the-act} | T=(1)
        m604 act 1 | who=:person.3 place=:policy id=[:picked :person.3 5001 1] | lean=judged.refused.code build=judged.refused.code | notes={} | T=(1)
        m1604 act 1 | who=:person.3 place=:fixed id=[:picked :person.3 5001 1] | lean=judged.refused.code build=judged.refused.code | notes={} | T=(99)
        m2894 act 2 | who=:person.2 place=[:part 5] id=[:picked :person.2 5002 1] | lean=judged.refused.code build=judged.refused.code | notes={} | T=(1)
      Synthetic unlawful T=99 making act by unrecorded person via live way:
        Lean answer:   judged.refused.code | started=- ended=- reached=-
        Correct store: {:missed [[syn-unlawful-T99 1]]} (FAILS :missed even though store rightly refused :code!)
        Buggy store (lawful-state?=true -> TAKES T=99!): {:missed [], :explained [[syn-unlawful-T99 1]]} firsts= [{:lean judged.refused.code, :build judged.taken}]
    ```

#### Break 7 `[run]` — `step_conform/row-beside-another-right?` over-broadly excludes histories where no other right can write (hiding unauthorized-write bugs) and masked Break 3

- **Where:** `test-store/softland/store/step_conform.clj:610-625` (`row-beside-another-right?`), `step_conform.clj:789`.
- **How it works:**
  1. Line 624 excludes *every* history where Lean returned `judged.refused.backed`, the act writes a row with a lowered `:src`, and `:stands` contains at least one other right — **without checking whether that other right is on the same part, held by the sender, standing, or has `:write true`**. When `p2` holds `g1` (`part 5, write=false`) and `g2` (`part 6, write=true`), neither right can write `part 5`, so both Lean and the store must refuse. Yet `compare-history` drops the history as `:inexpressible` — and even when `stands/may-write` is mutated to `(constantly {:answer :yes})`, the catastrophic unauthorized-write bug is silently hidden.
  2. Line 625 excludes *every* history where any non-source right in `:stands` has an exact cover (`acts-covered`), regardless of whether that right has `:write true`. That broad exclusion directly masked Break 3 (`stands/used-by` destroying `:write false :give true` exact-cover permissions).
- **How to see it:**
  - Script: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/rh4a_harness_attack.clj` (`H3a` and `H3b`).
  - Printed output (`H3a`; `H3b` shown under Break 3):
    ```text
    === H3. row-beside-another-right? over-broad exclusion hides real store bugs ===
      H3a (g1 part 5 write=false, g2 part 6 write=true -> NEITHER can write part 5):
        Lean answer:                      judged.refused.backed | started=1,2,3,10,11 ended=- reached=-
        compare-history (normal store):   {:inexpressible :a-right-beside-the-one-its-row-is-written-under}
        compare-history (BUGGY may-write=yes!): {:inexpressible :a-right-beside-the-one-its-row-is-written-under} (bug SILENTLY HIDDEN!)
    ```

---

### P2 — Proof & Pin Coverage Gaps

#### Break 8 `[run]` — `step_conform` never triggers `:owner-state` acts under `:keep-base-signed-T?` across 40,000 acts, and `edition_1.edn` has zero coverage of `:keep-base-signed-T?` and `:chain-ceiling 16`

- **Where:** `test-store/softland/store/step_draw.clj:668-677` (`base-history`), `test-store/softland/store/editions/edition_1.edn`, `test-store/softland/store/{stands_proof,seam_proof,voices_proof}.clj`.
- **How it works:**
  1. Across `step_conform 20261215 10000 keep-base-signed-T?` (`35/35`) and `step_conform 20261216 40000 keep-base-signed-T?` (`126/126`), **100% of triggered differences** were 1-end key revocations (`kind 126 [:answer "judged.taken" "judged.refused.code" [] 1]`); **0** were `:owner-state` acts (dropping a keyed owner, raising `T`, or reweighting) because `base-history` rarely reaches a multi-owner state with a keyless owner before replacing `:owner-state`. Likewise, in `10000` acts under `:live-way-counts-as-signed-in?`, `12/12` were lane-making acts (`0` self-seating owner acts; `1/60` in `40000` acts).
  2. In `edition_1.edn`, disabling `:keep-base-signed-T?` or setting `:chain-ceiling 8` leaves the fixture digest (`94ce3d15...`) **100% unchanged** (`E1`). Only `:live-way-counts-as-signed-in?` and deploy `:came-in` moved the digest from `b19682b1`'s `c342a931...` to `94ce3d15...` (exact bit-for-bit match verified when both are turned off; 0 base answer diffs, 49 lane answer diffs from `person.1`'s and `person.5`'s lanes at `0.5 * newest`).
  3. `[read]` `seam_proof.clj` (`s29-narrowed-to-one-act`) and `stands_proof.clj` (`exact-cases`, `narrowed-cases`) never test `stands/used-by` with `:write false` or emptied narrowings; `voices_proof.clj` (`check-4`) never tests `speaks-for` with a non-owner `:holder` carrying a `:src`.
- **How to see it:**
  - Script: `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/rh4a_store_attack.clj` (`E1`), plus `step_conform 20261216 40000 keep-base-signed-T?`.
  - Printed output (`E1`):
    ```text
    === E1. edition_1.edn digest breakdown ===
      fixture digest:                       94ce3d157adda9ce66c6cd1318222517132bc19076f68950463605d74037550f
      1546126a deployed:                    94ce3d157adda9ce66c6cd1318222517132bc19076f68950463605d74037550f (matches fixture? true )
      - :keep-base-signed-T? false:         94ce3d157adda9ce66c6cd1318222517132bc19076f68950463605d74037550f (unchanged? true )
      - :chain-ceiling 8:                   94ce3d157adda9ce66c6cd1318222517132bc19076f68950463605d74037550f (unchanged? true )
      - :live-way-counts-as-signed-in? F:   2b5ab1f296d46b357fa0a5a53e905fffafeac21e9975ef54b7cb3ec26fc2baa2 (unchanged? false )
      - deploy :came-in off only:           ad8ed23e9292873bddf2f6a81b73f1a2480e56e19ef024f319039fbd854ddf57
      - BOTH live-way F + deploy came-in F: c342a93188925cfdd742fd92d3c05aea1dadc24e00f750cfd3c36796061c0581 (matches b19682b1 c342a931...? true )
      answer diffs (both-off -> deployed): base= 0 lanes= 49
    ```

---

## 3. What held

1. **`:keep-base-signed-T?` functional soundness (`[run]`, `A3`):**
   - 1-act key rotation (`{:facts [new-key] :ends [old-key]}`) for sole base owner is **taken**, and ending the rotated key is then refused `:code`.
   - Owners revoking another owner's key by T when a third owner is keyless (dropping keyed weight below T) is refused `:code`.
   - Raising `T` above keyed owners' weight and reweighting a keyless owner so keyed weight `< T` are both refused `:code`.
   - Setting `:signatures false` on the base owner state still enforces Law 32 (`must-sign?`) and `locks-the-base?` (ending the sole owner's last key is still refused `:code`).
   - Duplicate `:owner-state` facts in one act are refused `:code`; non-base unsigned lanes remain unaffected.
   - `[read]` `microbatch_gate.clj` + `walk.clj` judge acts sequentially on the base task, updating `$$microbatch-entries` before the next act in the same batch, so two acts in one microbatch cannot both pass against stale key state.
2. **`:live-way-counts-as-signed-in?` and deploy `:came-in` (`[run]`, `B1`):**
   - Non-persons (`:agent`, `:run`, `:system`) arriving through a live way are NOT treated as signed-in (`[:judged [:refused :policy]]` for agent/run, `[:judged [:refused :backed]]` for `:system`).
   - An unrecorded person via a live way may make a lane and self-seat in an unsigned lane (with T voices), but cannot seat a second unrecorded person (`:code`), and cannot self-seat in a signed lane without a key/signature (`:backed`).
   - A sign-in way revoked between door stamp (`:base-point 3`) and judging point (`:reached :base 4`) is refused `:backed` (neither `signed-in?` nor `with-her-who-came` accepts the revoked way).
   - `:deploy` after the deploy lock has closed (both while a way lives and after all ways have been ended, `:ways-ever true`) is refused `:backed`; `p2` sending a `:deploy` key while the lock is open after `p1`'s Act 1 is refused `:backed`.
   - Deploy `[:came-in :person.1] true` is properly copied into `:copy` at base-point 1 (`adds-a-point?` is true for `[:rec p]`).
3. **Mended `RH1` edge cases (`[run]`, `C2`):**
   - 3 narrowings in 1 act (`part -> part-b -> part`) leave both the give and its hung lend unable to write (`:backed`); narrowing + ending the same permission in 1 act leaves it ended (`:live`); narrowing a lend to `D1`, narrowing its lender to `D2`, then narrowing its lender back to `part` leaves the lend dead (`:backed`).
   - Removal by silence with 1 start + 2 ends (`[o2, v_old]`) and with `[owner-state, challenge]` are refused `:backed` in both open and closed lanes.
   - `seam/arrive` on a broken `act/rules` act combined with `> 1 MiB` value (`:value-too-large-for-the-store`), `> 18 MiB` act-bytes (`:act-too-large-for-the-store`), or a 65,537-char keyword (`:number-or-keyword-too-long`) consistently returns the bound word as `:refused-unheld` without computing an act digest for the over-ceiling cases.
4. **Harness & comparer pieces (`[run]`, `H5`, baseline `step_conform`):**
   - `conform/text.clj` (`owners-text` / `parse-owners` with `*owner-settings?* true`) round-trips cleanly across all 24 combinations (`8 :voice` bit combos × `3 :stops` strings, `0` mismatches) and matches `proofs/Conform/Text.lean` bit order (`dies-with-state`, `taken-back`, `lent`) and `all-stops` (`"hvcoxty"`).
   - `with-the-one-clock` modifies only 5 of 550 pairs (`pairs/g-f024Red`, `-2`, `-3`, `-4` with `:stops "hv"`, and `pairs/e3-readNeon8aRed` with `:stops "hvoxty"`), matching `H4a`'s report.
   - `lane-of-another-maker?` excludes only multi-maker lane-ID mismatches; `seam_proof.clj` independently covers `join.clj:742` (`s-making-lane-id`) with a valid red copy.
   - All 7 new `step_conform` shapes are reached and `step_conform 20261215 10000` (`as-the-lean`) passes with `0` differences across `724` drawn histories + pairs + generated + base-first.
   - All 10 non-timing pure store proofs pass (`act`, `stands`, `voices`, `editions`, `allowed`, `intents`, `cover-fence`, `seam`, `pins`, `read-path-pure`), and every new red copy in `seam_proof`, `stands_proof`, `voices_proof`, and `read_path_pure_proof` fails for the exact rule it names (`[read]`).

---

## 4. Lines to add to the store's mend (`H4b`)

1. **Fix `RH2 #2` before shipping `:chain-ceiling 16`** (`join.clj:255-262`): do not read `[:person-count]` or `[:last [:counted ...]]` (or walk their ancestor chains) for level-0 / only-takes-away acts (`{:facts [] :ends [...]}` and pure narrowings), and bound lend-chain ancestor reads so `:chain-ceiling 16` cannot lock out lawful revokes.
2. **Eliminate `:keep-base-signed-T?` read amplification and non-owner revoke tax** (`join.clj:198-207, 242`):
   - In `owners-after`, **gate** reading `[:policy [:keys-of p]]` on: (a) for `:owner-state` acts, only after checking the act is signed with a valid key / lawful owner state (or keep a small base-owner-count / keyed-owner fold in `seam/writes`, OR only read `[:keys-of p]` after `standing` / in a gated round when `:signature` is present and seats are distinct/within a bound), and (b) for key-ending acts, **only when an ended key is live (`(nil? (have-entry have [:ended id]))`) AND its `:holder` is actually a current base owner** (and if that owner holds `>= 2` live keys in `[:keys-of holder]`, ending 1 key cannot reduce keyed weight, so zero other owners' `[:keys-of]` need to be read!).
3. **Fix `stands/used-by` and stale `:exact` on empty rights** (`stands.clj:153, 443`, `seam.clj:172`):
   - In `stands/used-by` (`stands.clj:443`), require **`(:write r)`** (and `(= part (:part r))`) before marking an exact-cover permission used.
   - In `seam/narrower` (`seam.clj:172`) and `stands/meet-rights` (`stands.clj:153`), `dissoc :exact` when covers do not meet (leaving `{:part (:part r1) :see false :write false :give #{}}`), so emptied permissions never carry a stale `:exact` into `used-by` or `sight/as-told`.
   - Add regression tests + red copies to `stands_proof.clj`, `seam_proof.clj`, and `read_path_pure_proof.clj` covering `:write false :give true` exact covers with hung lends and emptied exact narrowings.
4. **Fix `:voice :src` handling and `voices/speaks-for`** (`join_forms.clj:128-129`, `voices.clj:217`, `step_conform.clj:248`):
   - In `join_forms.clj:128`, prefer a **seated** live ownership of `who` in `:stands-on` (matching the current owner state's `:seats`) when filling `:src` for a voice.
   - In `voices/speaks-for` (`voices.clj:217`), verify that `(:holder voice)` owns `:src` (or borrows from `:src` under `:voice-can-be-lent?`) rather than blindly trusting `:src`.
   - In `step_conform.clj:248`, exclude Lean voices whose `st.src` is not a seated ownership of `who` present in `:stands` (or document the exact store-form restriction explicitly) so `step_conform` never silently passes divergent voice histories.
5. **Harden `step_conform` deployed-rule checking and exclusions** (`step_conform.clj:610-625, 724-735, 879-890`):
   - In `about-the-rule` (`step_conform.clj:879-890`), reject `:what :threw` and `:what :state` as `:unexplained` and check that `(:build first)` matches the expected deployed answer (`"judged.refused.code"` for `:keep-base-signed-T?`; `"judged.taken"` or `"judged.refused.policy"` for `:live-way-counts-as-signed-in?`).
   - Tighten `came-in-and-seats-herself?` (`step_conform.clj:724-735`) so it only fires when the act is otherwise valid (not a stray, sits at `:fixed-path`, lawful owner state, has key if `:signatures true`, no other unrecorded person seated, within `:act-size`), eliminating the 4 false `:missed` failures on `20261216 40000` and the inverted oracle on unlawful owner states.
   - Narrow `row-beside-another-right?` (`step_conform.clj:610-625`): on line 624, only exclude when another standing right in `:stands` held by `(:who a)` actually grants `:write` on `(:place a)`; on line 625, only exclude when a non-source right in `:stands` has an exact cover **with `:write true` reaching `a`**.
6. **Close proof and pin coverage gaps** (`step_draw.clj`, `pins_proof.clj` / `edition_1.edn`):
   - Add a `base-history` plan in `step_draw.clj` that seats multiple base owners, revokes one owner's key, and proposes an `:owner-state` dropping a keyed owner or raising `T`, so `step_conform ... keep-base-signed-T?` exercises `:owner-state` lockouts, not only key revocations.
   - When `edition_1.edn` is next regenerated, include at least one `:keep-base-signed-T?` refusal and one chain of length `> 8` so the pin actually guards both deployed settings.

---

## 5. What was run, what was read, and what was not checked

### What was run (in clean scratch archive `../scratch/rh4a/` of `1546126a`)
- Pure store proofs (all 11):
  - `act-proof` (42/42 pass), `stands-proof` (All held), `voices-proof` (17/17 + 52 red), `editions-proof` (19/19 + 41 red), `allowed-proof` (13/13), `intents-proof` (4/4), `cover-fence-proof` (13/13), `seam-proof` (all pass + red), `pins-proof` (PASSED + red), `read-path-pure-proof` (all pass + red): **all green**.
  - `door-proof`: 47/48 passed; 1 wall-clock timing assertion failed on cloud VM (`675.8 / 608.6 / 444.0 / 543.3 ms` vs `250 ms` bound — timing not trusted on cloud per `CLOUD.md`).
- Lean conformance harness (`step_conform`, against locally built `proofs/.lake/build/bin/machine`):
  - `step-conform 20261215 10000` (`as-the-lean`): **PASSED** (724 drawn histories compared, 0 diffs).
  - `step-conform 20261215 10000 keep-base-signed-T?`: **PASSED** (35 explained, all `[] 1` key revokes, 0 unexplained, 0 missed).
  - `step-conform 20261215 10000 live-way-counts-as-signed-in?`: **PASSED** (12 explained, all making acts, 0 unexplained, 0 missed).
  - `step-conform 20261216 40000 live-way-counts-as-signed-in?`: **FAILED** (60 explained, 0 unexplained, **4 missed**: `m404` act 4, `m604` act 1, `m1604` act 1, `m2894` act 2 — Break 6).
  - `step-conform 20261216 40000 keep-base-signed-T?`: **PASSED** (126 explained, 126/126 `[] 1` key revokes, 0 `:owner-state` acts — Break 8).
- Custom adversarial scripts (kept under `src/proposal/waist1-machine-2026-12-15/run-5/reviews/rh4a/`):
  - `rh4a_store_attack.clj` (`A1`, `A2`, `A3`, `B1`, `C1`, `C2`, `D1`, `E1`).
  - `rh4a_harness_attack.clj` (`H1`, `H2`, `H3a`, `H3b`, `H4`, `H5`).

### What was read
- Full `git diff b19682b1..1546126a` (all 14 files).
- Store source at `1546126a`: `src-store/softland/store/gate/{join,join_forms,seam,stands,voices,sight,silence,signing_keys}.clj`, `door/{declaration,ceilings}.clj`, `act.clj`, `module/{microbatch_gate,walk}.clj`, `record/in_memory.clj`.
- Tests & comparer at `1546126a`: `test-store/softland/store/{step_conform,step_draw,seam_proof,stands_proof,voices_proof,read_path_pure_proof,pins_proof,hand}.clj`, `editions/edition_1.edn`, `proofs/compare/src/softland/compare/conform/text.clj`.
- Laws & Lean at `1546126a`: `proofs/LAWS.md`, `proofs/Machine/Core.lean`, `proofs/Conform/Text.lean`.
- Context & prior reviews: `CLOUD.md`, `RH4a-review-H4a.md`, `H4a-store-mend-judge.md`, `H-design-note.md`, `H-report.md`, `RH2-report.md`, `RH3-report.md`, `reviews/rh1-at-h4a/out-attack{1,2}.txt`, `reviews/h4a/*`.

### What was not checked
- **Rama cluster proofs** (`gates_proof`, `second_run_proof`, `weight_proof`, live `InProcessCluster` / multi-task runs): **not run: cloud** (per `CLOUD.md`).
- **Wall-clock timing assertions** (`door_proof` 250 ms bound, Sentence 20 `<3 s` / `<10 ms` bounds): **not run: cloud** (per `CLOUD.md`).
- **`src/app/server/env.clj` and `.env` files:** never read.
