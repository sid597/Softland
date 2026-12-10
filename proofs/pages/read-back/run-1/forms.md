# Read-back of 4-forms.md, in plain words

A blind reading of `proofs/pages/4-forms.md` and nothing else. How I read the
page's fixed words:

- **party**: someone who acts. Five kinds: a person, an agent, a run (a job
  doing work), "the software's name" (the system acting as itself), and
  whoever deploys (whoever puts out new code).
- **act / sender / from inside**: every action records who did it. "From
  inside" means any ordinary action, not a deploy.
- **layer**: a space of content. **G** is the shared space everyone has in
  common. **K** is the code itself. Each party gets a space of **its own**.
  **Here** means the party has joined.
- **line**: the log of one space's actions, in order. An action can point at
  ("name") an earlier one.
- **thing / says**: a slot in a space. At a slot a space either holds a value,
  holds an explicit "deleted" marker ("nothing here"), or holds nothing at all
  ("silent", so you look through to what lies underneath).
- **rests on**: a space sits on top of another, so a read falls through to the
  one below where the top one is silent, nearest first.
- **may**: a permission (see, change, give) a party holds on a slot of a space.
- **lent / came from**: who granted a permission; a lent one lasts only as
  long as the lender keeps theirs.
- **answers for**: the owner who is asked about a space and replies.
- **heard / refused**: accepted or rejected, judged on the state just before.
- **shown**: the party can read the action without asking anyone.
- **decides by**: the system's accept/reject decisions depend on a value held
  in a space (a setting, such as a limit).
- **ask / reply**: a request put to a space; a reply is one of three kinds:
  "it's there" (points to where), "make it here" (points to a space to build
  it on), or "needs code".
- **deploy**: someone changes the code.

Sentence kinds: "never/always" (true after every possible history),
"each act" (true of every single step), "can (always) alone" (the named
parties, by their own actions only, can get there, from wherever things stand),
"the same" (results do not depend on something that should not matter),
"cannot tell" (a party cannot detect what she is not allowed to see).

## The entries

- **S1@1** Two versions, and the statement does not say which it means. (a)
  At all times, every party that has joined has her own space sitting on top
  of the shared space, and she can see all of the shared space. (b) Weaker: she
  can always, on her own, set that up. These can come apart: under (b) a party
  might currently not be layered on the shared space or not see it, as long as
  she could make it so.
- **S2@1** Two versions. (a) For values that are only read or passed through
  a run: the people and agents inside can always get the shared space to hold
  any value at a slot. (b) For values the system makes decisions with (like a
  limit): the same, and changing that value really changes what the system
  accepts or rejects. They can come apart: (a) can hold while a setting that
  drives decisions is out of the users' reach, or changing it has no effect.
- **S3@1** Anyone with permission to change a slot of the shared space can, on
  her own and at any time, set it to any value or mark it deleted. A person
  can lend that permission to an agent. Nothing here says how many such people
  there are.
- **S4@1** Even a party with no permission to change anything in the shared
  space can, on her own and at any time, layer her own space on top of the
  shared space and add things to her own space.
- **S5@1** No form. It is about everything that could ever be built (the
  broad ambition), which is not a property of this one system's histories.
- **S6@1** Not a sentence but a fact of how the model is shaped: a tool's
  code, and what it needs and produces, are just values held in slots of
  spaces. The model never looks inside a value.
- **S7@1** Same as S12@1: a person who has joined can, on her own, always
  write any value into her own space at any empty slot, and keep doing so
  indefinitely.
- **S8@1** Three versions. (a) Every single action that changes what a space
  holds was done by someone permitted to change it. (b) What a party can do
  depends only on its kind and its permissions, not on which particular party
  it is (rename the parties and nothing changes). (c) Permissions are handed
  out from inside the system, by those who already hold them. These can come
  apart: each could hold while another fails (e.g. permissions given only by
  holders, yet one named party has special powers).
- **S9@1** No form of its own; it is ambiguous. Three readings are S24@1,
  S50@1 and S66@1 (written out under those). A fourth reading that no
  statement makes: nothing another party does ever changes what she reads in
  her own space; only her own actions do.
