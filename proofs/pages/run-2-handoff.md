# RUN 2 — where it stands, for the session that carries it on

Written on 11 December 2026 by two sessions: the one that orchestrated RUN 2
until a shutdown of Sid's machine ended it, and the one that carried it on
from the breaks on M1 to packet B. Read [WORK.md](../WORK.md) first. This
page holds what a new session needs and what was only in a session's head.
Everything on it is a session's, and Sid's to turn.

## In one screen

**RUN 2 has stopped at packet B** ([packets/B.md](packets/B.md)), which
waits on Sid. Nothing before it needed him.

| Step of RUN 2 | State |
|---|---|
| D2 and D3 applied to the statements | Done (`d8df729f`). 59 must hold, 12 on trial, 4 examples, S38 struck; S68 to S76 new. |
| Forms, theory, map | Done, and mended three times: twice after the blind read-backs, and once after M1 was searched (seven sentences: X125 to X129, X133, X134, X140). 76 sentences, 72 of them in `Holds`. |
| M0 against each sentence | Done: 42 broken, 17 stand, 14 empty, 3 not checked ([6-m0-against-the-theory.md](6-m0-against-the-theory.md)). Held again to the seven mended sentences: no count moved. |
| M1, the mend | At **d5** ([m1.md](m1.md)). d3 broke 14 sentences in the search and d4 broke 1; each break is judged in [findings/m1-breaks.md](findings/m1-breaks.md). On d5 all ten walks run, `Runs` is proved, and the search in 18 small worlds breaks no sentence ([6-m1-against-the-theory.md](6-m1-against-the-theory.md)). |
| Does M1 hold them all | By argument, sentence by sentence: [joint-check-m1.md](joint-check-m1.md), written of d4, with what the maths side is not sure of. |
| Proofs for all histories | 8 of the 72 are proved of M1 ([7-m1-proofs.md](7-m1-proofs.md)): the ones that rest on the shape of the step and that no choice can turn. The rest wait for Sid's word, since a proof of a choice he turns is thrown away. |
| Packet B | Written: thirteen choices, with [choices.md](choices.md) (57 entries) behind it. |

## What to do next, in order

0. **Sid's word comes first.** He asked for every choice as a product
   statement that he can judge: "lean can code anything if we want to
   formalize a bad idea it will, it is on us to have the right choices that
   can be then formalised" (‹9feec35a›, 11 December). His word on packet B
   and on [choices.md](choices.md) is kept as a D on the statements page.
   Each statement or sentence it turns gets a new version, and what names
   the old one is derived again (`scripts/stale.py` lists it).
1. **Mend the theory once more**, in one ask to the maths side: whatever
   his word turns, and the three small findings of the last read-back
   ([findings/read-back-2b.md](findings/read-back-2b.md): X143, X145, and
   X144 if he takes the other way).
2. **Mend M1 to d6** as his word requires, build it, and search again. The
   builder's briefs: [briefs/run-2/b3-m1-d4.md](briefs/run-2/b3-m1-d4.md),
   [b4-m1-d5.md](briefs/run-2/b4-m1-d5.md). `m1 all` takes about an hour on
   d5, most of it the sentences over two histories in the world
   `roadHolders`.
3. **Prove the rest.** The map is section 4 of
   [joint-check-m1.md](joint-check-m1.md): fifteen invariants in the order
   in which they can be proved, which sentence needs which, and the hard
   ones (`NothingExposed`, `SameInAnyOrder`, `TiesBackToAPerson`). The first
   prover's lemmas are under `Softland/M1/Proofs/` and named on
   [7-m1-proofs.md](7-m1-proofs.md); its brief is
   [briefs/run-2/p1-proofs-foundations.md](briefs/run-2/p1-proofs-foundations.md).
   It proved seven sentences in one sitting, so the sentences that need
   only I4 to I7 are within reach of a second one.
4. **Then RUN 3**, the spec. It has to carry what the model assumes: that
   the id of an act cannot be guessed (X130), and who is shown that a
   person has signed in (X132).

## What the carrying session decided, and where each is written

None needed Sid, by the rules of WORK.md. Each is on
[choices.md](choices.md), marked d4 or d5.

