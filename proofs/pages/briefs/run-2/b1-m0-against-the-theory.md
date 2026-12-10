# Brief — hold M0, the store as built, to the theory of run 2

Your whole brief is this file. Paths are from the repository root,
`/mnt/data/projects/Softland`. How you do the work is yours to decide; what
done is, and what is not touched, is below.

## Where this sits

Statements about the product are Lean sentences about any design
(`proofs/Softland/Theory.lean`). In run 1 the store's gate as built was
modelled as M0 (`proofs/Softland/M0/`, page `proofs/pages/m0.md`), filled
into the structure `Design`, and each of 65 provisional sentences was held to
it (`M0/Design.lean`, `M0/Forms.lean`, the program `m0`, page
`proofs/pages/6-m0-against-the-forms.md`).

Since then Sid has set the statements and the theory was derived again: 76
sentences now (72 gathered in `Holds`, 2 in `Deploy`, and `TheirsToSet`,
`TightWall`), of which 21 are kept as they were, 19 changed and 36 new; of
run 1's, eleven are gone. `Design` gained seven questions. So
`M0/Design.lean` and `M0/Forms.lean` no longer compile, they are left out of
`proofs/Softland.lean`, and `lake build m0` fails.

You bring M0 back to the theory: it compiles again, and each of the 76
sentences has an outcome on M0. Nothing here judges the store or mends it. A
break is a fact about what the code does. This is not new research: most of
what M0 does is known from run 1, and the cheapest honest account is wanted.

## What exists

- `proofs/pages/m0.md`: what M0 holds, its small world, the search, the
  harness and how to run each. Read it first.
- `proofs/pages/6-m0-against-the-forms.md`: run 1's outcome for each of its
  65 sentences, and "Where the reading of the brief met the code".
- `proofs/pages/briefs/run-1/b2-m0-against-the-forms.md`, the section "How M0
  answers the questions of `Design`": the reading that run 1 built to. It
  stands for the questions that have not changed.
- `proofs/Softland/Theory.lean` as it is now, and `proofs/pages/4-forms.md`,
  which marks each sentence k (kept), c (changed, and by what) or n (new),
  and lists the ten that are gone.
- What changed in `Design`, as the maths side reported it:
  - Seven questions added at the end, none reshaped: `holds`, `number`,
    `closes`, `staysAt`, `saidAt`, `judgedAt`, `voice`.
  - `Alike` is now `Unchanged ∧ heard ∧ shown ∧ judgedAt`; `Unchanged` is
    new and compares the added questions too.
  - `NothingByName` asks for a third map (`onLayer`) and that may, holds,
    answersFor and shown follow.
  - `KeepsOldAnswers` lost its `old` argument; run 1's form is now
    `OldKindsJudgedAsBefore`.
  - `CannotTell` takes a common start; `SeesSame` compares more;
    `SomeoneInsideMay` uses `Someone` (a person or an agent that is here).
  - `ReadIsNearestFirst` reads each layer beneath at its point, and only
    where the holders may see it.
  - Four sentences tell a first by "nobody held the layer before", not by an
    empty line: `HoldingGivenByAHolder`, `LayerDeedsAreHolders`,
    `NothingComesAlong`, `SoftwareIsOnlyAName`.
  - "It takes the number" is now five sentences that count voices on a
    layer's line: `EndedOnlyByTheNumber`, `LetInOnlyByTheNumber`,
    `NumberLoweredOnlyByTheNumber`, `ClosedOnlyByTheNumber`,
    `NumberAtLeastTwo`. `FewerCannotEnd` is gone, and `OneAloneCannot` is a
    theorem about every design that holds those (`one_alone_cannot`), no
    longer a sentence to check.
  - `OwnIsOnesOwn` is a pair; `NeedsCodeNamesARequest` asks more; `SeesSame`
    compares the reads from every layer a party holds; `DifferOnlyAt` and
    `DifferOnlyAtThePoint` have more conjuncts; five sentences about a
    person's own layer say "while she holds it"; `HoldersCanEnd`,
    `CanStayOrFollow` and `ReadIsNearestFirst` are said of a layer that
    someone holds. The docstrings in `Theory.lean` say each exactly.
- `proofs/compare/run replay <history file>` and `proofs/compare/histories/`:
  the histories already shown on the gate's own code.

Do not read `proofs/pages/3-statements.md`, `sources*.md`, the findings
pages, `proofs/pages/m1.md`, or anything under `proofs/gemini/`.

