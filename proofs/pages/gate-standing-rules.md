# The gate's rules on standing, permissions and settings, as gathered

What this is: a list of facts read from the store's code on 10 December 2026,
with `main` at `f12eebfb`, by a read-only gatherer (Opus) for the model under
`proofs/`. It is the gatherer's report as it came, not a judgment and not a
spec. The session that asked for it read for itself only the passages of
`gate/decision.clj` on passing rights, ending, owners and the keep-an-owner
rule. The code is the source: when the gate changes, this page is behind.

Paths are relative to `src-store/softland/store/`. The gatherer read whole:
`gate/decision.clj`, `gate/chain.clj`, `gate/first_act.clj`,
`door/declaration.clj`, `act.clj`, `record/rows.clj`; and in part
`gate/walk.clj:1-200`, `record/tables.clj:85-187`, `door/digest.clj:195-274`.
All six are pure Clojure, with no Rama dataflow in any of them.

## 1. What a decision reads

`rows` is a map from a key to its row. A key that was read is in the map with nil when its place is empty (decision.clj:9-14).

- **Place key.** `record/place-key lane entity k` = `"<lane> <entity> <k>"` (rows.clj:53-57). The row is in the `facts` PState (tables.clj:50).
  - Permission place: `chain/place lane id` = place-key lane id `:softland.store/permission` (chain.clj:49-51; decision.clj:96-100 `permission-place`).
  - Depot place: place-key lane lane `:softland.store/depot` (decision.clj:102-104). Whether the lane is made is `(some? (get rows (depot-place act)))` (decision.clj:288).
  - Limits place: place-key lane lane `:softland.store/limits` (decision.clj:806-817). The walk reads it after standing (walk.clj:162-168).
  - Marked-keys place (decision.clj:821-825). It is read only after `places` passes (walk.clj:186-194).
  - The place of each fact that has `:replaces` or is under the permission key (decision.clj:481-484).
- **Fact row.** `{:by-act uuid :by-index long :stamp :time :who text [:permission text] [:value text]}` (rows.clj:112-119).
  - Use row: `{:by-act :stamp :time :who :permission}`, with no `:value` and no `:by-index` (rows.clj:128-129).
  - `ended?` = `(and row (nil? (:value row)) (some? (:by-index row)))` (rows.clj:259-263).
  - `used?` = `(and row (nil? (:value row)) (nil? (:by-index row)))` (rows.clj:252-257).
  - `held-permission` = `declaration/permission-value` of the EDN read of `:value`. It is nil for no row, for an end, for a use, or for a value that is not a permission (rows.clj:215-250).
  - `written-by?` checks lane, `:by-act` and `:by-index` (rows.clj:140-146).
- **The chain.** Rows above a permission, one at a time, through `chain/climb` (chain.clj:66-96) and `chain/above?` (chain.clj:120-137).
- **`owners-key` = `:owners`** (decision.clj:69-76). The walk reads it as `[:owners lane-text]` (walk.clj:21-22, 70).
  - Table: `task` PState field `:owners`, `{lane-text #{UUID}}`, an inner set that tracks its size; the count is read (tables.clj:163-167, 183-184).
  - Writes: `[:owner id true]` and `[:owner id nil]` from `permission-writes` (decision.clj:952-953).
- **`holder-count-key lane holder limit`** = `[:holder-count from to limit]` (decision.clj:78-90).
  - `from`/`to` = `by-holder-run` = `["<lane> <holder> " "<lane> <holder>!"]` (rows.clj:485-490).
  - Key by holder: `"<lane> <holder> <permission-uuid>"` (rows.clj:478-483), in the `permissions-by-holder` table `{String Long}` (tables.clj:90-97).
  - Written as `[:holder-permission key stamp]` and removed as `[:holder-permission key nil]` (decision.clj:950-951).
- Never read by any check: the other gate's record, the time on the act, a stamp, marked keys (decision.clj:37-39).

## 2. Parties

- **`:who`** must be `:author-party` (act.clj:86, refusal `:who-not-a-party`). That means `party-kind` ∈ `#{:person :agent :run :system}` (act.clj:356-360).
- **`party-kind`** (act.clj:342-354), first match wins:
  - `(= :system x)` → `:system`
  - `(contains? everyone x)` → `:everyone`
  - `(and (id-keyword? x) (nil? (namespace x)))` and name matches `#"(person|agent|run)\..+"` (act.clj:337-340) → `:person`, `:agent` or `:run`
  - anything else → nil.
