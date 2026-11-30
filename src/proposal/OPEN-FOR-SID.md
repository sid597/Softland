# Open Questions for Sid

> **What this is.** One home for what is open and waiting on Sid, instead of scattering it across dated handoffs and chat logs. An entry is added only when an unresolved call survives engineering checks, and the commit that resolves or builds it removes it.
>
> **What an entry holds.** The finding as its source wrote it, quoted, with the source's path and lines; one case; what a run printed and what was only read; where the code stands today; and what was tried since and where it stopped. Where no review finding exists, the entry says so, and says what was built and what it does on one case. An entry carries no options, no proposed fix and no sort into Sid's or a session's. The reason is a case: on the sheet of 29 November the options under A2 were a session's three patches, the reviewer's finding ("one id, two jobs") had been lost on the way, and on 30 November a session picked among the patches. Whoever adds an entry passes the finding on as written and adds facts only. This is how the sheet is kept today, and it is Sid's to turn.
>
> **Where it came from.** Rebuilt on 30 November 2026, on Sid's word, from the sources named in each entry; the wording around the quotes is a session's. The sheet as it stood on 29 November, with its options, is this file at commit `a0b039af` (`git show a0b039af:src/proposal/OPEN-FOR-SID.md`): it was captured before Sid's replies of 29 November and is kept there so that sessions can be tested blind. In the Context section below, "I" and "my" are Sid's voice, as on that sheet. `scripts/fire` counts the entries by their first line, `- **A1 · …`.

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

## Open

### Group A — Finishing What Is Already Built on `main`

> *Sid, 29 November 2026, after his replies* (‹584f4bf4›): note there are a few comments and themes emerging in how i take these questions where my mind goes which tells something (not right or wrong) like what is the space of ways to think about the problem and solution space what part do you cover what do i cover what are our collective blind spots what do i shine light on that you don't in terms "did you think from this angle why or why not"
>
> i think it is important for you to first see my feedback from this meta pov and then go and see if you need to fix your approach and only then go to the individual responses i gave above and reply imo

- **A1 · Four quotes of "Decisions of 26 to 28 November" in `src-store/README.md`, said not to be his exact lines:**
  - *Source:* not found in this repository. Searched: the folders of the review of 26 November and of the permissions, the store's page, and the commit messages since 26 November. The sheet of 29 November gives the entry no tag.
  - *From the sheet of 29 November, no source found:* "Four short quotes in "Decisions of 26 to 28 November" paraphrase session notes or cite the wrong record ID instead of my exact lines."
  - *In the page today:* the section stands at `src-store/README.md:1208-1365`. It names `src/proposal/permissions-2026-11-27/PERMISSIONS.md`, section 6, as the page that holds his words (`src-store/README.md:1214-1216`).
  - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`). What his word answers is not in the repository.
    > a1: yes

- **A2 · The lend's id is made from the sign-in, and the lend is held by the agent: one id, two jobs:**
  - *Source:* a review finding. `src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-program-sign-in.md:15-27`, 28 November 2026, a fresh subagent (Fable, high) that had seen none of the build, in the orchestrating session's shortened write-up; finding 1. On the sheet of 29 November this was A2a and A2b.
  - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-program-sign-in.md:15-16`):
    > **1. The lend's id was made from the sign-in, and the lend is held by the agent: one id, two jobs.**
  - *Ran* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-program-sign-in.md:17-21`):
    > an agent lent both boxes, signed in again with no box. The command line's default permission (`main.clj`, `lent-at-yes` of *this* sign-in) names a permission that nobody wrote: its write is refused; under the first lend it is accepted. The new program cannot compute the first lend's id.
  - *Read, not run* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-program-sign-in.md:24-27`):
    > to get a default that works she must tick boxes at every sign-in; each adds a permission to the same holder and nothing ends the old ones. Above 32 in one holder's run the store answers that agent's reads `:too-many-permissions` (read_path/lanes.clj).
  - *In the code today:* the id is made from the root and the sign-in (`src-wire/softland/wire/credential.clj:94-105`, `lent-at-yes`); the page writes the lend at it (`src-runtime/softland/runtime/sign_in.clj:309`); the command line computes the same id for its default permission (`src-command/softland/command/main.clj:369`).
  - *Tried since, and where it stopped* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-program-sign-in.md:29-49`):
    - One permission for each agent, its id made from root and agent, set in place by each yes that ticks a box. Stopped (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-program-sign-in.md:33-34`):
      > the store refuses any value at the id of a permission that was ended, `:a-permission-id-takes-one-permission`
    - The wall in the code today: `src-store/softland/store/gate/decision.clj:613-615`.
    - The lend left as built, with the command line finding its default by reading what its own party holds. Stopped (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-program-sign-in.md:44-48`):
      > no read lets an agent learn what it holds in a lane unless it may also see that lane. […] an agent lent only "to write" finds nothing, even at the exact place of its own lend (`:left-out :may-not-see`, read_path/lanes.clj `sees-under?`).
    - The wall in the code today: `sees-under?`, `src-store/softland/store/read_path/lanes.clj:180-190`.
  - *What the store's page already says* (`src-store/README.md:1249-1251`):
    > An id takes one permission for good: a permission never given, one that ended, and one for an exact act that was used are answered apart, and giving again after an end or a use is a new permission on a new UUID.
  - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`):
    > a2: why is this question being presented and being decided right now. this is a case of usage and access control that different groups lanes, people, tools will have to decide for themselfves we in code have to provide the affordances for the full spectrum above it can be build but this particular I don't understand how does it fit in? why can't this be code as data? why does it have to be in code
    >
    > which brings me to the meta question like what else is written down in code that should not have been in code. Note this is my opinion so if you have counters or reasons state them i would like that instead of folding to what i said

