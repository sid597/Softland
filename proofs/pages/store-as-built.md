# The store as built: its rules and decisions that bear on the machinery

A gatherer's page of 10 December 2026 for a reader who has not read the store.
It sets down what the store's documents say, where, and whose they say it is.
It judges no rule and proposes nothing. "Code read" marks where the page read
code to settle what a document leaves unclear. To keep the page short, each
entry's "Standing" closes its "Whose" line.

Short names: README = `src-store/README.md` ("Decisions of ..." by date and
entry). MODEL = `src-store/MODEL.md`. SR = `src-store/softland/store/README.md`.
GSR = `proofs/pages/gate-standing-rules.md` (by section). Ids in ‹ › are as the
document gives them, not checked. Quotations are as the document has them.

"Whose" is tagged: **[Q]** Sid, quoted; **[N]** given as Sid's decision, no
quote; **[S]** a session's default; **[H]** a call he handed to a session;
**[-]** not said.

## Glossary

- **act**: one or more facts that one maker sends into one lane, taken or refused whole. Sid's word.
- **act-id**: `[lane uuid]`, made by the door on request. A session's name; Sid asked why not "act-uuid".
- **fact**: entity, key, value, and optionally the fact it replaces; no value is a retract. **place**: one entity and one key.
- **lane**: what one gate puts in order. "Layer" stays Sid's word for a group of acts of any size; the store gives it no meaning.
- **depot**: where a lane's acts arrive, `:streaming` or `:microbatch`; one gate for each. Sid's word. **door**: the client that puts an act on a depot and reads its answer back.
- **stamp**: an act's number in its lane's order, no gaps, refusals included. **base**: `:base`, the lane everyone subscribes to. **system**: `:system`, "software that acts for the architects of the medium".
- **party**: a who that acts: `:person.<id>`, `:agent.<id>`, `:run.<id>`, `:system`. **everyone**: `:anyone`, `:anyone-signed-in`, holders only. **run**: a party, one sitting of a program.
- **permission**: a give, a fact on its own UUID under `:softland.store/permission`: `:holder`, `:allows`, `:covers`, `:given-by`, optionally `:under`, `:lent-from`.
- **allows**: some of `:see`, `:write`, `:give #{...}`, `:owner`. **covers**: `[:default-group lane]` (the lane's whole set of acts) or `[:exact-act digest]` (one act, "a yes").
- **lend**: a permission with `:lent-from`; capped at each moment by its lenders, falls when one ends. **end**: a permission fact with no value. **owner**: a holder whose permission allows `:owner`, which needs every right.
- **setting**: a fact on the lane's entity that the gate or read reads: depot, who-may-read-acts, builds-on, marked-keys, limits. **limits**: the numbers one act of a lane is held to (store default, floor, ceiling).
- **stack**: the lanes one read looks through, nearest first. **mark**: a key a lane indexes by value. **line**: a lane's row for each decision, by stamp.

## 1. Who can send an act

- **Rule.** `:who` must be a party; the id carries the kind (`:person.<id>`, `:agent.<id>`, `:run.<id>`); everyone holds and never acts.
  Where: README 26-28 Nov, entry 2; GSR 2.
  Whose: [Q] "1a" (item 22). **Standing:** decided.
- **Rule.** A gate checks no sender: for the store `:who` is what the sending program said; any program that can send can name `:system`.
  Where: SR "What the gate does not check", first entry; MODEL "What cannot be got back"; GSR 13.
  Whose: [N] "what Sid's go of 19 November 2026 to a session's answer chose" (his words are in `src/proposal/first-act-2026-11-18/PROGRESS.md`). **Standing:** decided; no "Decisions of" entry holds it.
- **Rule.** Only programs on machines Sid runs may reach Rama's ports; each is trusted with the whole store in any person's name. A setting of the network, not code.
  Where: README 11-12 Oct, entry 4.
  Whose: [Q] "A", "yes"; "this is a solved problem correct you can say the same for google.com ... even if someone hits to the server ip we can reject because of no permisisons or other techinques nginx etc." **Standing:** decided; set when a cluster first runs real data.
- **Rule.** The runtime's seam refuses a caller's act whose `:who` is not hers or `:run.<her session>`; only its own code sends as the system.
  Where: README 2 Dec, entry 2; SR (`act-fault`, `send-as-system`).
  Whose: [S] "What comes with it, a session's". **Standing:** as built; a run is a name, not a wall, is listed open.
- **Rule.** A run is the who of its own acts; an act carries no `:session`; a run's id is a session's id in Auth. An agent or run only borrows: its permission is always lent.
  Where: README 2 Dec, entry 2; 26-28 Nov, entry 4.
  Whose: [Q] "1. the who" (‹cb89b70c›); "5. yeah" (‹e14a5bd4›). **Standing:** decided.
- **Rule.** Only an agent Sid made himself may say `:make-lane` to the runtime; ten lanes a sign-in in sixty seconds, a default in code.
  Where: README 2 Dec, entry 4.
  Whose: [S] the guard and numbers; he met the guard with "very cool yesss" (‹026d88d8›). **Standing:** as built.
- **Rule.** A signed-in user has a personal lane and a permission in it without asking.
  Where: README 8 Oct, entry 2.
  Whose: [Q] "the user already is logged in as a user so they automatically have their personal layer and permissions" (‹f3f530b8›); the form, the system makes it at first sign-in, is [S] ("2. ok", ‹751c2af7›). **Standing:** decided.

## 2. The names the code itself knows

- **Rule.** `:system`: a party kind; may hold a permission; may be the first holder of any lane (the base's must be); is the `:who` of a making act or the holder; alone writes a lane's limits, with no permission needed; never matches through everyone.
  Where: GSR 2 (every place it is tested).
  Whose: [Q] "system", for the top of the base's chain (‹f3f530b8›); the other uses are the code's [-]. **Standing:** decided for the base; others as built.
- **Rule.** `:base`: starts on the microbatch depot; its first permission must be `:system`'s. The runtime's making act opens it to `:anyone` for `:see` (code read: `making-act`, `src-runtime/softland/runtime/sign_in.clj`).
  Where: GSR 2 (first_act.clj:26-28, 42, 108); README 7 Oct, entry 4.
  Whose: [Q] "Base:: Microbatch I think ..." (‹32f65085›). **Standing:** decided.
- **Rule.** Six store keys in the namespace `softland.store`: `/depot`, `/permission`, `/who-may-read-acts`, `/builds-on`, `/marked-keys`, `/limits`. A gate refuses an unknown key of that namespace. A tool's bare `:permission` is an ordinary key.
  Where: README 9 Oct, entry 4; MODEL "What the gate judges".
  Whose: [Q] "4B and all else A" (‹15af6243›); unknown key refused: "yes" (‹1a5ec25a›). **Standing:** decided. `/who-may-see` is gone (26-28 Nov, entry 7); `/lock-request` left 12 Oct.
## 3. Lanes and groups

- **Rule.** A lane is what one gate puts in order; where older entries say layer, read lane.
  Where: README 25 Nov.
  Whose: [Q] "yes lane is the name", "yes put in readme" (‹d5172c3f›); first sentence trimmed by "5.yse" (‹e17932a7›). **Standing:** decided.
- **Rule.** A lane comes to exist by its first act: it names no permission, writes its depot fact and first owner permission (and may write builds-on and marked keys; limits only if `:who` is `:system`). The system makes a person's own lane and any lane she or her agent asks for.
  Where: GSR 3; README 8 Oct, entry 2; 9 Oct, entry 3; 2 Dec, entries 4, 5.
  Whose: [S] the form ("The builder's part, not his"); [Q] "my preference is a uh, system can have uh, many layers" (‹6d5e8c3c›). **Standing:** decided.
- **Rule.** A lane starts on a depot by its id: the base microbatch, others streaming; a lane's speed is to be changeable later; changing it is not built (`:changing-a-depot-not-decided`).
  Where: README 7 Oct, entry 4; 28 Nov, entry 3.
  Whose: [Q] "members choose yes, default is streaming yes" (‹27882354›); "4c yes should be controllable" (‹b8e1bdaf›); the pure function of the id is [S]. **Standing:** decided; the change open.
- **Rule.** The base is "the code that we are writing"; its acts are one line placed by lane key; its rows are a copy on every task, one task decides.
  Where: README 13 Oct, "What the base is", entries 3, 4.
  Whose: [Q] "The base there means like the code that we are writing" (‹4123e23c›); "ok B it is" (‹f5283354›). **Standing:** decided; whether the layer many people write into is separate from the base: not decided.
- **Rule.** A layer is not the smallest thing a permission covers: "a term or concept that i use to define arbitrary boundary over any set of context a human can define as much as they want". Smaller than a lane is not built.
  Where: README 20-21 Nov, entry 4; MODEL "Not decided".
  Whose: [Q] (‹45c7127b›). **Standing:** decided for one act; groups smaller than a lane open.
- **Rule.** "Group" in the store is only `:default-group`, the cover of a lane's whole set of acts. Sid's "world group" ("the open group that every group if make open their data publishes to") and whether it is the base is open (K14).
  Where: README 9 Oct, entry 3; 20-21 Nov, entry 5.
  Whose: [S] `:default-group`; [Q] the world-group line (2 Oct). **Standing:** open.
- **Rule.** An agent of his may make lanes as drafts; a draft is never taken over; work enters his lane by an act that refers to the draft's act.
  Where: README 2 Dec, entry 4.
  Whose: [Q] "Q3: yes it can make the lanes and its like a proposal from the agent to me" (‹23c5e100›); "3. yes to all three" (‹cb89b70c›). **Standing:** decided; taking over later.

## 4. Permissions

- **Rule.** A permission is a give on a UUID of its own; an act names the give it acts under; omitted on a making act and an act that only ends its author's own.
  Where: README 26-28 Nov, entry 1; GSR 3, 4.
  Whose: [Q] "5. yeah" (‹e14a5bd4›, item 5). **Standing:** decided; replaces the 6 Oct structured permission `[who layer granted-in]` (entry 8, [N]).
- **Rule.** Values: `:see true`, `:write :all`, `:give #{...}`, `:owner true` (needs all rights). Passing to a person needs the right inside `:give`; `:anyone` holds only `{:see true}`; `:anyone-signed-in` only see and write.
  Where: README 26-28 Nov, entries 3, 7; GSR 2, 5, 8.
  Whose: [Q] "yeah we on the same page for all 7" (‹4fede476›); "yes tighten anyone signed in and land readme" (item 27). No quote of its own for the `:anyone` cap. **Standing:** decided.
- **Rule.** A holder can hold more than one permission in a lane; over the default group 32 at most, not ended; for exact acts any number.
  Where: README 20-21 Nov, entry 6; 7 Dec, entry 1.
  Whose: [Q] "I think yes it can have more than one permission because bio-agent is not a single thing ..." (‹95754ddf›); the 32 is [S], "no decision of Sid's". **Standing:** decided; 32 a floor a session chose.
- **Rule.** Changing in place: a new `:allows` at an existing UUID; holder, giver, `:under`, `:lent-from` and `:covers` stay; rights added need what a give needs, taken need what an end needs.
  Where: README 26-28 Nov, entry 5; GSR 6.
  Whose: [S] "A session's derivation". **Standing:** as built; changing covers `:changing-what-a-permission-covers-not-built`.
- **Rule.** Ending: by its holder (a see-only holder too), its giver while her `:under` stands, a holder of a permission it is lent from, or an owner. An id takes one permission for good; giving again is a new permission on a new UUID.
  Where: README 26-28 Nov, entries 1, 5; GSR 7.
  Whose: [Q] "2 yes," (‹b09854a6›, item 18); "1. agree" (demoted givers). **Standing:** decided; 20-21 Nov, entries 1 ("2A") and 2 ("yess") are earlier and replaced for id reuse.
- **Rule.** A lane keeps at least one standing owner (`:lane-would-have-no-owner`); a lane can be handed over in one act; one owner may end another, the first included.
  Where: README 26-28 Nov, entry 6; GSR 7, 8.
  Whose: [Q] "4. both yes" (‹e17932a7›); "4. your recommendation" (item 21); the one-owner-ends-another point [N] "flagged and kept on 28 November, item 27". **Standing:** decided; replaces "a lane's first permission never ends".
- **Rule.** Several permission changes in one act pass or fail as one, each checked against what the author held just before the act.
  Where: README 26-28 Nov, entry 6; GSR 11.
  Whose: [Q] "7. i was reading the part before this so when i got to this i thought it should ablso be idempotent that is passed and failed as one  so yes i think so too." (‹5e1eac98›). **Standing:** decided.
- **Rule.** A yes for one exact act is held to the act's digest and used up only by an accepted act.
  Where: GSR 10; MODEL step 13.
  Whose: [S] the forms; he said the choice between two forms of a yes is "the product's question" (‹4eaf571e›). **Standing:** as built.
- **Rule.** How much one yes covers is a spectrum, from one act up to a layer, for one act, one run or until ended.
  Where: README 20-21 Nov, entry 5.
  Whose: [Q] "permissions is also like someone is asking for read write access and that has the spectrum of everytime to always allow and that can be per run of some task/query/agent" (‹45c7127b›). **Standing:** decided as direction; forms are a session's.

## 5. Lending

- **Rule.** Whoever holds `:see` or `:write` may lend it to an agent or run without `:give`.
  Where: README 26-28 Nov, entry 3.
  Whose: [Q] "1. agree with your 2 split" (item 19). **Standing:** decided.
- **Rule.** A give to an agent or run is always lent; it allows no more than every permission above it allows now (intersection, chain 32 deep at most). A person's give stands on its own unless lent.
  Where: README 26-28 Nov, entry 4; GSR 4, 5.
  Whose: [Q] "5. yeah" (‹e14a5bd4›); the 32 is [S]. **Standing:** decided; chain depth listed open in MODEL.
- **Rule.** When a lender's permission ends, nothing is written to those beneath: each falls at its next decision. They keep their rows and by-holder keys and count toward the 32 until their holder or an owner ends them.
  Where: README 26-28 Nov, entry 4; 7 Dec, entry 1; GSR 4, 7.
  Whose: [Q] carbon's words that he ticked ("2A"): "You (or any ancestor in the grant chain) write a revoke act for bio-agent -> gate invalidates BOTH bio-agent AND lit-bot beneath it." (‹93a88844›); how it is worked is [S]. **Standing:** decided; above an end the chain cannot be read (chain.clj:29-32).
- **Rule.** The system's making act may lend `:see`/`:write` to the agent or run that asked, and carry the lane's builds-on and marked keys. Nothing at the store ties that agent to the person; the runtime does.
  Where: README 2 Dec, entry 5 and "Not built, and open"; GSR 3.
  Whose: [Q] "3. yes to all three" (‹cb89b70c›); on settings lent "at max": "The agents can at max lend the settings that it was given over the builds on it has ..." (‹23c5e100›). **Standing:** decided; lending settings on is not built.
- **Rule.** `run end` closes the run's session in Auth and writes nothing in the store; what was lent to the run stands until a lender ends it.
  Where: README 2 Dec, "Not built, and open".
  Whose: [-]; the review asks for his word (B8). **Standing:** open.

## 6. Owners and maintainers

"Maintainer" is in none of the three documents.

- **Rule.** Owner is a permission with `:owner`; owner is different from maker; an owner may end or lower any permission in its scope.
  Where: README 26-28 Nov, entry 6; GSR 8.
  Whose: [Q] "6. yes owner is different from maker both can be same but also one is subset of another." (‹5e1eac98›). **Standing:** decided.
- **Rule.** Any owner writes a lane's builds-on, marked-keys and who-may-read-acts (`:only-an-owner-writes-a-setting`).
  Where: README 26-28 Nov, entry 6 and its 7 Dec line; GSR 8, 9.
  Whose: [Q] "any owner and owner is who has all the permissions access" (7 Dec, from a brief; no id). **Standing:** decided; replaces 20-21 Nov, entry 3 (only the root holder, "2A"). SR still says only the first holder writes settings.
- **Rule.** Only the system writes a lane's limits; the owner is refused (`:only-the-system-writes-limits`).
  Where: README 8 Dec, "only the system writes a lane's limits"; GSR 9.
  Whose: [Q] "Yes I agree and this seems right to me.", "yes to all" (from the brief; no ids). **Standing:** decided; who asks, who answers: not decided.
- **Rule.** A lane's first permission is its first owner; the base is owned "initially" by `:system`. The runtime's setup gives the first person see, write and give in the base, no owner (code read: `setup!`, `sign_in.clj:437-449`).
  Where: README 26-28 Nov, entry 7; GSR 3.
  Whose: [Q] on who changes the base: "at that layer things are only going to change by either me making the changes or a few set of people or agents making the changes to the core of uh, system." (‹4123e23c›); the setup's allows [-]. **Standing:** his line decided; how it is enforced beyond permissions not said.
## 7. The first start

- **Rule.** The store's module writes nothing by itself: it has the two depots and no other, and no topology appends to a depot. On a conductor's cluster `serve` does not make the base but says to run `setup` once; on the in-process cluster `serve` runs it.
  Where: README 13 Oct, entry 5; SR "Decisions this module stands on"; code read: `src-runtime/softland/runtime/main.clj:40-50`.
  Whose: [Q] "no i will remove them this is weak logic imo" (‹6f6300a5›) for two depots; the `setup` rule is [S]. **Standing:** decided / as built.
- **Rule.** `setup` sends, as `:system`: the base's making act (depot `:microbatch`, first owner permission held by `:system`, an `:anyone` `{:see true}` permission), then a give under the system's permission to the first person. Each step holds if done twice.
  Where: code read: `setup!`, `making-act`, `sign_in.clj`; MODEL says only that the system makes the base.
  Whose: [-]. **Standing:** as built.
- **Rule.** At a person's first sign-in the system sends her own lane's making act (her permission, depot `:streaming`, no limits); Auth fixes the lane's id first; the next sign-in resends it if the answer was lost.
  Where: README 8 Oct, entry 2; code read: `enter!`.
  Whose: [Q] K2 (see 1); the order is [S]. **Standing:** decided / as built.
- **Rule.** No limits act is written at the start; the base and personal lanes are held to the store's defaults. The runtime's `:make-lane` passes its caller's limits to the system's making act; no word changes a made lane's limits.
  Where: README 8 Dec, "What comes with it"; MODEL "Not decided".
  Whose: [-] "That is the runtime's default today and no rule of the store." **Standing:** open.

## 8. Settings, defaults and limits

- **Rule.** Facts that change from inside: who-may-read-acts, builds-on, marked-keys (any owner), limits (the system). The depot is written once. A setting is written again, never retracted.
  Where: README 26-28 Nov, entry 6; 8 Dec; MODEL step 2; GSR 9.
  Whose: [Q] for the writers (see 6); depot-once and no-retract [S]. **Standing:** decided / as built.
- **Rule.** Limits are six numbers (`:facts :based-on :value-bytes :act-bytes :builds-on :marked-keys`); the store's default, floor and ceiling are Clojure maps (`door/declaration.clj:34-120`); a lane names its own between floor and ceiling.
  Where: MODEL "The numbers"; code read.
  Whose: [Q] "The limits are what we should be optimising for what we measured is starting point maybe a better optimised sytem will perform better" (‹27882354›); the ceiling's docstring cites "we should not be making decisions on the loosing case but on the winning case" (7 Dec review, no id); numbers [S]. **Standing:** decided as targets; the ceiling "decided by heuristics now".
- **Rule.** Fixed in code, set by no lane or person: 32 permissions a holder, chain depth 32, kept weight 32 MiB (256 KiB for a sender with no standing), `max-token-text`, `max-id-text`, nesting depth, the read path's numbers.
  Where: MODEL "The numbers, and where each is set"; README 7 Dec, entry 1; 8 Dec (two sections).
  Whose: [Q] for the weight rule: "Yes, build 3a, 3b and 3c"; "that session is closed you do it" (‹92da6315›); 39 MiB had been "Sid's call of 22 November 2026"; the 32 holders [S]. **Standing:** decided; the later 8 Dec section replaces 3a and 3c of the earlier.
- **Rule.** What must be Clojure code is decided now; what can be data is not decided now.
  Where: README 8 Dec, "only the system writes a lane's limits".
  Whose: [Q] "anything that has to be has to be in clojure code i want to decide now anythign that can be data i don't want to sdecide now". **Standing:** decided for that build.
- **Rule.** A gate refuses an act it cannot keep whole (`:too-heavy-to-keep`) and holds an act to the limits that stood before it.
  Where: README 8 Dec; GSR 9, 12.
  Whose: [Q] "Yes, build 3a, 3b and 3c"; the word, row 2, `:too-heavy-to-keep`. **Standing:** decided.

## 9. Reading

- **Rule.** Who may see a lane is the permissions that stand there, `:anyone` among them; it is no setting. One not signed in sees only lanes where `:anyone` holds `:see`.
  Where: README 26-28 Nov, entry 7; MODEL "What can be asked".
  Whose: [Q] "3. yes" (‹e17932a7›); the earlier W1 C setting is replaced: "yes ofc and I am not sure why is this a question as i have said many times the softland system is providing the full spectrum so". **Standing:** decided.
- **Rule.** A read goes through a stack, nearest first; the nearest lane holding a fact wins, a retract too; a lane the asker may not see is left out and the read says so. Started from a lane, it takes that lane's builds-on list only.
  Where: README 11-12 Oct, entry 2; MODEL steps 5, 9, 11.
  Whose: [Q] "yes", "ok" after two follow-ons shown; three more are [S], struck by none. How far a read walks: "a working answer". **Standing:** decided; walk depth open.
- **Rule.** A read is done in the runtime straight from the tables with Rama's push; the pushed value is not a cache.
  Where: README 11-12 Oct, entry 3.
  Whose: [Q] "I think yes", "ok"; "yeah i also don't consider it a cache". **Standing:** decided.
- **Rule.** A query is data made of a few words; a missing word is added once, in code; one more order of facts by value for marked keys.
  Where: README 11-12 Oct, entry 6.
  Whose: [Q] "yes" (W11), after "can this not be set for each user, tool, layer, group from data??". **Standing:** decided.
- **Rule.** A read gives the lane that won, fact id and stamp; on request who wrote it, the permission and the time; one that does not ask is sent none.
  Where: README 11-12 Oct, entry 7; 14 Oct, entry 3.
  Whose: [Q] W12 B, by a session's reading of "agree with you"; "1) yes" (‹296a2a7b›) for the time. **Standing:** decided.
- **Rule.** A reader is never shown: a lane she may not see (the read says it left one out); an act itself by act-id, only its answer; `:based-on`; another's decision whole, unless she holds a standing permission or the lane's first holder opened acts to everyone.
  Where: MODEL "What cannot be got back", "What can be asked".
  Whose: [-] as a list. **Standing:** as built.
- **Rule.** A lane's acts can be read by stamp; a refused act by its own who and by holders; a visitor to an everyone-lane reads her own whole.
  Where: README 20-21 Nov, entry 9 ("Not built"); MODEL "What can be asked" (present).
  Whose: [Q] "5.2 B I think" (‹93a88844›); the narrowing agreed "on the phone", a line the record does not hold. **Standing:** README and MODEL disagree; neither marks the other replaced.
- **Rule.** Any client of the cluster reads every value in a table and a log; the one check of who may see is in the read path.
  Where: SR "Who reads a value"; MODEL "What cannot be got back".
  Whose: [N] under the Rama-ports decision (see 1). **Standing:** decided.
- **Rule.** A live read holds a lane's standing only while its pushes match the read-set; a one-act permission transfer shows no half state.
  Where: README 26-28 Nov, entry 7.
  Whose: [Q] "2. can't we do them as a single atomic unit?", "go", "1. agree" (items 23, 26). **Standing:** decided.
- **Rule.** Reads kept: a model's always, a person's until she turns it off.
  Where: README 12 Oct, entry 4 (Z4 B).
  Whose: [Q] "yes by default if its not set then we take the side of spectrum that captures more because we are not choosing the destructive side by defualt that can happen even after but the other side cannot." **Standing:** decided; not built.

## 10. What the record keeps

- **Rule.** The depots keep every act as it arrived, taken or refused, never trimmed; the tables hold the present, each decision's answer and each lane's line.
  Where: README 12 Oct, entry 3; MODEL "What the store keeps".
  Whose: [Q] "forever never trim". **Standing:** decided.
- **Rule.** A maker who may not act has her act written to the log and then refused; the door checks nothing first; no fact of it is in the tables.
  Where: README 12 Oct, entry 7.
  Whose: [Q] "why don't we store both? Like the data is useful." (‹071290dc›); "Yes, B". **Standing:** decided; 7 Dec, entry 3 departs for a string with half a surrogate pair (the door appends nothing), "his to say".
- **Rule.** Record of a passed act: answer (verdict, stamp, time, digest), its facts, its act again in the line if within 32 MiB (256 KiB from a sender with no standing). Of a refused act: an answer with the reason word and stamp; the act stays in the depot. A stray, and a second thing under a used act-id, are in no line.
  Where: MODEL "What the store keeps"; GSR 12.
  Whose: [S]. **Standing:** as built.
- **Rule.** An act names the version of the list of parts (`:version`, the code knows 1). No document says an act names a version of the gate's rules or the limits that judged it; limits are those the lane's line held before it.
  Where: README 6 Oct, entry 4; MODEL; GSR 1.
  Whose: [S] "A session's default, Sid's to turn". **Standing:** as built; the rules' edition is not built.
- **Rule.** A change in what a gate accepts is a new version of the act; old rules stay in the code; a second run decides an act under its own version's rules.
  Where: README 13 Oct, entry 6.
  Whose: [S] "no line of his says it". The page also quotes his 7 Oct note (F2 A): "it is recomputable given the version a act was proposed at". **Standing:** decided as default; "the code still knows one version".
- **Rule.** A5: no gate rule changes after the first kept act until the way to mark the rules' edition is built.
  Where: README 2 Dec, entry 6; 7 Dec, "What the three meet".
  Whose: [H] "4.bro i am spent i don't have in me to make any more decisions what is pending on a5 that might require later on to fix it i would rather do it now" (‹cb89b70c›). **Standing:** the picks are the session's; no act is yet kept for good.
- **Rule.** The store comes out the same when its gates are run again over the two depots; a proof compares every table; the fixture has been made again eighteen times for rules changed on purpose.
  Where: README 13 Oct, "The aim"; 8 Dec.
  Whose: [Q] "The store has to come out the same when it is run again from its depots." (the prompt he sent, a session's text at his word); "There is local ordering and then everything is partitioned by the layer key." (‹f8a673a6›). **Standing:** decided.
- **Rule.** The experiments' logs are kept for good; depots from before the 2 Dec build are thrown away with Auth's log.
  Where: README 2 Dec, entry 1 and "Not built, and open"; 7 Dec.
  Whose: [Q] "the whole value of experiments is the log of experiments so it can be evaluated in future as well" (‹23c5e100›); the throw-away [S]. **Standing:** decided; the two Experiment 1 runs' stores ended with their containers.

## 11. Undo, retiring, ending

- **Rule.** No undo is built. Sid: "what does undo and redo mean if it is like per value how much are we undoing ... maybe all this could be uh, tool choice because we cannot uh, make that decision right now".
  Where: README 9 Oct, entry 5.
  Whose: [Q] (‹85a64cfb›). **Standing:** open.
- **Rule.** A delete is a retract: gone from now, stays in the past; a retract hides a lower lane's fact. A fact with no value is a retract, "Kept from today's code, not decided".
  Where: README 12 Oct, entry 2; 6 Oct, entry 6; MODEL step 11.
  Whose: [Q] "yeah lets remove it" (‹55b56bf3›), on removing locks; the retract form [S]. **Standing:** decided / default.
- **Rule.** The store forgets nothing and cuts nothing out of a shared log; locks are a layer's or tool's own.
  Where: README 12 Oct, entry 2; MODEL "What cannot be got back".
  Whose: [Q] "I think the answer is we will not do the trim, say there is a sensitive organisation we might have a seperate depot for them specifically if that works not sure"; "plain we will not store any locks and such by default it is up to the layer, tool, group etc". **Standing:** decided; a separate depot and hosted locks "named and not built".
- **Rule.** Ending a permission: see 4. Other retracts under a store key are not built; a lane's depot is not changed; the store's word is "end"; the product's word is his.
  Where: README 20-21 Nov, entry 1; GSR 9, 12.
  Whose: [S] "end"; [-] the product's word. **Standing:** not built / open.
## 12. Code and data

- **Rule.** As data in a lane: permissions (seen by everyone included), the depot, builds-on, marked keys, limits, who may read acts. As Clojure code: the act's form, gate checks, store keys and their shapes, default/floor/ceiling, `depot-at-making`, a query's words.
  Where: README 26-28 Nov, entry 7; 8 Dec; 11-12 Oct, entry 6.
  Whose: [Q] "3. yes" (‹e17932a7›) and the 8 Dec rule in 8; the rest [S]. **Standing:** decided / as built.
- **Rule.** Each lane holds a copy of each grammar it uses and a gate reads it on its own task; the check of a key's grammar is not built.
  Where: README 7 Oct, entry 5; MODEL "Not decided".
  Whose: [Q] "copy .. i agree with your logic here" (‹32f65085›). **Standing:** decided; not built.
- **Rule.** Tools decide the grain of their acts and values and how often they write ("a choice that uh, layers and tools and uh, groups can make"); system layers are "kind of libraries", "converters or importers, ingesters"; others make their own.
  Where: README 9 Oct, entries 3, 5; 13 Oct, "What the base is".
  Whose: [Q] (‹85a64cfb›, ‹6d5e8c3c›, ‹4123e23c›); "maker is fine general word" (‹22f90886›). **Standing:** positions, "none is a tick on a row"; how a person's tool becomes the system's (K13) open.
- **Rule.** The store keeps no locks and seals nothing; whoever wants a value only they can open seals it before the door.
  Where: README 12 Oct, entry 2.
  Whose: [Q] "yeah lets remove it" (‹55b56bf3›); "They can lock their values if they want add encryption". **Standing:** decided; locks' code at commit `13a1d65b`.
- **Rule.** Sign-in lives in Auth, not the store; a person's accounts link to her UUID by links the store can erase; the id is the store's own random id. The ways built are runtime code (Google; a stand-in).
  Where: README 9 Oct, entry 1; code read: header of `sign_in.clj`.
  Whose: [Q] ?4 A, "if we go with uuid that would still be possible????"; links for each account [S]. **Standing:** decided; "Open, for sign-in: the queue, K7 to K10".

## 13. Order, acts that name acts, ids

- **Rule.** Order and time are apart; order never uses time; the door writes a time label from its own clock; no gate reads a clock; an act with no time is refused.
  Where: README 14 Oct, entries 1, 4; 13 Oct, entry 1.
  Whose: [Q] "so from what i am understanding: order and time are different and we don't use the time for ordering. every thing that goes in depot has a time attached to it" (‹2f80019d›); "my intent was the same yes"; "2) refuse" (‹296a2a7b›). **Standing:** decided; replaces 8 Oct, entry 4 ("clock-time+counter").
- **Rule.** In a lane, acts have one order, the stamp (last plus one, or 0), refusals in it; a lane's acts are one line in one depot partition; none between lanes or depots, "except where one act names another".
  Where: README 13 Oct, entries 2, 3, 8; 14 Oct, entry 1; MODEL "What the store promises".
  Whose: [Q] "There is local ordering and then everything is partitioned by the layer key." (‹f8a673a6›); "why is it a case for us that we are having two partitions? ..." (‹7b869b91›); the per-lane count: "to me the remaining ones and what to do with them seems right to me" (‹febe1bee›). **Standing:** decided.
- **Rule.** An act names another by `:based-on`, a map from a fact id to a carried stamp; no gate reads or checks a carried stamp. `:replaces` names a fact id and works only on a fact of the act's own lane.
  Where: README 6 Oct, entries 6, 11, 12; 14 Oct, entry 2; MODEL step 7.
  Whose: [Q] "I think we agree on this" (‹61dbaec7›) for 6b; "makes sense both of them" (‹f6a39dde›) for 14 Oct. The own-lane rule [-]. **Standing:** decided.
- **Rule.** `:because-of`, `:subjects`, `:claimed-when` are no parts; what set an act off is a reference fact (`:ref/as :set-off-by`, a sketch, none built). The act has six parts: `:version :who :lane :permission :based-on :facts`.
  Where: README 28 Nov, entry 2; 2 Dec, entries 2, 3.
  Whose: [Q] "4b yes but then to get what we are removing how would this work? Ok we can do it as ordinary fact as you mention" (‹b8e1bdaf›); "2. yes agree" (‹cb89b70c›), where taking the session's pick is the session's reading. **Standing:** decided; the form of a reference open (C2).
- **Rule.** An id is a UUID or a readable keyword, a fact's key included. No id holds a UTF-16 unit from U+D800 on; a keyword that needs a mark (Devanagari) is no id; a string with half a surrogate pair is no value.
  Where: README 28 Nov, entry 1; 7 Dec, entries 2, 3; 6 Oct, entry 9 (closed).
  Whose: [Q] "Yes to all that i dont explicitly comment below" (‹b8e1bdaf›); "3. A2 so we can cover the chinese script as well, not sure what benefit we get for the id but fine" (‹340262e7›); the surrogate rule [S], "no decision of Sid's". **Standing:** decided; the wider bound and marks "his".
- **Rule.** What an id may mean. (a) A person's id says nothing: it is a UUID; nothing plain in an act is made from the person. (b) A party's id says its kind: `:person.<id>`, `:agent.<id>`, `:run.<id>`; Auth keeps plain UUIDs.
  Where: (a) README 9 Oct, entry 1; (b) 26-28 Nov, entry 2.
  Whose: (a) [Q] ?4 A; (b) [Q] "1a". **Standing:** both decided; neither entry names the other as replacing it.
- **Rule.** An act-id is `[lane uuid]`, a fact id `[[lane uuid] index]`; the door makes the act-id on request before sending; it names no depot. A second send under the same act-id gets the first answer; a different act under a used act-id is "not mine".
  Where: README 28 Nov, entry 3; 6 Oct, entry 5; MODEL step 8; GSR 5.
  Whose: [Q] "4c yes should be controllable" (‹b8e1bdaf›); "so yeah A it is" (‹9b8f461f›), a gate reads its own record by act-id; the name "act-id" [S]. **Standing:** decided; the word "his to change".
## 14. Open, missing or put off, as the documents say

- Who may act as the system (K9); whether the "world group" is the base (K14); how a person's tool becomes the system's (K13); how layers build on layers (W2). README 9 Oct, entry 3.
- Groups smaller than a lane; `refer`; keeping concurrent replacements to raise conflict at read; who sees refused acts and the store's own facts. README 26-28 Nov, entry 7; MODEL.
- Changing a made lane's depot, or starting a lane on the other. README 28 Nov, entry 3.
- Who asks for a lane's limits, who answers, which raises are free, numbers for each person, what a new lane starts with. README 8 Dec; MODEL.
- A right of settings; taking a draft over; a lasting count of lanes made; the end of a run; `:making-session` in Auth; `src-server/` still writes `:session`. README 2 Dec, "Not built, and open".
- A5, the rules' edition. README 2 Dec, entry 6.
- Real data: three machines, Rama's backups; whether the experiments' log is that data. README 12 Oct, entry 5.
- Due before a stranger can reach the door: a bound on what one sender puts in the log, a way to block one; nothing reads a refused act today. README 12 Oct, entry 7.
- Whose reads are kept: nothing says who is a model. README 12 Oct, Z4.
- Time travel; a boundary smaller than a lane. README 14 Oct; 20-21 Nov, entry 7.
- Which letters an id may hold (U+E000 bound, marks); the door keeping the attempt of a lone-surrogate string. README 7 Dec.
- The product's word for ending; the form of a yes for one act. README 20-21 Nov, entries 1, 5.
- How deep a lent chain and a value may go; the check of a key's grammar. MODEL "Not decided".
- Discrepancies between documents: SR says only the first holder writes settings, README 26-28 Nov entry 6 says any owner; README 20-21 Nov entry 9 says reading a lane's acts is not built, MODEL describes it as present.