- **S10@1** Half a form, on trial. At all times, only the system itself ("the
  software's name") may change the slots of the shared space that guard it.
  The other half is true of every design, so it says nothing. I am not sure
  what "the things of G that guard it" are: either (i) the slots that protect
  the shared space (its permission and limit settings), or (ii) the slots that
  protect the software itself.
- **S11@1** Three versions. (a) Starting from the very first state, the
  people and agents inside can get the shared space to hold any value at any
  slot. (b) Anything a single action could do to the shared space, even a
  deploy from outside, the insiders can also bring about themselves: there is
  no wall that only a code change can cross. (c) Insiders can add new settings
  that the system then makes decisions by. They can come apart: (a) only
  covers values; (b) also covers permissions; (c) covers what drives decisions.
- **S12@1** A person who has joined can, on her own and at any time, write
  any value into her own space at any slot that is empty there, and after any
  number of such writes she can write one more.
- **S13@1** At the moment a person joins: from then on she has every
  permission in her own space, she is its owner, and no one else has any
  permission in it. After that, S12@1 holds (she can always write into it).
- **S14@1** A joined party can always, on her own, send a request to any
  space other than her own, and the request is accepted (not rejected). That
  requests are the same kind of thing between any two spaces is part of how
  the model is built, not a sentence.
- **S15@1** Same as S14@1, for a request sent to a space that her own space
  sits on top of.
- **S16@1** Same as S52@1: for every request on record, the owner of the
  asked space can always answer it in any of the three kinds (it's there /
  make it here / needs code), and the answer is accepted. Plus: at all times,
  whoever owns a space may see all of it.
- **S17@1** What a reply looks like: "it's there" points to a space and a
  slot; "make it here" points to the space to build it on; "needs code" points
  to nothing; no reply carries a value itself. An accepted reply points to the
  request it answers.
- **S18@1** Same as S52@1 (the owner can always answer any request in any of
  the three kinds), with the sorting of the request recorded on the log. It
  differs from S16@1 only in who gets to see it. I cannot tell from the page
  what "the sorting" is: either (i) the choice among the three reply kinds, or
  (ii) some triage of requests.
- **S19@1** The owner of the shared space can always, on her own, send a
  request to the code itself; the request is shown to the owner of the code,
  who is whoever deploys.
- **S20@1** Two directions. Down: as S15@1, one can always send a request to
  a space one sits on. Up: as S52@1, the owner can always answer; and every
  accepted action that points to a request is shown to whoever sent that
  request. I read "down" as toward the space below and "up" as the answer
  coming back, but this is a guess.
- **S21@1** A request that is not answered "it's there" stays in its log and
  stays visible to those it was shown to, and it can still be answered (S52@1).
  What kinds of conversation follow is not stated anywhere.
- **S22@1** A person can, on her own, lend an agent the permissions she has,
  and make the agent the owner-in-reply of a space she owns. Then everything
  said about requests and replies holds of the agent too.
- **S23@1** Half a form. "How short a message is" has no form. The rest: every
  log only grows and keeps every action (F1@1); an accepted reply points to
  its request (S51@1); and whatever requests and replies a party was shown
  stay shown.
- **S24@1** Two versions that can hold or fail independently. (a) For every
  action: if what the shared space holds at a slot is different afterward,
  the sender had permission to change that slot, checked on the state before.
  (b) For every action: any permission a party gains through it is one the
  sender already had before. Only together do they give: those without
  permission never change the slot by their own actions, and never come to be
  allowed to.
- **S25@1** Two versions. (a) For reading: at all times, where none of the
  spaces nearer to her holds anything at a slot, reading from her own space
  gives what the shared space holds now (changes below show through at once).
  (b) For values the system decides by: no form yet, because spaces have no
  order among themselves in the model.
- **S26@1** A party can always, on her own, write a value into her own space
  that overrides what the shared space holds at that slot, and can clear it
  again so the shared value shows through.
- **S27@1** She, together with those permitted to change that slot of the
  shared space, can bring it about that the shared space holds the value her
  own space holds (promote a local change to the shared space). Not alone: she
  needs them.
- **S28@1** A party who may both change and grant at a slot of the shared
  space can always, on her own, give any other joined party the ability to
  change it.
- **S29@1** A special case of S31@1: no action ever gives its own sender a
  permission she did not already have (nobody can raise herself). Proved.
- **S30@1** At all times, if you follow back who granted each permission,
  the chain ends at a person who got it from nobody.
- **S31@1** Two parts: S24@1's second version (any permission gained through
  an action was already held by the sender); and when a person joins, no one
  else has any permission in her own space.
- **S32@1** At all times, every permission an agent has was lent to it by
  someone, and anything it passes on, it already had. That a lent permission
  ends when the lender's ends is not part of this statement.
