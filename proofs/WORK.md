# The work — holding Softland's product statements to Lean

Read this page first, before any other page or file of this work. It says what
the work is, its parts, what crosses between them, how a run goes and where it
stops for Sid, and where each part stands.

A session drew it on 10 December 2026 in a chat with Sid, and he took it to a
new session ("ok now i want to use this in new session"). It is how the work is
run today, not a fixed procedure. Every name and rule on it is a session's and
his to turn, except the lines quoted as his.

A session that runs a part of the work decides how to do it. Where it would
turn a rule of this page, it says so with its reason and carries on. Three
things it does not turn by itself: only Sid's word makes a statement "must
hold" or changes parts 1 to 3; a rule of the store as built enters as a design
on trial; and a run stops where something is his alone.

## What Sid asked for

His first prompt of 10 December (‹b8efca83›, which the record holds as a paste):
"i am asking how do i formalize the product side in lean to get first the full
scope of loopy loops or edge cases that we will figure out in lean so that we
can then derive the spec from there and hen implement in softland. Also don't
only take what i have specially said here you know the intent behind this as
well".

His third (‹ab658e05›, held as a paste): "we should be finding and trying to
build our problem equivalent in mathematics so that you can work on it in the
best loop possible (lean) for you the ai and then we can rederive the spec to
this example."

His frame for the work (‹6b504219›), as typed:

> - first we have the biggest vision of what softland should be able to do. But for this work we are not thinking about that.
> - we are taking a smaller closed YET complex machinery that should be able to do the work we assign now and in the bigger visions.
> - I described one example of process that I would like to have on codebase, first softland layer: the base and the next "sid" layer, N similar users. And how there is division of work, permissions, knowing their own layer, building on top etc. grab all from the prompts i alredy gave you.
> - Then there is a concrete goal of do we have the statements that we need in prose form, what are the contradictions in them, if you bought statements from past logs, chats, etc. then how much weightage did you yourself gave to them because if something is added here that i think is old decisions that need not be carried and they are then it will lead to proof that is correct from mathematical pov but not the product pov.
> - do we have the layer that lean or you would require to think through and generalise to find the mathematical equivalent in the topics so that it can then be taken to the pure mathematical work.

From the same line: "for this whole work to be truly useful we should have each
piece covered fully and in the correct form otherwise there will be drift when
looked as a whole", and "It is very important that we we pay attention to these
communication boundaries as well."

How it should run (‹d047b0f6›): "something that i can take to a new session and
let it autorun until it reaches some point that needs my input".

## The parts

Parts 1 to 5 are his five. "Walks" is a session's word for his "example of
process", and "forms" for his "layer that lean or you would require". Parts 6
to 8 are a session's, added so that the map is whole.

```
 YOUR WORDS  (the record: what Sid typed, each line with its id and date)
      |
      v
+------------------------------------------------------------+
| 1 MACHINERY    what is inside this work, in one paragraph  |
+------------------------------------------------------------+
      |
      v
+----------------------+  made     +--------------------------------------+
| 2 WALKS   W1..       | together  | 3 STATEMENTS   S1..                  |<-- STORE AS BUILT:
| codebase > base >    |<--------->| his words . a wording . source .     |    candidates only,
| sid > N users,       |           | weight . status                      |    weight "on trial"
| step by step         |           | + contradictions + empty cells       |
+----------------------+           +--------------------------------------+
                                        |
          ================ GATE A : SID ================
                                        v
                    +----------------------------------------+
                    | 4 FORMS   the statements again, in a   |
                    |           few fixed words and forms    |
                    +----------------------------------------+
                                        |
                                        v
                    +----------------------------------------+
                    | 5 MAP     each form to mathematics     |
                    |           that exists, or "ours"       |
                    +----------------------------------------+
                                        |
                                        v      (the store as built enters here, as M0)
+------------------------------------------------------------------------------------+
| 6 LEAN                                                                             |
|   THEORY   the forms as Lean sentences     DESIGNS   M0 = the store as built,      |
|            some design holds them all                     held to the real gate    |
|            every walk can run                        M1.. = mends                  |
|   each sentence against each design:  BREAK it in small worlds, or PROVE it        |
+------------------------------------------------------------------------------------+
                                        |
          ================ GATE B : SID ================
                                        v
                    +----------------------------------------+
                    | 7 SPEC    rules in code . choices as   |
                    |           data . what is assumed .     |
                    |           cases for checks             |
                    +----------------------------------------+
                                        |
          ================ GATE C : SID ================
                                        v
                    +----------------------------------------+
                    | 8 BUILD   held to the spec, on the     |
                    |           same acts                    |
                    +----------------------------------------+
```

