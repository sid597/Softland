# Brief t2 — the maths side: five forms to mend, and M1 d4 held to the theory by argument

RUN 2, 11 December 2026. For one subagent on the mathematics. Your whole
brief is this page. Work in `/mnt/data/projects/Softland/proofs`.

## What the work is, in four lines

Softland's product statements (`pages/3-statements.md`, set by Sid) were put
into fixed forms (`pages/4-forms.md`) and into Lean sentences over any design
(`Softland/Theory.lean`: 72 in `Holds`, 2 in `Deploy`, the walks in `Runs`).
M1 is a design meant to hold them all (`pages/m1.md`). A search in small
worlds broke 14 sentences on M1 d3. The orchestrator judged each break
(`pages/findings/m1-breaks.md`) and mended the design to d4. Five of the
judgments say a sentence is wrong. Those five are yours, and so is the
question the search cannot answer: do the sentences hold together on d4?

`WORK.md` is the map of the whole work if you need it. You do not need the
statements page beyond the statements a mend rests on.

## Read, in this order

1. `pages/findings/m1-breaks.md` (the judgment, and findings X125 to X132)
2. `pages/m1.md` (M1 d4; "What changed from d3" at its end)
3. `Softland/Theory.lean`
4. `pages/4-forms.md`, and `pages/joint-check.md` for what was argued before
5. `Softland/M1/Basic.lean` only if a rule of the page is unclear: it is d3
   as built, and a builder is changing it to d4 while you work

## Part A — mend five forms

For each: change the definition and its docstring in `Theory.lean` (keep the
"Rests on" line true), the entry on `pages/4-forms.md`, and
`pages/5-map.md` where the map changes. The positions below are the
orchestrator's. Turn one if the mathematics says otherwise, and say so with
your grounds.

- **X128, `CanAddToOwn`.** It leaves out what the software decides by in her
  own layer, which is nothing. Position: "in the common layer", as its
  siblings say.
- **X129, `CanRestOnAnother`.** Position: the two parties differ.
- **X125, `CannotTell` / `NothingExposed`.** As formed it cannot hold beside
  S50 and S44: it hides a person's entry, and it counts the verdict on an
  act of hers that names an act which is there after one way on and not
  after the other. Position: both ways on are histories in which every act
  comes after the acts it names (`Causal`), and in `SeesSame` the verdict on
  an act of hers counts only where each act it names is on its line after
  both or after neither (the pattern `JudgedAtItsPoint` already uses). Say
  what the mended sentence still forbids, with two histories it catches, and
  what it gives up (X130). If a stronger mend holds on d4 and keeps more of
  S34, prefer it.
- **X126, `RoadStaysShown` against `ShownOnlyIfHers`.** They cannot both
  hold once someone who answers is ended; with `SameInAnyOrder`, "stays
  shown" would also show her asks put after she was ended. Position: shown
  follows who answers now. `RoadStaysShown` becomes what S51 says: the asker
  is always shown her ask and what names it, and whoever answers for a layer
  is shown every ask on the record that was put to it. Check `AskIsShown`,
  `AnswerIsShown` and `ShownOnlyIfHers` against d4's rule for "shown".
- **X127, `CanStayOrFollow`.** The exact point "where the common layer's
  line now ends" cannot be named when the newest act of that line repeats an
  older one, and naming by place breaks `SameInAnyOrder`. Position: it asks
  for a point at which the common layer said what it says now.

Rules for part A:

- **Keep the `Design` structure as it is.** M0 and M1 both fill it. If a
  mend needs a new question, do not add it: write the finding and what it
  would cost.
- **Keep every name.** M0's and M1's checks are written against them. A
  changed meaning under an old name is the point; a new name is not.
- Make each change to `Theory.lean` whole, then build it:
  `lake build Softland.Theory` (`proofs/README.md` says how). Leave the file
  compiling whenever you stop. A builder compiles against it in the same
  tree while you work.
- Do not edit anything under `Softland/M0/` or `Softland/M1/`. List in your
  report which of their checks restate a sentence you changed.
- What a mend gives up is a finding: number new findings from X133, at the
  end of `pages/findings/m1-breaks.md`, in the form the page uses.

## Part B — hold M1 d4 to every sentence, by argument

The search runs worlds of a few parties to depth 2 to 4, and no world mixes
every kind of act. X125, X126 and X127 were found by thought, not by the
search. Before a builder spends days on proofs, go through every field of
`Holds` and both of `Deploy`, on M1 d4 as `pages/m1.md` says it, and write
`pages/joint-check-m1.md`:

1. **For each sentence**: holds by an invariant (state it), holds by a
   witness (give the acts), holds for a reason of shape, or **breaks** (give
   the shortest history you can). One line each where it is plain; more
   where it is not.
2. **Where two or more sentences cannot hold together on any honest
   design**, as in X125: the sentences, the history, and which you would
   mend. This is the part that matters most. "Honest" means no empty truth:
   a base that can come to three holders, layers that can be made, asks that
   are replied to, holders that can be ended.
3. **Where d4 is wrong or loose**: a finding against M1@d4, with what you
   would change. Do not edit `pages/m1.md`: the orchestrator mends the
   design.
4. **The map for the proofs**: the invariants of M1 d4 that the proofs will
   stand on, each stated exactly in words that a builder can turn into a
   Lean statement over M1's state (for example "every holder of every layer
   is a person who is here", "the base has a holder", "a given 'may' hangs
   on something that is still there"), in an order in which they can be
   proved one by one, and for each sentence which invariants it needs. Mark
   the sentences that are hard, and say why.

Give your view and its grounds on each point. Where you are not sure a
sentence holds, say so plainly rather than argue it through.

## What not to do

- No gathering, no building of M1, no search runs, no proofs in Lean beyond
  what `Theory.lean` already holds. No redoing of forms that no finding
  touches.
- Write only under `proofs/`. Leave `proofs/gemini/` alone. Never read
  `src/app/server/env.clj` or a `.env` file.
- **No command that deletes or overwrites**: no `rm`, no `mv` onto an
  existing file, no `git clean`, no `git checkout` of a file, no `git
  stash`. Such a command waits for an approval that nobody is there to give.
  Do not commit: the orchestrator commits.
- Write each page as soon as it is whole. If you stop early, what is on disk
  is what counts.

## Done is

- `Theory.lean` builds, with the five sentences mended (or a position turned
  and said).
- `pages/4-forms.md` and `pages/5-map.md` agree with it.
- `pages/joint-check-m1.md` is written.
- `pages/briefs/run-2/t2-report.md` is written, and your last message is the
  same text, in at most 50 lines: what changed in each of the five and
  where you turned a position; the sentences that break or cannot hold
  together on d4, each in one line; what you would change in d4; which
  checks of M0 and M1 are now stale; what you are not sure of.