- **S33@1** Every action, accepted or rejected, is recorded on its log. A
  rejected action changes nothing else, and is shown to the owners of the
  space it was aimed at.
- **S34@1** Two versions. (a) For every party and space: if two histories
  differ only in other people's actions in a space she is not allowed to see
  any of (in either history), then her reads, what she is shown, and the
  accept/reject verdicts on her own actions are identical: she cannot tell
  anything happened. (b) At all times, she is shown an action only if she sent
  it, may see its space, owns the space it asks of, or it points to an action
  of hers. These can come apart: (b) restricts what is shown directly; (a)
  also rules out leaks through reads and verdicts.
- **S35@1** This compares designs, not histories of one design. On one
  design, once all the "never" rules are listed: every kind of action that
  only an outsider (a deploy) can do would, if opened to insiders, break one
  of those rules. In other words, nothing is locked away from insiders without
  a reason.
- **S36@1** Two joined parties, acting together, can make the first one's own
  space sit on top of the second one's own space.
- **S37@1** At all times, every permission in a space traces back to a party
  that owns that space. So a permission that arrived with content copied from
  elsewhere has either lapsed or been granted afresh.
- **S38@1** The opposite of S11@1's first version: what the shared space
  holds can change only by a deploy. "Not carried": I read this as the
  statement being dropped (not adopted), since it contradicts S11@1; it could
  also mean it was not carried into a form for some other reason.
- **S39@1** Renaming parties of the same kind changes nothing, with no party
  exempt: no party, not even the system itself, has power just because of who
  it is.
- **S40@1** About a setting, not about histories. For each question marked as
  the users' to decide: the system makes its decision from a value in their
  space, and each owner of that space can always, on her own, set it to any
  value in an allowed range. The range and the starting value are the
  design's choice.
- **S41@1** No form here: it speaks of two systems, and this page models one.
- **S42@1** No form: it is the broad ambition. What of it applies here is
  S11@1 (insiders can do whatever an outsider could) and S35@1 (nothing is
  walled off without reason).
- **S43@1** No form of its own: it is S24@1 (only permitted changes, only held
  permissions passed on), S33@1 (every action recorded; rejected ones change
  nothing and are shown to owners) and S30@1 (permissions trace back to a
  person), said of one action; plus: no ordinary action is ever sent under the
  system's own name.
- **S44@1** Where a party may change a slot of the shared space and some other
  insider may grant there, those others can always, on their own, take her
  permission away, provided she does nothing meanwhile. ("if she is still":
  I read "still" as "not acting", not as "still has it".)
- **S45@1** As S28@1 (a holder can give another party the ability to change a
  slot), and doing so gives that party no permission on any other slot of the
  shared space.
- **S46@1** Those who may change the shared space can always, on their own,
  reach a state where some parties see a new value at a slot while the shared
  space still holds the old value and every other party sees what she saw
  before: a change can be tried out on some people first.
- **S47@1** A case of S3@1: whoever may change a slot of the shared space can
  set it back to an earlier value, and the earlier value is still in the log.
- **S48@1** S59@1 applied to a run (every permission it has is lent, and some
  lender still holds it), and a run changes a space only where it is
  permitted.
- **S49@1** The order in which actions on different spaces interleave does
  not matter: histories that leave every space with the same log give the same
  answers everywhere. So which version of a slot a decision was based on can
  be read off the logs.
- **S50@1** At all times, every slot of the shared space can be changed by
  some joined party who acts from inside, and the insiders can get it to hold
  any value there.
- **S51@1** Every log only grows and keeps every action (F1@1); and an
  accepted reply points to its request, which is already in the log.
- **S52@1** For every request on record and each of the three reply kinds,
  some owner of the asked space can always reply in that kind from inside, and
  the reply is accepted. A weaker version (named `CanReplyWhileAnswered`, not
  explained on the page) also exists; I guess it means "can reply as long as
  the space still has an owner", but cannot tell.
- **S53@1** Two parts. Every accepted action points only to actions already
  logged. A request passed on downward is never sent to a space that a
  request above it in the chain was already sent to or came from: no loops.
- **S54@1** Sending a request changes nothing: not what any space holds, not
  what any read gives, not who has which permission.
- **S55@1** S34@1 with the requester as the party and the asked space as the
  space: a requester who may not see the asked space learns nothing of it
  beyond what she is shown. And a reply only points; it carries no value.