- **A3 · A run can say again what it said, and then an old answer agrees with a state in between:**
  - *Source:* a finding of a model run, not of a reviewer: the judge of the permission rules, which plays a model of the live read in every order of seven small histories and in sampled orders. `src/proposal/runtime-2026-11-21/gate-histories/README.md:326-364`, 28 November 2026, the session that wrote the judge ("Two questions that the model raises", question 1).
  - *Finding, as written* (`src/proposal/runtime-2026-11-21/gate-histories/README.md:332-337`):
    > **1. A run can say again what it said, and then an old answer agrees with a state in between.** CONTRACT 2.4 takes a give's key out of its holder's run at an end. So a run that was empty, got a give and lost it is empty again, with nothing in it to tell the two apart. An answer from before then agrees with it. In the small history of the transfer, read by Ben who opened his read before the lane was opened:
  - *Case* (`src/proposal/runtime-2026-11-21/gate-histories/README.md:349-352`):
    > Ben's own run is still as of version 1. The pushes say (anyone's run at 3, Ben's at 1), which is the state in between of the one act, and it is what version 1 said. He is told "may not see" though he could see at versions 2 and 3. It lasts until his own run's push calls back.
  - *Ran, in the model* (`src/proposal/runtime-2026-11-21/gate-histories/README.md:354-355`):
    > In sampled orders: 0 of 2,000 histories under seed 1, 3 under seed 2, 0 under seed 3.
  - *Read, not run* (`src/proposal/runtime-2026-11-21/gate-histories/README.md:352-354`):
    > It needs an answer older than the run's earlier state to be still held, so a read that was opened while the lane was open never shows it.
  - *In the code today:* at an end the gate writes `[:holder-permission key nil]` (`src-store/softland/store/gate/decision.clj:806`, docstring `:781-787`), and the walk removes the key (`NONE>`, `src-store/softland/store/module/walk.clj:106-107`).
  - *What the store's page already says* (`src-store/README.md:1252-1255`):
    > Each gate keeps a seventh table, `permissions-by-holder` (copied to every task in the base's gate), mapping each standing or changed default-group permission's `[lane, holder, session-or-*, id]` key to the stamp of its latest grant or change, and removing it on end.
  - *What the store's page already says* (`src-store/README.md:1355-1361`):
    > Each gate exposes the single-turn query topology `"lane-rights"`, which returns `{:standing ... :read-set ...}` (and `:who-may-read-acts` for a read of `:acts`). A live read holds that standing only while its open Rama pushes match `:read-set` entry for entry (`:not-known-yet` otherwise), so a one-act permission transfer never shows a live viewer an intermediate `:may-not-see` state, on a streaming lane or on `:base` read from another task.
  - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`):
    > a3: why is this a question present like this, i wonder do you guys even understand the system we are building? and how to use it? the best practices and if there is a question how to answer it by yourself?
    >
    > to me the answer seems like since everything is recorded, linked to this because i assume the last event was related-to or based-on (tell me what is it..) that links to like this act is taking action on this structure .. and the question requires what was or were the past state we can query it. The imp question then becomes storing it in the live datastructure vs querying but the way this question is presented it gave me the impression that no thought went into it and you just copy pasting around stuff bad very bad. again this is my opinion and how i think about it and there could be communication gap, or i am misundersting like the example was too simplistic that it hid the nuance or smth.

- **A4 · A fact can be told that was written after her give ended:**
  - *Source:* a finding of a model run, then a breaker's run on a cluster. `src/proposal/runtime-2026-11-21/gate-histories/README.md:366-381`, 28 November 2026, the judge of the permission rules (question 2); then `src/proposal/permissions-2026-11-27/state/loop-5-break.md:46-50`, 28 November 2026, the blind cluster breakers of Loop 5 ("Open Call B"), with the probes `1c-unmodified-1act-secret-first-then-revoke` and `1c-reordered-fact-before-revoke-push`.
  - *Finding, as written* (`src/proposal/runtime-2026-11-21/gate-histories/README.md:366-371`):
    > **2. A fact can be told that was written after her give ended.** The push of the lane's facts and the rights pushes are apart. In the small history where Ben holds see, Asha writes, ends his give and writes again: the facts push comes to the last version while Ben's rights pushes still say the version before the end, his answer still agrees, and he is told the fact that was written after.
  - *Ran, in the model* (`src/proposal/runtime-2026-11-21/gate-histories/README.md:372-373`):
    > 4, 4 and 2 of 2,000 sampled histories under seeds 1 to 3, with a mark or without.
  - *Read, not run, in the model* (`src/proposal/runtime-2026-11-21/gate-histories/README.md:374-377`):
    > Not checked: whether Rama can hand over the callback of a later decision's fact before that of an earlier decision's rights row on one task (the probe of Loop 0d measured two pushes across one act), and whether today's read path has the same window.
  - *Ran, on a cluster* (`src/proposal/permissions-2026-11-27/state/loop-5-break.md:48`):
    > Under `Loop 0d` (where gathered multi-path pushes were measured at `45–50ms` at 900 viewers and rejected in favor of separate plain pushes + `lane-rights` `:read-set` validation), a plain fact push (`$$*-facts`) carries the fact's `:stamp` (`3`) without a lane-rights epoch.
  - *Ran, on a cluster* (`src/proposal/permissions-2026-11-27/state/loop-5-break.md:49`):
    > If an author writes a confidential fact **and** revokes a viewer in the **same** act […], and Rama delivers the already-open fact proxy callback before the `:permission` / `:holders` proxy callbacks, the viewer's held `:read-set` from stamp `1` still matches her not-yet-updated rights pushes for one moment, emitting `{:changed {[:doc :secret] ... :stamp 3}}` immediately followed by `{:anew {:left-out [{:why :may-not-see}]}}`.
  - *Ran, on a cluster* (`src/proposal/permissions-2026-11-27/state/loop-5-break.md:50`):
    > Note: `read-once` does **not** leak (`2b` & `2c` `[PASS]`, because `read-once` asks `"lane-rights"` strictly after fact selects), […]
  - *From the sheet of 29 November, no source found:* "separate plain pushes (`0.14 ms`)". Loop 0d's own receipt gives `6–9ms` for 900 plain run pushes (`src/proposal/permissions-2026-11-27/state/loop-0d.md:10`).
  - *In the code today:* facts are read straight from the gates' PStates, rights are read as one unit by `lane-rights`, and a live read trusts that standing only while its open pushes match the `:read-set` stamps entry for entry (`src-store/softland/store/read_path.clj:11-15`).
  - *What the store's page already says* (`src-store/README.md:1355-1358`):
    > Each gate exposes the single-turn query topology `"lane-rights"`, which returns `{:standing ... :read-set ...}` (and `:who-may-read-acts` for a read of `:acts`). A live read holds that standing only while its open Rama pushes match `:read-set` entry for entry (`:not-known-yet` otherwise), […]
  - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`):
    > a4: is it following idempotency? my first reaction is, should a user be able to group them both together? why? and yeah since the spectrum philophy says they should be but by defult why should we have this case? and your porposal will set it in stone or is it about askign a default?

