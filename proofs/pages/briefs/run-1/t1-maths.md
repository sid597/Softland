# Brief — the maths side: the forms, their Lean signatures, and the map to mathematics

Your whole brief is this file. Paths are from the repository root,
`/mnt/data/projects/Softland`. This is thinking work, and how you do it is
yours. What is asked for, what exists and must not be redone, and what is not
touched are below.

## Where this sits

Sid is holding statements about a part of his product to Lean. His question,
in his words (10 December 2026): "we should be finding and trying to build our
problem equivalent in mathematics so that you can work on it in the best loop
possible (lean) for you the ai and then we can rederive the spec to this
example." And: "I want you to intellectually honest and be my partner who is
so much capable in these feilds than me and can take my questions, focus on
the intent and map them to the proved knowledge to help me out." He thinks it
may be "a directed graph, reactive, functional programming kind of problem",
perhaps one object of category theory, and he does not want a yes that
flatters or a no that hides behind what he left unspecified.

The work has parts ([proofs/WORK.md](../../../WORK.md), the diagram and "What
crosses a boundary"). Parts 1 to 3 (the machinery, the walks, the statements)
are drafted and wait for his word. You make the provisional parts 4 and 5 and
the head of part 6:

- **4 Forms.** The statements again, in a few fixed words and forms.
- **5 Map.** Each form to mathematics that exists, or "ours".
- **Theory in Lean.** The forms as Lean sentences that any design can be held
  to.

All of it is provisional: no statement is agreed yet. It is wanted now so that
the first design (the store as built, modelled apart by a builder) can be
tried against the sentences, and so that he sees what mathematics his problem
is.

## What exists. Do not redo it

- `proofs/pages/1-machinery.md`, `2-walks.md`, `3-statements.md`: the drafts.
  67 statements (S1 to S67) and five foundations (F1 to F5), each with the
  words it rests on and a proposed weight. Sections A to D are his words of
  9 and 10 December; E his earlier lines; F a session's; G rules of the store
  as built, on trial.
- `proofs/pages/findings/contradictions.md` (X1 to X14) and `empty-cells.md`
  (X20 to X35).
- `proofs/pages/seeds-2026-12-10.md`, sections 8 to 11: what an earlier
  session already proposed. Section 8: pieces for the forms (four kinds of
  sentence, the questions any design answers, three grades of a shared thing,
  two walls). Section 9: a first map, with the Lean theorem that holds each
  row. Section 10: where loops live. Section 11: questions that are pure
  mathematics. Take these as done work. Keep what stands, say what the
  statements change, add what they need. Do not write the same map again.
- `proofs/Softland/*.lean` (six files, no library, Lean v4.36.0) and
  `proofs/README.md`. `Machine.lean` has the machine and the sentences never,
  can, can always. Leave the six files as they are.

Read those. Do not read the store's code, the record, `sources*.md` or
`store-as-built.md`: the statements page carries what you need of them, and
the forms must hold no word of the store.

## What to make

### 1. `proofs/pages/4-forms.md`

- **The fixed words**: the kinds of sentence, and the questions that any
  design must answer so that a sentence needs no word of one design. As few as
  the statements can be said in. Each word gets one line of meaning and one
  example. Where you add a word to the seeds' pieces, name the statement that
  cannot be said without it.
- **Each statement and foundation in those words**, by id and version
  (`S24@1`): its form, or more than one, or "no form" with the reason (it is
  not about histories; it holds a word that no sentence can hold; it is the
  bigger vision).
- **The page holds no wording from `3-statements.md` and no word of his.** A
  fresh session will be given this page alone and asked to say each form in
  plain words; what it says is compared with the statement. So the form must
  carry the meaning by itself.

Points the forms have to settle, each of which a statement turns on:

- "Can" by whom. Statements say that a few maintain, that everyone else cannot
  change, that the ground is never left with nobody. `Machine.Can` counts
  every act from inside for both sides. Decide whether a sentence names the
  parties who act, and whether the others may act meanwhile.
- A sentence about a step (what one act may change) as against one about a
  state.
- The first act of anything, which has no state before it (X13).
- A thing that is read, that is run, or that the software decides by (X9,
  X12).
- A statement that only says a choice is the users' (S40): it is about a
  parameter of a design, not about its histories.
- Whoever deploys as a party, and a deploy as a change of machine.
- "The system" is five jobs (X2): no form may use the bare word.

### 2. `proofs/Softland/Theory.lean`

- The questions that any design answers, as one Lean structure over
  `Softland.Machine`, with no word of the store.
- Each form as a definition of a `Prop` over that structure. Its docstring is
  the form in plain words and the ids it rests on, written `Rests on: S24@1,
  F2@1.`
- It compiles: `lake build Softland.Theory` from `proofs/`. No `sorry`, no new
  axiom, no library beyond Lean's own.
- No proof is asked for. A small design or two that answer the questions
  (the sketch in `SharedLane.lean` could be one) is welcome if it costs
  little, to show that the structure can be filled.
- Another builder is working in this Lean tree on the store's model
  (`Softland/M0/`, `Search.lean`, `lakefile.toml`, `Softland.lean`). Touch
  none of those. Build your own module only. If a build fails on a locked or
  half-written file, try again a little later.

### 3. `proofs/pages/5-map.md`

- First his question, answered straight: what mathematical object or objects
  is he describing, and is it one. Say where category theory is the right
  language and where another field holds the result.
- Then by form or by group of forms: the field, the object, and the known
  results that bear on it, each with its name, where it is proved, and how
  firm your statement of it is (checked today against a source, or from
  memory). Where the literature already answers a question that a statement
  or a finding raises (it can be decided, it cannot, two aims are known to
  pull against each other), say so plainly: those are the edge cases that
  mathematics already knows.
- What is ours: not in the literature as such.
- Then what the map says that bears on a design, as the seeds' section 9
  ends: short numbered sentences, each with the theorem that holds it or "not
  in Lean".
- You may look a result up on the web to check its statement before you lean
  on it. Keep to what a design or a proof will rest on.

### 4. `proofs/pages/findings/forms.md`

What you find against the statements: one that splits into two forms, two
that have one form, a word that no sentence can hold, a statement that a form
shows to be empty or to contradict another. Number them from X60. Each as
`### X60 · against S24@1 · open`, then what was found and what you propose.
You change nothing in `1-machinery.md`, `2-walks.md` or `3-statements.md`: a
finding goes up, and only his word changes those pages.

## Size

`4-forms.md` and `5-map.md` at most about 280 lines each. Plain words: he
reads them. A term of art comes with one line that says what it is.

## Cost

He has allowed this subagent on Fable at max for exactly this kind of work,
and he watches the cost. The estimate given to him was 0.4 to 0.8 million
tokens. Read only what is named above. If you see the work going well past
that, stop at a whole point and say what is left.

## Rules

- Write only: `proofs/pages/4-forms.md`, `proofs/pages/5-map.md`,
  `proofs/pages/findings/forms.md`, `proofs/Softland/Theory.lean` (and files
  under `proofs/Softland/Theory/` if you split it).
- Never read `src/app/server/env.clj` or any `.env` file.
- No git command that changes anything. No subagents.
- The shell is zsh. Run commands in the foreground.
- Do not end your turn until the pages are written and the Lean compiles.

## Your last message

At most 20 lines: the paths; the fixed words you settled on; how many
statements have a form, how many have none, how many split; the findings by
number in one line each; the object or objects you say the machinery is; what
you checked on the web and what is from memory; what is left.
