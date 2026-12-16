# Run 5, stage 1: the cause map of edition 4

Fable 5.2, xhigh, 16 December 2026, 17:51 to 18:13 IST. One page; no Lean
changed. Lines are of edition 3 (`af839ec6`): `Core.lean`, `LawsDefs.lean`,
`Reached.lean` are unchanged since it (`R5/START.md`, 17:49). `R3`, `R4`,
`R5` as in `R5/briefs/COMMON.md`. The judge is `proofs/LAWS.md` at its sixth
pass. Every line here is a session's.

**Read:** `LAWS.md` whole; `R5/sitting-3-answers.md`; `R5/M-edition-4.md`;
`R4/next-edition.md` (27 entries, lines 5 to 31); `R3/ledger.md` K217, K316 to
K350 and "Run 4's rows"; `R5/faults-before-act-1.md`; `R4/MORNING.md`;
`R4/lawscheck-report.md`; `LawsCheck.lean`; `R4/forms.md`; the review's "What
the judge reads", B9 and "For brief H and for the core"; `Reached.lean`,
`NextAct.lean` whole; `Core.lean` in windows (about 1,500 of 2,894 lines);
`Contract.lean` by its lemma names only; the ten statements as written.
**Not read:** the `_false` proofs themselves (their histories are taken from
`next-edition.md` and the ledger), `R4/sections/*-prove*.md`,
`R4/START.md`, `Edition3Pairs.lean` but for two windows.

**Checked in Lean** (`proofs/.lake/scratch/map5/Map5.lean`, `lake env lean`,
18:07, on edition 3 as built): three things, each marked **[Lean]** below.
Everything else is **worked by hand** from the lines cited.

1. One cover of one exact act lets the same content through twice, under the
   picks 501 and 999: `verdicts .v5 b0 lane3 [rGiveExact, rUseExact 501,
   rUseExact 999]` = `[taken, taken, taken]`.
2. **New, not on any list:** two voices let one act of the base through
   twice. `runBase .v5 aBase3 [rHandV1, rHandV2, rHandBy1 vs, handAgain]`
   = `[taken, taken, taken, taken]`, where `handAgain` is `rHandBy1 vs` under
   the pick 661. Under `Table.v5` a voice is not used up by the act it lets
   through (law 53, Q13). K339 is therefore not only its statement's: D7.
   One owner alone reaches it: from `ReachedExamples.d1.state` (person 1,
   T of 1, `d1.ok` true), her one voice, then the hand act under the picks
   660 and 661: `[taken, taken, taken]`.
3. K347: a row whose holder is person 9, sent by person 1, is taken at a
   reached lane under `.v3` and `.v5`, and the state keeps person 9 as its
   holder.

## Recorded

**Rule 1.** 15 causes, D1 to D15. Of the 10 false: 5 go to a cause (K334,
K336 twice, K338, K340) and 5 to their statement (K337, K339, K341, K342,
K343), two of those with a cause beside them (K341 with D4, K339 with D7).
Of the 16 stuck: 2 are unblocked by a cause, 14 by an invariant or the
contract; none is left with "ran out of memory or time".

| Cause | Of the 10 it must turn | Of the 16 it unblocks |
|---|---:|---:|
| D1 the base's first acts | 0 | 0 (it changes the first case of every invariant) |
| D2 which line | 0 | 0 |
| D3 the writer of an agent's bytes | 0 | 1 (`aHoldIsMadeOnlyByUploading`) |
| D4 a voice in a closed lane | 0 (K341 is restated on it) | 0 |
| D5 `:based-on` | 0 | 0 |
| D6 everyone | 0 | 0 |
| D7 a use is not kept | 0 (K339 is restated on it) | 0 |
| D8 the table's two kinds | 0 | 0 |
| D9 what a content holds | 0 | 0 |
| D10 the base's own point | 0 | 1 (`aTakenWriteIsWithinTheLimitInForce`) |
| D11 what a limit counts | 2 (K334, K340) | 0 |
| D12 who reads a receipt | 2 (K336, both) | 0 |
| D13 what she may name | 1 (K338) | 0 |
| D14 her clock | 0 | 0 |
| D15 the shared definitions | 0 | 0 |

**Change 3.** Full road 11 (A, B, D, E, F, G, H, I, J, T, U); contract road
2 (C, S). The table is in "The two roads".

## The causes

A change is given as a rule to write the definition from. Names inside the
code are the mender's; the ones used here are only so that the rule can be
said.

### D1. The base is begun from a given state