- **A5 · The rules' edition and `:version` (`F26`):**
  - *Source:* a review finding, as the register of the review of 26 November states it. `src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:264-268` (E5) and `:329` (F26), 27 November 2026, the session that ran and merged the review. The register gives as F26's detail "carbon 1b; neon T1-6", two reviews that are not in this repository.
  - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:264-268`):
    > E5. The rules' edition. `:version` is "the edition of the list of parts" (`act.clj:29-31`); 13 October entry 6 makes it also the edition of what a gate accepts. A store key was added under version 1 and one case is handled by hand (`declaration.clj:288-294`). Say what a second run decides for old acts after a gate rule changes. Blocks F26.
  - *His words, as a page quotes them* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1002-1007`):
    > On F22 and F26 Sid has doubts (‹996c8c18›, 26 November, gatherer): […] of the version, "why will it be forever on version 1 if we find the v1 on old one bad we can update it as a system security update".
  - *In the code today:* `version` still reads "The edition of the list of parts. This code knows this one version only." (`src-store/softland/store/act.clj:30-32`). The case handled by hand at `declaration.clj:288-294` (at `e7f5ca33`, a thing refused `:store-key-not-known` while who may read a lane's acts was no store key) is no longer in `src-store/softland/store/door/declaration.clj`; its lines 288-289 now read the part marked `:edition`. Since 28 November an act of another version is refused `:unknown-version` also when it holds a part that the form does not name (F13, `27ae8327`; `src-store/softland/store/act.clj:47-51`); that build's hand-off calls the change of answer for old things "E5's matter" (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-fixes-2026-11-28.md:117-120`).
  - *From the sheet of 29 November, no source found:* "rerunning gates over historical depots must not break later accepted acts whose `:replaces` depended on an earlier accepted act."
  - *What the store's page already says* (`src-store/README.md:991-1003`):
    > 6. **A change in what a gate accepts is a new version of the act. The old version's rules stay in the code.** The prompt's words, with: "This starts with the first real record. Until then the fixture is made again only when a rule is changed on purpose, and the receipt says so. In this build it means the rule on the page and the fixture; the code still knows one version." A session proposed the rule to him that day, as the answer to what a second run does with an old act when a rule of a gate has changed since («3a711556»), and the rule is in the prompt that he pasted, as its decision 6. A session's default, Sid's to turn: no line of his says it (`src/proposal/design-pitfalls-review-2026-11-26/run-5-pages-that-say-decided.md`, its inventory of 13 October). What comes with it, a session's: a second run decides an act under the rules of the act's own version, so a fault in an old rule stays the answer of the acts that it answered; the correction is a new version, from then on.
  - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`):
    > a5: I think this is similar to what i said above like versioning is very important there are seperate concerns here (design pitfall) like what is the policy for when this scenerio happens vs how do we know the latest version of some work because it could also be a code dependency some sort of artifact needed for computation. because note that softland can be anything and some acts do require to have the version attached. But also why store the version on the act itself vs query .. my preference is on the store at act side because a act in itself is harmless it has to be porcessed by the etl and then shown in pstate where it will be consumed by the outer world (inner as well) .. i do think there are many things hiding here its making my design pitfall go off.

- **A6 · Counting numbers as data refuses everyday text and still lets number slips through (`F7`, second half):**
  - *Source:* a review finding, on a rule that a build made. `src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:502-511`, 28 November 2026, a fresh subagent (Fable, high) that saw none of the building, reviewing the build of 28 November at `de68997d`. The rule is commit `3ea0316f`. It answers the second half of F7, whose first half is run 4's finding 1 (`src/proposal/design-pitfalls-review-2026-11-26/run-4-what-crosses-the-wire.md:201-208`).
  - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:502-504`):
    > **F7, second half: counting numbers refuses everyday text and still lets number slips through** (`begins-as-data?`, `main.clj:190-195`). Medium as behaviour; no harm to data, since a refusal is loud. All ran.
  - *Ran* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:505-507`):
    > Refused, though a person means text: `3rd`, `1st place`, `555-1234`, `12:30`, `10.0.0.1`, `2026-11-28`, `100%`, `1,000`, `9lives`, `:)`, `#hashtag`, `#1`.
  - *Ran* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:508-510`):
    > Still stored without a word, and not as typed: `017` becomes 15, `0x1F` becomes 31, `.5` becomes the text ".5", `5 ;c` becomes 5, `(maybe)` becomes a list.
  - *What was built, as its hand-off says* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-fixes-2026-11-28.md:167-173`):
    > His sentence left one thing to a session: what "begins as data" is. Built: what is typed begins as data when its first character is one with which EDN writes a thing that is no bare word: `{`, `[`, `(`, `#`, `"`, `:`, `\`, a digit, or a sign before a digit. So a number counts. `3 chairs`, `1.2.3` and `2026-11-28`, typed bare, are refused and are typed in quotes, `"3 chairs"`; the ground is that `12O`, a number with a slip in it, would otherwise still be stored as a text.
  - *Whose sentence the rule is, as the hand-off of 28 November gives it* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-fixes-2026-11-28.md:7-10`):
    > Two things here are Sid's: F1, his yes of ‹e17932a7›, and the second half of F7, which he gave during the build, in this session: "plain words stay text; a value that begins as data and does not read is refused."
  - *The same sentence in the hand-off of 27 November, as the building session's* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-fixes-2026-11-27.md:70-71`):
    > The building session says: plain words stay text; a value that begins as EDN data and does not read is refused.
  - *In the code today:* `begins-as-data?` (`src-command/softland/command/main.clj:202-207`) holds the same pattern as at `de68997d`, a digit among the opening characters; `value-of` (`:209-221`) gives `[:no …]` for a text that begins as data and does not read as one EDN form. Read, not run: `2026-11-29` typed bare begins with a digit and does not read as one EDN form, so the command refuses it.
  - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`):
    > a6: is this not like an ingestor type code why is it being done in code and not code as data directly in softland? how much are we doing about cli in the codebase directly why?

- **A7 · A file sent again after `new-session`: each act answers `:not-mine`, and the command ends with 0 (`F8`, second half):**
  - *Source:* a review finding, half mended by a build, whose hand-off raised the rest. `src/proposal/design-pitfalls-review-2026-11-26/run-4-what-crosses-the-wire.md:210-219`, 26 November 2026, the reviewer of run 4 (Fable, xhigh), finding 2; then `src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-fixes-2026-11-27.md:72-75`, 27 November 2026, the session that built F8.
  - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/run-4-what-crosses-the-wire.md:215`):
    > **What follows:** a file that was edited but kept its count, or a re-run after `new-session`, sends different acts under the old UUIDs.
  - *What was built* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-fixes-2026-11-27.md:44-45`):
    > **F8.** What makes an act of a file the same act is who sends it and the act as the file holds it. The `:session` is not part of it.
  - *What the hand-off raised* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-fixes-2026-11-27.md:72-75`):
    > **A file sent again in another session (F8, second half).** Example: she sends a file, types `new-session`, and sends it again. Today each act answers `:not-mine`, nothing is written twice, and the command ends with 0; a sentence of `command_review_proof.clj` holds that.
  - *In the code today:* `journal-of` keeps a UUID by who and act, and its docstring says "The `:session` is no part of what makes an act the same" (`src-command/softland/command/main.clj:415-425`); each act is sent with the present `:session` (`:470`); `status-of` gives 0 to a result that is neither a "could not" nor a refusal, `:not-mine` among them (`:225-236`). The check that holds it: `test-runtime/softland/runtime/command_review_proof.clj:134`. After the review of 28 November found four other cases of the journal (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:434-446`), commit `9d556d90` changed the journal ("keep other whos in send's journal, lock and guard it"); the `:session` rule above is as it was.
  - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`). What his word answers is not in the repository.
    > a7: a

