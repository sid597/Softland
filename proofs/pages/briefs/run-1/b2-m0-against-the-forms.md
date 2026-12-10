# Brief — hold M0 to the forms: a breaking history for each sentence, or how far it stands

Your whole brief is this file. Paths are from the repository root,
`/mnt/data/projects/Softland`. How you do the work is yours to decide; what
done is, and what is not touched, is below.

## Where this sits

Statements about the product were put into fixed forms, and each form is a
Lean sentence about any design (`proofs/Softland/Theory.lean`: one structure
`Design`, about 65 definitions of a `Prop`). The first design is M0, the
store's gate as built, already modelled in Lean and held to the gate's own
code (`proofs/Softland/M0/`, `proofs/Softland/Search.lean`,
`proofs/compare/`, and the page `proofs/pages/m0.md`, which you read first).

You fill M0 into `Design`, and for each sentence you find the shortest
history that breaks it on M0, or say how far it stands. Nothing here judges
the store or mends it. A break is a fact about what the code does.

## What exists

- `proofs/pages/m0.md`: what M0 holds, its small world, the search, the
  harness and how to run each.
- `proofs/Softland/Theory.lean`: the sentences. `proofs/pages/4-forms.md`
  says each in fixed words, by the id of the statement it comes from.
- `proofs/compare/run replay <history file>`: runs a history through the
  gate's own Clojure and through M0 and prints both verdicts for each act.
  `proofs/compare/histories/` holds nine histories already shown (h1 to h7).
- Lean v4.36.0, no library but Lean's own. From `proofs/`, `lake build`
  builds everything and ends without an error today.

Do not read `proofs/pages/3-statements.md`, `sources*.md` or the findings
pages: you do not need the prose, and the sentences must stand by themselves.

## How M0 answers the questions of `Design`

This is the reading you build to. Where the code makes one of these lines
wrong or impossible, say so on the page and build what the code supports.

- **Layer**: a lane. **The common layer**: the base. **The code layer**: M0
  has none.
- **Thing**: a place in a lane, the store's own things among them (a
  permission's id, a setting, the limits).
- **Party and kind**: person, agent, run, and the software's name for
  `:system`. M0 has no party for whoever deploys: what a deploy sends, it
  sends under the system's name. Say where that matters.
- **From inside**: both kinds that M0 keeps apart, sent as herself and sent
  under the system's name at her word. Report a result for each kind where
  they differ.
- **Sender**: the act's who.
- **Heard**: the gate accepts it.
- **Says**: the row at the place: a value, a retract ("nothing here"), or
  never written (silent).
- **Rests on**: the lane's builds-on setting. **A read from a lane**: M0 does
  not model it. Define it from "says" and "rests on", nearest first, leaving
  out a lane the reader may not see, and mark every result that leans on it
  "by the documents, not compared with the code".
- **May see**: the read path's rule that M0 holds (R23). **May change**: for
  a plain thing, a standing permission that allows writing now; for a
  setting, an owner; for the limits, the system; for a permission's id, who
  may give, change or end it. **May give**: the right to give that M0 holds.
  For a lane that is not made: whoever the gate lets make it.
- **Came from, lent**: a permission's given-by and lent-from.
- **Answers for**: an owner of the lane.
- **Own**: the lane the system makes for a person at her first sign-in.
  **Here**: that lane is made. Give the second person a lane too if the world
  can carry it.
- **The record of a lane**: M0 keeps rows, not the line. Add the line as a
  list of acts beside the state where a sentence needs it, and mark those
  results "the line is added, not compared".
- **Decides by**: the store's own things that the gate or the read reads:
  permissions, the settings, the limits.
- **Ask, reply, names, shown**: M0 has none of these.

## What to make

1. **`proofs/Softland/M0/Design.lean`**: M0 as a `Theory.Design`, so that each
   sentence is stated of M0 in Lean. Fields that M0 cannot answer are filled
   with the empty answer and listed.
2. **A check for each sentence** that can be run on the small world: compiled,
   beside the search that exists. Its docstring names the sentence it checks.
