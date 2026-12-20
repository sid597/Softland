# Post-Act-1 Work & Open Questions

> **What this is.** The single top-level map of everything intentionally deferred past the first server deployment (Act 1), grouped by when it comes due and which part of Softland it touches.
>
> **Why this file exists.** Before 20 December 2026, open post-deploy questions and designs were split across `OPEN-FOR-SID.md`, `waist1-machine-2026-12-15/run-5/` (`ACT-1-CUT.md`, `later.md`, `next-edition.md`), `src-store/OPEN-QUESTIONS-rama.md`, `proofs/`, and five dated October–November proposal directories (560 files, 15.2 MB). All five dated October–November proposal directories now live intact under `archive-2026-12-20:history/proposals/`, and every still-unanswered question from them that was not already in the active registers is extracted below with its original wording and exact provenance path.
>
> **Evidence rule (from `OPEN-FOR-SID.md` and `CLAUDE.md`).** Nothing extracted here is decided unless explicitly marked as Sid's with its record ID. Where an earlier session framed lettered options or a working default, that framing is noted as a session's and never treated as settled. This map does **not** flatten `OPEN-FOR-SID.md`, `ACT-1-CUT.md`, `later.md`, or `src-store/OPEN-QUESTIONS-rama.md`; it links them into one sequence and holds the remaining extracted items directly.

---

## Active Registers Beside This Map