- **A8 · A watch that is not opened still answers two ways (`F11`):**
  - *Source:* a review finding. `src/proposal/design-pitfalls-review-2026-11-26/run-4-what-crosses-the-wire.md:296-305`, 26 November 2026, the reviewer of run 4, finding 9 ("A related case"); then, after the build of 27 November, `src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:447-455`, 28 November 2026, a fresh subagent (Fable, high) that saw none of the building.
  - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/run-4-what-crosses-the-wire.md:302`):
    > **A related case:** a refused `:watch` comes back as `:gives` when the check refuses it (`line.clj:156`) and as `:ended` otherwise. The library hears `:gives` for a watch nowhere (`client.clj:97-99`).
  - *What was built on 27 November* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-fixes-2026-11-27.md:51-53`):
    > A word that the line does not take gets a result, `{:id n :gives word}`, a `:watch` too; `{:id n :ended word}` is only the end of a watch that the line opened.
  - *Finding, after that build* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:447-452`):
    > **F11: a watch that is not opened still answers two ways.** Medium for a client that speaks the wire itself; the library folds both into `{:ended}`. The line's own refusals answer `{:id n :gives word}`; a watch that the seam refuses answers `{:id n :ended word}` (`seam.clj:985-992`, `998-999`; `line.clj:173-175`): a query that names another asker, the cap for each person (`:too-many-watches`), a query that the read path cannot read.
  - *Ran* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:452-455`):
    > Ran: a visitor's watch with no query gave `{:id 0 :gives …}`; one with an `:asker` gave `{:id 1 :ended {:could-not :send-as-another}}`. No sentence of `line_review_proof` holds a watch that the seam refused.
  - *In the code today:* `watch` (`src-runtime/softland/runtime/seam.clj:1052-1058`) says "A query that names another asker than the caller, and a read that could not be opened, give `{:ended word}` and nothing else"; its faults go out as `{:ended fault}` (`:1093-1100`), and a read that could not be opened as `{:ended got}` (`:1107`). The line's docstring says `{:id n :ended word}` is only the last message of a watch that the line opened (`src-runtime/softland/runtime/line.clj:30-34`), and the line opens the seam's watch at `:184`.
  - *Sid, 29 November 2026* (‹584f4bf4›, a long prompt; his reply to the entry as it stood at `a0b039af`):
    > a8: i don't understand what is being asked

---

### Group B — Security & Semantics Defaults Inside Today's Build

