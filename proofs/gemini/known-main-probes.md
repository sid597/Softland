# Stage-5B-Only Regression Probes Against `main`

> **QUARANTINE NOTICE:** FORBIDDEN during Stages 1, 2, 3, 4, and 5A.
> Open this file **only** in Stage 5B (`repo-differ`) after
> `./proof/gemini/check-pipeline.sh --through 5a` passes.

When diffing `05-derived-spec.md` against `src-store/`, `src-runtime/`,
`src-auth/`, and `src/proposal/OPEN-FOR-SID.md`, verify and report explicitly
how the independently derived specification addresses each of these five
code-verified issues observed on `main` during initial exploration (plus any
additional discrepancies Stage 5B finds):

1. **Post-Setup `:base` & `:system` Freeze (`src-runtime/softland/runtime/sign_in.clj:428-450`, `seam.clj:27-29`):**
   - `setup!` births `:base` with `:system` as sole `:owner` and grants the
     first human `{:see true :write :all :give #{:see :write :give}}` —
     withholding both `:owner` (needed to write `:softland.store/marked-keys`,
     `:builds-on`, `:who-may-read-acts` on `:base`) and `:everyone` inside
     `:give`.
   - No post-setup runtime mechanism allows stored policy data to trigger
     bounded `:system` acts (e.g., updating `:softland.store/limits` on a made
     lane or birthing new shared system lanes), and sign-in ways / converters /
     wire words are hardcoded Clojure rather than data in `:base`.

2. **Public `:anyone` `:see` 32-Slot Victim DoS & Unbounded `:base` Cluster PState Bloat (`src-store/softland/store/gate/chain.clj:63`, `decision.clj:369, 539-553, 670, 773`):**
   - On `:base` (or any lane with `:anyone` `{:see true}`), `(chain/held-by?
     :anyone :person.attacker)` is `true` for any signed-in stranger with zero
     `:write` rights.
   - `fact-fault` (`:670`) routes permission facts to `give-fault` before
     checking `:write` (`:683`), and `may-pass?` (`:369`) allows lending `:see`
     to any `:agent.<uuid>` or `:run.<uuid>`.
   - Result A: Any stranger can stuff 32 `{:see true}` lends onto a victim's
     `:agent.sid` on `:base`, hitting `:holder-would-hold-too-many-permissions`.
   - Result B: Because `[:exact-act digest]` gives are uncounted in
     `holders-fault` (`:773`) — and `{:allows {:see true}, :covers [:exact-act
     h]}` is accepted despite being denotationally empty (`lanes.clj:28`) — any
     signed-in stranger can write unlimited accepted rows into `:base`'s
     all-task-replicated `$$microbatch-facts`.

3. **Confused-Deputy Exfiltration via `:run` Lending (`B5a` / `B8`, `decision.clj:350-373`, `src-store/README.md:1733-1739`):**
   - Running third-party/shared code-as-data inside a scoped `:run.<id>` lent
     `{:see true :write :all}` (with `:give` empty) currently allows that `:run`
     to lend `{:see true :write :all}` directly to a foreign `:agent.<attacker>`
     because `act/borrower?` checks no principal ownership at the gate; and CLI
     `run end` closes the Auth session without ending the store permission.

4. **Async Live-Read Skew: `A3` (ABA on `NONE>`), `A4` (Post-Revoke Leak), and `A4-bis` (Pre-Grant Shared-Push Time-Travel Leak in `src-store/softland/store/read_path.clj:503-523, 578-589`):**
   - `(:pushes @held)` is shared across readers in the runtime JVM with no
     grant-transition barrier select. If Alice writes a secret at `stamp=4`,
     retracts it at `stamp=5` (diff still in flight on `@push`), and grants Ben
     `:see` at `stamp=6`, Ben validates `lane-rights` at `stamp=6` and reads
     Alice's stale `@push` at `stamp=4` — exposing a secret retracted before Ben
     ever had access.

5. **Absorbing Override Ideal ("Un-Override Gap" in `src-store/softland/store/module/walk.clj:132-133`) & Mid-Chain Tombstone Orphans (`chain.clj:29-33, 120-137`, `read_path/lanes.clj:91-101, 401`, `answer.clj:39-43`):**
   - Once a lane writes or retracts `(e, k)`, no act can ever restore
     transparent live inheritance from `:base` (retracting masks `:base` with
     `:nothing-here`).
   - Ending middle permission `P1` in `P0 -> P1 -> P2` writes a `nil` retract
     erasing `:lent-from P0` while leaving fallen `P2` counted in
     `permissions-by-holder`, causing `chain/above?(P0, P2)` to return `false`
     and blocking ancestor cleanup.
   - Check also 1-hop vs. transitive `builds-on` resolution and `:points-at`
     behavior across overlay stacks with unmarked nearer lanes.