**The store as built is not a part of the chain.** It comes in from the side:
into the statements only as candidates with the weight "design on trial", and
into Lean as the design M0. So a decision of an earlier month can be found
wanting by a statement, and never becomes a statement by being old.

## Ids, weights and status

| Id | What it names |
|---|---|
| W | a walk: one example gone through step by step |
| S | a statement in prose |
| F | a foundation: something the mathematics stands on that was taken from what exists |
| M | a design: M0 is the store as built at a named commit, M1 and on are mends |
| X | a finding |
| D | a word of Sid's on a statement, a foundation or a finding, with its record id |

A statement has one of three **weights**: *must hold* (Sid's word only),
*design on trial*, or *example*. And one **status**: *proposed*, *agreed* (with
the D that agreed it), or *struck*. A statement also names its **source**: a
line that Sid typed (record id and date), a text that a session wrote (which
one), the store's code or decisions (where), or the session that worded it.

## What crosses a boundary

```
 down, every arrow carries ids:        S7   W2   F1   M0

 up, a finding names the id it is about:

   lower part --- X12 against S7: what was found, the history, a proposal ---> upper part
   Sid        --- his word on X12, kept as D4 ----------------------------> S7 changes
   a script   --- everything that names S7 is stale ----------------------> redone, not patched
```

- **Ids go down.** Each form, each Lean sentence and each theorem names the ids
  and versions that it rests on.
- **Findings go up.** No lower part edits an upper one. It writes a finding
  against an id: what was found, the history that shows it, what it proposes.
- **Only Sid's word changes parts 1, 2 and 3.** What a session draws from his
  word is not written as his.
- **Change, then redo.** Whatever names a changed id is stale, and is derived
  again from the changed statement. It is not patched.
- **Break first, then prove.** A broken sentence comes back as a short
  history, which is what Sid can judge.
- **Read back blind** wherever meaning changes its form (prose to forms, forms
  to Lean): a fresh session that has not seen the prose writes the form in
  plain words, and a mismatch is a finding.
- **No empty truths.** Some design must hold all the "must hold" statements at
  once, and every walk must be a history that the model can run.
- **Each report says** which ids it rested on and which it found wanting.

## The runs, and where they stop

```
RUN 1   needs nothing from Sid
  his words --gather--> draft 1 MACHINERY --> draft 2 WALKS <--> draft 3 STATEMENTS ----+
                                                  contradictions, empty cells ----------+
  store as built ------> M0 in Lean ------> M0 held to the real gate -------------------+
  draft statements ----> provisional FORMS --> broken against M0: histories ------------+
                                           \-> read back blind: mismatches -------------+
                                                                                        v
STOP A   PACKET A: the paragraph, the walks, each statement's weight,
         F1 to F5, and each history with "is this wrong?"

RUN 2   the long one
  statements as he set them --> FORMS --> MAP --> THEORY in Lean
     --> does some design hold them all, and can every walk run?
     --> M0 against each sentence: a history that breaks it, or a proof
     --> mends M1.. until all hold
                                                                                        v
STOP B   PACKET B: where two mends differ in what people can do,
         and what stays theirs to choose

RUN 3
  SPEC out --> briefs for the builds
                                                                                        v
STOP C   any rule of the store that changes
  build --> the store and the model on the same acts --> each difference is a finding
```

A **packet** is one short page for Sid. It opens with what is asked of him and
why. Each item is a sentence or a history in plain words, with the session's
position and three boxes: yes, no, turn.

**A run also stops early** when two "must hold" statements contradict; when a
foundation is contradicted; when no design can hold the statements; when
something is Sid's alone (a rule of the store, a stored form, money, a
deletion, a line that binds later sessions); or when a budget that he set is
reached.

## Who does what

- **The orchestrator** words the statements, judges findings and designs
  mends. It reads pages and reports, never transcripts.
- **Gatherers,** on the cheapest model that can: Sid's words verbatim with
  their ids, and who typed each.
- **Builders:** the Lean, the proofs, the harness that holds M0 to the gate.
- **Breakers and blind readers,** each a fresh session: they try to break a
  sentence or a design, or read a form back into plain words.

Judgment is not handed to a lower model. The cost of a step is said before it
starts.

**Sid's words on models and subagents.** As typed, in the session that ran
RUN 1 (`181182ea`, 10 and 11 December 2026; ids by `memtool who`), and one
line of the session before it:

- "you can also use some subagents for data gathering note all thinking has
  to be yours" (‹6d8469d2›, 10 Dec)
- "ok if you need 1 or 2 subagents for you to help out with thinking part on
  maths or catogrizing you can even fable-max but not data gathering please"
