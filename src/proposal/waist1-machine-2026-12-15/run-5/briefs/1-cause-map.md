# Stage 1: the cause map of edition 4 (fable, xhigh; 30 minutes, 40 tool rounds)

Read `R5/briefs/COMMON.md` first. You write one page and change no Lean.

## Goal

Run 4 mended the core by cause and froze edition 3 at `af839ec6`. After
the freeze, provers and breakers still found 10 statements false of it and
left 16 stuck; 27 lines of changes went to `R4/next-edition.md`. Sid has
since answered sitting 3 and the laws stand at their sixth pass. Your page,
`R5/cause-map.md`, sorts every known fault of edition 3 by its cause, so
that the mend closes each cause once, the guards bite on each, and every
later breaker and prover can tell a known fault from a new one (rule 6).
It also sorts the thirteen sections into two roads (change 3), so stage 3
spends a breaker only where something changed.

## What exists

- `proofs/LAWS.md` at its sixth pass (1,005 lines), the authority. Its
  last section, "The sixth pass, 16 December" (line 943 on), holds Sid's
  words and what changed: laws 16, 20, 23, 24, 31, 39, 47, 49, 53, 56, 57
  and sections K and L. `R5/sitting-3-answers.md`, "The answers, in
  short", the lines and A, B, and "For the core's fourth edition" (line
  393 on): what this edition must hold. `R5/M-edition-4.md`, "What Sid
  decided for this run".
- `R4/next-edition.md`: the 27 entries (31 lines) the frozen core still
  needs, each with its law, cause and tags.
