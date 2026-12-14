# D · `path2/line-editions`: report

Written 15 December 2026 by the session that carried out brief D. Every line
is a session's. Nothing here is Sid's decision.

## Done

All sixteen sentences print `PASSED`. Each of sentences 1 to 14 went red on
at least one copy of the code with one rule taken out: 28 copies, all red,
none red by throwing (each check returned false on its copy). The proof
exits 0.

```
clojure -M:store -m softland.store.editions-proof
16 of 16 passed; 28 of 28 copies went red, covering 14 of the 14 sentences.
```

Files, all new, on branch `path2/line-editions` in
`/mnt/data/projects/Softland-path2-line-editions`:

- `src-store/softland/store/record/judged.clj`: the row, the record of
  arrivals, the record of act ids.
- `src-store/softland/store/gate/editions.clj`: the clocks, the judging
  point, the code's own checks (id, cause, place, slot, an act that does
  nothing), the table of editions, the step (`arrive`, `step`, `run`) and
  `replay`.
- `src-store/softland/store/gate/live.clj`: Live.
- `test-store/softland/store/editions_proof.clj`: the proof.
- this report.

No existing file changed. Nothing is wired into the module.

## What I read

`CLAUDE.md`, `src-store/CLAUDE.md`; `proofs/LAWS.md` (sections A to L
whole); `proofs/MACHINE.md` (whole); `proofs/Machine/Core.lean` (stamps,
act ids, items, `find`, `slotItems`, `isLatest`, `stands`, `namesOk`,
`liveWith`, `Live`, `placed`, `oncePerSlot`, `caused`, `reachedOf`,
`judgingPoint`, `judge`, `State.take`, `step`, `Judged`, `Line`,
`Line.held`, `Line.causeOk`, `Answer`, `Line.answer`, `Line.step`, `run`,
`baseStep`, the `Table` fields, `State.lane`, `State.base`, `State.base3`);
`proofs/Machine/Pairs.lean` (fixtures, sections 1 and 7, the pairs of item
9); `statements.md`; `run-2/mend-list.md`; `run-2/shapes.md` sections 3, 5,
6a, 6b, 7, 14; `PASS-3.md` L20 to L26; `gate/stamp.clj`; the head of
`gate/walk.clj`; the head of `pure_proof.clj` for the form of a proof.

**`run-2/mend-core-report.md` was not on disk**, at the start or at the
end. `Core.lean`, `Pairs.lean` and `Statements.lean` carry uncommitted
changes in the main tree. So I took the rules from the laws, from the brief
and from the mend list (items 1, 2, 3 and 6). I read the Lean as it stood on
disk and used it only to see how a rule can be computed and which answers
its pairs give.

## What I ran

- The proof, as above, from the worktree's root, several times while
  writing; the last run is the one quoted.
- A scratch check (not committed) that each of the 28 copies fails its
  check by value and not by an exception, and that the generated histories
  are not mostly refusals: over 10,000 of them, 18,849 arrivals were taken,
  34,479 refused by Live, 22,122 for doing nothing, 9,747 for an id not the
  sender's, 6,236 for the cause, 3,632 for the place, 2,833 by an edition's
  function, 520 for a slot; and in 2,000 of them 1,511 arrivals were
  answered as a repeat and 2,794 got the word for a used id. The copies
  that take out rules 3, 5 and 7 also make sentence 16 fail.

**How far sentence 15 reaches.** Some answers in those pairs are the Lean's
`Backed` (`R .backed`), which is not this build's. The proof gives the
pairs a stand-in edition function (`stand-in`) that does only what those
histories need: her sign-in way is live in the policy at the judging point,
she holds each right she stands on, an owner act or an end of a sign-in way
in the base has voices that reach T, and a removal by silence needs a
challenge that started the set time before now. So the pairs check the
clocks, the judging point, the position in the base, Live, the place and
the slot against the Lean, with `Backed` stood in. The Lean's `.code`
stands for the code's own words here (`:place`, `:slot`, and the rest). For
`theBaseAtItsOwnPositionDoesNot` both the page's histories (lines 697 to
699, with the position off and on) and the third pass's (lines 704 and
706) are run.

## How the step goes

For each arrival, in this order:

1. If its id is not made from its sender (`:made-by?`): refused
   `[:refused :not-her-id]`, a row in the record, nothing in the record of
   ids.
2. If the line holds its id: the same digest is answered `[:again
   <kept verdict>]`, another digest `[:used]`. No row, nothing changes.
3. Otherwise it is judged at its judging point, by the first that refuses
   of: an act that does nothing (`:does-nothing`); its cause (`:cause`);
   Live (`:live`); where it sits (`:place`); what it puts in a slot, and
   whether it names the item it replaces as its kind asks (`:slot`); the
   edition's function. A taken act starts its items, ends what it names and
   moves its own place's clock. The id, digest and verdict are kept, taken
   or refused, and a row is added.

Answers are `[:judged v]`, `[:again v]` and `[:used]`.

## Each input, an input and not decided