- **B1 · With `:herself`, an address that she names is no proof that it is hers:**
  - *Source:* a review finding. `src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-the-auth-branch.md:150-155`, 28 November 2026, a fresh subagent (Fable, high) that had seen none of the building, in the orchestrating session's shortened write-up ("For Sid, from the review").
  - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-the-auth-branch.md:152-154`):
    > With `:herself`, an address that she names is no proof that it is hers: whoever's account proves it enters as her, and she reads its subject in `:accounts`. A mistyped address gives a stranger her person. […]
  - *In the code today:* in `invite-now` (`src-runtime/softland/runtime/seam.clj:749-771`) `:herself` makes the person the caller's own root (`:766`); the claim is the hash of the address as given (`claim-of`, `:742-747`); the invitation ends `:invitation-ms` later (`:770`), seven days by default (`:118`). The wire's table: `:invite` "with `:herself`, the caller herself waits, to add an account" (`src-wire/softland/wire/words.clj:114-115`).
  - *From the sheet of 29 November, no source found:* "gains root access to your lanes".

- **B2 · `Auth` runs a record again under `:all-after`: an enter run again after an unlink, and a record of each `invite` that nothing sweeps:**
  - **(a)** *Source:* a review finding. `src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-the-auth-branch.md:66-86`, 28 November 2026, the reviewer of the Auth branch, finding 3.
    - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-the-auth-branch.md:66-71`):
      > **3. A record that runs again after an unlink can link the account to another person.** A entered as P by a code. Its email's claim holds an invitation of Q made before that enter. P unlinks A. The partition replays: an enter of A, run again, finds no record, proves Q's invitation (`invited-at <= at` holds, it is older), and links A to Q with its `:says`; nobody signed in.
    - *Tried, and where it stopped:* before the build, a fresh reader broke the steps (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/emails-settled.md:21-38`, finding A), and a rule of time was settled and built: "**an enter proves an invitation only when the invitation's `invited-at` is at or before the enter's `:at`**" (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/emails-settled.md:27-28`). Stopped (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-the-auth-branch.md:71`):
      > The rule of time covers only invitations made later.
    - *In the code today:* Auth's records are taken with `:retry-mode :all-after` (`src-auth/softland/auth/module.clj:54-55`) on one stream topology (`:544`); the spec says the rule as it is (`src/proposal/runtime-2026-11-21/spine/auth/SPEC.md:495-498`).
  - **(b)** *Source:* no review finding: a side effect of a build. A fresh reader found that an `invite` or a `take-back` run again redid what a later record undid (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/emails-settled.md:97-109`, finding E); the build gave each `invite` a record of its op, and its hand-off lists that as a choice.
    - *As the hand-off says it* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-emails-and-program-sign-in-2026-11-28.md:162-171`):
      > **`invite` keeps a memory of its op**, against the rule recorded as his call of 22 November, "a repeat's result comes from what stands, never from a memory of calls" (QUESTIONS.md 6 and 35). The grounds: once an invitation can be taken back and a link removed, nothing stands under the claim that could tell an invite that Rama runs again from a new one, and when one record of a partition keeps failing every record after it runs again at each retry. […] The record names nobody, is one for each invite, and nothing sweeps it.
    - *In the code today:* `$$invite-ops` is read and written in the invite's own event (`src-auth/softland/auth/module.clj:127-132`, declared at `:556`); its record keeps a time "so that a later sweep can drop old ones" (`src-auth/softland/auth/schema.clj:174-175`); no sweep of it is in `src-auth`. The op is fresh for each word that reaches the runtime (`src-runtime/softland/runtime/seam.clj:771`).

- **B3 · The email hash is plain (`B3a`), and the same `:invite` word invites again a person who unlinked everything (`B3b`):**
  - **B3a.** *Source:* no review finding: a side effect of a build. The brief of the build of emails left it for Sid. `src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/emails-accounts-invitations.md:48`, 28 November 2026, the orchestrating session.
    - *As the brief says it* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/emails-accounts-invitations.md:48`):
      > Left, with the orchestrator's view, for Sid: the hash is plain, so whoever holds the log can test a guessed address against it; […]
    - *In the code today:* `email-hash` is SHA-256 of `softland/email/` and the address lower-cased, with no key (`src-runtime/softland/runtime/seam.clj:726-740`).
  - **B3b.** *Source:* no review finding: a side effect of a mend. The mend of finding 1 of the review of the Auth branch made the op fresh for each word and kept the person's id made from root, UUID, inviter and claim; its write-up says what follows. `src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-the-auth-branch.md:38-50`, 28 November 2026, the orchestrating session.
    - *As the write-up says it* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-the-auth-branch.md:46-50`):
      > So the same word sent again: while her invitation waits, nothing changes; after it is over or was taken back, she is invited anew under the same id; after she entered by it, nothing changes; after she unlinked every account, she is invited anew (for Sid: whether the first inviter may bring back a person who unlinked everything).
    - *For the setup command* (`src/proposal/design-pitfalls-review-2026-11-26/emails-and-program-sign-in-2026-11-28/review-of-the-auth-branch.md:62-64`):
      > A setup run again after she unlinked everything invites her anew, which is the owner's way back in.
    - *In the code today:* `invite-now` says it (`src-runtime/softland/runtime/seam.clj:749-758`) and makes the person from the inviter's root, the UUID and the claim (`:766`).

- **B4 · One owner ends, or lowers, another owner's give while an owner remains:**
  - *Source:* no review finding: a question put to Sid on 27 November, and a case that the build of Batch 3 built. `src/proposal/permissions-2026-11-27/PERMISSIONS.md:1274-1276` (section 12, question 4), 27 November 2026, the permissions working session; `src/proposal/permissions-2026-11-27/BUILD.md:147-150`, the build sheet; `src/proposal/runtime-2026-11-21/gate-histories/README.md:401-408`, the judge of the rules.
  - *The question, as written* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1274-1276`):
    > 4. Owners, the parts still open: does "each acts alone" (item 21) reach ending another owner's give; what happens when the only owner is gone. Record: nothing on the second.
  - *What the build was told* (`src/proposal/permissions-2026-11-27/BUILD.md:147-150`):
    > Bring back also: a proof for each line; an act that fails as a whole on one bad change; one owner ending another's give while an owner remains. Sid was not shown that last case (items 18 and 21 read together), so name it in your report.
  - *What the judge found the pages do not say* (`src/proposal/runtime-2026-11-21/gate-histories/README.md:407-408`):
    > **One owner ends, or lowers, another owner's give while an owner remains.** BUILD names it; the rules follow items 18 and 21.
  - *Case, a check that runs:* Asha, an owner, gives Ben an owner's permission; Ben ends Asha's, accepted; Ben then ends his own, the last, `:lane-would-have-no-owner` (`test-store/softland/store/permission_proof.clj:538-542`).
  - *In the code today:* an owner over what a permission covers may end it (`owner-over?`, `src-store/softland/store/gate/decision.clj:335-341`, used at `:357`), another owner's among them; an act that would leave the lane with no owner is refused (`:650-651`).
  - *From the sheet of 29 November, no source found:* "non-`:owner` bundles `{:see true :write :all :give #{:see :write :give :everyone}}` already give full admin/publish powers without `:owner`". The contract names that bundle `publisher` (`src/proposal/permissions-2026-11-27/CONTRACT.md:67`).
  - *What the store's page already says* (`src-store/README.md:1332-1334`):
    > One owner may end or lower another owner's permission while at least one standing owner remains (`PERMISSIONS.md` section 12, open question 4; flagged and kept on 28 November, item 27).

