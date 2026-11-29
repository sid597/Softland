# Open Questions for Sid

> **Live queue:** One home for unresolved calls waiting on Sid, instead of scattering them across dated handoffs and chat logs. Add an entry here only when an unresolved call survives engineering checks; delete the entry in the same commit that resolves or builds it.
>
> **Provenance:** Extracted verbatim (neutral, without session picks) from the 2026-11-29 `05:53 UTC` consolidation against `main` (`06709190`) — captured *before* Sid's 29 Nov Group A pushbacks, so sessions testing blind triage against pre-Nov-29 records meet all 21 items uncontaminated. Note that `"I"` / `"my"` in the body below reflects Sid's voice from that neutral sheet; items listed here are *candidates* put to Sid, not automatically confirmed decisions.

## Context: What Softland Is Committed To, and What Exists on `main` Today

- **Core commitment:** Softland is a medium where humans and agents understand, create, and change things together. On every layer and dimension we want to provide the full spectrum of solutions with a clean day-1 default — keeping independent jobs apart in IDs, keys, and stored shapes rather than fusing concerns that merely coincide on day 1.
- **Stack & truth:** Rama is truth (depots -> topologies -> PStates; clients read materialized state via Rama pushes; caching is stopped for adversarial examination). No real user data is kept yet, so changing a stored shape today costs fixture regeneration, whereas once real data starts, depot logs are kept forever and never trimmed.
- **Store (`src-store`) as built on `main`:**
  - Two depots (`*streaming-depot`, `*microbatch-depot`), partitioned by `:lane`. No gate reads a clock or the other gate's PStates; rerunning the gates over the two depots reproduces identical PStates. `:base` starts on microbatch (fact rows copied to all tasks); every other lane starts on streaming.
  - **Lane vs. Layer:** A **lane** is strictly what one gate orders (one depot partition). **Layer** is my product word for a group of acts of any size; the store enforces no fixed hierarchy on layers (`:softland.store/builds-on` is an optional default read list on a lane; any read can pass its own `:lanes` list).
  - **Act shape:** 8 parts (`:version 1`, `:who`, `:lane`, optional `:permission` UUID, `:session` id, optional `:based-on {fact-id carried-stamp}`, optional `:because-of act-id`, `:facts [{:e id :k id :v optional :replaces optional-fact-id}]`). The door adds `:act-id [lane uuid]` (speed word removed from `act-id`; door reads `[lane :softland.store/depot]`) and `:door-time`. IDs and fact keys `:k` are readable keywords or UUIDs.
  - **Permissions (Slice 1 built on `main`):**
    - Each permission is a fact under `:softland.store/permission` on its own UUID, holding `:holder`, `:allows` (some of `:see true`, `:write :all`, `:give #{:see :write :give :everyone}`, `:owner true`), `:covers` (`[:default-group lane]` or `[:exact-act digest]`), `:given-by`, and optional `:session`, `:under`, `:lent-from`.
    - Store party IDs carry kind: `:person.<uuid>`, `:agent.<uuid>`, `:run.<uuid>`, `:system`, plus holder-only `:anyone` (`:see` only) and `:anyone-signed-in` (`:see` and `:write` only).
    - Holding `:see` or `:write` includes lending it (`:lent-from`) to an agent or run; passing rights to another person requires `:give` (`:everyone` inside `:give` is required to grant/raise for `:anyone` or `:anyone-signed-in`).
    - A give to a person stands on its own by default (`:lent-from nil`, surviving if the inviter leaves). A give to an agent or run is always `:lent-from` (max depth 32), capped at each moment by what every lender above holds, and falls if any lender above ends.
    - Four parties may end a give: its `:holder` (including see-only), its `:given-by` (while `:under` stands and still lets her pass what target holds), a lender above on `:lent-from`, or a lane `:owner`. Writing a new `:allows` at an existing UUID changes it in place. Multiple permission changes in one act pass or fail atomically; every act must leave $\ge 1$ standing owner on the lane, enabling 1-act lane ownership handover.
    - Each gate keeps a 7th PState, `permissions-by-holder` (copied to all tasks on `:base`), mapping `[lane, holder, session-or-*, perm-uuid] -> stamp` and deleting the entry on end. Live reads invoke a single-turn task query `"lane-rights"` returning `{:standing, :read-set}` and treat standing as valid while open Rama pushes on `facts` and `permissions-by-holder` match `:read-set` stamps entry-for-entry.
