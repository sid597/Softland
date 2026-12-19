# Part 1 · The laws of Waist 1 as a graph: what it must show, in MIRA's kinds, and the graph itself

Brief for one Fable session at xhigh, 16 December 2026. Part 2, done by another
session after this one, puts the graph on a tldraw canvas. This part designs
the representation and makes the graph.

## The ask, in Sid's words

Typed by Sid on 16 December 2026:

> so we have been building the formal verification system for waist 1 [...] so
> it has 3 layers ... the prose of what we all want, the middle ontology i.e
> the laws ... lean verified laws ... and code .... right
>
> so what I want to do is have a visual and a way to see this laws or the
> ontology part to lean part better like i think there is a better
> representation of ::: why do we want this law, which other part does it
> support or what it opposes, is this law veriefied, if its build then what
> malicious product side things that we want or don't want become possible
> etc. etc.
>
> [...] you would need to understand what I am asking of you and what the
> ontology of this MIRA is and how you should be mapping then do that

So, for any law, a reader should be able to see at least:

- why we want it (what it answers, and whose words stand behind it);
- what it supports, what it opposes or pulls against, among the laws and the
  other parts;
- whether it is verified, and how far: stated in Lean or not, the statement
  proved, proved false or stuck, the statement found weak by a breaker, held
  by built code or not;
- if it is built, what becomes possible on the product side, for a person and
  for a bad actor, that we want or do not want.

His "etc. etc." says the list is open. What else a reader of the laws needs to
see is yours to decide, with grounds. The first part of the job is to
understand the ask; say how you read it before the mapping.

## The four layers as they are on disk

1. **What is wanted, in prose.** Sid's words and the statements he approved,
   which the laws' tags point to.
2. **The laws.** `proofs/LAWS.md`: 59 laws (1 to 60, law 10 removed) in
   sections A to L, at the fifth pass of 15 December. Every wording is a
   session's; the tag after each law names what stands behind it, and the
   page's header says what each kind of tag means. `proofs/MACHINE.md` is one
   machine read out of the laws (a session's proposal).
3. **Lean.** `proofs/Machine/`: the core, frozen at edition 3 (`af839ec6`),
   and 121 statements of the laws in `proofs/Machine/Laws/*.lean`, each doc
   comment naming its laws. `proofs/Machine/Proofs/LawsCheck.lean` lists every
   statement that is proved false (with its `_false` theorem) or stuck, with a
   reason; every other statement has a proof (its doc comment says how that
   is checked). The last build gave "95 statements of the laws proved, 10
   proved false, 16 stuck, of 121" (`run-4/gate-2.md`). A proved statement is
   a proved sentence about the frozen core, not yet a law held: a breaker
   found 20 of 109 statements weak in its last round.
4. **Code.** The Path-2 builds A to H, each on its own branch, none merged.
   A conformance harness runs the builds against the Lean machine, sentence
   by sentence.

## MIRA, and the canvas the graph goes to

MIRA (Modular Interoperable Research Attribution, mira.science) is the target
ontology: Question, Claim, Evidence, Study, Protocol, Request, SourceDocument,
and the relations of `mira.yaml` (supports, opposes, addresses, grounds,
follows, request_for, request_target, the observation slots), with PROV and
the discourse-graph base underneath. The schema files are fetched in
`/mnt/data/projects/research/softland/waist1-laws-graph/mira-schema-fetched/`
(MIRA-science/schema at `54530df6`, 6 December 2026).

MIRA may be grown where it lacks what this needs. When a session first set
Softland work down in MIRA (13 November), it found no relation between two
claims except "replaces", and Sid answered, typed: "we can definetly grow the
schema it was to show a way of thinking and then it is for us to use in our
context how we can." Every kind, relation or attribute you add is named in
`ontology.md` with what MIRA lacked and why yours is the right addition.

The canvas is Sid's PR 23 on `oasisresearchlab/dg-tldraw-web-view` (branch
`feat/swimlane-initial-views`, checked out at
`/mnt/data/projects/dg-tldraw-web-view/dg-tldraw-web-view`). It reads MIRA
JSON-LD through `tools/mira-to-dg-jsonld.mjs` (written for one earlier Softland
graph, Experiment 1), imports it as discourse-graph JSON-LD
(`schema/README.md`), and lays it out in swimlanes with lenses and a focus
spotlight; a graph of more than 90 nodes is shown one group at a time
(`/mnt/data/projects/research/softland/waist1-laws-graph/pr-23-description.md`).
You do not build or change the canvas: part 2 changes the canvas and the
converter to fit your graph, not the other way round. Write the graph as
MIRA JSON-LD in the form that converter reads, extended where your ontology
needs it, and say in `ontology.md` what a view must show that kinds and ties
alone do not (a status, a level, a grouping, what a reader sees first when
zoomed out and how they go in).

The Experiment 1 graph and the 13 November round
(`round-in-mira-2026-11-13-README.md` in the research folder above) are
examples of MIRA used for Softland, not sources for this design.

## What to read