1. **`proposal/waist1-machine-2026-12-15/run-5/ACT-1-CUT.md` & `later.md`** — The 16–18 December Act-1 cut: the three Act-1 operating preconditions (only Sid invited in Auth, `--allow-visitors` off / no public part, Rama ports firewalled), the 56 deferred review/build findings (`RH2`, `RH3`, `RH4a`, `H4m`, `RC1b`, `C2a`, `C2b`, `RC2a`, `ROB`, `RD1`), the second list of stored fields (`drafts/L-list-of-fields-2.md`), and conditional triggers.
2. **`proposal/OPEN-FOR-SID.md`** — 19 verbatim-evidence product, Auth, runtime, CLI, and Slice-2 permissions entries (`A3–A8`, `B1–B8`, `C1–C6`), last updated 2 December 2026 (pre-Path-2). *Note for the first post-Act-1 hygiene pass:* audit its code citations against the 15–18 December Waist-1 `src-store` rebuild before retiring or editing any entry.
3. **`src-store/OPEN-QUESTIONS-rama.md`** — 14 empirical Rama 1.6.0 questions (11 still open), backed by probe code and logs in `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/reads/` and `run-again/`.
4. **`proofs/`** — `LAWS.md` (§L open governance/law questions), `MACHINE.md` & `Machine/` (Lean Core Edition 4 -> Edition 5 in `run-5/next-edition.md`), `Conform/` & `compare/`, `Fusion/` (replay/fusion proof mend before Person #2), `Softland/` (`3-statements.md` ask/reply road `S14–S22`, `packets/B.md` & `choices.md` ~38 product choices), `sketch-2026-12-13/`, and `gemini/` (`swarm-304934cf`, `swarm-8e06cbae`, `swarm-c5f298c0`, `waist-overnight` holding Waist-2 `W2.1–W2.8` specs and proofs).

---

## Bucket 1 — Solo Daily Loop: Hands, Eyes & First Ingestors (Right After Act 1)

Work needed while still solo so daily development, sessions, and experiments actually run through Softland rather than only copying data in.

### 1.1 Store, Runtime & Client Enablers
- **Bytes beside the line (`laws 46–48`; `run-5/later.md`, `drafts/L-list-of-fields-2.md`):** Erasable blob storage beside the permanent depot line (with hold on bytes: sender, stands-on, writer setting), so raw transcripts, PDFs, images, and >1 MiB files can enter Softland and be discarded without bloating depot replay or keeping accidental secrets forever.
- **Act & lane-line readback (`ACT-1-CUT.md` "Other open items"):** Reading an act back as sent with what it stood on (`raised` / `:based-on`, currently a stub) and reading a lane's line from a position so workers and indexers can resume cleanly.
- **You as a sender (person-level browser/CLI surface):** Today `/` only shows your ID + Sign Out and `/yes` only lends `:see`/`:write` on your own lane. Needed: a minimal client/tool to make lanes, lend `:give`, grant voices, and run person-only verbs (`invite`, `take-back`, `under`, `end-sign-in`, `accounts`, `unlink`), plus the **agent `lane new` flow** (`C2b` / `RC2a #5`, parked 17 Dec as one post-Act-1 unit).
- **MCP server on the current runtime (`Piece 6`):** Exposing Waist-1 reads, watches, and act writes to Claude Code, Codex, and Antigravity sessions (replacing the retired `src-cli` protocol).
- **Intents wired (`law 15`):** Store intent code exists; needs worker host wiring so Softland facts can ask an external worker to lay out files, run `clojure`/`lake`, or invoke a model and write the result back as an act.
- **WebAuthn / Passkeys (`:webauthn-p256`; `run-5/later.md`):** Browser ECDSA P-256 passkey registration + signing so the Day-1 Ed25519 keyfile (`/etc/softland/owner-key.edn`) can be revoked under law 56 and shredded.
- **Terminology cleanup (`ACT-1-CUT.md`):** Rename `"layer"` -> `"part"` in callers and docs where the store's sub-lane unit is meant.

### 1.2 First Ingestor & Repo-Import Decisions (Extracted from `archive-2026-12-20:history/proposals/first-maker-2026-10-14/`)

> *Already settled and NOT re-opened here:*
> - **Decision 1 (`code or data`):** Answered **E** on 16 October 2026 (`docs/decisions.md`, "Tools are records over a vocabulary"; `archive-2026-12-20:history/proposals/first-maker-2026-10-14/decision-1-code-or-data.md:5`): a converter is a record; one grammar reader in code, each format's grammar a record.
> - **Decision 4, Question 2 (`sign-in before keeping data`):** Answered and built (`src-auth`, `/yes` device-grant sign-in, `:agent.<uuid>` lent from `:person.<uuid>`).

Still open for the first file / git / transcript ingestors:

- **FM-1 · What a `.clj`/`.cljc` or `.md` file becomes (`decision-2` Q1, `walk-2` Q1):**
  - *Source:* `archive-2026-12-20:history/proposals/first-maker-2026-10-14/decision-2-what-a-file-becomes.md:113-120`, `walk-1-stamp.md:67`, `walk-2-readme.md:58-61`.
  - *Question:* When an ingestor cuts a code or markdown file into entities:
    1. In Clojure, if each named top-level form is an entity, how are `declare` announcements, multi-method `defmethod` dispatch values (`print-method` defined twice in one file), unnamed top-level forms/comments/order (needed if the store must reconstruct the exact file), and `.cljc` reader conditionals (two platform bodies for one definition) represented? (Session framing in `decision-2`: tiling parts in order vs named forms only vs paragraphs too.)
    2. In Markdown, where does a page split into entities — at headings/sections and numbered entries, or finer at paragraphs, bullets, and quotes?
    3. Does the raw file go beside the line (see §1.1 bytes) while the line holds the structural entities, or both? (Compare Sid, `‹b22e6278›`, of transcripts: *"we keep both the raw but also store it in softland way"*; June notes `vision/LOG.md:119, 126, 193-197`.)

- **FM-2 · Entity identity across edits, renames, and file moves (`decision-2` Q2, `decision-3` Q1, `walk-1` Q1):**
  - *Source:* `archive-2026-12-20:history/proposals/first-maker-2026-10-14/decision-2-what-a-file-becomes.md:121-129`, `decision-3-same-thing-across-commits.md:63-69`, `walk-1-stamp.md:71-73`.
  - *Question:* Is an entity's ID remade from its path/qualified name each time, or minted/derived once when it first appears and kept across moves (with its current path and name written as marked facts on it)? And when a file moves (`085bca4a` moved 13 files and changed 12 `ns` forms) or a definition is renamed in place (`c296a459`), what judges sameness — a git-rename + bare-name ladder in the ingestor, content matching, or user/layer continuity claims above the import?

- **FM-3 · Replace vs. unconditional overwrite on re-import (`decision-3` Q2):**
  - *Source:* `archive-2026-12-20:history/proposals/first-maker-2026-10-14/decision-3-same-thing-across-commits.md:70-74`.
  - *Question:* When an ingestor updates a changed function or section, does it name the prior state (`:replaces` / `:stands-on`, so the store refuses or flags a conflict if someone edited it inside Softland first) or write over unconditionally? (Note: deterministic `:pick` from `(source-item, version)` already makes exact re-runs idempotent.)

- **FM-4 · Act grain for multi-file commits (`walk-1` Q2):**
  - *Source:* `archive-2026-12-20:history/proposals/first-maker-2026-10-14/walk-1-stamp.md:62-63, 74-75`.
  - *Question:* One commit touching 25 files can produce >1,024 facts (and single large files can exceed one act's write cap). Does the ingestor emit one act per file (splitting oversized files across acts, so a reader mid-import can see a partial commit) or one act per commit under raised per-lane limits (`L` 3-level limits; compare Sid `‹85a64cfb›`: *"the tool is deciding how much of their different actions are put together inside a single value or inside a single act"*)?

- **FM-5 · Committed git history only vs. live working tree (`walk-1` Q3):**
  - *Source:* `archive-2026-12-20:history/proposals/first-maker-2026-10-14/walk-1-stamp.md:64, 76-78`.
  - *Question:* Does the repo ingestor read committed git blobs only, or uncommitted/untracked working-tree files as well (e.g., into an active layer above the last-commit layer)?

- **FM-6 · Prose cross-references and record citations (`walk-2` Q2):**
  - *Source:* `archive-2026-12-20:history/proposals/first-maker-2026-10-14/walk-2-readme.md:33, 47-48, 62-65`.
  - *Question:* When prose says `"It replaces entry 4 of 8 October"` or cites a record ID `‹296a2a7b›`, does that stay plain text or get extracted as a relation/pointer fact queryable by `"what replaced / cited this?"` (ties to `C2` `refer`), and does an ingestor or checker verify that cited record IDs exist?

- **FM-7 · Target lane and writer for Softland's own repository (`decision-4` Q1):**
  - *Source:* `archive-2026-12-20:history/proposals/first-maker-2026-10-14/decision-4-who-acts.md:32-36, 46-50`.
  - *Question:* Into which lane and under which `:who` does this closed-source repository's imported material land — `:base` (`"the code that we are writing"`, `‹4123e23c›`), your personal lane, or a dedicated repo lane with Softland edits in an active layer above (`vision/LOG.md:146`: *"the last commit is its base layer whatever i build on top is in the active layer"*), and which of the repo's `.md` / `archive-2026-12-20:history/` files count as system material vs project notes?

### 1.3 Typing, Presence & Write Grain (Extracted from `backend-on-rama-2026-10-02`)
- **K12 · Ephemeral / keystroke road vs. permanent acts (`Pieces 5 & 7`):**
  - *Source:* `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md:118`; `vision/LOG.md:698`.
  - *Question:* Showing live typing, cursor, and presence changes to collaborators with snappy per-letter feedback without recording every keystroke forever in the depot log — and how layers, tools, and groups choose their write grain along that spectrum (`9 Oct`: *"a spectrum, and that is a choice that layers and tools and groups can make"*).

---

## Bucket 2 — Next Store & Permissions Slice: Collaboration Primitives

Design and store/caller work for multi-agent runs, cross-references, non-destructive conflict handling, sub-lane grouping, and publishing (`Pieces 5–8`).

### 2.1 Tracked in `proposal/OPEN-FOR-SID.md`
- **C1 (`F28` + `F16`):** Cross-lane runs, whether `run end` writes an end act in the store (`B8`), and dropping `:driven-by` from Auth/wire/CLI.
- **C2 (`F25`):** Bidirectional multi-references (`refer`) between acts/entities and how `refer` composes as an atomic permission (`‹e14a5bd4›`, `‹68b918be›`).
- **C3 (`F32`):** Concurrent writes from the same prior fact — keeping both branches without refusal and raising the conflict for the lane/group/read policy to resolve (`‹d0f62e81›`).
- **C4 (`Q5` + `Q6`):** Compositional groups smaller than a lane (`‹af5a942e›`, same-clearance sharing `‹45c7127b›`) and what a writer always holds over her own act (`‹071290dc›`, `‹6ce6e4dd›`).
- **C5 (`Q9` + `Q14`):** Which runs a give to an agent reaches, and org/group-owned agents whose authority outlives one employee (`‹ddf13d17›` vs `‹f3f530b8›`).
- **C6 (`Q15`):** Exact gate of fixes required before starting Pieces 5–8.
- **A6 (`F7` part 2) & A8 (`F11`):** CLI `begins-as-data?` bare-digit refusal vs moving CLI parsing to code-as-data (`‹584f4bf4›`), and unifying wire answers (`:gives` vs `:ended`) when a watch is refused before opening.

### 2.2 Extracted from `permissions-2026-11-27` & `design-pitfalls-review-2026-11-26` (Not Separate Bullets in `OPEN-FOR-SID.md`)
- **P12-Q8 · Handing a standing give on (`PERMISSIONS.md` §12 Q8):**
  - *Source:* `archive-2026-12-20:history/proposals/permissions-2026-11-27/PERMISSIONS.md:1294-1297`.
  - *Question:* Passing a standing permission on to a replacement holder so the new give stands as the old one stood (whether covered by `:give` / ownership replacement or its own `"hand on"` right).
- **P12-18 · System blocking and blocking by action type (`PERMISSIONS.md` §12 item 18):**
  - *Source:* `archive-2026-12-20:history/proposals/permissions-2026-11-27/PERMISSIONS.md:1335-1342` (`‹e5a2200e›` item 5, 15 Oct).
  - *Question:* System-level blocking of malicious users at the door, and letting users/groups block specific *types* of actions (negative/subtracted capabilities, e.g., excluding secret/env keys from an otherwise broad agent grant, `‹b6b0f700›`).
- **DPR-O3 / O4 / O7 · Three open calls from `DECISIONS-AND-FIXES.md` §6.1:**
  - *Source:* `archive-2026-12-20:history/proposals/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:229-242`.
  - *Questions:* (`O3`) Whether keeping `:own-lane` on each sign-in record counts against the stop on caching; (`O4`) whether a refused submission is called an `"act"` and what the `:acts` read query is named; (`O7`) refused payloads larger than the kept-readback threshold staying in the depot while absent from readback (see also `ACT-1-CUT.md` `RH2 #8`).

### 2.3 Extracted from `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md`
- **K5 · Vocabulary keys as opaque entity IDs vs. readable namespaced keywords:**
  - *Source:* `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md:111`.
  - *Question:* Both UUID and keyword keys are now valid on the wire (`F23`), leaving the product/schema call open: should Softland vocabularies identify keys by opaque IDs (with human words and grammars stored as facts on them) or by readable `:vocab/word` keywords (and must non-store keywords carry a namespace)?
- **K11 + V15 + H9–H11 · Cascading forget & erasure discovery:**
  - *Source:* `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md:117, 156-158, 178`.
  - *Question:* When erasing/forgetting bytes or sealed content (`9 Oct`: *"if we delete a block, we might also want to delete some thing more related to it ... some context around it that was added, some relation link"*), what queries let the user find all related blocks, links, and dependent facts so the whole set goes in one act, and how does forget order against concurrent read-out (`H9`), revoke (`H10`), and later writes (`H11`)?
- **K13 + ?10 · How a person's tool becomes the system's (`Piece 8` / promotion):**
  - *Source:* `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md:94, 119`.
  - *Question:* When a user-built tool or layer becomes a default system offering (`9 Oct`: *"maybe it turns out like the other people's becomes the system one on some point"*), is its content promoted/rewritten into `:base` or does `:base` build on / point to the maker's lane?
- **K14 + V20 + V25 · The `"world"` open group vs. `:base`, visitor roaming, and publishing:**
  - *Source:* `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md:120, 183, 188`.
  - *Question:* Is `"world"` (`2 Oct`: *"world is the open group that every group if make open their data publishes to"*; `8 Oct`: visitors *"roaming around on what is open by the system or world group"*) a separate lane from `:base` (`13 Oct`: *"the code that we are writing, and the basic things the system provides to anyone who gets onboarded"*), and is publishing a copy into `"world"` or opening `:see` to `:anyone` on one's own lane?
- **Q11 + ?6 + ?12 + S3 + H3 + ?16 · Recorded reads, cross-lane frontiers, and full-context queries:**
  - *Source:* `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md:122-127, 152`.
  - *Question:* Where recorded reads sit (`21 Nov` `‹45c7127b›`: *"yes to the general idea of reads are writtien down as well"*), how a read entry's frontier/fingerprint lines up moments across multiple lanes (`?6`, `S3`, `H3`), how recorded reads avoid self-ringing (`?12`), and one-query full-context reads (`?16`).
- **V53 · Time travel above the log:**
  - *Source:* `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md:208` (`14 Oct`: *"time travel will do later"*).
  - *Question:* What a tool, lane, or group can ask of past states (go to a point, name a point, compare two points, fork from a point, choose grain) while honoring forgotten/erased bytes and `:see` permissions over earlier states.

---

## Bucket 3 — Before Person #2 or Any Public Part: Hardening, Edition 2, Auth & Proofs

Everything parked behind the three Act-1 operating preconditions (single user in Auth, no public part, Rama ports firewalled).

### 3.1 Deferred Engineering, Stored Fields & Ops (`run-5/ACT-1-CUT.md` & `later.md`)
- **All 56 deferred review/build findings in `ACT-1-CUT.md` ("After act 1"):**
  - Store & Judge -> Rules Edition 2 (`RH2`, `RH4a`, `H4m` — 16 rows, plus your call on refusing ending the first key before any owner is seated, and whether a person's own agent sees what she sees as lane-owner data `RH3 P1-1`).
  - Read path & rebuildable indexes (`RH3` — 10 rows + new read queries in `later.md` lines 33–37).
  - Callers, CLI & outer boundary (`RC1b`, `C1b`, `C2a`, `C2b`, `RC2a`, `ROB` — 24 rows + 2 `A2` door checks in `later.md` lines 66–69).
  - Deploy, `store-node` hardening & cloud-VM reboot verification (`RD1` — 6 rows), bit-for-bit Edition-1 depot replay check before deploying Rules Edition 2 (`later.md` lines 48–50), and 3-node / 3-copy HA (`12 Oct` ruling) once multi-person data warrants it.
- **Second list of stored fields (`run-5/later.md` & `drafts/L-list-of-fields-2.md` — needs your approval of stored forms):**
  - Three-level act size limits (code ceiling, base default, per-lane data setting + window/metrics).
  - Non-owner `"give to everyone"` permission field (`27 Nov` option b).
  - Signed-text record (exact signed text kept so kept signatures do not depend on JVM/Clojure EDN printing — due before JVM/Clojure upgrade and before Person #2).
  - Hold on bytes (due with blob uploads).
- **Conditional triggers (`run-5/later.md` lines 27–38):** Per-task copy of `:base` rows for readers; base policy allowing owners to hold back a rules edition; door signature on depot records + void by `T` *(permanent field, needs your approval before a second program appends to a depot)*; changing a lane's speed class (`?9`); raising 1,023-voice or 256-key caps.

### 3.2 Auth, Live-Read Skew & Privacy Calls (`OPEN-FOR-SID.md` Groups A & B + Extracts)
- **Tracked in `OPEN-FOR-SID.md`:**
  - Live-read skew & versioning: `A3` (ABA on deleted holder-permission row), `A4` (same-act fact push arriving before revoke push), `A5` (rules edition vs artifact/dependency versioning).
  - **FM-8 · Multi-layer watch intermediate messages on permission join (extracted from `first-maker-2026-10-14/ground-check.md`):**
    - *Source:* `archive-2026-12-20:history/proposals/first-maker-2026-10-14/ground-check.md:33-50, 62-69`.
    - *Question:* When a viewer watching `"what points at X"` across three layers is granted `:see` in the nearest layer, 3 of 20 cluster runs emitted two messages (one partial) before settling on the right final state. Must a permission join arrive as strictly one atomic `:anew` answer, or are intermediate messages acceptable when the settled state matches `read-once`? (Pairs directly with `A3`/`A4`.)
  - Auth & boundary defaults: `B1` (`:herself` unverified email takeover risk), `B2` (`:all-after` replay after unlink + unswept `$$invite-ops`), `B3b` (re-inviting someone who unlinked everything), `B4` (one owner ending/lowering another owner while >=1 owner remains), `B5a/b` (lending to any `:agent.<id>` without Auth check; lending person-only verbs), `B6a/b` (who sees `:stores-own-facts` permissions and refused acts), `B7a/b` (duplicate act-id across both depots on speed change; querying acts about a person).
- **Extracted from `archive-2026-12-20:history/proposals/backend-on-rama-2026-10-02/decisions/OPEN-QUESTIONS.md`:**
  - **K8 · Auth account merge & total-loss recovery (`OPEN-QUESTIONS.md:114`):** Joining two `:person` IDs created by accidental separate first sign-ins, and recovery if every account/key of a person is lost (see also `proofs/LAWS.md` §L deadlock recovery).
  - **K10 · Privacy of plain IDs in permanent acts (`OPEN-QUESTIONS.md:116`):** Ensuring nothing written plain in an act (personal lane ID, entity ID, session/run ID) is derived from a person's identity in a way that survives Auth account erasure.
  - **V40 · Plaintext depot backups vs. offsite backup encryption/custody (`OPEN-QUESTIONS.md:195`):** Depot backups hold every unsealed value in plain text — whether offsite backup targets require client-side encryption before multi-person data.
  - **V42 · Unpaired UTF-16 surrogates (`OPEN-QUESTIONS.md:197`):** Rama replaces an unpaired UTF-16 surrogate with `?` on depot write — whether the door should refuse unpaired surrogates up front so kept text never silently differs from sent text.

### 3.3 Rama Cluster Probes & Formal Verification
- **11 open Rama 1.6.0 behaviors (`src-store/OPEN-QUESTIONS-rama.md`):** Byte arrays in watched PStates causing `ResyncDiff` (Q1), partition-to-task mapping (Q2), `pstate.proxy.limit` across clients on a real cluster (Q4), non-BMP String key ordering (Q5), unserved path worker stop (Q7), stream batch failure without worker restart (`Q11` / `V47`), microbatch per-partition record order (Q12), and changing task count on hash-placed lanes (`Q14` / `V48`).
- **Lean Core Edition 5, Fusion Proof & Multi-Person Red Team:**
  - `run-5/next-edition.md`: close Edition 4's 12 proved-false and 21 stuck law statements (of 125), bring breaker weak-rate under 20%, carry base key-lockout invariant (`owners with live key >= T`), and close minor `LAWS.md` wording items (`K393`, `K394`, `K395` in `run-5/M-MORNING.md` §7).
  - `proofs/Fusion/`: mend 65 compile errors on Edition 2+ and re-prove against the built store's edition.
  - `run-5/drafts/W-fusion-red-team.md`: multi-person red team + verifying `S34`, `S50`, `S73`, `S74` on the built gate.

---

## Bucket 4 — Waist 2 & Upper Architecture: Stored Code, Views & Vocabularies

### 4.1 Waist 2, Governance Laws & Product Packets (`proofs/`)
- **Waist 2 (`proofs/gemini/swarm-304934cf`, `swarm-8e06cbae`, `swarm-c5f298c0`, `waist-overnight`):** Metered total interpreter (~16 ops), Clojure compiler as data in `:base`, stored gate rules, deterministic reactions/index folds, and cross-lane intents (`W2.1–W2.8`).
- **Open governance & law calls (`proofs/LAWS.md` §L):** Multi-class voting seats & per-power thresholds; owner consent on addition; concrete clock-skew distances (Law 58); atomic multi-part changes; `T`-act submission rights; deadlock recovery when quorum or all base owners are lost; ending sole sign-in way / 2nd-way or wait on key addition / security-officer instant revocation; sender-history-only stored rules; finer per-agent limits; release as lend value vs its own kind.
- **Ask/reply road & Packet B product choices (`proofs/Softland/` & `proofs/sketch-2026-12-13/`):** `3-statements.md` (`S14–S22` ask/reply road), `packets/B.md` & `choices.md` (~38 unanswered product choices), `Road` / `Emergence` / single-spend voucher / `noop_blocks` narrowing-liveness proof templates, and Tier-3 founder calls `C6–C10` + `DECISIONS-DECK.html` (`D3`, `D5`, `D6`).

### 4.2 Upper-Stack Convergence (Extracted from `archive-2026-12-20:history/proposals/levels-2026-10-21/`)

The 21 October `"few-many-few"` exploration (`MAP.md` + rounds `01`–`07`) fanned out 11 abstraction levels (`Log` -> `Facts` -> `Live` -> `Layers` -> `Standing` -> `Computation` -> `Meaning` -> `Change` -> `Surfaces` & `Components` -> `Work`). Waist 1 converged levels 1–5 in December; Waist 2 scopes level 6. The upper levels (7–11) and cross-level vocabulary have **not** run their convergence session yet (`archive-2026-12-20:history/proposals/levels-2026-10-21/STARTER.md` holds the ready-to-run prompt).

Open questions and tensions preserved from `MAP.md`:

- **LV-1 · Stored code & interpretation depth (`MAP.md` Q1, Q5b):**
  - *Source:* `archive-2026-12-20:history/proposals/levels-2026-10-21/MAP.md:122-125, 134-137`.
  - *Question:* Keeping the three meanings of `"Code is going to be stored"` distinct (Softland's own code as material to inspect, computation as data records over capabilities, and stored rules/programs evaluated by Waist 2), and whether interpretation stops at one executor or grows a language per level (`02b`, `05`, `06`).
- **LV-2 · Resident-builder causality from day one (`MAP.md` Q2):**
  - *Source:* `archive-2026-12-20:history/proposals/levels-2026-10-21/MAP.md:99-103, 126-128`.
  - *Question:* Does the resident builder's `"why"` live in the store from day one — recording your ask as an act so every resulting act of the builder points back to it?
- **LV-3 · Words, pace promises, and untangling `"base"` / `"system"` (`MAP.md` Q3, Q5a, Q5c, Time-sensitive, Words):**
  - *Source:* `archive-2026-12-20:history/proposals/levels-2026-10-21/MAP.md:129-138, 257-266, 297-309`.
  - *Question:* Using `"layer"` for your fractal composition unit above `"lane"` (`‹bb0ad8a0›`) and choosing the word for an abstraction `"level"`; whether `"streaming"` and `"microbatch"` name a user-facing pace promise or an internal mechanism (`02b`), and which promise words a user/typist sees; untangling `"base"` and `"system"` across levels 4 (shared foundation), 5 (root authority), 6 (built-in capabilities), and 11 (accepted canon).
- **LV-4 · Fractal layer composition: delegation, containment/transclusion, and vocabulary translation (`MAP.md` Tensions 3, 7, 8, 9, 10, 12, 16):**
  - *Source:* `archive-2026-12-20:history/proposals/levels-2026-10-21/MAP.md:191-214, 224-240` (and `05`, `06`).
  - *Questions:*
    - Exposing delegation (`builds-on`), containment/transclusion (shared components via `Poly`), and vocabulary translation/migrations as one fractal-layer mechanism or three (`Tension 3`).
    - When a shared component is transcluded into two wholes, does an override inside it apply per whole or globally (`Tension 9`)?
    - Union grain when combining layers: extend vs. replace per place or per part, as a controllable knob (`Tension 8`), and whether pace belongs to a layer or to each `builds-on` edge (`Tension 7`).
    - Surfaces and Components as one level or two (`Tension 10`).
    - Declared vocabularies vs. open keys (`Tension 12`), and which policy governs a vocabulary translation/migration that maps two places into one (`Tension 16`).
- **LV-5 · OS/process level, knob governance, and commons model (`MAP.md` Tensions 4, 5, 6, 13–15):**
  - *Source:* `archive-2026-12-20:history/proposals/levels-2026-10-21/MAP.md:227-239`.
  - *Questions:* Whether Softland needs an OS-like process/shell/workspace level above computation (`Tension 4`); where meaning sits between low key grammars and a higher catalog (`Tension 5`); who may turn which knobs at what grain (`Tension 6`); gift, commons, or market defaults, whether layers mirror or break the social graph, and stewardship of shared layers (`Tensions 13–15`).