- **The 14 breaks on d3** had one root under ten of them: a verdict looked
  at another layer as it is now. d4 has one rule against it.
  [findings/m1-breaks.md](findings/m1-breaks.md).
- **Three places where sentences could not hold together** in any honest
  design (X125, X126, X127), found while mending and not by the search. Each
  was mended in the theory, not in a statement: his words stand.
- **The maths side's ten findings** (X133 to X142) are judged at the end of
  that page: two more faults of the design (X138, X139) and one of a
  sentence (X140).
- **d5 gives each act an id** and refuses a second sending, as the store
  does (X137). On d4 an act was what it says, so its identity and its words
  were one thing.
- **The proofs were cut short on purpose**, as step 0 of this page asked
  when it was first written.

## Decisions the old session took, and where each is written

None needed Sid, by the rules of WORK.md. Each goes on packet B.

- **X102.** With the number at 2, two holders cannot end each other; S44
  speaks from three holders on. Taken as within S44's own words ("how many
  of them it takes"). [findings/run-2.md](findings/run-2.md).
- **X104.** What the software decides by judges another layer at a point
  that the layer's own line names (way (a)). Way (b), one order for all
  layers, would change F4, which Sid accepted in his own words, so a session
  cannot take it. Not an early stop: under (a) both hold.
- **X116, X117.** Defects of the theory found by the blind read-backs, and
  mended: a layer nobody holds; "it takes the number" as voices on the line.
  [findings/read-back-2.md](findings/read-back-2.md) is the old session's
  judgment of all 161 differences.
- **M1's design**, with eleven ways the theory also allows and M1 does not
  take: [m1.md](m1.md), "Ways not taken".

## What this machine taught, on no other page

- **A command that deletes waits for ever.** Two M1 builders stopped on
  `rm`: in this session a deleting command waits for an approval, and nobody
  was there. Briefs now forbid `rm`, `mv` onto an existing file and
  `git clean`. The orchestrating session did not run one either.
  `proofs/Softland/M1/Scratch.lean` is a builder's scratch file, left in
  place for that reason, and not imported by anything.
- **A subagent can go silent without ending.** A watch on its transcript's
  time of last change told the old session within minutes
  (`~/.claude/projects/-mnt-data-projects-Softland/<session>/subagents/agent-<id>.jsonl`;
  never read the file itself, only its time and, with a few lines of Python,
  the name of its last tool call).
- **A builder should write each file as soon as it is whole.** The third
  builder was told so, and its work survived the shutdown.
- **A blind read-back is worth its cost.** The reader of the Lean found that
  no design could hold the theory, after the maths side had called it sound.
- A subagent of the old session cannot be resumed from a new one. Start a
  fresh one and point it at what is on disk.

- **The login can run out in the middle of a run.** Both subagents of the
  carrying session ended with "authentication failed". After Sid logged in
  again, a message to each agent's id resumed it from its own transcript,
  with what it had read. What it had not yet written to disk was the only
  thing at risk, so a subagent that thinks for long is told to write early.
- **A subagent that waits on its own background run wakes the orchestrator
  each time it waits.** The builder's second round did so sixteen times.
- **The watch on a transcript's time of last change** is a small script run
  in the background: `proofs/scripts/watch-subagents.sh`. It has to print a
  line now and then, or the harness takes it for hung.

## What RUN 2 has spent, by subagents

| Model | Tokens | On what |
|---|---|---|
| Sonnet | 252K | one gatherer: Sid's lines on twenty open questions |
| Fable at max | 564K | one subagent, three asks: forms, theory, map, joint check; the verdict half of S25; the mends after the read-backs |
| Opus | 1,087K | two blind readers (113K, 178K), the comparison (340K), M0 against the theory (457K) |
| Opus | not reported | three starts of the M1 builder: two stopped on `rm` after their reads, the third cut off by the shutdown after most of the build |
| Fable at max | 626K | the carrying session's one subagent, one ask: seven sentences mended, M1 d4 held to every sentence by argument, the map for the proofs |
| Opus | 845K | the carrying session's builder, two rounds (d4, then d5 and M0 again: 550K); a blind reader (99K); a prover (196K) |

Both orchestrating sessions grew large. To keep the next one small: read
this page, WORK.md, packet B and Sid's answer to it; leave the forms, the
theory and the findings to subagents unless a judgment rests on a line of
them.