- After a session proposed a Fable subagent as a second reader of his words:
  "no no do not use it for as a second opinion on already done data i meant
  categorizing as in mapping the product to mathematical fields that side not
  redoign things again that are arlaidy done nope" and "do not use any fable
  subagent to redo this kind of work i don't want to spend tokens on these
  type of rework 0 value"
- "we should include in new seeeion what i said to you about the subagents
  and also be able to use fable-max but only for what type of tasks" (11 Dec)

How RUN 1 read them, a session's reading and his to turn:

- **Fable at max, one or two subagents, for thinking on the mathematics
  only:** putting statements into forms, the Lean signatures of the
  sentences, mapping the product to fields of mathematics, the mathematics of
  a mend.
- **Never a Fable subagent for:** gathering; building or proof runs; a second
  opinion on, or a redoing of, work that is done.
- **Sonnet** gathers. **Opus** builds, runs proofs and searches, and reads
  back blind. No subagent above high effort except the Fable ones above.
- What RUN 1 spent, for scale: Sonnet 663K tokens (three gatherers), Opus
  945K (two builders, two readers), Fable 389K (one subagent), and the
  orchestrating session itself, which reached about 470K of context.

## Where things are

| Path | What it is |
|---|---|
| `proofs/WORK.md` | This page. |
| `proofs/pages/run-2-handoff.md` | Where RUN 2 stands and what to do next, for the session that carries it on. Read it second. |
| `proofs/pages/choices.md` | Every choice that sessions made between Sid's statements and the Lean, as 57 product statements for him to judge: his, following from his yes, or a session's pick, with the other way and the session's position. |
| `proofs/pages/run-1-sketch-2026-12-10.md` | One session's sketch of how it would do RUN 1. Not a brief. |
| `proofs/README.md` | The Lean tree's entry: how to build, what each file holds. |
| `proofs/Softland/` | The Lean. |
| `proofs/pages/` | The pages of parts 1 to 5 and 7, as runs make them; `findings/` and `packets/` under it. |
| `proofs/pages/sids-notes-2026-12-10.md` | Sid's two handwritten pages, transcribed. |
| `proofs/pages/seeds-2026-12-10.md` | What the session of 10 December held that is on no other page: candidates, foundations, contradictions in sight, a first map. |
| `proofs/pages/gate-standing-rules.md` | The gate's rules on standing as gathered, with file and line: the base for M0. |
| `proofs/pages/1-machinery.md`, `2-walks.md`, `3-statements.md` | Parts 1 to 3: drafted by RUN 1, set by Sid on 11 December (D2, D3), which RUN 2 applied. |
| `proofs/pages/4-forms.md`, `5-map.md` | The forms and the map, derived again by RUN 2 from the statements as he set them. |
| `proofs/pages/joint-check.md` | The maths side's argument that one design can hold every sentence: what is forced, the real "or"s, what pulls, the smallest design. An argument, not a proof. |
| `proofs/pages/m1.md` | M1, the first mend, at d5: its design, the ways it does not take, what it changes of M0, and what changed from d3 to d4 to d5. |
| `proofs/pages/m0.md`, `6-m0-against-the-theory.md` | What M0 holds and how it was held to the gate; each sentence of RUN 2's theory against M0, and the rules of the store that a must-hold sentence breaks. `6-m0-against-the-forms.md` is RUN 1's. |
| `proofs/pages/6-m1-against-the-theory.md`, `m1-runs/` | M1 d5 in Lean, the walks on it, and each sentence in the search of 18 small worlds. `m1-runs/` keeps the output of each whole run of the program `m1` (d3, d4, d5). |
| `proofs/pages/joint-check-m1.md` | The maths side's argument, sentence by sentence, that M1 holds the theory (written of d4), where sentences cannot hold together, and the map for the proofs: fifteen invariants in the order in which they can be proved. |
| `proofs/pages/7-m1-proofs.md`, `Softland/M1/Proofs/` | What is proved of M1 for every history: seven sentences, four invariants, and the lemmas that later proofs stand on. |
| `proofs/pages/sources-open-questions.md` | Gathered: Sid's own lines on twenty questions that the mend has to go round. |
| `proofs/pages/sources.md`, `sources-earlier.md`, `store-as-built.md` | Gathered: his words of 9 and 10 December, his earlier lines by topic, the store's decisions. |
| `proofs/pages/findings/` | Findings by kind. RUN 1: `contradictions.md`, `empty-cells.md`, `histories.md`, `forms.md`, `read-back.md`, each finding marked answered, closed or open after gate A. RUN 2: `run-2.md` (X102 to X117, from the forms), `read-back-2.md` (X118 to X124), `m1-breaks.md` (the breaks on M1 judged, and X125 to X142), `read-back-2b.md` (X143 to X145). |
| `proofs/pages/read-back/` | The blind read-backs, by run (`run-1/`, `run-2/`, and `run-2b/` for the twelve definitions mended after M1), each with the comment-free copy of the theory that one reader was given. `run-2/differences.md` sets both beside the statements and the forms. |
| `proofs/pages/packets/A.md` | Packet A: what RUN 1 asks of Sid, on one short page. `A-detail.md` beside it is the full list, for looking a thing up. |
| `proofs/pages/packets/A-answers.md` | Sid's word on packet A (D2), and what a session reads it to mean for the statements. |
| `proofs/pages/packets/B.md` | Packet B: what RUN 2 asks of Sid, thirteen choices on one short page, each pointing at its entry on `choices.md`. |
| `proofs/pages/briefs/run-1/`, `run-2/` | The briefs each run gave its subagents, as given. |
| `proofs/compare/` | The harness: the same acts through the gate's own Clojure and through M0. `histories/` holds each history shown. |
| `proofs/scripts/stale.py`, `bare.py`, `watch-subagents.sh` | Reports ids named at a version the pages no longer hold; prints a Lean file without its comments; wakes an orchestrating session when a background subagent has gone silent. |