## How M0 answers the new questions

The reading to build to. Where the code makes one of these lines wrong, say
so on the page and build what the code supports.

- **holds**: an owner of the lane, as M0's words have it (an owner's
  permission over the lane's default group that stands on its own). The
  software's name can hold; an agent cannot, since what it has is lent.
- **number**: 1 everywhere. One owner alone can do each deed over the lane.
- **closes**: no act says "close".
- **staysAt**: nothing stays at a point. **saidAt**: M0 keeps no past; answer
  with what the lane says now, and mark every result that leans on it "M0
  keeps no points".
- **judgedAt**: 0 for every act. M0 judges no act of one lane by another
  lane's facts; if you find that it does (the limits, a lane not made), say
  where.
- **voice**: an act that ends an owner's permission says "end her holding";
  an act that gives an owner's permission says "let her in"; nothing sets a
  number. With the number at 1 the voice sentences can hold of M0 and
  `NumberAtLeastTwo` cannot: report what the checks find.

## What to make

1. **`proofs/Softland/M0/Design.lean` and `M0/Forms.lean` compile again**
   against `Theory.lean` as it is, and are back in `proofs/Softland.lean`.
   `lake build` and `lake build m0` end without an error. Checks for the
   sentences that are gone are removed.
2. **An outcome for each of the 76 sentences**, on the page
   `proofs/pages/6-m0-against-the-theory.md`, in the order of `Holds`, then
   `Deploy`, `TheirsToSet`, `TightWall`:
   - **kept** sentences: run 1's outcome, run again on today's build (the
     compiled check exists). Say if it moved.
   - **changed** sentences: the check brought to the new form and run.
   - **new** sentences: a compiled check where M0 has something of the kind;
     otherwise **empty on M0**, with the question M0 cannot answer. Where a
     history that was already replayed on the gate breaks the sentence
     (`h1b`, `h2`, `h6`, `h7`, `f6` and the others in
     `proofs/compare/histories/`), name the file: that is the receipt, and no
     new search is needed. Expect, and check rather than assume: no holder
     inside the base at the first start; one owner alone ends another and
     hands the lane to the software's name; a lent permission ends its
     lender's; what a removed owner gave stays; a lane closed with no act
     that says so.
   - The outcomes are the four of run 1: **broken** (the shortest history,
     replayed on the gate where a file exists), **stands to depth d**,
     **empty on M0**, **not checked** (with the reason). Never report a
     sentence as standing when it holds only because M0 has nothing of the
     kind.
3. **At the top of the page, one table for the next run: the rules of the
   store that a must-hold sentence breaks.** For each rule of `m0.md`
   section 2 (R1 to R23) and of its birth and seam (sections 3 and 4) that
   some broken sentence turns on: the rule, the sentences it breaks, the
   history. A rule that no sentence touches is not listed.
4. Leave `proofs/pages/6-m0-against-the-forms.md` as it is, with one line
   added at its top that says it is run 1's and where the new page is.

## Rules

- Write only: `proofs/Softland/M0/`, `proofs/Softland.lean` (put back the two
  imports of M0, at the very end, when they compile; leave every other
  line), `proofs/compare/histories/` (new files only),
  `proofs/pages/6-m0-against-the-theory.md`, and the one line in
  `6-m0-against-the-forms.md`. Leave `Theory.lean`, `lakefile.toml` and
  `proofs/Softland/M1/` alone: another builder is working on M1 in this tree
  at the same time. If a build fails on a file under `M1/`, wait a little
  and try again; build your own modules by name meanwhile
  (`lake build Softland.M0.Forms`).
- No `sorry`, no new axiom, no `native_decide` in a theorem.
- Never read `src/app/server/env.clj` or any `.env` file. Never open a file
  under a `runs/` folder whose name begins `raw-`. No Rama cluster. Do not
  run the store's own proofs.
- No git command that changes anything. No subagents.
- The shell is zsh: an unquoted variable is not split into words. Run long
  commands in the foreground with a long timeout. Do not start background
  runs, and do not end your turn until the page is written.
- Cost: the estimate given to Sid for this step is 0.3 to 0.6 million tokens.
  If you see it going well past that, make everything compile, write the
  page with what is run, mark the rest "not checked", and stop.

## Your last message

At most 20 lines: the paths; that both builds pass; how many sentences are
broken, stand, are empty on M0, are not checked; which of run 1's outcomes
moved; the table of rules in a few lines; what in the reading above the code
made wrong; what stopped you.