**Wrong.** `Reached.lean` begins the base from `Deploy.state`
(`Reached.lean:83`, `Whole.begin` `:102`), which is `State.base3`
(`Core.lean:2865`): ownerships, an owner state held by `:system` (`:2868`),
sign-in ways held by `:system` (`:2871`), keys and vault entries, under ids
no act made. No act of them is judged. The core says so twice: `unmade`
(`:840`, "The base is never one") and `Reached.lean:26` ("a deploy here may
name several owners … assumed, not proved").

**The acts, in order.** All at the base, all sent by the first owner `p`.
"The deploy" is the sign-in outcome that names the deploy in place of a
sign-in way (law 31).

| | The act | Place | Outcome | Signed | The law that lets her |
|---|---|---|---|---|---|
| 1 | her first key: one start of kind `key`, held by her | her record | the deploy | no | 23 ("her first key, unsigned as any first key is"), 32 ("her first key apart"), 56 ("the base's first owner's at deploy") |
| 2 | her seat and the base's first owner state: one ownership held by her, and an owner state of that one seat | the fixed path | the deploy | yes, with the key of act 1 | 16 ("the one exception: she adds her first key and is seated at deploy"), 23, 32 (every act on the base's fixed path) |
| 3 | her voice for act 4 | the fixed path | the deploy | yes | 53, 32 |
| 4 | the act that adds the first sign-in way, on that voice | the policy | the deploy | no (law 32: "Every other act is unsigned") | 22, 52 (a change to the base's policy takes T) |

From act 5 on the lock is closed. `:system` sends none of them; it sends only
what the table gives the door (a vault entry, `Backed` `:1905`, unchanged).

**The change.**

- *The outcome.* `Sender` (`:464`) gains a yes or no, off by default: the
  outcome names the deploy. `Act.sent` (`:508`) clears it with the verifier.
- *The lock.* `SignIns` (`:1125`) gains two values that `judge` (`:2271`)
  sets from the state it is given, never from the base's record:
  `deployOpen` = this line is the base (D2) and its line has never started a
  sign-in way (`!s.started.any (·.kind == .signInWay)`); `firstOwner` = the
  person who holds the first item the base's line started, if that item is
  a key. Both are off in a lane and in a state that does not say which line
  it is. `Backed`'s sign-in test (`:1910`) becomes: a stored reaction as
  today; an act whose outcome names the deploy passes only if `deployOpen`
  and (no first owner yet and the act is a first key, `firstKey` `:1889`; or
  its sender is the first owner); any other act as today
  (`si.ways.contains a.sender.verifier`).
- *The base's first owner act.* `birth` in `startBacked` (`:1769`) also
  holds where `deployOpen`, the line has nothing on its fixed path, the
  sender is the first owner, the act ends nothing and starts exactly one
  ownership held by her and one owner state of that one seat. It is signed:
  `mustSign` (`:1533`) asks a key of every fixed-path act in the base, the
  first among them (today its `unmade` branch reads the proposed state's
  `signatures`).
- *Law 16.* The refuser's test of an ownership (`:2083` to `:2089`) takes
  `pol.signedIn.contains p` or (`deployOpen` and `p` is the first owner).
  The key it asks in the base she holds after act 1.
- *What reads "the base".* `inBase` (`:844`), `openFor` (`:2235`), `makes`
  (`:1525`), `mustSign`, `voiceSigned` (`:1518`) read which line it is
  (D2), not `isBase`/`unmade`: the base is unmade until act 2, and an act
  that starts an "open" there is refused in the code's name.
- *`takesT`* (`LawsDefs.lean:135`): the base's first owner act is not an act
  that takes T, as the making of a lane is not (its first line). Without
  this, `anActThatTakesTPassesInOneWay` and `nonEscalation` become false at
  act 2.
- *`Reached.lean`.* `Deploy`, `Deploy.state`, `Deploy.ok` go. `Whole.begin
  (ns)` is the base as an empty line that says it is the base, with the one
  point `policyOf {}` (no way, no key, nobody signed in), and each lane an
  empty line that says its number. `ReachedWhole t w` is `∃ ns h`, the
  points exist, `w = Whole.run t (Whole.begin ns) h`. `ReachedBase`,
  `ReachedLane`, `Reached` keep their signatures, so no statement's text
  changes for this. `aLaneRunsUnderItsBaseRecord` (`:150`) is said from the
  lane's own empty line. `ReachedExamples` gains the first acts as one
  history (person 1, key 11, way 7, then the door's entries for persons 1
  and 4), names for the ids they make, and each example runs after it.
  `State.base3` stays in `Core.lean` for the pairs written before this
  edition; nothing reached begins from it.
- *`NextAct.lean`*: nothing for D1 (D10 changes its base half).

**"Has ever held".** The state already keeps it: `started` only grows, and
an ended way stays in it. The lock must read `started`, not `policyOf.ways`
(`:2451`, live ways only).

**Laws.** 16, 23, 31, 56 at the sixth pass, as quoted in the table; law 23:
"The gate takes that outcome only in the base, only from the base's first
owner, and only until its policy has ever held a sign-in way: once one is
added, the deploy's outcome is refused for good."

**Must not open.** The deploy's outcome in a lane; after a way was added and
ended; from anyone but her; a second first owner (in the empty base only a
first key passes, so the first item is her key); law 16's exception for
anyone else, or for her once the lock has closed (a session's reading: she
signs in before she is seated again). Rule 1's two causes: D1 touches no
lend, hand or draft. A draft beside a base at deploy stays shut: `mayMake`
(`:2069`) asks that the lane's owner has signed in, and an agent's own act
needs a sign-in way.

**Closes.** `shapes.md` F1; the row of `R5/faults-before-act-1.md`; K129.
No `next-edition.md` line. **Turns** none of the 10. **Guards:** none yet;
Edition4Pairs: the four acts taken from the empty base; each of the five
"must not open" refused; a history that begins with any other act refused.
**Contract:** `Backed_iff` (`Contract.lean:407`), `Backed_signed_in`
(`:441`), `starterOk` (`:97`) and `starterOk_winning`, `starterOk_making`,
`codeObjects` (`:450`), `refuser_eq`; the invariants of `Reached.lean` all
restart from the empty base.

**Cost, said plainly.** Every pair and proof that reaches a base through
`Whole.begin d ns` gains the first acts in front, and names the base's
ownership, owner state, key and way by the ids those acts make, not by
101, 100, 91, 90. A base of several owners is reached by an owner act, not
written. A proof by evaluation of such a history gets longer: change 6
applies.

### D2. A line does not say which line it is (C1, the lane's half, again)

**Wrong.** `Line.answer` (`:2410`) holds the lane inside a picked id against
`Line.laneOf` (`:2371`), the lane of the line's first taken id, never the
lane the act arrives at; `Store.step` (`:2624`) gives a line no number. And
after D1 an empty base and a lane not yet made are the same state.

**The change.** `State` (`:450`) gains one value with three cases: not said
(the default, for a state written by hand: edition 3's reading stays for
it), the base, or lane `n`. `State.take` (`:2321`) keeps it. `Whole.begin`
sets it. `Line.answer` refuses in the code's name a picked id whose lane is
not the line's; the base's number is one constant of `Code` (`:641`), and a
reached whole has no lane of that number. `isBase`, `unmade`, `inBase`,
`openOf` read it where it is said. Those that take `started` today
(`unmade`, `inBase`, `makes`, `mustSign`, `voiceSigned`, and through them
`startBacked` and `Backed`) gain it as a last argument whose default is
"not said", so no caller's text changes and only `judge` passes it.

**Laws.** 54: "one hash of the sender, the lane and the value she picks".
Sitting 3, B, a default he let stand: "the base's id is one fixed id of the
code". **Must not open:** nothing; it refuses more. **Closes**
`next-edition.md` line 17, K332. **Turns** none; `anIdIsMadeForItsLane` (B)
can then say "this lane". **Guards:** none; `ReachedExamples.hWrite` and
`LawsPairs.B4` show the fault by being taken, and their ids are picked
again for lane 5 (one helper). **Contract:** `Line.answer_taken` (`:842`),
`Line.step_state` (`:853`), `Line.step_congr_base` (`:869`).

### D3. K318: the writer of bytes an agent uploads

**Wrong.** `writerOf` (`:978`) gives an agent's hold to the person at the
root of the lend its row is written under. **The change.** For a sender
`.agent n`: the person the base keeps it for at the judging point
(`si.agents`), as `actRoot` (`:963`) reads her; where the base keeps it for
nobody, as today (the root of the lend). A stored reaction as today.
`startBacked`'s upload (`:1832`) passes `si.agents`.

**Laws.** 47: "The writer of bytes that an agent uploaded is the person whose
agent it is (law 60); of bytes that a run uploaded, the person at the root
of its lend." **Must not open:** rule 1's second cause: in a draft the
roots are `draftPairs` (`:2251`), read from `policyOf.makers`, which keeps
a lend only while it stands; nothing ended is read. **Closes** K318 (the
core's half of C12). **Turns** none; **unblocks**
`aHoldIsMadeOnlyByUploading`. **Guards:** `Edition3Pairs.lean:655` (K305)
holds the root as writer and turns. **Contract:** `starterOk` (no lemma of
its own for an upload; add one).

### D4. A closed lane sorts a voice by what it is for (C14, again)

**Wrong.** `Act.level` (`:2149`) gives a voice the level of the content it
names (`contentLevel`, `:2136`), so close refuses a voice for anything above
level 0; and `Table.v3` puts a narrowing at level 1 (`:2722`).

**The change.** In `Table.v3` (so `.v5`): the voice's entry is `level := .is
0` (`:2686`), the narrowing's `level := .is 0`. `contentLevel` and
`Lvl.named` leave the judge. `levelAt` (`:2167`) still puts at level 0 an
owner act that rests on silence or only switches the timer on.

**Laws.** 20: "A closed lane takes any voice: a voice by itself changes
nothing, and the act it is for is what is judged when it lands"; "the
ending or the narrowing of a permission". **Must not open:** the act a
voice is for is still judged at its own level, so close still refuses it. A
voice of a challenged owner stops her clock in a closed lane, as her "I am
here" already does (he was shown this). No limit or rule reached a voice
before (they read parts and rows). **Closes** `next-edition.md` line 27,
K341, K345 (G1), K321. After it, under `.v5`, the judge reads a voice's
content only by equality with the content of the act that cites it
(`:1490`, `:2285`), so the store's digest is enough and no form changes.
Two other reads, by hand and not run: `answers` (`:1346`) does not read it
where `stopsBySetting` is on; `voiceSigned` (`:1517`) still does, since
`tActsOnState` is off in `.v3`, but what it asks `mustSign` already asks of
every fixed-path act where `signFixed` is on, so no verdict turns on it.
The mender takes that read out of `voiceSigned`, so that the claim holds by
the text.
**Guards:** `Edition3Pairs.lean:1385` (read-neon-12) turns. **Contract:**
`levelZero` (`:588`), `levelAt_eq`, `levelAt_of_off`, `closeObjects_iff`.

### D5. `:based-on` sits on each row, inside the content

**Wrong.** `Body.row … (basedOn : Option Id)` (`:377`), written into the
content by `Body.code` (`:1224`). **The change.** `Body.row` loses it. `Act`
(`:487`) gains `basedOn : List (Id × Nat)`, empty by default. `Act.sent`
keeps it (law 54's digest covers what she sent, K288). `contentOf` (`:1276`)
does not hold it, and no definition of the judge reads it.
`Act.withBasedOn` (`LawsDefs.lean:397`) sets the act's field.

**Laws.** 39: "`:based-on` is kept on every act, and a read can give it back.
It is a map from an id to a whole number and holds nothing else … The code
checks that form and holds it against nothing". **Must not open:** a voice
or a cover of one exact act now fits the act under any `:based-on`; that is
the law (it is outside the content), and it is why the field may hold no
free content. **Closes** K348, D3 of `forms.md`. **Guards:** none.
**Contract:** the `idsOf_*` lemmas gain one for the new field.

### D6. No party is everyone

**The change, with the fewest matches touched.** `Party` (`:111`) gains
`everyone`. It never sends (`Backed` refuses it as a sender) and holds one
kind only, a give: `payloadOk` (`:1644` on) refuses it as the holder of
anything else. Three readers take "held by her or by everyone": `stood`
(`:957`), `maySee` (`:998`), `seesItem` (`:1006`). `startBacked`'s give
(`:1798`) gains one arm: to everyone, the source she stands on is her own
ownership (`it.kind == .ownership`, with `ownerGives`), so a right to give
does not reach it. `endBacked`'s `.holder` (`:1713`) stays an equality with
the sender: nobody ends it as its holder; its giver and any one owner do.
Nothing is lent to everyone, and nothing is lent from a right everyone
holds (row 1 for the ledger). `Party.code` gains a case.

**Laws.** 24: "The right to give reaches named parties. Giving to everyone
is apart from it: until a permission can carry that, only an owner gives to
everyone." **Must not open:** rule 1's first cause: a lend to her own agent
from what everyone holds would put everyone at the root of a chain, and
`rootHolder`'s readers (`actRoot`, `writerOf`, the invariant "the top of
every lend chain is a person's item") would count borrowers together; so
that lend is refused. **Closes** line 7 of the sitting. **Guards:** none.
**Contract:** `starterOk` (the give), `enderOk` (`:348`).

### D7. A use is not kept: a voice, and a cover of one exact act

**Wrong.** `State.take` (`:2328`) ends only what the act names. Under
`Table.v5` an act's own items are named by their place inside a content
(`Id.inAct`, `:1250`), so the same content under a new pick is a new act
with new ids, the voices still stand, and `Right.reaches` (`:1287`) still
fits. Both **[Lean]**, items 1 and 2 at the top. Edition 2 was safe only
because the content held the ids the act wrote.

**The change.** A taken act ends what it used: `State.take`'s `ended` also
takes (a) each voice the act stands on that agrees to this act
(`.names (contentOf a) _`), and (b) each right it stands on that a start
names as its source and whose right now (`rightNow`, `:945`) covers one
exact act, and each right above it in its chain of lends whose cover is
that exact act.

**Laws.** 53: "A voice is used up by the one act it lets through, whoever
sends that act: once that act is taken, the voice counts for nothing more."
26 to 28 November, entry 1, with law 26: "Ended is ended: giving again is a
new permission with a new id". **Must not open:** a refused act, and an act
only answered, use nothing (law 2). A give made from a used cover stands
(law 26); what was lent from it falls (law 25). A used voice still answered
her challenge when it was taken. Rule 1: a used right is in `ended`, so
`stands` and `chainLive` read it as ended everywhere; a hand has no cover.
**Closes** the review's B9 and its row of `R5/faults-before-act-1.md`; the
core's half of K339 (new). **Guards:** `readNeon3Twin`
(`Edition3Pairs.lean:1211`) holds the first use only; Edition4Pairs: both
scratch histories, each with its last act refused. **Contract:**
`take_ended` (`:824`), `step_of_taken` (`:804`), `Line.step_state`.

### D8. K217: the table lacks two kinds

`Kind` (`:255`) gains the door's pace of making lanes (law 55: "by a number
in the base's policy") and the door's distances (law 58: "The distances are
data"; law 9 lists both). In `Table.v3`, so in `.v5`, each sits as `cap`
and `lendMax` do (`:2696`): `startedBy := .winningOrHanded`, `sits :=
.policy`, `level := .is 1`, `lasts := .untilReplaced`, `baseOnly := true`.
The pace holds one number; the distances hold three (`Door`, `:2888`:
behind, ahead, lag), so `Body` gains one case. `policyOf` keeps the latest
of each. No verdict reads either. `Kind.inThePolicy` (`LawsDefs.lean:68`)
and `Kind.readByPolicy` (`Reached.lean:132`) name them. It must be `.v3`
too: `.v5` is `.v3` with made ids. **Closes** `next-edition.md` line 21.
**Guards:** none (the harness's sentence 7). **Contract:** none.

### D9. What a content holds beyond what was agreed

- *The holder* (K347, D2 of `forms.md`). `payloadOk` takes a row of any
  holder (`:1642`; **[Lean]**, item 3): a row's holder is its sender. And
  `bodyAll` (`:1266`) writes each holder into the content, so an owner act,
  whose owner state is held by its sender (`:1682`), is one content per
  sender, against law 53's "whoever sends that act". In `contentOf`, a
  start whose holder is the act's sender is written with one fixed
  placeholder; any other holder is kept.
- *A payload not of its kind* (the core's half of K343). The catch-all arms
  of `payloadOk` (`:1696` to `:1702`, and `keyLeave` `:1678`) take a
  `.names` payload; they take a body only. The store's form already refuses
  it (brief A).

**Must not open:** a voice for an owner act now fits the same act from
another owner; that is Q13. **Contract:** `startBacked_payloadOk` (`:224`).
**Guards:** none.

The rest of `forms.md`, each with whose it is: G1 (K345), the core's, D4,
no form changes. D1 (K346, K324), the store's (A2's N1, made): the core
already names own items by place. D3 (K348), the core's, D5. A hand lent to
her own agent has no stored form: the store's, a later list of fields, not
on act 1's road. `stops` as one word: the store's, narrower, not missing.
The four that wait (a cause, a row's digest, a stored rule): the store's,
by `shapes.md`'s own word.

### D10. A base act is stamped at a point that does not exist yet

**Wrong.** `baseStep` (`:2487`) stamps `x.2.length`; `BaseRecord.at`
(`:2243`) clamps it to the newest, and the record keeps the number, which
reads a newer policy once a later act adds a point. **The change.** The
stamp is the newest point that exists, `x.2.length - 1`; `nextActAt`
(`NextAct.lean:13`) and `Act.atBasePoint` follow. **Laws.** 5: "It stamps
only a base point that exists"; 7: "A base point counts the base's taken
acts that changed its policy or a person's record"; 2. **Closes**
`next-edition.md` line 30, K344 (the core's of its two mends; the statement
then stands). **Unblocks** `aTakenWriteIsWithinTheLimitInForce`: the step
of its `#eval` history that turns is the read of the agent's row at its
kept point, which now reads the policy the verdict read. **Guards:** none
(`proofs/.lake/scratch/B_Judging/p2base.lean`). **Contract:**
`judge_congr_base` (`:787`), `stamp_base_le_judgingPoint`. Statements that
write `b.length` themselves (A, B, F, G, U) change with it.

### D11. What a limit counts (C13, again)

- `Table.v3`'s `countHeld` (`:2734`) is on: `countFor` (`:2206`) counts what
  stands. Law 51: "The code holds no lifetime total for a lane." It turns
  `theCodeHoldsNoLifetimeTotal_false` at its fifth act: after two gives are
  ended nothing stands, so the third give is under the limit of 2.
- The refuser (`:2102`) adds the act's counted starts
  (`(a.starts.filter (·.kind.counted)).length`), not every start. Law 19. It
  turns `oneCountAppliesToEveryParty_false` at its last act: an upload is
  one row and one hold, one counted.

**Must not open:** rule 1's second cause runs the other way: the count now
reads `stands`, so nothing ended is counted. **Closes** lines 19 and 26,
K334, K340. **Guards:** `LawsPairs/J_Limits.lean` J4 `hLife`,
`LawsPairs.H4` `hL`. **Contract:** `limitObjects` (`:473`),
`refuser_limit_iff`, `judge_refused_limit_iff`. Build F's count moves.

### D12. A receipt goes to whoever the act is counted to (C12, again)

`Line.seenBy` (`:2524`) reads `j.root`. **The change.** Law 40's list: the
receipts of the acts she sent, of an agent's acts counted to her, and every
receipt for an owner. `seenByParty` (`:2533`) the same. It turns both
`U_NonInterference` theorems at the read of `reactRow`'s receipt: the act's
sender is a stored reaction, so person 4 no longer reads it and the two
lines read alike. **Laws.** 40: "by its sender, the lane's owners and, for
an agent's act, the person whose agent it is (law 60), and by nobody else."
**Closes** line 22, K336; narrows K278. **Guards:** U4's history.
**Contract:** none (a read, not the judge).

### D13. What she may name is held to every right she holds (C4, C5, again)

`judge`'s test of what an act ends (`:2287`) and `namesHers` (`:1109`) read
`seesItem`. **The change.** Both read a see drawn only from the ids the act
names: her ownership if she stands on it, a part's see from `stood` (as
`viewOf` `:2220` does), a giver's or lender's see only by an id in
`standsOn`; her own item by being its holder. It turns the B theorem at
person 4's end of `R1`: with or without the see she does not name, the
answer is `.refused .live`. **Law.** 59: "A verdict reads her standing from
those ids and nowhere else". **Must not open:** no verdict moves from
refused to taken; some refusals move from `.backed` to `.live`, and a pair
that expects `.backed` for an owner who names no ownership turns.
**Closes** line 24, K338. **Guards:**
`proofs/.lake/scratch/B_Judging/r4break.lean`. **Contract:** `refusedLive`
(`:643`), `refusedLive_eq_false_iff`, `judge_refused_live_iff`.

### D14. Her clock reads an item's holder, not the act's sender (C15, again)

`stoppedBySent` (`:1382`) matches the pair's party, which `fixedActsOf`
(`:2304`) fills with the item's holder. **The change.** It matches
`Sent.who`, the act's sender, with the kind. `Sent` keeps both, so a
setting that lets a lent voice count can be added later without a new
stored fact. **Law.** 21: "Any taken act of hers on the fixed path stops
the clock". **Closes** line 31, K349. **Guards:**
`proofs/.lake/scratch/arbiter/Arbiter.lean`; `Edition3Pairs.lean:1321`.
**Contract:** none.

### D15. The statements' shared definitions lag the core

- `State.rowsFor` (`LawsDefs.lean:330`) takes the act and gives the rows by
  a see the act names (C's `StoredCode.rowsNamed` moves here). Line 18,
  K333.
- `Policy.sameFor` (`:236`) asks of agents only those the act names (A's
  `sameByLaw3` and `Act.agentsNamed` move here). Line 20, K335.
- `Reached.lean` gains a reached world: a reached lane run by `World.step`
  from no bytes. Line 16, K331.
- `NextAct.lean` freezes with the core this time. Line 15, K330.

**Guards:** `k275Red`/`k275Twin` (`Edition3Pairs.lean:313`) turn.

### Lines of the page, not causes

- K316 (line 8) and K325 (line 9): the guards' (`k309bRed`, `k308Red`). Red
  first turns them; the core stays.
- Lines 10 to 13: closed before run 4's freeze.
- **The runner's three picks stand.** `Table.madeIds`: D7 and D9 rest on it.
  Statements of `Table.v5`: D4, D8 and D11 change `Table.v3`, and `.v5`
  with it; K342's restatement uses it. The builds under one table through
  A's door: D8 gives it the two kinds F holds; D11 moves F's count.

## 1. The 10

| Row | Statement (section) | Goes to | The mend, in one line |
|---|---|---|---|
| K334 | `theCodeHoldsNoLifetimeTotal` (J) | D11 | the statement stands |
| K336 | `nonInterference` (U) | D12 | the statement stands |
| K336 | `nonInterferenceForNamesNotHidden` (U) | D12 | the statement stands |
| K337 | `nonEscalation` (T) | the statement | part 1 is said of the act as the record keeps it, `backedByTheirOwners l … (Table.v5.idsOf a)`, and "starts no voice" by kind, `st.kind != .voice` |
| K338 | `aVerdictReadsHerStandingOnlyFromTheIdsItNames` (B) | D13 | the statement stands |
| K339 | `aVoiceIsUsedUpByTheActItLetsThrough` (D) | the statement, and D7 | said of an act that cites a voice: once it is taken, no later act at that line that stands on one of those voices is taken. The row's "the statement's" is right of the text and not of the core: **[Lean]**, item 2 |
| K340 | `oneCountAppliesToEveryParty` (H) | D11 | the statement stands |
| K341 | `whatAClosedLaneTakes` (D) | the statement (line 6), on D4 | a taken act at a reached closed line starts only a challenge, an "I am here", a voice (any voice), a narrowing, or the owner state of a removal by silence or of switching the timer on; it ends no "open", and no ownership unless it is a removal by silence |
| K342 | `aClosedLaneStaysReadable` (D) | the statement | said of `Table.v5`, not of every table |
| K343 | `anActThatTakesTPassesInOneWay` (D) | the statement | "starts no voice of its own" by kind, `∀ st ∈ a.starts, st.kind ≠ .voice`; D9 closes the core's half |

None of the ten is false only at a state no lane reaches
(`R4/lawscheck-report.md`, rule 4: 0 of 10).

## 2. The 16 stuck

Only the first died by evaluation. A lemma named here that `Contract.lean`
does not hold is added before the freeze if the contract's session can
have it; if not it goes in `Proofs/Ed4/Invariants.lean`, which is not
frozen.

| | Statement (section) | Route | Tier |
|---|---|---|---|
| 1 | `aTakenWriteIsWithinTheLimitInForce` (B) | D10, then `judge_taken_refusal` with `limitObjects`, and one invariant: every entry of a reached record keeps a point that existed when it was judged. Never `decide` on the history again | B's prover |
| 2 | `aStoredRuleCanOnlyRefuse` (C) | a new lemma: the judge is unchanged by one more started item that the act does not name and nothing named hangs on; no lend cycle is had (`sound_reached_of_v5`) | the stuck tier |
| 3 | `anOwnerActIsJudgedByTheStateItLeaves` (D) | a new lemma `tBacked_iff`; then `Backed_iff`, `starterOk_winning`, `starterOk_ownerAct`, `endBacked_iff` | D's stuck |
| 4 | `aWellMadeStateStaysWellMade` (D) | the invariant `everyReachedStateIsWellMade`; its first case is the empty line after D1 | the contract's session, before the freeze |
| 5 | `aRemovalBySilenceIsTaken` (D) | as 3, with `levelAt_of_levelZero` and a lemma that `removesBySilence` gives `bySilence` | D's stuck |
| 6 | `theOwnerStateSaysWhoOwns` (D) | the invariant `ownersAsSaid`, as 4 | the contract's session |
| 7 | `anIAmHereIsTakenWhileSheOwns` (D) | `judge_taken_iff` built forward: `liveWith_iff`, `starterOk_herself`, `refuser_none_iff` at level 0 | D's prover, part 3 |
| 8 | `aNarrowingKeepsTheIdAndCapsWhatWasLent` (E) | two invariants had (ids differ, what hangs comes from an earlier item) and one new: a lend sits on its source's part | E's prover |
| 9 | `anOwnerCountsOnce` (F) | `tBacked_iff` and a lemma that `weightOf` counts a person once; no congruence of the judge is needed | F's prover |
| 10 | `anActOnAPartOrThePolicyIsUnsigned` (F) | `Backed_iff`'s signing conjunct with `unmadeNoOwnership_reached` (had); D1 changes `mustSign` | F's prover |
| 11 | `noRightReachesThePolicyOrAPersonsRecord` (F) | `rightOn` for the first half; the lemma of 2 for the second | F's prover |
| 12 | `aVerdictNeverReadsThroughLayers` (G) | the lemma of 2, and `chainLive` unchanged by more fuel | G's prover |
| 13 | `storedCodeWritesOnlyWhereItsCauseSat` (H) | a new invariant over every release of a reached state, then `Backed_iff`'s cause conjunct | H's prover |
| 14 | `aHoldIsMadeOnlyByUploading` (I) | D3, `rootHolder_person_reached` (had; D6 keeps it true), the reached world of D15 | I's prover |
| 15 | `bytesAndAVaultEntryAreErasedByTheirPersonOrByT` (I) | `endBacked_iff` with `tBacked_iff` | I's prover |
| 16 | `aSettingAboveTheCapIsKept` (J) | point 3: a lemma that the judge does not read the number of a limit or a setting it starts, for an act that stands on no voice and no cover of one exact act | J's prover |

By route: a cause with the contract 1; an invariant of `Reached.lean` 2;
the contract built forward 4; a congruence of the judge 5; an invariant
with the contract 4.

## 3. The two roads

| Section | Road | Why |
|---|---|---|
| A_Record | full | D15 restates `aVerdictReadsOnlyThePersonsItNames`; D10 changes the statements that write `b.length`; law 57's words |
| B_Judging | full | D13 turns its statement; D1 restates `anActComesThroughALiveSignInWay`; D2 `anIdIsMadeForItsLane`; D10 |
| C_StoredCode | contract | laws 6, 11 to 15 unchanged; no cause turns a statement; its one stuck goes to the stuck tier |
| D_Owners | full | four restatements (K339, K341, K342, K343); laws 16, 20, 23, 53; D1, D4, D7 |
| E_Permissions | full | law 24; D6 (`whoMaySee`, `eachOfTheFourCanEndAPermission`); D7 (`aPermissionIsEndedByOneOfFour`) |
| F_Identity | full | laws 31, 56; D1 (the first key, the lock: a new statement); D8 (`everyKindSitsWhereTheTableSays`) |
| G_PartsReading | full | laws 39, 57; D5 (`theCodeDoesNotCheckBasedOn`); D12 (the receipts); D15 (`rowsFor`) |
| H_Reactions | full | D11 turns `oneCountAppliesToEveryParty` |
| I_Beside | full | law 47 (D3); D15 says its three of a reached world |
| J_Limits | full | D11 turns `theCodeHoldsNoLifetimeTotal`; law 49's words |
| S_DualSilence | contract | laws 17, 18, 21 unchanged; the math of families, which no cause touches |
| T_NonEscalation | full | K337's restatement; laws 24, 53, 56; D1 (`takesT`) |
| U_NonInterference | full | D12 turns both; law 39; D6 (what is hidden) |

## 4. The order of mending

1. **D2, D6, D5, D8**: each changes a type (`State`, `Party`, `Act` and
   `Body`, `Kind`); everything after reads them.
2. **D1**: needs D2; before whatever reads the base's start.
3. **D10**: the base's stamp, on the new start.
4. **D9, D4, D7, D3, D11, D13, D12, D14**: bodies of definitions, each
   apart from the others. D9 before D7 (a use is read by content).
5. **D15**, last: it reads the core as mended.
6. `Reached.lean`'s invariants and `Contract.lean` again, with the lemmas
   section 2 names; then the ten against it (change 2).

## 5. Left out of this edition

Each is a line for `R5/next-edition.md`, in `COMMON.md`'s form.

- map · stage 1 · laws 11 to 15 · K274 · the core holds no interpreter and no runner, so C's four statements stand off it and a part's rule cannot read `:based-on` (law 39) · in the readers' diff: no · one person and her agents reach it: not checked · wrongly takes an act or touches a stored form: no
- map · stage 1 · laws 40, 43 · K278 · whose a stored reaction's count and refusals are waits on the interpreters (section L); D12 only stops the lender reading its receipt · in the readers' diff: yes · one person and her agents reach it: no · wrongly takes an act or touches a stored form: no
- map · stage 1 · law 49 · C22 (K270) · the code holds no ceiling on the work of one turn (`Code.turnMax`): a turn is the door's or the runner's · in the readers' diff: no · one person and her agents reach it: not checked · wrongly takes an act or touches a stored form: no
- map · stage 1 · law 46 · C21 (K271) · `World.step` keeps any bytes beside a taken hold, whatever digest its row names; it needs a model of a salted digest · in the readers' diff: no · one person and her agents reach it: not checked · wrongly takes an act or touches a stored form: no
- map · stage 1 · law 55 · K280, second half · a lane's id is a number, not made from its maker and her pick (`Store`, `Whole`, `Arrival`); D2 gives a line its number and no more, since a store keyed by maker and pick changes every history that makes a lane, so `aLaneIsMadeOnce` stays half said; the gate's rule is brief H's sentence (`R5/faults-before-act-1.md` had the core's half in edition 4) · in the readers' diff: yes · one person and her agents reach it: yes · wrongly takes an act or touches a stored form: yes
- map · stage 1 · laws 29, 54 · K329 · a see that covers one exact act shows neither that act nor its id (`seesItem`, `Line.seenBy` serve a row only by see of its part) · in the readers' diff: yes · one person and her agents reach it: no · wrongly takes an act or touches a stored form: no
- map · stage 1 · laws 18, 21 · K319 · a challenge is held against her ownership (`timedOut`, `challengesOwnership`), so an owner act that seats her again under a new id clears it; the mend reads her seat back through the act that replaced it · in the readers' diff: no · one person and her agents reach it: no · wrongly takes an act or touches a stored form: yes
- map · stage 1 · laws 21, 58 · new (K017) · `timedOut` adds no margin for the door's two distances (`Core.lean:1387`), where law 21 says her time runs out only when "the set time, plus the two distances" has passed; D8 puts the distances in the policy and no verdict reads them yet · in the readers' diff: no · one person and her agents reach it: no · wrongly takes an act or touches a stored form: yes
- map · stage 1 · law 24 · D6 · the place in a permission that lets someone who is not an owner give to everyone is a later list of fields (`R5/later.md`) · in the readers' diff: yes · one person and her agents reach it: no · wrongly takes an act or touches a stored form: no
- map · stage 1 · law 26 · K350 · who gives an ownership is drawn from the act that started it when a read needs it · in the readers' diff: no · one person and her agents reach it: not checked · wrongly takes an act or touches a stored form: no

Reported, not a line of the core's: a hand lent to her own agent has no
stored form (`shapes.md`; the review, "For brief H and for the core").

## 6. For the ledger

Where two laws pull apart; the map picked the reading that refuses, and
each is his to turn.

1. Law 24, "lending what one holds to one's own agent or run (law 60) comes
   with holding it", against law 44, "no shared pool exists that one party
   can drain for the others": on a right everyone holds, every borrower
   would be counted to one root. D6 refuses a lend from it.
2. Law 28, "A permission can be ended by its holder", against law 24's
   holder who is everyone: D6 lets nobody end it as its holder.
3. Law 60, "Until it is kept for an agent, a lend to that agent is a lend
   to someone else's agent", against laws 43 and 47, "for a run … the
   person at the root of its lend": the core has one party for an agent
   nobody keeps and for a run. Its count goes to itself (C12), its bytes to
   the root of its lend (D3). Section L holds the open line.
4. Law 16, "She must have signed in first", against law 23's first owner:
   once the lock has closed, is she seated again without having signed in?
   D1 says no.
5. New, for a row of its own: under `Table.v5` a voice is not used up by
   the act it lets through (**[Lean]**, item 2; D7). One person reaches it
   (one owner alone, T of 1, run), and it wrongly takes an act: both halves
   of the cut of 16 December. It holds act 1 only if the store shares it:
   whether brief H's gate uses a voice up was not read
   (`R5/H-design-note.md` is another session's).

Already rows, no new one: law 40's "and by nobody else" against law 43's
"she answers for it" for a stored reaction (K336, K278).

**Theirs, each a default kept as data:** whether a right given to everyone
carries the right to give it on (the owner's, as she writes the give); what
stops a challenged owner's clock, a lent voice among it (the owner state,
law 17; default: her own taken acts, D14); who is the writer of an agent's
bytes in one part (a setting of the part when uploads are built; default:
the agent's person, D3); what a limit counts (K218: items started, and by
D11 those that stand).

## What was assumed

- The histories of the `_false` theorems are as `next-edition.md` and the
  ledger give them; the step each cause turns is worked by hand from them.
- `tBacked_iff`, the congruence of the judge and the other lemmas of
  section 2 are named from the reasons LawsCheck gives; none was tried.
- D6's three readers are all that must take "or everyone": found by reading
  the windows above, not by a search of every match on `Party`.
- D1's cost on the pairs is read from `Reached.lean` and from how
  `ReachedExamples` and `Edition3Pairs` name ids; the `LawsPairs` files
  were not opened.