- **S56@1** Every accepted action that points to a request is shown, right
  after, to whoever sent that request.
- **S57@1** (On trial; one design's choice.) At the very start: the shared
  space is one single space; only the system itself may change the slots of
  the shared space that guard it; and one person may see, change and grant
  everything else.
- **S58@1** (On trial.) No ordinary action is sent under the system's own
  name; insiders are only people, agents and runs.
- **S59@1** (On trial.) At all times, every permission of an agent or a run
  is lent, and at every moment some lender of it still holds it.
- **S60@1** (On trial.) At all times, someone holds the top permission in a
  space (possibly a party that cannot act from inside, such as whoever
  deploys); and any one such holder can, on her own, end another holder's
  permission.
- **S61@1** (On trial.) Any action that changes a space's limits is sent
  under the system's own name. I cannot tell what "a layer's limits" are:
  (i) quotas or bounds on the space, or (ii) the slots that guard it (as in
  S10@1).
- **S62@1** (On trial.) Every action that changes what a space sits on, who
  may read its log, or its "marked things" is sent by one who holds the top
  permission there. "Marked things" is not defined: perhaps the settings
  marked as the users' (S40@1), perhaps the guarding slots.
- **S63@1** (On trial.) At all times, a permission is for the whole space:
  if a party may do something with one slot of a space, she may do it with
  every slot of it. Note this seems to sit against S3@1, S28@1 and S45@1,
  which speak of a permission on one slot.
- **S64@1** (On trial.) As F5@1 (a read gives what the nearest space holding
  anything there holds); and when a party joins, her own space sits on
  nothing at all. Note this seems to sit against S1@1's first version (every
  joined party's space sits on the shared space at all times); it fits S1@1's
  second version, where she can set that up herself.
- **S65@1** (On trial.) At all times, the system makes decisions only by
  settings it already used at the very start; nothing new becomes a deciding
  setting. This sits against S11@1's third version.
- **S66@1** (On trial.) After a code change, actions of the kinds that existed
  before it are processed and accepted or rejected exactly as before. The old
  log replays the same (proved).
- **S67@1** (On trial.) Logs only grow; to retire a slot is to write the
  "deleted" marker into it. Clearing one's own override back to empty (S26@1)
  does not hold in this design. I read "does not hold" as: in this design you
  cannot return a slot to empty, only mark it deleted; so this design fails
  S26@1's second half.
- **F1@1** For every action: every log afterward starts with the whole log
  from before, and the action is appended at the end of its own space's log.
  One log per space.
- **F2@1** How the model is built: what an action does and whether it is
  accepted depend only on the state just before and the action itself, nothing
  else. A rejected action changes nothing but the record.
- **F3@1** Renaming parties of the same kind changes nothing, except for the
  few parties that are named specially (the system itself, whoever deploys),
  which stay as they are.
- **F4@1** The order of interleaving between spaces does not matter (as
  S49@1); every action changes only its own space and points only to what is
  already recorded.
- **F5@1** At all times, reading from a space gives, at each slot, what the
  nearest space in the stack that holds anything there holds.

## Least sure

Entries:

- **S10@1, S57@1, S61@1, S62@1**: "the things of G that guard it", "a
  layer's limits", "marked things" are never defined.
- **S18@1**: what "the sorting" is.
- **S20@1**: what "down" and "up" mean.
- **S38@1**: what "Not carried" means.
- **S44@1**: "if she is still" (not acting, or still holding).
- **S52@1**: what the weaker form `CanReplyWhileAnswered` says.
- **S67@1**: whether "`CanTakeBackOwn` does not hold" is a finding against
  S26@1 or a design choice.
- **S63@1, S64@1, S65@1**: seem to conflict with S3@1/S45@1, S1@1(a) and
  S11@1(c) respectively; I may be misreading, or these trial designs simply
  fail those.
- **S1@1, S2@1**: which version is meant is left open by the page itself.

Fixed words whose meaning I had to guess or stretch:

- **here** (joined, taken from "the party has entered").
- **from inside / outside** (I took outside to mean only a deploy).
- **the software's name** (the system acting as itself, as a party).
- **highest "may"** (S60@1, S62@1): not among the fixed words.
- **answers for** (I took it as "owner who replies").
- **shown**, versus **may see**: I took "shown" as delivered to her, "may
  see" as allowed to look.
- **rests on**: I took it as layering with fall-through reads.
- **G guarding itself, limits, marked things**: not defined (see above).