- **`:holder`** must be `:holder-party`, which is `(some? (party-kind x))` (act.clj:362-365, 381; declaration.clj:365). So the holder is person, agent, run, `:system`, `:anyone` or `:anyone-signed-in`.
- **`:given-by`** must be `:author-party` (declaration.clj:368).
- `everyone` = `#{:anyone :anyone-signed-in}` (act.clj:332-335). `borrower?` = kind ∈ `#{:agent :run}` (act.clj:367-370).
- **What `:anyone` may hold:** in a give, `(and (= :anyone (:holder says)) (not= {:see true} (:allows says)))` → `:anyone-only-sees` (decision.clj:548). The same test applies on a change (decision.clj:591-592).
- **What `:anyone-signed-in` may hold:** `(not-every? #{:see :write} (keys (:allows says)))` → `:anyone-signed-in-only-sees-and-writes` (decision.clj:549, 594-595).
- **Matching a party to a holder:** `chain/held-by? holder party` (chain.clj:53-64):
  `(or (and (some? party) (= holder party)) (and (= :anyone holder) (or (nil? party) person?)) (and (= :anyone-signed-in holder) person?))`, with `person?` = `(= :person (act/party-kind party))`.
  - A signed-in person is any `:who` whose kind is `:person`. Nothing else is checked: a gate checks no sender.
  - nil party means "not signed in" and only arises outside standing, since `:who` is required.
  - An agent, a run or `:system` never matches through everyone.
- **`:system` as a holder:** yes.
  - `holder-party?` accepts it.
  - The first permission may be held by `:system`: `(contains? #{:person :system} (act/party-kind holder))` (first_act.clj:107).
  - The base's first permission must be: `(or (not= base lane) (= system holder))` (first_act.clj:108).
  - `give-fault` has no test against a `:system` holder. `may-pass?` treats `:system` as neither a borrower nor everyone.
- **Every place `:system` or `:base` is tested:**
  - act.clj:349 `(= :system x) :system`; act.clj:360 author-party set includes `:system`.
  - first_act.clj:20-24 `(def system :system)`; first_act.clj:26-28 `(def base :base)`.
  - first_act.clj:42 `(if (= base lane) :microbatch :streaming)`.
  - first_act.clj:107 holder kind ∈ `#{:person :system}`.
  - first_act.clj:108 `(or (not= base lane) (= system holder))`.
  - first_act.clj:109 `(or (= (:who act) holder) (= (:who act) system))`.
  - first_act.clj:151 lend at making: `(= system (:given-by v))`.
  - first_act.clj:177 `limits-not-the-systems?`: `(not= system (:who act))`.
  - first_act.clj:236 `for-a-person?`: `(= system (:who act))` and holder kind `:person`.
  - decision.clj:164 `system-writes-only-the-limits?`: `(= first-act/system (:who act))`.
  - decision.clj:678 `fact-fault` limits branch: `(when-not (= first-act/system (:who act)) :only-the-system-writes-limits)`.
  - None in chain.clj, declaration.clj or rows.clj. The held-by? docstring says "The system is no person" (chain.clj:58-59).

## 3. Acts that name no `:permission`

All in `standing`, decision.clj:308-315, tested in this order:

1. `(and (not lane-made?) (lane-is-the-other-gates? gate-depot act))` → `:lane-belongs-to-the-other-gate`.
2. **Making act:** `(and (not lane-made?) (first-act/making-act? gate-depot act))` → nil.
   - `making-act?` = `making-form?` and not `limits-not-the-systems?` (first_act.clj:182-213).
   - `making-form?` (first_act.clj:226-251) requires all of:
     - `(= gate-depot (depot-at-making lane))`
     - `(nil? (:permission act))`
     - every fact is a depot fact, a give (permission key with a value), or a setting in `settings-at-making`
     - exactly one depot fact, equal to `{:e lane :k :softland.store/depot :v starts-as}`
     - a `first-fact` (the first give with `(nil? (:under v))`) that passes `first-permission?`
     - `(<= (count others) 1)`
     - every setting passes `setting-at-making?`
     - if `for-a-person?`, every other give passes `lend-at-making?`; else every other give passes `opening-permission?`.
   - `first-permission?` (first_act.clj:97-114):
     - holder kind ∈ `#{:person :system}`
     - in the base, holder = `:system`
     - who = holder or who = `:system`
     - `(= owner-allows (:allows v))`
     - `(= [:default-group lane] (:covers v))`
     - `(= (:who act) (:given-by v))`
     - `:under` nil and `:lent-from` nil.
   - `opening-permission?` (first_act.clj:116-129):
     - who = the first permission's holder
     - holder `:anyone`
     - allows `{:see true}`
     - covers `[:default-group lane]`
     - given-by = who
     - `:under` = the first fact's `:e`
     - no `:lent-from`.
   - `lend-at-making?` (first_act.clj:136-153):
     - `borrower?` holder
     - allows non-empty and ⊆ `{:see true :write :all}`
     - covers `[:default-group lane]`
     - given-by `:system`
     - `:under` = first id and `:lent-from` = first id.
   - `setting-at-making?`: k ∈ `#{builds-on marked-keys limits}`, `(= lane (:e fact))`, `(some? (:v fact))` (first_act.clj:155-168).