Read these, and a file one of them cites when you need it to settle a node or
a tie. Nothing else. Large files: search them and read windows. Paths are from
`/mnt/data/projects/Softland` unless absolute; `R2`, `R3`, `R4`, `R5` are
`src/proposal/waist1-machine-2026-12-15/run-2` … `run-5`.

The ask and the target:
- the MIRA schema folder and `pr-23-description.md` above;
- `/mnt/data/projects/dg-tldraw-web-view/dg-tldraw-web-view/tools/mira-to-dg-jsonld.mjs`
  and `schema/README.md` in the same checkout.

What is wanted, in prose:
- `proofs/LAWS.md`, its last sections above all: Sid's words for each lock,
  call, answer, Q and R;
- `proofs/pages/3-statements.md` (the S and F statements he approved on 11
  December); `proofs/pages/packets/A.md`, `A-answers.md`;
- `R3/sitting-2-answers.md`, `R3/replies-after-run-3.md`, `proofs/PASS-3.md`;
- `vision/LOG.md` (the vision in his words, verbatim, 174 KB);
- `src-store/README.md`, its "Decisions of …" sections, for the tags `7 Oct`,
  `13 Oct`, `Nov n` (large).

The laws: `proofs/LAWS.md`, `proofs/MACHINE.md`.

Lean:
- `proofs/Machine/Laws/*.lean`, `proofs/Machine/Proofs/LawsCheck.lean`;
- `R4/gate-2.md`, `R4/lawscheck-report.md`, `R4/MORNING.md`;
- `R4/neon-3-list.md`, `R4/arbiter.md` (the statements found weak);
- `R4/cause-map.md`, `R4/next-edition.md` (why statements are false; what the
  core still needs, each line naming its laws and whether one person and her
  agents reach it);
- `R4/red-report.md`, `R4/forms.md`;
- `proofs/Machine/Core.lean`, only where a statement needs it.

Code:
- `R2/builds/A.md` … `H.md`, `R4/builds/A.md`, `R4/builds/H.md` (which build
  owns which laws);
- `R4/harness-now.md`, `R3/harness.md`, `R5/V-report.md`;
- `R4/night/act-door-review.md` (large), `R4/shapes.md`;
- `NOW.md`: the blocks before section 1, and section 4's table.

The product side, what a person or a bad actor can do:
- `proofs/pages/findings/histories.md` (histories X40 to X58, shown on the
  store as built);
- `R5/drafts/W-fusion-red-team.md` (the attacks the red team is to try);
- `R3/ledger.md` (every point left for Sid, one row each, with a mark; 160 KB);
- `src/proposal/OPEN-FOR-SID.md` (large);
- `proofs/Machine/Laws/T_NonEscalation.lean`, `U_NonInterference.lean`,
  `S_DualSilence.lean`.

## What done is

Everything goes under
`src/proposal/waist1-laws-graph-2026-12-16/part-1/`:

1. **`ontology.md`.** How you read the ask. MIRA as it stands: what each kind
   and relation means, and what it lacks here. The mapping: what each thing of
   the four layers becomes, with which relations and attributes, and every
   extension with its reason. For each of the questions above (and the ones
   you add), the path or attribute in the graph that answers it, with one
   worked law shown end to end. What a reader sees at the top and how they go
   in. Which of these are your choices.
2. **`graph.mira.jsonld`.** The graph for every law (1 to 60, not 10), every
   statement in `proofs/Machine/Laws/`, and what you map them to. It says the
   commit of this repository it was made from.
3. **`make/`.** The laws, the statements and their status change every day,
   so the graph is made again, not edited by hand. What needs a reader's
   judgment (why a law is wanted, a tie between two laws, a product scenario)
   is kept in small files of judgment that point into the sources by file and
   line. A script makes `graph.mira.jsonld` from the sources and those files,
   and reads the mechanical parts from the files themselves: a law's text and
   tags from `LAWS.md`, each statement and the laws its comment names from
   `Laws/*.lean`, each statement's status from `LawsCheck.lean`. Running it
   twice on the same sources gives the same file. Python runs as
   `python3 -I`; node here is v20.
4. **`report.md`.** Counts by kind and relation. What was checked, and against
   what. What is left out or thin, and why. What, if anything, needs Sid.

Every node and every tie carries where it comes from (file and line) and
whether the source states it or you drew it. Sid's words are quoted exactly,
with their place; a session's wording is never put as his. Keep apart the law,
the Lean statement, the core's edition and the code: a status belongs to one
of them. A product scenario is grounded in a finding where one exists (an X
history, a takeover of packet A, a ledger row, a red guard, the red team's
list); a scenario you propose is marked as proposed.

Your last message, at most 40 lines: the ontology in brief, the counts, what
the graph cannot yet show, and what needs Sid.

## Bounds

- One session: no subagents, no Agent tool.
- No memtool, and no tool of the softland-memory or recall servers. No web.
- Write only under the folder above. Change no other file: no line of
  `LAWS.md`, no Lean, no code. Commit nothing; the orchestrating session
  reviews and commits.
- Run no Lean build: `lake build Machine` takes half an hour and tens of GB,
  and the statuses are in the files.
- Never read `src/app/server/env.clj` or a `.env` file.