- `R3/ledger.md`, "Run 4's rows" (line 412 on) and the rows K316 to K350
  (row K*n* at line 41 + *n*), each with its mark; K217 (line 258): the two
  kinds build F holds and `Table.v3` lacks (the door's pace of making
  lanes, law 55; the door's distances, law 58).
- `R5/faults-before-act-1.md`: which of run 4's faults hold act 1 and
  where each mend goes. The store's mends (briefs A, H, the callers) are
  not yours; the core's half of each row is.
- The 10 proved false: `R4/lawscheck-report.md` ("Proved false"), each
  `_false` theorem in `proofs/Machine/Proofs/Ed3/*.lean`, whose proof holds
  the history; `R4/MORNING.md` section 4 gives each with its smallest
  history and its ledger row (K334, K336 twice, K337 to K343).
- The 16 stuck: `proofs/Machine/Proofs/LawsCheck.lean` (the list as it
  stands, each with its reason), `R4/lawscheck-report.md` ("Stuck", of an
  earlier count of 20), the reports `R4/sections/*-prove*.md`,
  `R4/sections/D_Owners-stuck*.md`, and `R4/START.md` 22:55 to 23:44.
- The forms: `R4/forms.md` (the act's fields the core reads against the
  store's act form; D1 to D3, G1, the five not kept) and
  `R4/night/act-door-review.md`, sections "What the judge reads" and "For
  brief H and for the core".
- Edition 3: `proofs/Machine/Core.lean`, `LawsDefs.lean`, `Reached.lean`
  (it starts the base from `State.base3`), `Contract.lean`, `NextAct.lean`;
  `R5/core-digest.md` (every definition with its line; if it is not on
  disk yet, `R4/core-digest.md`, and check lines against the file).
  `R4/cause-map.md` (edition 3's causes C1 to C24, their ids and changes)
  and `R4/mend-report.md` (what the judge reads).
- `R5/briefs/3-sections.md`, if it is on disk when you reach the roads:
  the thirteen sections with their laws and statements. If it is not, the
  table of `R4/briefs/3-sections.md` gives the same sections and laws.

## The page

**Causes.** An id each (`D1`, `D2`, …; not `C`, which is edition 3's),
that every later session cites. Where an edition 3 cause stands again,
name its `C` id. For each:

- what is wrong, in which definition, at which line of `Core.lean`,
  `LawsDefs.lean`, `Reached.lean` or `NextAct.lean`;
- the change, as the text of the new definition or a rule exact enough to
  write it from;
- the laws it rests on (number and words, at the sixth pass), and what it
  must not open. The two causes of run 3's rule 1 (a hand lent to a
  person's own agent; a draft lane that counts an ended right as standing)
  are read against every change that touches a lend, a draft lane or a
  hand;
- the `next-edition.md` entries and ledger rows it closes;
- which `_false` theorems it must turn, which stuck statements it
  unblocks, and which guards exist for it (in `Edition3Pairs.lean`,
  `LawsPairs/`, or none yet);
- whether `Contract.lean` must change with it: name each contract lemma
  whose unfolded definition the change touches.

**Each of these is a cause or a line of the page, with its change:**

1. **The base's first acts are judged** (answer B, road (b); laws 16, 23,
   31, 56 at the sixth pass). The core no longer starts the base from a
   given state (`State.base3`). Write the acts in order, and for each:
   what it is, who sends it, signed or not and with what, and which law
   lets her: her first key, unsigned as any first key is; her seat and the
   base's first owner state, signed with that key; then, as Sid was shown,
   her voice and the act that adds the first sign-in way. Until the base's
   policy holds a sign-in way her acts in the base carry a sign-in outcome
   that names the deploy in place of a sign-in way. The rule of that
   outcome is a lock that closes once: taken only in the base, only from
   the base's first owner, and only until the base's policy has ever held
   a sign-in way; once one is added, the deploy outcome is refused for
   good. `:system` sends nothing. Say what of `State`, `Reached.lean`
   (its start) and `NextAct.lean` this changes, and what "has ever held"
   needs the state to keep.
2. **K318** (answer A): the writer of bytes an agent uploads is the person
   whose agent it is (law 47 at the sixth pass); a run's bytes stay with
   the person at the root of its lend.
3. **A closed lane takes any voice** (line 6, law 20): a voice by itself
   changes nothing, the act it is for is what is judged. The core no
   longer sorts a voice by what it is for (`contentLevel` no longer decides
   what a closed lane takes); a closed lane also takes the narrowing of a
   permission (K321). K341's statement is said again: give it.
4. **`:based-on`** (law 39; K348; line 2): per act, outside the content, a
   map from an id to a whole number.
5. **Giving to everyone** (law 24; line 7): apart from the right to give;
   until a permission can carry it, only an owner gives to everyone. The
   core has no party that is everyone: say how it gains one, with the
   fewest changes to `Party` and the definitions that match on it.
6. **A cover of one exact act is used up by the act it lets through** (26
   to 28 November, entry 1; the review's B9 in `R5/faults-before-act-1.md`;
   `Right.reaches`).
7. **K217:** the table gains the two kinds F holds and the machine lacks.
   Say for `Table.v5` (and `.v3`, if it must) what each kind is and where
   it sits.
8. **The forms' gap and differences** (`R4/forms.md`; K345 to K348; K346
   with line 4: inside what a voice agrees to, an act's own items are
   named by their place): for each, a change of the core, a change of a
   statement, or "the store's" with why.
9. The runner's three picks of run 4 (`R4/MORNING.md`, section 8) stand:
   `Table.madeIds`, statements of `Table.v5`, the builds held under a
   table through A's door. Do not reopen them; name any cause they touch.

**Then:**

1. **The 10, one row each:** the statement, its section, its ledger row,
   and either a cause (its id) or "the statement", with the restatement in
   one line, as the statement's mend will write it. K337, K339, K342 and
   K343 are the statement's by their rows; K341 by line 6; say so or say
   why not. A statement false only at a state no lane reaches is "the
   statement" (said of reached states).
2. **The 16 stuck, one row each:** a route (the cause, invariant or
   contract lemma that unblocks it, and the tier that should take it) or a
   reason other than "ran out of memory or time". By change 6, a statement
   whose proof died by evaluation gets a route through the contract or an
   invariant, never the same tactic again.
3. **The two roads** (change 3), one row per section of the thirteen:
   **the full road** (mend, break, mend, prove) if the map names it (a
   cause turns one of its statements, a restatement falls in it, a
   sixth-pass law it reads changed its words) or its statements' text
   changes; **the contract road** if its proofs only stopped building
   because the core's definitions moved. Give the reason in one line. The
   runner reads this table to set stage 3.
4. **The order of mending,** with why (a cause that changes a type first;
   the base's first acts before what reads the base's start).
5. **What is left out of this edition, and why** (the interpreters, K274
   and K278, and anything else), each as a line the mender copies into
   `R5/next-edition.md`.
6. **For the ledger:** a place where two laws pull apart is a row for the
   ledger, not a choice of the map's. One line each, with the two laws'
   words. A choice that is for those who use Softland (a default kept as
   data) is named as such, with its default.

## The judge

`proofs/LAWS.md` at its sixth pass, for what each change must do. Where
you claim a cause turns a `_false` theorem, name the step of its history
the change turns. A claim you checked in scratch Lean
(`proofs/.lake/scratch/map5/`, run with `lake env lean` from `proofs/`;
no `lake build`) is marked so; the rest is worked by hand.

## Files you may write

`R5/cause-map.md`, scratch under `proofs/.lake/scratch/map5/`.

## Recorded

Rule 1, at the top of the page: the number of causes; for each, how many
of the 10 it must turn and how many of the 16 it unblocks. Change 3: the
count of sections on each road.

## Reply

At most ten lines: the number of causes, how many of the 10 go to a cause
and how many to their statement, the 16 by route or reason (counts), the
sections on each road, what is left out, the rows for the ledger.