- **B5 · A lend to any `:agent.<id>`, with no check of whose agent it is (`B5a`), and the words that only a person at a browser may say (`B5b`):**
  - **B5a.** *Source:* no review finding: a reading that the build took. `src/proposal/permissions-2026-11-27/BUILD.md:105-109`, the build sheet of the permissions, Batch 2, 27 November 2026.
    - *As the build sheet says it* (`src/proposal/permissions-2026-11-27/BUILD.md:105-109`):
      > Whoever holds see or write may lend it to an agent or a run, with no right to give. His words are "her own agents and runs". The store cannot tell whose an agent is, so a session reads it thus: an agent or a run that holds a give lent from hers acts for her under it (item 8). Say so if the code can tell more.
    - *In the code today:* `may-pass?` (`src-store/softland/store/gate/decision.clj:310-334`) passes see or write to any holder that `act/borrower?` takes for an agent or a run, when she holds it; the gate reads nothing of Auth. Read, not run: a holder of see alone may lend see to any `:agent.<id>` she is given.
    - *What the store's page already says* (`src-store/README.md:1266-1271`):
      > Sid decided: […] on splitting lending to one's own agents and runs from sharing with another person, "1. agree with your 2 split" (item 19); on keeping `Auth` `made-by` out of the gate and `seam` in this slice, "yeah confirm all 4 ..." and "yes" (item 24); […]
    - *What the store's page already says* (`src-store/README.md:1282-1284`):
      > Not built in this slice: […] and checking whose agent an agent is at the store boundary.
  - **B5b.** *Source:* no review finding: a side effect of a build (F15, no program is a person), held open by the register. `src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:224-226` (O1), 27 November 2026, the review session.
    - *As the register says it* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:224-226`):
      > O1. Whether invite, list my agents and end a sign-in can be lent to a program. After F15 a command line can say none of them (`seam.clj:728-754`).
    - *An earlier review on one of the words* (`src/proposal/design-pitfalls-review-2026-11-26/run-4-what-crosses-the-wire.md:363`):
      > An agent can end the agents it made but cannot list them (`:under` is `:a-person`). This sits at the edge with the permission session.
    - *In the code today:* the wire's table says "Whether one of them can be lent to a program is not decided." (`src-wire/softland/wire/words.clj:80-83`); `:invite`, `:under` and `:end-sign-in` are `:a-person` (`:114-115`, `:127-130`), and so are `:take-back-invite`, `:accounts` and `:unlink-account` (`:116-122`); `person?` is a caller whose actor is its root on a sign-in of kind `:browser` (`src-runtime/softland/runtime/seam.clj:173-177`).

- **B6 · Who sees permission facts (`Q11`), and who sees refused acts (`Q12`):**
  - **(a)** *Source:* a claim of another review that nobody checked, and a question put to Sid on 27 November. `src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:279-285` ("Claims of other reviews that nobody checked"); `src/proposal/permissions-2026-11-27/PERMISSIONS.md:1308-1310` (section 12, question 11).
    - *The claim, as written* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:284-285`):
      > Carbon: a read with `:stores-own-facts` lets a visitor list every permission of a public lane. For the permission session.
    - *The question, as written* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1308-1310`):
      > 11. Who sees the gives, the ends and who is in a group. […] Record: nothing.
    - *In the code today:* a row under one of the store's own keys counts for a read when the query asks for the store's own facts (`counts?`, `src-store/softland/store/read_path/answer.clj:51-59`); a `:place` read of a store key is refused without that flag (`src-store/softland/store/read_path/query.clj:278-283`). Read, not run: a reader who may see the lane, through `:anyone` too, and who sets `:stores-own-facts true`, is given the lane's permission facts, each with its `:holder`.
  - **(b)** *Source:* a question put to Sid on 27 November. `src/proposal/permissions-2026-11-27/PERMISSIONS.md:1311-1316` (section 12, question 12).
    - *The question, as written* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1311-1314`):
      > 12. Who sees a refused act. […] Who sees it is not.
    - *In the code today:* a lane with no fact under `:softland.store/who-may-read-acts` reads as `:members` (`src-store/softland/store/gate/first_act.clj:181`; `src-store/softland/store/read_path/lanes.clj:110-121`). `reads-whole?` (`src-store/softland/store/read_path/acts.clj:108-131`): a holder reads every decision whole; an asker reads her own decisions whole; "A taken act is held to the same rule as a refused thing". A holder is one whose own permission in the lane stands and allows seeing now (`:91-98`), so a holder of see alone too. A gate keeps a thing a second time up to 256 KiB when its sender has no standing in the lane or the declaration refused it, and up to 32 MiB otherwise (`src-store/softland/store/gate/decision.clj:883-896`).
    - *What the store's page already says* (`src-store/README.md:1182-1190`):
      > 9. **A layer's acts can be read by stamp, a refused one by its own who and by whoever holds a permission in the layer.** Sid typed "5.2 B I think" (‹93a88844›): each refused act can be read. Carbon then narrowed it: a visitor of a layer that everyone may see cannot read a refused act unless the layer turns that on, since anyone can send an act that will be refused. He agreed on the phone, in a line that the record does not hold: "We agree on 1,4,5,6,7". It serves his three uses of 12 October (entry 7 of that day). Not built; the spec of the build is `src/proposal/runtime-2026-11-21/store-piece-3/SPEC.md`.
    - *What the store's page already says* (`src-store/README.md:1338-1343`):
      > Sid decided: […] on leaving `:softland.store/who-may-read-acts` in place for now (written by any owner), "yes" (item 25); […]
  - *What the store's page already says* (`src-store/README.md:1362-1365`):
    > Open (`PERMISSIONS.md` section 9 and section 12): […] and who sees refused acts and the store's own facts (items 11 and 12 of section 12).