**Who needs which page in their own context.** A session that orchestrates a
run has to last until its stop. Each large file that it reads itself, and each
report that wakes it, is paid for over the whole of what it already holds.
This page, the seeds and Sid's notes are short, and they are what its judging
rests on. The rest is for whoever does that part: the gathered rules and the
gate's code for the builder of M0, the record for the gatherers, the Lean for
its builders. For scale, `src-store/README.md` alone is about 38,000 tokens
and `gate/decision.clj` about 14,000.

## Where each part stands

Each run brings this table up to date in its last commit.

| Part | Stands, on 11 December 2026, with RUN 2 stopped at packet B |
|---|---|
| 1 Machinery | `pages/1-machinery.md`: a session's paragraph with his words beside it. Accepted as drafted (D3). |
| 2 Walks | `pages/2-walks.md`: W1 is his, step by step in his words; W2 to W10 are sessions'. Accepted as drafted (D3). |
| Gate A | Answered on 11 December. Sid approved the seven positions of packet A (D2) and said "yes to the rest" (D3): `pages/packets/A-answers.md` holds both, what each covers, and a session's reading of what they change. RUN 2 applied them. |
| 3 Statements | Set, in `pages/3-statements.md`: 76 statements, each with its source and the weight Sid gave it (59 must hold, 12 on trial, 4 examples, S38 struck), and five foundations. D1, D2 and D3 are the words of his that the page holds. Of RUN 1's 88 findings, 18 are answered, 24 closed, 46 open; RUN 2 added X102 to X145, of which eleven are closed by a mend of the theory or of M1. |
| 4 Forms | Derived again by RUN 2, in `pages/4-forms.md`: 56 of the 59 must-hold statements have a sentence, and the ten walks are sentences too. Read back blind and mended twice (X116, X117). Mended a third time after M1 was searched: seven sentences that no honest design could hold as they stood (X125 to X129, X133, X134, X140), read back blind again (`findings/read-back-2b.md`). |
| 5 Map | Brought up to date by RUN 2, in `pages/5-map.md`; `pages/joint-check.md` argues that one design can hold every sentence, and `pages/joint-check-m1.md` argues it of M1, sentence by sentence. |
| 6 Lean | `Softland/Theory.lean`: 76 sentences over any design, 72 gathered in `Holds`, 2 in `Deploy`, the walks in `Runs`. `Softland/M0/`: the store's gate at `f12eebfb` held to them (42 broken, 17 stand, 14 empty, 3 not checked; held again to the seven mended sentences, no count moved). `Softland/M1/`: the first mend as a machine, now at d5 after the search broke 14 sentences on d3 and 1 on d4. On d5 all ten walks run and `Runs` is proved, and the search in 18 small worlds breaks no sentence. Proved of M1 for every history: 8 of the 72 (`Softland/M1/Proofs/`, `pages/7-m1-proofs.md`). The other 64 stand in the search and by argument; their proofs wait for Sid's word on packet B. |
| Gate B | Packet B is written (`pages/packets/B.md`, 11 December): thirteen choices, with `pages/choices.md` behind it. It waits on Sid. `pages/run-2-handoff.md` says what a session does with his answer. |
| 7 Spec | Nothing. |
| 8 Build | Nothing. |

## Known to be missing, outside this work

The way to mark the rules' edition. On 2 December 2026 Sid handed a call to a
session, and the session took it: no gate rule changes after the first kept
act until that way is built (`src-store/README.md`, entry 6 of that day). The
call is a session's and his to turn. Gate C depends on it.