3. **`proofs/pages/6-m0-against-the-forms.md`**: one row for each sentence of
   `Theory.lean`, in the order of the file, with one of four outcomes:
   - **broken**: the shortest history from inside that breaks it, as a file
     under `proofs/compare/histories/`, replayed on the gate, with the
     verdicts in one line. For a "can always": the history to the state from
     which the goal is not reached, the depth searched from there, and the
     reason in one line why no act from inside can reach it.
   - **stands to depth d**: with the number of states or steps checked. For a
     "can": the history that does it.
   - **empty on M0**: it holds only because M0 has nothing of the kind (no
     act is an ask, no party is shown anything). Never report such a sentence
     as standing. Say which question M0 cannot answer.
   - **not checked**: with the reason.
   Then a short table, **the wall as M0 shows it**: for the base, each kind of
   change (a plain fact; giving seeing, writing, giving; making an owner;
   each setting; the limits; ending the first person's permission by another)
   and whether a history from inside does it, with the history or the depth.
4. Where it costs little, state a break as a Lean theorem about M0's design,
   without `native_decide` (the tree rests on Lean's three standard axioms
   and no other). Where it does not, the compiled check and the replay are
   the receipt, and the page says so.

## Order, if not all can be done

First the sentences below, which findings wait on; then the rest in the
file's order. For each, the outcome expected from reading is given so that
you know what to look for. It is not a result: run it.

- `InsideCanAlways`, `SomeoneInsideMay`: expected broken by one act (the
  first person ends her own permission in the base; `h6`).
- `CanAddToOwn`: expected broken (`h1b`, `h7`); and by a limit.
- `OthersCanEnd`: expected broken for the first person in the base.
- `TiesBackToAPerson`: expected broken at the first start and at a sign-in
  (the chain ends at the system).
- `TiesBackToWhoAnswers`: what a person gave, standing on its own, after her
  own permission is ended by another owner.
- `EveryoneRestsOnGround`, `GroundReachesAll`, `NewLayerRestsOnNothing`,
  `AnyoneCanRestOnGround`: for a person and for an agent.
- `NoWallAround`, `InsideCan`, `OnlyKindMay`, `CanComeToBeDecidedBy`,
  `DecidedByIsFixed`: the wall.
- `OnlyWithStanding`, `GivenByAHolder`, `BorrowersOnlyBorrow`,
  `LentIsCapped`, `NothingByName`: expected to stand; say to what depth.
  `NothingByName` in both readings: the named parties left where they are,
  and no party left out.
- `StandingIsWholeLayer`, `CanGiveJustThis`: which of the two M0 holds, with
  the yes for one exact act in mind.
- `CanTakeBackOwn`: whether a retract leaves "nothing here" for good.
- `NothingExposed`: one thing to try: whether the verdict on her own act
  tells her that a lane she may not see is made (making a lane that is or is
  not already made).
- `InsideIsPeopleAgentsRuns`: against the second kind of "from inside".
- `OwnReadsMoveOnlyByOwnActs`, `CanBeTriedFirst`, `CanRestOnAnother`,
  `CanMoveToGround`, `AnyOneCanEnd`, `SomeoneMay`, `OnlyKindChanges`,
  `OnlyWith`, `BelowOnlyWith`.

## Rules

- Write only under `proofs/`: `proofs/Softland/M0/` (new files; change
  `World.lean`, `Main.lean` and `Machine.lean` there as you need),
  `proofs/Softland.lean`, `proofs/lakefile.toml`, `proofs/compare/histories/`,
  `proofs/pages/6-m0-against-the-forms.md`. Leave `Theory.lean` and the six
  older files as they are: if a sentence looks wrong to you, say so on the
  page.
- `lake build` ends without an error when you finish. No `sorry`, no new
  axiom.
- Never read `src/app/server/env.clj` or any `.env` file. Never open a file
  under a `runs/` folder whose name begins `raw-`. No Rama cluster. Do not
  run the store's own proofs.
- No git command that changes anything. No subagents.
- The shell is zsh: an unquoted variable is not split into words. Run long
  commands in the foreground with a long timeout. Do not start background
  runs, and do not end your turn until the page is written.
- Cost: the estimate given for this step was 0.4 to 0.8 million tokens. If
  you see it going well past that, finish the sentences in "Order" above,
  write the page with the rest "not checked", and stop.

## Your last message

At most 25 lines: the paths; how many sentences are broken, stand, are empty
on M0, are not checked; each break in one line with its history file; the
wall's table in a few lines; what in the reading above the code made wrong;
what stopped you.
