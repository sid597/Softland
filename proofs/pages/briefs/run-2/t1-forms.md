# Brief — run 2, the maths side: the forms, the theory's signatures and the map, derived again from the statements as Sid set them

Your whole brief is this file. Paths are from the repository root,
`/mnt/data/projects/Softland`. This is thinking work on the mathematics, and
how you do it is yours. What is asked for, what exists and is not to be
redone, and what is not touched are below.

## Where this sits

Sid is holding statements about a part of his product to Lean, so that the
loops and edge cases are found there first, and a spec is derived from what
holds. Read `proofs/WORK.md` first: the parts, what crosses between them, and
"Who does what" (his own words on what a subagent like you is for).

Run 1 drafted the statements and made provisional forms, a provisional
`Theory.lean` and a map. On 11 December 2026 Sid set the statements (his words
D2 and D3), and the orchestrator applied them: `proofs/pages/3-statements.md`
now holds 76 statements, each with a weight that is his: 59 must hold (two of
them, S9 and S11, only name the statements they split into), 12 are on trial,
4 are examples, 1 is struck; and five foundations. 18 wordings changed, and
S68 to S76 are new.

You derive parts 4 and 5 and the head of part 6 again from those statements,
and you say whether one design can hold them all.

## What exists. Keep what stands

- `proofs/pages/3-statements.md`: the statements. Each changed entry has a
  line "Changed" that says from what and why. `proofs/pages/packets/A.md` is
  the short page he said yes to, and `A-answers.md` his words.
- `proofs/pages/2-walks.md`: ten walks, accepted as drafted, with three steps
  that his answers have since settled (the section near the end).
  `proofs/pages/1-machinery.md`: the paragraph.
- Run 1's work on your side: `proofs/pages/4-forms.md`,
  `proofs/Softland/Theory.lean` (65 sentences over a structure `Design`),
  `proofs/pages/5-map.md`, and `proofs/pages/seeds-2026-12-10.md` sections 8
  to 11.
- Findings: `proofs/pages/findings/forms.md` (X60 to X76, what run 1's forms
  found against the statements) and `findings/read-back.md` (X80 to X101,
  where a fresh reader's plain words for a form or a Lean sentence differed
  from the statement or the form). Each now has a line "After gate A" that
  says whether his word answered it. `findings/contradictions.md`,
  `empty-cells.md` and `histories.md` are there to look a thing up.
- `python3 proofs/scripts/stale.py` lists every mention of an id at a version
  the pages no longer hold: today 74, all in `4-forms.md` and `Theory.lean`.
  When your work is done it reports none.

**What is derived again, and what is kept.** A form or a Lean sentence is
derived again when the statement it rests on changed or is new, when a
finding of X60 to X101 says it differs from its statement or is wrong, or
when you now see that it is. Every other form and sentence of run 1 is kept
as it is, with its name. Sid's word on this is plain: he does not pay for
work that is done to be done a second time. So do not re-derive what stands,
and say of each entry which it is: kept, changed (and by what), or new.

Do not read the store's code, the record, `sources*.md`, `store-as-built.md`,
`gate-standing-rules.md` or `m0.md`: the forms must hold no word of the
store. Do not read anything under `proofs/gemini/`: it is another tool's
work.

## What to make

### 1. `proofs/pages/4-forms.md`, in place

- **The fixed words.** Kept. A word is added only where a statement cannot be
  said without it, and the page names that statement. The new statements will
  need some: a point of a layer's line that another layer rests at (S75,
  S25, S46); what it is to hold a layer and to answer for it (S69, S71); what
  a lent "may" is lent from (S74); a lane closed for good, and on purpose
  (S72, S73); a number of a layer (S44).
- **The theory: each "must hold" statement in those words,** by id and
  version (`S50@2`). One form, or more than one, or "no form" with the reason.
  S9 and S11 have no form of their own. Where several statements share one
  sentence (X61), say so; no statement changes for it.
- **What one design answers:** the statements on trial (S10, S57 to S65, S67,
  S76), each as what a design would have to answer for it to be so. They are
  not sentences of the theory. The examples (S5, S41, S42, S47) and S38 have
  no form.
- **The foundations** F1 to F5, as run 1 has them unless a finding says
  otherwise.
- **The walks in the fixed words:** W1 to W10, each step as an act that is
  heard or refused, or as something that holds after it, so that a builder
  can run the walk on a design and say at which step it fails. Short: a walk
  is a history that some design must be able to run.
- **The page holds no wording from `3-statements.md` and no word of his.** A
  fresh session will be given this page alone and asked to say each form in
  plain words; what it says is set beside the statement. Run 1's forms
  failed that for 11 statements (X80 to X90): hold each new form to those.
- No form uses the bare word for the software and its keepers (S71, and
  "The word 'system'" at the top of the statements page).

Readings that the orchestrator holds today. They are proposals to test, not
to take; say where a form shows one to be wrong or to be two things.

- S69, "someone inside holds the base": for every deed over the base that
  any party at all may do (what it says, what it rests on, who may read its
  line, who may what in it, its limits), some party that is here and sends
  from inside may do it. Run 1's `NoWallAround` is near it.
- S71, "only the name the software writes under": the software's name
  answers for no layer, and no "may" over a layer is held by it alone. What
  the software writes at a first start or at an entry is an act like any
  other, judged by the state before it.
- S50's second sentence: a party that cannot send from inside is never
  counted as the someone who can maintain.
- S72: closed for good means that no history from inside ever again changes
  what the layer says or who may what in it. "On purpose": the history holds
  an act of its holders that says so; no other act brings it about.