| Input | Default | Where open |
|---|---|---|
| `:made-by?`, the bytes of an act id | none: the caller must give one. The proof's id is `[sender pick]` | `LAWS.md` section L; `shapes.md` 14 |
| `:a-refused-act-uses-its-id?` | true | `PASS-3.md` L25 |
| `:refuse-an-act-that-does-nothing?` | true | `PASS-3.md` L20 |
| the cause's form `{:act :place :chain}`, `:made-from-cause?`, `:max-causes` | that form; none is made from its cause; nil, no length refused | `PASS-3.md` L26 |
| `:reaction?` | no party is a stored reaction. The proof's: `:reaction.<id>` | no party of today's store is one |
| a place | any value; `[:part <id>]` and `:fixed-path` are the two the laws name; `:sits :part` admits any part | `PASS-3.md` L22 |
| "or the fixed path" | a place with a clock of its own | law 57 failed step 0 |
| where an act that takes T sits | where the thing it ends sits | section L |
| `:kinds` | empty: every kind sits nowhere until the caller gives the table. The proof writes the rows it needs from `MACHINE.md` §11 | brief F's table |
| `:stands?` | started and not ended | brief B |
| `:stale-in-live?` | false | law 39 |
| the other two verdict functions | `:editions`, edition → function of the line, the act and the point | briefs B, C, F |

## Assumed, and not in the table of inputs

- **`:released?`**, a function of the line, the act and the place of its
  cause: whether it stands on a release from there. Default: never. Law 45
  needs it and no input gave it; what a release is, is brief B's.
- **`:base?`**, whether the line is the base. The position in the base's
  line is the act's `:position`, given by the gate; an act in the base
  without one throws. That is the gate's own fault, not something a sender
  can send.
- **An edition the gate does not hold.** An act whose judging point names
  an edition missing from `:editions` is refused `[:refused :no-edition]`,
  so that the gate stays total. See "For Sid".
- **The order of the checks.** The brief says Live first, then the
  edition's function. I put the act's own form (it does nothing) and its
  cause before Live, and where it sits and its slot between Live and the
  edition's function, as the Lean has place after Live. The order changes
  only which word an act that breaks two rules gets.
- **The words.** `:not-her-id`, `:does-nothing`, `:cause`, `:live`,
  `:place`, `:slot`, `:no-edition`, and `[:used]` for another thing under a
  used id. The Lean says `.code` for the first, third, fifth and sixth of
  them.
- **A slot** is a kind, a place and an item's `:slot`. "Must name" is
  `:naming :must` (an owner state), "may" `:may` (a row), "names none"
  `:never` (a rule, limit, setting). A start that breaks its kind's naming
  is refused `:slot`; one that names an item outside its own slot, or (for
  `:must`, or for `:may` with `:stale-in-live?`) one that is no longer the
  latest, is refused by Live.
- **The time coordinate** is in a point only on the fixed path, as the
  brief's forms say. The Lean keeps a time on every place's clock; no
  verdict reads a part's time.
- **Ending a slot item by name.** `MACHINE.md` §7 says slot items never
  enter ended. Live, as written in the brief and in the Lean, does not
  refuse an act that ends a row by name; who may end what is brief B's.
- **The digest** is given on the act. The proof's leaves out the stamp and
  the position.

## Missing shape

- **The chain of the held cause.** Rule 10 says that where the line holds
  the act that fired a reaction, its chain was one shorter. The row of the
  record (`{:act :digest :verdict :place :judged-at :door-time :who}`) and
  the record of ids keep no chain, so the gate cannot know it. That part is
  not written: the gate checks that the held act was taken and sat where the
  stamp says, and not its chain. The Lean checks it because its record keeps
  the whole act. Brief H's stored row, or the record of ids, would need the
  chain, or the gate would need the act itself.

## For Sid

Nothing is decided here. These are the points where the laws could not be
written as worded, or where the Lean and the laws differ.

1. **Law 2 against law 54** (L25, unanswered). A refused act changes one
   thing: its id is used. Written as L25 has it, with an input that turns
   it off.
2. **The order of rule 2 against the Lean.** Same order in both: the
   sender's half first (the act is refused, gets a row and uses no id), then
   the record of ids, then the cause, then judging. No difference.
3. **A cause in another lane needs a release.** Law 45: stored code run by
   the core writes only into the part it read; another part or another lane
   needs a release. The Lean (`caused`) believes a cause from another lane
   and asks no release of it. I followed the law: the act must stand on a
   release, which this lane can recognise but whose source it cannot check
   (law 3). L26's own trace ("writes into a second lane under a release")
   reads the same way.
4. **The longest chain of causes.** The Lean's `Code.maxCauses` defaults to
   0 and `Table.v3` sets 8, a session's number; the brief's default is no
   maximum. I followed the brief. Section L leaves the number open.
5. **An edition the gate does not hold** (law 6 with law 4). If a door
   stamps an edition that this gate's table lacks, any verdict now is one a
   gate that holds the edition might not give, so a second run after the
   deploy could differ. I refuse it, to keep the gate total. The other
   reading: a gate is always deployed with an edition before any door may
   stamp it, as law 58's assumptions on a door would then have to say.
6. **Law 57** failed step 0: "or the fixed path" was not in the question.
   The fixed path is a place with a clock of its own here, as law 7 has it.
7. **The base's position.** Law 7: "in the base, an act is judged at its
   own position in the base's line". What a base point counts is open
   (`shapes.md` 2b); here it is whatever `:position` the gate gives.
8. **Law 7 and an act that does nothing** (L20, unanswered). Without the
   refusal, anyone who has signed in moves a place's clock. Refused by
   default, with an input.

## The last commit

The commit that holds these five files; its id is in the reply to the
session that launched this build (`git -C
/mnt/data/projects/Softland-path2-line-editions log -1 path2/line-editions`).