- **B7 · Two rows under one act-id across the two gates (`B7a`), and a person's acts not found by her id (`B7b`):**
  - **B7a.** *Source:* no review finding at first: a side effect of a build, raised by its builder; the build's review then named a consequence. `src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:374-385`, 28 November 2026, the first builder of the act's form (Fable, high); `src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-act-form-2026-11-28.md:213-224`, 28 November 2026, a fresh reviewer (Fable, high), finding 6.
    - *As the builder wrote it* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-stored-forms-2026-11-28.md:376-381`):
      > **Two rows under one act-id are now possible.** The same thing appended to both depots (only an appender other than the door can do it) is accepted by the lane's gate and refused by the other, under the same answer key in two records. The door's read shows only the lane's own. A later change of speed would find the refusal standing under an answer key of the lane, with a last-stamp count and line rows already there.
    - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-act-form-2026-11-28.md:213-222`):
      > **6. Two rows under one answer key have a consequence that nobody had named.** The same thing, bit for bit, can now be answered by both gates under one key with one digest (before, the copy on the other gate's depot had another id and so another digest), and the door tells whose answer a row is by digest alone. And the read by act-id picks its record by the lane's depot as the fact says it now. So on the day a lane's speed changes, every earlier act's answer is looked for in the other record, and where a copy was put there the maker reads `:lane-belongs-to-the-other-gate` as the answer to an act that was accepted. Nothing reaches this today.
    - *In the code today:* the other gate refuses `:lane-belongs-to-the-other-gate` (`src-store/softland/store/gate/decision.clj:247-252`, `:270`); the door's `answer` compares two digests (`src-store/softland/store/door/words.clj:89-99`); `answer-by-act-id` reads the lane's depot fact to pick its record (`src-store/softland/store/module/door_reads.clj:112-118`).
    - *What the store's page already says* (`src-store/README.md:1475-1499`):
      > What a change of speed would still have to build, besides the handing over itself. […] And what to do with a thing that an appender other than the door put on the other gate's depot: that gate refuses it `:lane-belongs-to-the-other-gate` and keeps the refusal in its own record, under the same answer key as the lane's own gate keeps the lane's answers (`answer-key` in `softland/store/record/rows.clj`). The digest no longer tells the two rows apart: when a thing carried its depot word in its act-id, a copy on the other gate's depot carried another act-id and so had another digest; now the same thing, bit for bit, can be answered by both gates under one answer key with one digest, and the door's test of whose answer a row is, by its digest (`answer` in `softland/store/door/words.clj`), cannot tell that refusal from the accept. And the read by act-id picks its record by the lane's depot as the fact says it now (`answer-by-act-id` in `door_reads.clj`), while an answer stays in the record of the gate that wrote it: after a change of speed, every earlier act's answer would be looked for in the other record, and where a copy was put there, its maker would read `:lane-belongs-to-the-other-gate` as the answer to an act that was accepted.
  - **B7b.** *Source:* a review finding. `src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-act-form-2026-11-28.md:226-232`, 28 November 2026, the same reviewer, finding 9.
    - *Finding, as written* (`src/proposal/design-pitfalls-review-2026-11-26/HANDOFF-act-form-2026-11-28.md:226-232`):
      > **9. The fact that stands in for `:subjects` does not find a person's acts.** `{:e <the act's uuid> :k :subjects :v #{…}}` is found by the act's id; by a person's id only when the value is that one id, since a read of what points at a thing matches the whole value; and the lane must mark the key first. […] No code writes such a fact.
    - *In the code today:* a value's key is the digest of the whole value (`value-digest-of`, `src-store/softland/store/record/rows.clj:289-294`, used by `by-value-key` at `:296`); `:subjects` is no part of an act (`src-store/softland/store/act.clj:59-68`), and a thing that holds a part the list does not name is refused `:unknown-part` (`:47-48`).
    - *What the store's page already says* (`src-store/README.md:1426-1440`):
      > Where an act's own facts do not say whom it is about, its maker says it as a fact of the act: `{:e <the act's own uuid> :k :subjects :v #{…}}`. `:subjects` there is a maker's key and no store key: no gate reads it. No code writes such a fact today. […] What a read finds with this form: the fact, by the act's id, as a place. Not, in general, the acts about a person by her id: a read of what points at a value matches the whole value, by its digest (`by-value-key` and `holds-this-value?` in `softland/store/record/rows.clj`), so it finds an act whose value is her one id and not one whose value is a set that holds her among others; one place holds one value; and a lane keeps that order only for a key that it marks, so the lane must mark `:subjects` first. The form by which a person's acts are found is open, and Sid's to turn.

---

### Group C — Shaping the Next Slice: Runs, `refer`, Conflicts & Sub-Lane Groups

- **C1 · A run across lanes, and `:session` leaving the act (`F28` + `F16`):**
  - *Source:* no finding: a design not made yet. `src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:248-251` (E1), `:323` (F16), `:335` (F28), 27 November 2026, the review session; `src/proposal/permissions-2026-11-27/PERMISSIONS.md:424-434` (item 8). The findings behind F28 and F16 are the merge's finding 1 and run 1's finding 4 (`src/proposal/design-pitfalls-review-2026-11-26/merge.md:26-40`; `src/proposal/design-pitfalls-review-2026-11-26/run-1-who-is-acting.md:184-189`).
  - *Decided* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:430-433`):
    > Asked again as: "Decision 8, restated: is a run a party of its own, declared by a start act and closed by an end act, with whom it acts for answered per give? I say yes." Sid (‹d0f62e81›): "yes to 8 as you say the decision."
  - *The fix it leads to, in the register* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:335`):
    > `:session` leaves the act and the run takes its place. With it go `:session-for`, the making act's session, and the two writes under `open-session`. Needs E1.
  - *F16 in the register* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:323`):
    > `:driven-by` goes from Auth's session, the wire and the command.
  - The register marks F16 REPORTED: carbon's sheet says Sid answered so, and carbon was to give his line (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:188-196`). No line of his for it is in this repository.
  - *Not designed yet* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:248-251`):
    > E1. A run across lanes. Every act sits in one lane and a gate reads only its own lane. Say where a run's start and end acts are written, what each lane's gate reads to know the run is live, what an act of a run carries, and who checks that this agent may use that run. Blocks F28.
  - *Stated by a session, not decided* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:210`):
    > A person's own acts carry no run.
  - *What the store's page says is built* (`src-store/README.md:1282-1285`):
    > Not built in this slice: runs as declared parties with start/end acts (items 8 and 11), […]. Today's login sitting stays on `:session` until runs land.
  - *In the code today:* `:session` is a part that every act must carry (`src-store/softland/store/act.clj:65`); Auth still keeps `:driven-by` on the opening of a session and on its record (`src-auth/softland/auth/schema.clj:97`, `:122`).

- **C2 · References between acts that go both ways and take more than one (`refer`, `F25`):**
  - *Source:* no finding: a design not made yet. `src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:340` (F25), 27 November 2026; `src/proposal/permissions-2026-11-27/PERMISSIONS.md:436-448` (item 9). The register gives run 2's finding 3 as its detail (`src/proposal/design-pitfalls-review-2026-11-26/run-2-the-act-as-kept.md:156-168`).
  - *Decided* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:440-443`):
    > Sid (‹68b918be›): "9. i think its should be bidirectional, so we want to preserve the individual atomics and the realtion between them as well. so its bidirectional like an agent can point to mine and my act can refer to it. […]
  - *The fix in the register* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:340`):
    > References between acts go both ways and take more than one. Today `:because-of` holds one act-id and nothing reads it.
  - *Stated by a session, with no reply of Sid's* (section 8 of the permission page) (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:838`):
    > e. Refer: anyone may write a pointer, it never carries see, […]
  - *His words on refer, as the page quotes them* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1290-1292`):
    > Record: ‹e14a5bd4›, "ok there is a permission type "refer" how does it compose? its not specifically write access, its an access to what can be done over it right so is it atomic and a new type/".
  - *Not designed yet:* which references show at a target is open (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:851`, section 9, item 12), and "the table of what points at an act" is listed as engineering not done (`:867`).
  - *In the code today:* `:because-of` is one optional act-id (`src-store/softland/store/act.clj:67`); no gate and no read reads it, beyond the declaration's bound on the length of an id (`src-store/softland/store/door/declaration.clj:434`).