- **Auth, Runtime & CLI (`src-auth`, `src-runtime`, `src-wire`, `src-command`) as built on `main`:**
  - `Auth` is a separate Rama module beside `Store` because account links must be erasable while the Store never erases.
  - Only a person at a browser acts as `:person.<uuid>`. Every CLI/program signs in via device-code browser approval as a new or existing `:agent.<uuid>`; the browser yes-page sends her lend act (`:see`/`:write` in her personal lane) under deterministic IDs derived from `(root, sign-in)`.
  - Agent `:made-by` (creator) and `:ends-with` (whose ending cascades) are stored apart. Passing time thins watched `$$live` entries without marking sign-ins ended. `Auth` matches emails by plain SHA-256 hash (`{:by :email :hash H}`), supporting multiple accounts per person, `unlink` (frees email), `take-back`, and 7-day invite expiry; device-code polling uses a second throwaway `:asking-secret`.
- **Roadmap position:** Store Pieces 1–3 and Spine Piece 4 are on `main`. Pieces 5 (Trails & presence), 6 (MCP over HTTP), 7 (Browser WebGPU client), and 8 (`promote` from branch lanes) are held behind the items below.

---

## Pending Decisions

### Group A — Finishing What Is Already Built on `main`

- **A1 · Fixing 4 misattributed quotes in `src-store/README.md`:**
  - *Today:* Four short quotes in "Decisions of 26 to 28 November" paraphrase session notes or cite the wrong record ID instead of my exact lines.
  - *Options:* (1) Replace with exact lines and IDs; (2) Leave as written.

- **A2 · How a re-signed-in CLI/program knows what permissions its agent holds:**
  - *Today:* When you approve an existing agent on the browser yes-page with checkboxes unticked ("it keeps what it holds"), the Store keeps its earlier lends, **but** the CLI computes its default permission UUID from *this* sign-in `(root, current-sign-in)`, which nobody wrote—so writes fail without `--permission <old-uuid>`. An agent lent only `:write` (not `:see`) cannot find its own permission by reading the lane either, because `read_path` gates every read of a lane on holding `:see` in that lane (`:may-not-see`). Meanwhile, re-ticking the boxes on every re-login adds another unended permission each time until read #33 hits `:too-many-permissions` (bound 32). One earlier attempt to use a single fixed UUID per `(root, agent)` hit `:a-permission-id-takes-one-permission` once ended.
  - *Questions:*
    - **A2a (Discovery):** (1) Store rule: let any party read/query permissions where `:holder` is itself on a lane, even without `:see` on the lane; (2) Runtime rule: tell a program at sign-in/`:hello` what permissions the yes-page lent its agent; (3) Another mechanism?
    - **A2b (Re-ticking boxes for an existing agent on the yes-page):** (1) End the yes-page's earlier lend(s) to that agent and write the new lend in one atomic act; (2) Accumulate a new lend alongside earlier ones; (3) Something else?