3. `(and (not lane-made?) (making-act-but-for-its-limits? ...))` → `:only-the-system-writes-limits` (first_act.clj:215-224).
4. `(not lane-made?)` → `:lane-not-made`.
5. **Ends only its author's own:** `(ends-only-her-own? act rows)` → nil (decision.clj:144-153):
   `(every? (fn [fact] (and (end-fact? fact) (= (:who act) (:holder (record/held-permission (get rows (place-of act fact))))))) (:facts act))`.
   - The holder must be the named party: through-everyone does not count.
   - An ended or used row gives a nil holder, so the test is false.
   - The places are read only when every fact is an end (decision.clj:197-198).
6. **System's limits act:** `(system-writes-only-the-limits? act)` → nil (decision.clj:155-169):
   `(and (= first-act/system (:who act)) fact (empty? more) (= declaration/limits-key (:k fact)) (= (:lane act) (:e fact)) (some? (:v fact)))`. That is exactly one fact.
7. Otherwise `:no-permission`.

Both 5 and 6 still go through `places`.

## 4. Standing of an act that names a permission

`standing`, decision.clj:292-307, in this order. `row` is the row at `chain/place lane id`.

1. `(and (nil? row) (not lane-made?))` → `:lane-belongs-to-the-other-gate` or `:lane-not-made`.
2. `(nil? row)` → `:permission-never-given`.
3. `(record/ended? row)` → `:permission-ended`.
4. `(record/used? row)` → `:permission-used-up`.
5. `(nil? says)` → `:permission-never-given`. The row holds something that is not a permission value.
6. `holder-fault`: `(when-not (chain/held-by? (:holder says) (:who act)) :who-not-the-permissions-holder)` (decision.clj:137-142).
7. `(and (= :exact-act kind) (not= hex hex-of-the-act))` → `:act-not-the-one-permitted`.
8. `(when-not (chain/stands? lane id rows) :permission-above-ended)`.

Notes:
- Standing does not ask what the permission allows: a see-only holder is heard (decision.clj:236-238).
- Standing does not compare a default-group `:covers` with the act's lane.
- **Stands:** `stands?` = `(:whole? (climb lane id rows))` (chain.clj:98-101). `climb` (chain.clj:82-96) walks up through `:lent-from`:
  - a row with no held-permission ends the walk with no `:whole?`
  - `(nil? lender)` → `:whole? true`
  - `(<= max-lent-depth (count values))` with a lender → not whole.
  - Only "every row up the chain holds a permission value" is checked. The lenders' holders and covers are not checked.
- **Max depth:** `max-lent-depth` = 32 permissions in a chain, its own and the top one counted (chain.clj:41-47).
- **Effective allows:** `chain/allows-now values` = `(reduce meet (:allows (first values)) (map :allows (rest values)))` (chain.clj:113-118). `meet` (chain.clj:103-111):
  - `:see` if both have it; `:write :all` if both
  - `:give` = the intersection of the two sets, present only if non-empty
  - `:owner` if both.
  - So it is an intersection with each ancestor's own stated `:allows`.
  - `under` puts this in `:allows`, and `:depth (count values)` (decision.clj:123-133).
- **Each fact against the effective allows** (`fact-fault`, decision.clj:663-684): a plain-key fact, retracts included, needs `(:write (:allows acts-own))`, else `:permission-does-not-allow-writing`. Store keys follow sections 5-9.
- **"Falls with its lender"** is worked out at each decision, by `climb` and `above?`, and written nowhere (chain.clj:24-27).
  - An end writes only the ended id's own row with no value, `[:holder-permission key nil]` if it is default-group, and `[:owner id nil]` if it was an owner of the lane (decision.clj:943-953).
  - Lent permissions beneath keep their rows and their by-holder keys (rows.clj:514-516; decision.clj:773-774).
  - Lowering or raising a lender caps or uncaps those beneath it with nothing written (chain.clj:18-22).

## 5. Give: a value at a place whose row is nil

Path: `fact-fault` (decision.clj:668-670). First `(and (permission-fact? fact) (nil? acts-own))` → `:no-permission`. Then `(and (permission-fact? fact) (nil? row))` → `give-fault` (decision.clj:539-553), in this order:

1. `(not= (:who act) (:given-by says))` → `:permission-not-given-by-the-acts-who`
2. `(not= (:id acts-own) (:under says))` → `:permission-not-under-the-acts-own`. So `:under` is required and equals the act's permission.
3. `(and lent-from (not= lent-from (:id acts-own)))` → `:permission-not-lent-from-the-acts-own`
4. `(and (:lent-from (:says acts-own)) (nil? lent-from))` → `:made-under-a-lent-permission-is-lent`
5. `(and (act/borrower? (:holder says)) (nil? lent-from))` → `:an-agent-or-a-run-only-borrows`
6. `:anyone` and not exactly `{:see true}` → `:anyone-only-sees`
7. `:anyone-signed-in` and keys not ⊆ `#{:see :write}` → `:anyone-signed-in-only-sees-and-writes`
8. `(not (within-scope? says (:says acts-own)))` → `:permission-covers-more-than-the-acts-own`
9. `(not (may-pass? (:allows acts-own) (:allows says) (:holder says)))` → `:permission-gives-more-than-its-giver-may`
10. `(and lent-from (<= chain/max-lent-depth (:depth acts-own)))` → `:permission-lent-too-deep`