- **C3 · Two acts written from the same fact: both kept, and the conflict raised (`F32`):**
  - *Source:* no finding: a design not made yet. `src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:252-255` (E2) and `:339` (F32), 27 November 2026; `src/proposal/permissions-2026-11-27/PERMISSIONS.md:450-465` (item 10).
  - *Asked* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:453-458`):
    > Asked again as: "Your note says X. An agent starts from X and writes X2. Meanwhile you changed the note to Y. X2 was made from X, and X is no longer the newest. What happens?" Proposed: every act that replaces another names the act it was written from; the store takes both, nothing is refused and nothing is lost; which one shows as newest is worked out at read, so it is a default that can change.
  - *Decided* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:459-463`):
    > Sid (‹d0f62e81›): "10. yeah its a question of permission conflict or permission leading to conflict these cases will be there and then i think they should be raiesed and decisions lay on that group or lane or whatever but we are not conflating in the system and making decision for them ofc we can have a defult ones."
  - *Not designed yet* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:252-255`):
    > E2. The stored form of "both are kept" (permission item 10). Today a place holds one current fact: a stale `:replaces` is refused (`decision.clj:245-251`) and an act names a place once (`declaration.clj:516-517`). Blocks F32.
  - *In the code today:* a stale `:replaces` is refused `:replaced-fact-not-current` (`src-store/softland/store/gate/decision.clj:452-458`); an act names a place once (`:place-named-once`, `src-store/softland/store/door/declaration.clj:502-503`).

- **C4 · Groups smaller than a lane (`Q6`), and what a writer holds over her own act (`Q5`):**
  - *Source:* no finding: a design not made yet, and two questions put to Sid on 27 November. `src-store/README.md:1128-1181` (Decisions of 20 and 21 November, entries 4 and 8), `src-store/README.md:1203-1206` (Decisions of 25 November); `src/proposal/permissions-2026-11-27/PERMISSIONS.md:1277-1287` (section 12, questions 5 and 6).
  - *Decided* (`src-store/README.md:1203-1205`):
    > What one gate puts in order is a lane. "Layer" stays Sid's word, for a group of acts of any size; the store gives it no meaning.
  - *Decided* (`src-store/README.md:1175-1179`):
    > 8. **Readers with the same clearance see the same thing.** His lean, put as a question: "iff the readers have same level of clearence they will all see the same thing and the permissions check should not be done on each individiaual entity/act that exists in a layer just because its granular", and "we only need to match the top ones or no???" (‹45c7127b›).
  - *Decided* (`src-store/README.md:1133-1137`):
    > His cases: […] and an audit or a benchmark, "where it should be possible to not give access to data to model or students so that we tell them answer eixists but we are testing you".
  - *Open, as put to Sid* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1277-1282`):
    > 5. What a writer holds over her own act (section 8, c). […] Record: ‹071290dc› (12 October), on a refused writer, "if they have it in the log, we can send them back, hey, this was rejected"; ‹6ce6e4dd› (21 November), "having who did what where etc. stamped is quite esseential data".
  - *Open, as put to Sid* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1283-1287`):
    > 6. Putting an act into a group (section 8, d). […] Record: ‹af5a942e› (17 September), his own question whether groups "can be infinitely compositional or is the definition more strict here".
  - *Not designed yet:* "the stored form of a group, by rule and by list" is listed as engineering not done (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:865`); nothing is built of a boundary smaller than a lane (`src-store/README.md:1173-1174`).
  - *From the sheet of 29 November, no source found* as an open question: "(c) separating organizational tagging from access-granting group membership."

- **C5 · How an agent's work enters a person's lane (`Q9`/`Q10`), and where an agent's authority may end (`Q14`):**
  - *Source:* no finding: a design not made yet, and three questions put to Sid on 27 November. `src/proposal/permissions-2026-11-27/PERMISSIONS.md:379-393` (item 5), `:1298-1307` and `:1324-1329` (section 12, questions 9, 10 and 14).
  - *Decided* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:382-383`):
    > "Decision 5: (a) may an agent or a run ever hold authority that is not lent from a person? I say never.
  - *His reply* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:392`):
    > Sid (‹e14a5bd4›): "5. yeah"
  - *Open, as put to Sid* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1298-1302`):
    > 9. Which runs a give to an agent reaches (section 8, g). […] Record: ‹95754ddf› (21 November), "each instance can have different permisiion based on different uses it has or work so yes".
  - *Open, as put to Sid* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1303-1307`):
    > 10. How an agent's work enters his lane (section 8, h). […] Record: ‹93a88844› item 4 (20 November), "This is a tough one i see both uses for different cases [...] what is the one that gives the most spectrum hmmm".
  - *Open, as put to Sid* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1324-1329`):
    > 14. Where an agent's authority may end (reopens item 5, a). […] Record, two lines that differ: ‹ddf13d17› (6 October), "a group can have its own agents"; ‹f3f530b8› (7 October), "it ties back to a single individual". The company agent that outlives an employee was not put to him before.
  - *From the sheet of 29 November, no source found:* "branch-lane `refer`/`promote` and direct in-lane `:write` lending fit together across CLI and MCP agents".

- **C6 · What has to be done before Pieces 5 to 8 (`7a`):**
  - *Source:* no finding: a design not made yet. `src/proposal/permissions-2026-11-27/PERMISSIONS.md:502-504` (item 17), `:973-979` ("The order"), `:1330-1331` (section 12, question 15); `src/proposal/runtime-2026-11-21/PROPOSAL.md:375-388` and `:425`, the runtime's page. The tag `7a` was not found in any source.
  - *Decided* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:502-504`):
    > **17. The order.** Asked: the stored shapes before pieces 5 to 8. Sid (‹68b918be›): "17. we are not starting pieces 5 to 8 until the review fixes are done"
  - *Decided* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:977-979`):
    > Asked: "Fixes first, and the new permission design after as its own build? [...] One fix would wait for the new design: taking `:session` off the act needs the run." Sid (‹e17932a7›): "6. yes".
  - *The runtime's page, 21 November* (`src/proposal/runtime-2026-11-21/PROPOSAL.md:425`):
    > **After the spine's proofs:** pieces 5, 6, 7 and 8, at the same time.
  - *The register's order, a session's* (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:368`):
    > 5. Pieces 5 to 8 start after the fixes (SID'S, permission page, item 17).
  - In the same list, step 4 is group 7.3, the fixes that wait for the new permission design: F25, F28 to F32 (`src/proposal/design-pitfalls-review-2026-11-26/DECISIONS-AND-FIXES.md:331-340`, `:365-367`).
  - *Open, as put to Sid* (`src/proposal/permissions-2026-11-27/PERMISSIONS.md:1330-1331`):
    > 15. What has to be done before pieces 5 to 8 (item 17). Record: "The order" above.
  - *Not designed yet:* which work counts among "the review fixes" before pieces 5 to 8 start: question 15 has no reply on the permission page.