- **A3 · False transient `:may-not-see` from deleting ended keys in `permissions-by-holder`:**
  - *Today:* Ending a permission deletes its key from `permissions-by-holder`. Thus a holder's range is `{}` both at stamp 1 (never held a permission) and at stamp 3 (granted at stamp 2, ended at stamp 3). If Ben opens a live read at stamp 1 (`may-not-see`, `anyone={}`, `ben={}`), stamp 2 opens the lane to `:anyone`, and stamp 3 atomically ends `:anyone` and grants Ben `:see`, `:anyone`'s push arriving at stamp 3 (`{}`) before Ben's push leaves stamp 1 (`{}`) matches Ben's old stamp-1 `:read-set` and briefly tells Ben `:may-not-see` despite continuous access across stamps 2–3. Keeping one last-touched stamp per `(lane, holder)` (including ends) or tombstoning ended entries eliminates this in model checks, but changes the table shape.
  - *Options:* (1) Add the per-holder last-touched stamp / end marker in `permissions-by-holder`; (2) Keep deletion as built and accept the transient `:may-not-see` until Ben's push arrives.

- **A4 · Live read delivering a fact written as the viewer's permission ended:**
  - *Today:* `Loop 0d` rejected gathered multi-table Rama pushes (`45–50 ms` at 900 viewers) in favor of separate plain pushes (`0.14 ms`). Because `facts` pushes and permission pushes arrive on independent callbacks, if an act writes a confidential fact and revokes Alice (in the same act, or just before her rights push callback fires), and the `facts` push callback runs first, Alice's client sees her prior `:read-set` still matching, delivers `{:changed ...}` with the new fact, and immediately follows with `{:anew {:left-out [{:why :may-not-see}]}}`. (`read-once` never leaks because it queries `"lane-rights"` after reading facts.)
  - *Options:*
    - (1) Track the lane's latest permission-change stamp in the gate and write that `Long` onto accepted fact/by-value rows; if a pushed fact's `perm-stamp` exceeds the viewer's `"lane-rights"` snapshot, hold the fact back and re-query `"lane-rights"`.
    - (2) Keep row shapes unchanged and document the single-frame window on simultaneous write+revoke.
    - (3) Gate live `:changed` delivery on invoking `"lane-rights"` up to the fact's stamp without changing row shapes.
    - (4) Another design?

- **A5 · Gate-rules edition vs. `:version` on an act (`F26`):**
  - *Today:* `:version` (`1`) on an act declares the edition of the act's part list (`act.clj`). An earlier unconfirmed session note also used `:version` as the edition of gate rules on replay ("a change in what a gate accepts is a new `:version` of the act, and old versions' rules stay in gate code forever"). My pushback earlier was: why would old bad rules stay frozen on version 1 forever if a system security/policy update can upgrade or supersede them via acts or pointers? At the same time, rerunning gates over historical depots must not break later accepted acts whose `:replaces` depended on an earlier accepted act.
  - *Options:* (1) Separate act-envelope schema `:version` from gate-rule evolution (using logged system/lane rule-epoch or migration acts once real data starts); (2) Keep gate-rule versions tied to the act's `:version` field; (3) Park until real data starts.