- S73 with S44: with a number k of the layer, a holder is removed only by k
  holders together, and the layer is closed only by all of them. Whether one
  can still take a layer from the other when there are two is exactly what
  the default of k decides.
- S74: an act sent under a lent "may" never ends, or narrows, a "may" that
  it is lent from, at any distance along the lends.
- S75, S25: a layer rests on the base at a point of the base's line: the
  newest (follows), or a named earlier one (stays). What the software
  decides by is read at the newest point for every layer.
- S66: a deploy leaves the verdict and the step of every act already on a
  line as they were.

### 2. `proofs/Softland/Theory.lean`, in place

- The questions that any design answers, as the structure `Design` over
  `Softland.Machine`, with no word of the store. Change its shape only where
  a statement needs it: another builder holds the store's model
  (`proofs/Softland/M0/Design.lean`, `M0/Forms.lean`) to this structure, and
  will have to follow each change. Prefer adding a question to reshaping one.
- Each form as a `def … : Prop`, its docstring the form in plain words and
  `Rests on: S50@2, F2@1.` A kept sentence keeps its name.
- One definition that gathers the theory, so that "this design holds them
  all" is one `Prop` (a structure with a field for each must-hold sentence
  is one way).
- Each walk as a sentence too, if it costs little: there is a history from
  inside whose steps are these.
- It compiles: from `proofs/`, `lake build Softland.Theory`. No `sorry`, no
  new axiom, no library beyond Lean's own. No proof is asked for beyond the
  small consequences that run 1 already proved; keep those that still hold.
- Write no other Lean file. `M0/Design.lean` and `M0/Forms.lean` will stop
  compiling against a changed `Design`; that is expected, and a builder
  follows you. Do not build the whole tree.

### 3. `proofs/pages/5-map.md`, in place

Keep the map as it is where the forms did not change. Add or change only the
rows that the new and changed forms need, and the numbered sentences at its
end ("what the map says that bears on a design"). The next step of this run
is a mended design, so what matters most is what mathematics already knows
about the places where the statements pull on each other, each with its name
and where it is proved, and whether you checked it today or have it from
memory:

- a holder who can be removed by the others, a layer that is never left with
  nobody, and one who cannot take it alone (S44, S50, S73);
- what is lent, what it is lent from, and ending (S32, S74, W4);
- resting on a line at a point, following or staying, and a thing that must
  reach every layer (S75, S25, S46, S49, F4);
- "cannot tell" when a "may" begins or ends, and reads as of an earlier
  moment (S34, X73);
- "can always" as a property that a design can be checked for, and when a
  question of the kind "can this party ever come to hold this" can be
  decided at all (seeds, section 11).

You may look a result up on the web to check its statement before you lean
on it.

### 4. `proofs/pages/findings/run-2.md`, new

What you find against the statements as they now stand. Number from X102.
Each as `### X102 · against S44@2 S73@1 · open`, then what was found, how it
is known, and what you propose. You change nothing in `1-machinery.md`,
`2-walks.md`, `3-statements.md` or the other findings pages.

### 5. `proofs/pages/joint-check.md`, new: can one design hold them all?

WORK.md, "No empty truths": some design must hold all the "must hold"
statements at once, and every walk must be a history it can run. Before
anyone builds that design, say what the mathematics says about it. Not a
Lean proof: an argument that a builder and Sid can follow.

- **What every such design is forced to have.** Short numbered sentences,
  each naming the forms that force it.
- **Where the theory leaves a real "or".** For each: the two or more ways,
  what a person can do under one and not under the other, and whether the
  choice can be a setting of a layer with a default (then it is the users',
  S40) or has to be one answer for all of Softland.
- **Pairs and triples that pull on each other,** with the exact condition
  under which all hold. If some must-hold forms cannot all hold in any
  design, say so first and plainly, with the shortest argument: the run
  stops there for Sid.
- **The smallest design you can describe that holds them all,** in the fixed
  words, as a list of what its state has and which acts it hears. This is a
  sketch for the orchestrator, who designs the mend; mark each rule as forced
  or as one way among several.
- **Which sentences can be proved for all histories by an invariant, and
  which only searched in a small world,** and what makes the second kind
  hard.

## Size

`4-forms.md` at most about 340 lines, `5-map.md` about 300,
`joint-check.md` about 220. Plain words: Sid reads them. A term of art comes
with one line that says what it is.

## Cost

Sid allows one or two subagents on Fable at max for exactly this kind of
work, and he watches the cost. The estimate given to him for this step is
0.5 to 0.9 million tokens. Read only what is named above. If you see the work
going well past that, stop at a whole point and say what is left.

## Rules

- Write only: `proofs/pages/4-forms.md`, `proofs/pages/5-map.md`,
  `proofs/pages/findings/run-2.md`, `proofs/pages/joint-check.md`,
  `proofs/Softland/Theory.lean` (and files under `proofs/Softland/Theory/`
  if you split it).
- Never read `src/app/server/env.clj` or any `.env` file.
- No git command that changes anything. No subagents.
- The shell is zsh. Run commands in the foreground.
- Do not end your turn until the pages are written, `Theory.lean` compiles
  and `stale.py` reports no stale mention in your files.

## Your last message

At most 30 lines. The paths. The fixed words added. How many must-hold
statements have a form, how many sentences the theory has, how many are
kept, changed, new. Each change to the shape of `Design`, one line each, for
the builder who follows. The findings by number, one line each. The answer
of the joint check in three lines: can one design hold them all; the real
"or"s; what pulls. What you checked on the web and what is from memory. What
is left.