**`within-scope?`** (decision.clj:319-328): `(or (= inner-covers outer-covers) (and (= :default-group outer-kind) (= :exact-act inner-kind)))`.

**`may-pass? held rights to`** (decision.clj:360-373). `held` is the act's own allows-now; `may-give` = `(:give held #{})`. It requires `(seq rights)`, and `(or (not (contains? act/everyone to)) (contains? may-give :everyone))`, and for every right:
- `:see`/`:write`: `(and (get held right) (or (act/borrower? to) (contains? may-give right)))`
- `:give`: `(and (contains? may-give :give) (set/subset? value may-give))`
- `:owner`: `(and (:owner held) (contains? may-give :owner))`
- any other right: false.

**`:lent-from` by holder kind:**

| Holder | `:lent-from` | `:see`/`:write` need | Other conditions |
|---|---|---|---|
| person, `:system` | Optional when the act's own permission stands on its own; required (= the act's own id) when the act's own is lent | Held and in `:give` | — |
| agent, run | Required (= the act's own id) | Held only | — |
| `:anyone` | As person | Held and in `:give` | `:give` contains `:everyone`; allows exactly `{:see true}` |
| `:anyone-signed-in` | As person | Held and in `:give` | `:give` contains `:everyone`; allows ⊆ see/write |

- `:lent-from` is never forbidden. When present it must equal the act's own id.
- **Can a lent permission carry `:give` or `:owner`?** Yes. Nothing in `give-fault` forbids it; only `may-pass?` limits it. Only the making-act lend is limited to see/write (first_act.clj:131-134, 149).
- **Fresh UUID:**
  - The `:e` must be a UUID: `(uuid? (:e fact))`, else `:permission-fact-not-on-an-id` (declaration.clj:661-664).
  - A give needs the row at (lane, e, `:softland.store/permission`) to be nil. A row that exists but holds no permission (ended, used, or another hand's) → `:a-permission-id-takes-one-permission` (decision.clj:671-673).
  - The UUID's version is not checked. The making-act ids from `first-permission-id` and `first-anyone-id` are not enforced (first_act.clj:80-93).
- **The cap of 32** (`max-holder-permissions`, rows.clj:504-522):
  - It counts, per (lane, holder), the keys in that holder's by-holder run: every permission with `:covers` `[:default-group ...]` that was not ended. Lent ones and fallen ones count. `:anyone`, `:anyone-signed-in`, `:system`, agents and runs each have their own run.
  - `by-holder-moves` (decision.clj:736-747): `:in` = `(and is (nil? was) (kept-by-holder? is))`; `:out` = `(and (nil? is) was (kept-by-holder? was))`. Only holders with at least one `:in` are checked.
  - The check: `(< record/max-holder-permissions (+ (- before out) in))` → `:holder-would-hold-too-many-permissions` (decision.clj:781-788).
  - `before` is 0 for a making act. A count that is missing or nil reads as its limit (`(nth k 3)`), so the act is refused.
  - The count is read only to `32 + 1 + out` (decision.clj:749-755). Exact-act permissions and changes are not counted.
- **Exact-act permissions:**
  - Covers `[:exact-act hex]`, where `hex` is 64 lowercase hex characters (act.clj:382).
  - Who can grant one: anyone who passes `give-fault` while acting under a permission whose covers is any `[:default-group ...]`, or the same `[:exact-act hex]` (`within-scope?`).
  - To whom: any holder kind, under the rules above.
  - The hex is the digest of the act without `:act-id`, `:door-time` and `:permission`. Version, who, lane, based-on and facts are all in it (digest.clj:200-229; decision.clj:201-213).

## 6. Change in place: a value at a place whose row holds a permission

`change-fault`, decision.clj:578-609, in this order:

1. `[:holder :given-by :under :lent-from]` differ → `:a-change-keeps-holder-giver-and-lender`
2. `(not= (:covers target) (:covers says))` → `:changing-what-a-permission-covers-not-built`
3. `(= (:allows target) (:allows says))` → `:change-changes-nothing`
4. The `:anyone` cap → `:anyone-only-sees`
5. The `:anyone-signed-in` cap → `:anyone-signed-in-only-sees-and-writes`
6. `(and (takes-away? target fact) (not (may-end? act acts-own (:e fact) target rows)))` → `:may-not-lower-the-permission`
7. `added = (allows-added new old)`. If empty → nil. Otherwise, with `lender` = the target's `:lent-from`:
   - `(and lender (not= lender (:id acts-own)))` → `:permission-not-lent-from-the-acts-own`. The act must be under the target's direct lender.
   - `(and (nil? lender) (:lent-from (:says acts-own)))` → `:made-under-a-lent-permission-is-lent`
   - `(not (within-scope? target (:says acts-own)))` → `:permission-covers-more-than-the-acts-own`
   - `(not (may-pass? (:allows acts-own) added (:holder says)))` → `:permission-gives-more-than-its-giver-may`

Definitions:
- `takes-away?` = `(not (allows-within? (:allows target) (:allows new)))` (decision.clj:417-421).
- `allows-within?`: `:give` must be a subset; any other right must be present in the outer set (decision.clj:330-337).
- `allows-added`: for `:give`, the set difference; for other rights, those not present before (decision.clj:339-348).

Scope:
- Only `:allows` may change.
- Removing rights needs what an end needs (section 7).
- A change that both adds and removes needs both.
- The holder herself may lower her own permission. To raise it, she is held to the same rules as anyone.
- A change keeps the by-holder key and writes it again with the new stamp (decision.clj:950). It may move the permission into or out of the owners set (decision.clj:952-953).

## 7. End: a permission fact with no value

`end-fault`, decision.clj:634-642, in this order:

1. `(nil? row)` → `:no-permission-to-end`
2. `ended?` → `:permission-already-ended`
3. `used?` → `:permission-already-used`
4. `(nil? target)` → `:no-permission-to-end`
5. `may-end?` → nil
6. otherwise `:may-not-end-the-permission`

`may-end?` = `(or (ends-with-no-chain? ...) (true? (lender-above ...)))` (decision.clj:412-415). The four who may end:
- **(a) Holder:** `(= who (:holder target))`, whatever her act names, or no permission named (decision.clj:392).
- **(b) Giver:** `(and acts-own (= who (:given-by target)) (= (:id acts-own) (:under target)) (may-pass? (:allows acts-own) (:allows target) (:holder target)))` (decision.clj:393-396). This uses the target's stated `:allows`, not its allows-now.
- **(c) Owner:** `owner-over?` = `(and acts-own (:owner (:allows acts-own)) (within-scope? target (:says acts-own)))` (decision.clj:375-381).
- **(d) Lender above:** `lender-above` requires `(= (:who act) (:holder (:says acts-own)))` (named holder, not through everyone), then `chain/above? lane (:id acts-own) target-id rows` (decision.clj:407-410).
  - `above?` walks `:lent-from` up from the target. It is false at a row that holds no permission, or after 32 steps (chain.clj:126-137).
  - So it is false when an ended row lies between the target and the act's own permission (decision.clj:404-406).

What happens to permissions lent from an ended one: nothing is written to them. Each falls at its next decision (section 4).

**Keep at least one owner** (`whole-fault`, decision.clj:699-714):
- `owners-moved` (decision.clj:446-457): for each permission fact, `was?` = `owner-of-the-lane?` of the row before, `is?` = `owner-of-the-lane?` of `(:v fact)`. `out` = was and not is; `in` = is and not was.
- Refusal: `(and (seq out) (empty? in) (<= (long (or (get rows owners-key) 0)) (count out)))` → `:lane-would-have-no-owner`.
- The count is asked only in that case (decision.clj:498-499). If the act makes any owner, no count is checked.
- **What counts as an owner** — `owner-of-the-lane? lane says` (decision.clj:425-430): `(and says (:owner (:allows says)) (not (contains? act/everyone (:holder says))) (nil? (:lent-from says)) (= [:default-group lane] (:covers says)))`.
  - A `:system`-held owner permission counts.
  - A lent owner permission does not count.
  - `:anyone` and `:anyone-signed-in` are excluded, and cannot hold owner anyway (section 2).
  - An agent or run cannot hold a permission that stands on its own (`:an-agent-or-a-run-only-borrows`), so in practice only persons and `:system` count.
  - Exact-act owners do not count.
  - The gate's set `:owners` is kept by `[:owner id true|nil]` (decision.clj:952-953), the making act included.

## 8. Owner

- **Owner permission:** `:owner` in `:allows`. `permission-value` requires `(or (not (:owner allows)) (= owner-allows allows))` (declaration.clj:399-401). `owner-allows` = `{:see true :write :all :give #{:see :write :give :owner :everyone} :owner true}` (declaration.clj:381-386). Otherwise the declaration refuses with `:permission-fact-not-a-permission`.
- **Effective owner** for `owner-over?`: allows-now has `:owner`, which needs every permission up the chain to have it (chain.clj:111).
- **What only an owner may do:**
  - write builds-on, marked-keys and who-may-read-acts: `(owner-over? acts-own {:covers [:default-group (:lane act)]})`, else `:only-an-owner-writes-a-setting` (decision.clj:680-682)
  - end or lower any permission within its scope without being its holder, giver or lender (decision.clj:397)
  - give `:owner`: `(and (:owner held) (contains? may-give :owner))` (decision.clj:371).
- **Who can be given an owner permission:**
  - Person or `:system`: yes, standing on its own (counts as owner of the lane) or lent.
  - Agent or run: yes, but always lent. It never counts toward the keep-an-owner rule, yet `owner-over?` gives it owner powers while its chain all has `:owner`.
  - `:anyone` or `:anyone-signed-in`: no.
- **Can it be lent?** Yes. Nothing forbids `:owner` on a lent permission.
- **One owner against another:** one owner can end or lower another owner, the lane's first included, and including its own lender (`owner-over?` has no exception). Only `:lane-would-have-no-owner` stops it.
- **Lowering an owner** must drop `:owner`: a value with `:owner` and less than everything fails `permission-value`.

## 9. Setting facts

`setting-keys` = depot, who-may-read-acts, builds-on, marked-keys, limits (declaration.clj:252-296). `second-write-settings` = all of these but depot (declaration.clj:298-301).

**Rules for every setting:**
- In every act, the making act included, `setting-fault`: `(not= (:e fact) (:lane act))` → `:setting-not-on-the-lane` (decision.clj:515-519).
- In a made lane, a retract → `:store-key-retract-not-built` (decision.clj:674).

| Setting | In a making act | In a made lane |
|---|---|---|
| `:softland.store/depot` | Exactly one, `{:e lane :v (depot-at-making lane)}`, else the act is no making act → `:lane-not-made` | Another depot word → `:changing-a-depot-not-decided` (decision.clj:675); same word → `:store-key-takes-one-write` (decision.clj:676) |
| `:softland.store/builds-on`, `:softland.store/marked-keys` | Allowed if `:e` = lane and a value is given; else no making act → `:lane-not-made` | Owner only, else `:only-an-owner-writes-a-setting` (decision.clj:680-682) |
| `:softland.store/who-may-read-acts` | Not in `settings-at-making`, so the act is no making act → `:lane-not-made` | Owner only, as above |
| `:softland.store/limits` | Only when `:who` = `:system`; otherwise `making-act-but-for-its-limits?` → `:only-the-system-writes-limits` (first_act.clj:170-178, 215-224) | `(when-not (= first-act/system (:who act)) :only-the-system-writes-limits)` (decision.clj:677-679) |

More on limits in a made lane:
- No permission is needed when the act is the system's single limits fact on the lane (section 3).
- Otherwise the system needs a standing permission. The limits branch checks neither its `:write` nor `:owner`. An owner who is not the system is refused.
- An act is held to the limits that stood before it. A making act is held to the limits it writes (`limits-at-making`, first_act.clj:253-263; walk.clj:162-168).

Refusals from the declaration:
- `:depot-fact-not-a-depot-word`
- `:who-may-read-acts-fact-not-members-or-everyone`
- `:builds-on-fact-not-a-list-of-lanes`, `:builds-on-too-many-lanes(-for-the-store)`
- `:marked-keys-fact-not-a-set-of-keys`, `:too-many-marked-keys(-for-the-store)`, `:marked-key-in-the-stores-namespace`
- `:limits-fact-not-limits`, `:limit-over-the-ceiling`, `:limit-below-the-floor`
- `:store-key-not-known`

(declaration.clj:429-446)

## 10. Using an exact-act yes

- **Digest:** `hex-for-its-permission` computes `digest/hex-of-the-act thing` only when the act's permission row says `(= :exact-act (first (:covers ...)))` (decision.clj:211-213).
- **Match:** in standing, `(and (= :exact-act kind) (not= hex hex-of-the-act))` → `:act-not-the-one-permitted` (decision.clj:303-305). This comes after the holder check and before the chain check. The act may be sent under any act-id (decision.clj:271-274).
- **Consumption:** `use-of-its-permission` (decision.clj:915-921) writes `[:fact k (record/use-row ...)]` at the permission's place, when the act was accepted under an exact-act permission and no fact of the act ends that same place.
  - If the act changes its own permission, the change row is written, then the use row, which stays.
  - A refused act writes no use.
- **After a use:**
  - standing → `:permission-used-up`
  - an end → `:permission-already-used`
  - a give or change at that id → `:a-permission-id-takes-one-permission`
  - anything lent from it falls, since `climb` finds no value.
- Exact-act permissions are not counted in the 32 cap and are not in the by-holder order (`kept-by-holder?` = default-group only, decision.clj:432-436).

## 11. Acts with several permission facts

**Order of checks in the walk** (walk.clj:32-46, 143-199): stray → existing answer → declaration at the ceiling → digest and weight → `standing` → lane limits (`held-to`) → `places` → `not-kept-whole` → marks → stamp → writes.

**`places` = `fault-before-the-bound`, then `holders-fault`** (decision.clj:716-726, 800-802):
1. `replaced-fact-fault` over all facts (`:replaced-fact-not-current`)
2. `setting-fault` over all facts
3. unless it is the making act: `fact-fault` over the facts in act order, the first fault wins
4. `whole-fault`
5. `holders-fault`

**"Checked against what its author held just before the act":**
- `rows` holds only rows read before any write; the walk writes only in `finish`.
- `acts-own` = `(under act rows)` is computed once from those rows (decision.clj:724) and used for every fact.
- No fact is checked against what an earlier fact of the same act writes (decision.clj:31-35).

**Whole-act conditions:**
- **No permission named twice:** the declaration rule `:place-named-once`, `(apply distinct? (map (juxt :e :k) (:facts act)))` → `:place-named-twice` (declaration.clj:425-427, 444, 700-701). It holds for every (e,k), not only permissions.
- **No give lent from a permission the act ends:**
  `(some (fn [fact] (and (permission-fact? fact) (some? (:v fact)) (nil? (get rows (place-of act fact))) (contains? ended-here (:lent-from (:v fact))))) facts)` → `:permission-lent-from-one-the-act-ends` (decision.clj:703-709).
  - It applies only to gives (place row nil). A change to a permission lent from one ended in the same act is not tested by it.
- **An owner remains:** section 7.
- **`:replaces-own-fact`:** declaration.clj:445, 703-705.

## 12. Refusal words about standing, permissions and settings

**Standing** (decision.clj:286-315):
- `:lane-belongs-to-the-other-gate`: lane not made, and its id starts on the other depot.
- `:lane-not-made`: lane not made and the act is no making act.
- `:only-the-system-writes-limits`: lane not made, the act would be a making act but holds limits and `:who` ≠ `:system`. Also in a made lane, a limits fact with `:who` ≠ `:system` (decision.clj:677-679).
- `:no-permission`: made lane, no permission named, the act neither ends only its author's own nor is the system's limits act. Also `fact-fault` at decision.clj:669, a permission fact with no `acts-own`.
- `:permission-never-given`: row nil in a made lane, or the row's value is not a permission.
- `:permission-ended`: `ended?` row.
- `:permission-used-up`: `used?` row.
- `:who-not-the-permissions-holder`: `(not (held-by? holder who))`.
- `:act-not-the-one-permitted`: exact-act hex ≠ the act's hex.
- `:permission-above-ended`: `(not (chain/stands? ...))`, which includes a chain over 32.

**Places** (decision.clj):
- `:replaced-fact-not-current`: `:replaces` names a fact that is not the current writer of the place.
- `:setting-not-on-the-lane`: setting `:e` ≠ lane.
- End: `:no-permission-to-end`, `:permission-already-ended`, `:permission-already-used`, `:may-not-end-the-permission` (section 7).
- Give: `:permission-not-given-by-the-acts-who`, `:permission-not-under-the-acts-own`, `:permission-not-lent-from-the-acts-own`, `:made-under-a-lent-permission-is-lent`, `:an-agent-or-a-run-only-borrows`, `:anyone-only-sees`, `:anyone-signed-in-only-sees-and-writes`, `:permission-covers-more-than-the-acts-own`, `:permission-gives-more-than-its-giver-may`, `:permission-lent-too-deep` (section 5).
- Change: `:a-change-keeps-holder-giver-and-lender`, `:changing-what-a-permission-covers-not-built`, `:change-changes-nothing`, `:may-not-lower-the-permission`, plus the give words reused (section 6).
- `:a-permission-id-takes-one-permission`: a value at an id whose row is ended, used, or not a permission.
- `:store-key-retract-not-built`: a retract under a store key that is not a permission.
- `:changing-a-depot-not-decided`: a depot fact with the other depot word, in a made lane.
- `:store-key-takes-one-write`: a depot fact with its own depot word, in a made lane.
- `:only-an-owner-writes-a-setting`: builds-on, marked-keys or who-may-read-acts without `owner-over?` the lane's default group.
- `:permission-does-not-allow-writing`: a plain-key fact without `:write` in allows-now.
- `:permission-lent-from-one-the-act-ends`, `:lane-would-have-no-owner`: section 11 and section 7.
- `:holder-would-hold-too-many-permissions`: the run of keys would exceed 32.
- `:too-heavy-to-keep`: weight over 32 MiB or not a long (decision.clj:1123-1125).

**Declaration** (declaration.clj:429-446, 661-672):
- `:permission-fact-not-on-an-id`: `:e` is not a UUID.
- `:permission-fact-not-a-permission`: `permission-value` is nil. That covers a bad shape, empty allows, `:owner` without full `owner-allows`, a bad holder or given-by kind, and covers that are neither default-group nor exact-act.
- `:place-named-twice`.
- The setting words in section 9.

**Act form:** `:who-not-a-party` (act.clj:86), `:permission-not-an-id` (act.clj:88).

## 13. Notes in these files on what is not decided or built, on limits, and on traps (verbatim)

- **"Not decided" and "kept for now":** no comment says either. The only "not decided" is the keyword `:changing-a-depot-not-decided` (decision.clj:675).
- chain.clj:24-27: "The end of what is beneath is read at each decision, up the chain, and written nowhere. To write an end on each permission beneath needs a table of who lent to whom, and one end then writes a row for each holder beneath, with no bound, in one decision of the lane's one line."
- chain.clj:29-32: "A limit. A row with no value does not say what the permission that it ended was lent from. So above an end the chain cannot be read: a permission that fell with the one above it is known to have fallen, and not who stands further up."
- chain.clj:41-46: "How many permissions a chain holds at most, the lowest and the one that stands on its own among them. A gate refuses the give that would make a chain longer, so a walk up a chain reads this many rows at most; and a walk stops there whatever the rows say, so rows that came to the table by another hand cannot make it go round."
- decision.clj:404-406: "False for a permission that fell with an end above it, when the act's own is above that end: a row with no value does not say what it was lent from"
- decision.clj:573-577: "Not built: a change of what a permission covers. What is lent from it would have to be capped by what it covers at each moment, and its key by holder put in or taken out. A change that changes nothing is refused: it would write a row, and name a new writer of it, for one who was held to nothing."
- decision.clj:626-628: "A permission that fell with one above it is ended by the same four, as far as the rows say who they are (`lender-above`)."
- decision.clj:654-656: "A retract under a store key other than a permission's is not built."
- decision.clj:696-698: "`rows` holds the count of the owners only when the act takes one away and makes none (`places-wanted`); a count that is not there, or that a reader gave as nil, reads as none."
- decision.clj:773-780: "A permission that fell with one above it was not ended, and counts. A count that was not read, or that a reader gave as nil, reads as its limit, so the act is refused. What must hold: each permission over the lane's default group that was not ended has its key in the order by holder, which `permission-writes` puts there at its give and takes out at its end."
- decision.clj:158-161: "A gate checks the act's `:who` and no sender, so who may send an act in the system's name is the runtime's part, as of every act."
- decision.clj:263-269: "Whether the lane is the other gate's counts only when the record holds nothing of the lane, and no table of the other gate is read for it. … The word cannot follow the other gate's record: it would follow an order across two depots, which no second run gives again."
- decision.clj:276-279: "The who is what the sending program said: a gate checks no sender. A run is a who like any other: a give for one run is a give whose holder is the run, and so its acts are held to that give, its end among them."
- decision.clj:1062-1065: "Relied on and not checked: that no act which the declaration takes has more around its values than the act of the arithmetic above. The pure proof builds that act, with a value in each fact and with none, and holds its weight to the number."
- decision.clj:1100-1104: "Whoever holds a permission through everyone has that standing only for an act that is taken. A gate checks no sender, so on a lane that is open to everyone any program holds everyone's permission: were a refused act of such a sender kept at the larger bound, anybody could make the task write and hold the bytes of a large thing twice."
- first_act.clj:5-8: "A gate checks no sender. So any program that can send can name `system`, and can make any lane that is not made. What a gate can tell is what a party is, since a party's id says it"
- first_act.clj:37-40: "Not built: a maker who chooses the other depot as she makes her lane. That is the step of changing a made lane's depot, a handing over of the lane from one gate to the other, and no gate takes either"
- first_act.clj:83-84: "No gate holds a making act to it: an id is its giver's."
- first_act.clj:202-207: "The system holds no permission in a lane that it made for another. It writes that lane's limits all the same, … and limits at the floor let in no fact under a plain key that has a value … So the system can stop the writing in a lane, and let it go on again."
- rows.clj:504-521, `max-holder-permissions` 32: "A permission that fell with one above it was not ended: it keeps its key, and counts, until its holder or an owner of the lane ends it, since a read examines its key too. Why 32: a read of an asker's rights reads up to four runs in one turn of the task that it does not give back, and each key it examines can cost a row for each permission of its chain, its own among them, up to `softland.store.gate.chain/max-lent-depth`."
- declaration.clj:26: "A grammar check is not built."
- declaration.clj:55-59: "Not counted: the rows of the facts by value hold who and permission once more for each fact under a marked key … Nor the use of a permission for one exact act, the one row more that an accept under it writes"
- declaration.clj:99-101: "No read is yet bounded in bytes: a read of a lane raised to 1 MiB can give sixteen times what the largest read at the defaults gives."
- declaration.clj:391-393: "A lane always has an owner, and an owner that could not see, write or give owning on would hold a lane that nobody can hand over."
- act.clj:555-557: "Limits. It reads no clock. Of the permission that the act names it examines that it is an id, and nothing of what that id holds."
- digest.clj:269-271 (outside the six files): "What it cannot hold: a giver who makes the text by another hand gives a permission that names an act which no gate takes, and the gate cannot tell, since the act is named by the digest alone."