- **A6 · Bare dates, times, and ordinals in the CLI (`F7`):**
  - *Today:* The CLI's rule is *"plain words stay text; a value that begins as data and does not read is refused"* (so `{:a 1` errors out instead of storing `"{:a 1"`). Today `begins-as-data?` includes leading digits `0–9` (catching typos like `12O`), which means bare `2026-11-29`, `12:30`, `555-1234`, and `3rd` are refused unless quoted.
  - *Options:* (1) Treat only `{ [ ( # " : \` as data starters (valid numbers still parse as numbers; `2026-11-29` stays text); (2) Keep leading digits strict.

- **A7 · CLI `send` exit status when resending a file after `new-session` (`F8`):**
  - *Today:* Resending `acts.edn` after `new-session` reuses the journaled act UUIDs; the Store takes nothing twice, answers `:not-mine` (because `:session` changed), and the CLI exits `0`.
  - *Options:* (1) Leave exit `0` until Runs (`C1`) replace `:session`; (2) Exit `3` (refused) on `:not-mine` now.

- **A8 · Wire frame shape when the seam refuses a `:watch` (`F11`):**
  - *Today:* When `line` rejects a `:watch` synchronously (duplicate `:id` or per-connection watch cap), it sends `{:id n :gives word}`. When `seam/watch` (an async Missionary flow) rejects one (`:too-many-watches` per root or bad `:asker` or `read-live` failure), it emits `{:id n :ended word}` (the Clojure client library folds both to `{:ended word}`).
  - *Options:* (1) Keep `{:id n :ended word}` for seam-level watch refusals; (2) Pre-check synchronous seam faults before opening the flow so they return `{:id n :gives word}`.

---

### Group B — Security & Semantics Defaults Inside Today's Build

- **B1 · Adding a second email to yourself (`:herself`) without proving ownership first:**
  - *Today:* `:invite` with `:herself true` and `"me2@example.com"` writes a 7-day waiting claim under your person ID. Nothing proves that address is yours first — if you mistype `"m2@example.com"`, whoever owns that email and signs in via OAuth within 7 days links into your person ID and gains root access to your lanes.
  - *Options:* (1) Require completing OAuth proof of the second account in the same authenticated browser before linking; (2) Leave as an open claim until browser settings UI is built; (3) Another flow?

- **B2 · `Auth` streaming retries: replayed `enter` after `unlink`, and unswept `$$invite-ops`:**
  - *Today:* `Auth` runs on a streaming topology (`:all-after` retry). Two consequences: (a) if an account is `unlink`ed and a task failure later replays an old `*enters` event while an older unexpired invite for that email still waits, `Auth` judges it at its old `:at` and relinks the account; (b) `invite` keeps an unswept `$$invite-ops` PState so retries don't resurrect taken-back invites.
  - *Options:* (1) Move `Auth` writes onto an exactly-once microbatch topology; (2) Add per-enter/unlink tombstones on the streaming topology; (3) Leave as documented until pre-production.

- **B3 · Email hash secrecy (`B3a`) & re-inviting an unlinked person (`B3b`):**
  - **B3a:** `Auth` hashes `"softland/email/" + lower(email)` with unsalted SHA-256 (offline-guessable by someone holding raw logs, vs. HMAC keyed by a secret whose loss strands bound email lookups). Options: plain SHA-256 vs. keyed HMAC (now or at production).
  - **B3b:** Re-sending the exact same `:invite` UUID after a person unlinked all accounts re-invites that *same* person ID (used by `setup!` for owner recovery). Options: allow for all inviters vs. `setup!` only.

- **B4 · Co-owner removing or lowering another co-owner:**
  - *Today:* Multiple owners act alone, and a lane must keep $\ge 1$ standing owner. Together, if Owner A grants `:owner` to Owner B, Owner B can unilaterally end Owner A's `:owner` permission in one act (while non-`:owner` bundles `{:see true :write :all :give #{:see :write :give :everyone}}` already give full admin/publish powers without `:owner`).
  - *Options:* (1) Keep peer `:owner`s able to remove co-owners; (2) Forbid ending/lowering another `:owner` without their own act (or protect upstream/founding owners); (3) Another rule?

- **B5 · Lending to arbitrary `:agent.<id>` (`B5a`) & browser-only `Auth` words (`B5b`):**
  - **B5a:** Neither Store nor `seam` checks `Auth`'s `:made-by` when a holder lends `:see`/`:write` to `:agent.<id>` (so a read-only member can lend `:see` to any agent UUID she is given). Options: keep open vs. check `made-by` in `seam` or via door vouchers.
  - **B5b:** `invite`, `under` (list actors/sign-ins), and `end-sign-in` are restricted to `person?` at a browser. Options: keep browser-only vs. allow lending/scoping some of them (e.g. `under` for sub-agents) to programs.

- **B6 · Visibility of permission facts (`Q11`) and refused acts (`Q12`):**
  - *Today:* (a) Any reader with `:see` on a lane (including anonymous visitors on `:anyone` lanes like `:base`) can pass `:stores-own-facts true` and read every permission row and holder ID in the lane. (b) `:softland.store/who-may-read-acts` defaults to `:members`, letting every permission holder in the lane (even `:see`-only) read every refused act's full payload (up to 256 KiB from non-holders / 32 MiB from holders), while a refused act's own `:who` can always read her own.
  - *Options:* (1) Tighten permission-row visibility (e.g., to `:holder`, `:given-by`/`:lent-from` chain, and `:owner`s) and/or narrow refused-act default to `:who` + `:owner`s; (2) Keep current visibility; (3) Another split?

- **B7 · Wrong-depot arrivals as strays (`B7a`) & finding all acts about a person (`B7b`):**
  - **B7a:** A non-door append of a streaming lane's act onto the microbatch depot currently writes `:lane-belongs-to-the-other-gate` under `[lane uuid]`, which would collide if lane speed later flips. Should wrong-gate arrivals for unmade lanes become strays in `walk/begin` now?
  - **B7b:** With `:subjects` removed from the act envelope, `:points-at` hashes whole values so `{:e act-uuid :k :subjects :v #{:person.a :person.b}}` cannot be queried by `:person.a` alone. Should multi-subject indexing fold into `refer` (`C2`) or take its own shape?

---

### Group C — Shaping the Next Slice: Runs, `refer`, Conflicts & Sub-Lane Groups

- **C1 · Declared Runs across lanes (`F28` + `F16`):**
  - *Decided on 26 Nov:* A run is a party of its own (`:run.<id>`), declared by a start act and closed by an end act, with whom it acts for answered per give; `:driven-by` leaves `Auth` for the run; `:session` (login sitting) leaves the act.
  - *Open:* How a run works when one run writes across several lanes while each gate reads only its own lane, and whether a person's own browser acts carry no run at all. What architecture should we build here (purely local per-lane borrows to `:run.<id>`/`agent.<id>` with run start/end/`driven-by` acts in a home lane or Trails, vs. replicated run lifecycle state across gate tasks, vs. another design)?

- **C2 · Two-way multi-target references (`refer`, `F25`) & incoming backlinks:**
  - *Decided on 26 Nov:* Acts can point to multiple acts, preserved both ways; writing a pointer never grants `:see` on its target.
  - *Open:* How outgoing and incoming references are stored across lanes without cross-partition write coupling, and which incoming backlinks show when reading a target act (scoped by the reader's `:lanes` stack, filtered by a target group/lane policy, or another model)?

- **C3 · Concurrent edits: keeping both & raising conflicts (`F32`):**
  - *Decided on 26 Nov:* When two acts `:replaces` the same fact, the store accepts both (refusing neither), picks a changeable default at read, and raises the conflict for that lane/group to settle.
  - *Open:* What stored shape in `facts` / `facts-by-value` represents multi-head places cleanly, which branch wins the default read before resolution (first-accepted vs. latest-stamp vs. configurable), and how a merge/resolution act collapses competing heads (`:replaces #{fact-1 fact-2}` or another form)?

- **C4 · Sub-lane groups (`Q6`) & what an author holds over her own act (`Q5`):**
  - *Open:* (a) How acts inside one lane belong to one or more groups smaller than the lane (at birth and added later) while keeping clearance checks O(1)/top-level rather than scanning every act; (b) whether an act's author always retains `:see` over the act she wrote even inside a write-only group (like an exam/submission box); and (c) separating organizational tagging from access-granting group membership.

- **C5 · How agent work enters a person's lane (`Q9`/`Q10`) & org/group agents (`Q14`):**
  - *Open:* (a) How branch-lane `refer`/`promote` and direct in-lane `:write` lending fit together across CLI and MCP agents (and which runs a give to `:agent.<id>` reaches); (b) how company/project agents outlive the individual employee who created them (`:lent-from` ending at a group or transferable standing permission vs. tied to one individual).

- **C6 · Sequencing Pieces 5–8 (`7a`):**
  - *Open:* Hold all of Pieces 5 (Trails), 6 (MCP), 7 (Browser WebGPU client), and 8 (`promote`) until Group C lands, or open Piece 7 in parallel right after Group A/B?
