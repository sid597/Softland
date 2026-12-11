# RUN 2 — where it stands, for the session that carries it on

Written on 11 December 2026 by the session that orchestrated RUN 2 until a
shutdown of Sid's machine ended it (about 06:56, in the middle of the M1
builder's work). Read [WORK.md](../WORK.md) first. This page holds what a new
session needs and what was only in the old session's head. Everything on it
is a session's, and Sid's to turn.

## In one screen

RUN 2 is at the step "mends M1.. until all hold". It has not reached packet
B, and nothing so far needed Sid.

| Step of RUN 2 | State |
|---|---|
| D2 and D3 applied to the statements | Done (`d8df729f`). 59 must hold, 12 on trial, 4 examples, S38 struck; S68 to S76 new. |
| Forms, theory, map | Done, and mended twice after the blind read-backs (`a210f742`, `68c9565d`, `8a44aa9d`). 76 sentences, 72 of them in `Holds`. |
| Does some design hold them all | An argument says yes ([joint-check.md](joint-check.md)). It was wrong twice and says where. Nothing is proved for a design yet. |
| M0 against each sentence | Done (`69c2baa4`): 42 broken, 17 stand, 14 empty, 3 not checked ([6-m0-against-the-theory.md](6-m0-against-the-theory.md)). |
| M1, the mend | Designed ([m1.md](m1.md), d3). Built in Lean (`Softland/M1/`): all ten walks run and `Runs` is proved. Its search reports **breaks in 14 sentences**, not yet judged. The builder's page is unfinished. |
| Proofs for all histories | Not started. |
| Packet B | Not written. Its likely items are below. |

## What to do next, in order

0. **Sid's word on the choices comes first.** After the shutdown he asked
   for every choice as a product statement that he can judge: "lean can code
   anything if we want to formalize a bad idea it will, it is on us to have
   the right choices that can be then formalised". The list is
   [choices.md](choices.md): 53 statements, each marked as his, as following
   from his yes, or as a session's pick, with the other way and the old
   session's position. Whatever he has said on it is applied before anything
   more is built: as a D on the statements page, a new version of each
   statement or sentence it turns, and M1's design mended to match. Where he
   has said nothing yet, steps 1 and 2 below turn on no open choice and can
   go on; step 3, the proofs, should wait for his word on the eleven entries
   that the page names first, since a proof of a choice he turns is thrown
   away.
1. **Judge the breaks** that the search found on M1. The run's output is
   kept: [m1-runs/2026-12-11-m1-all.txt](m1-runs/2026-12-11-m1-all.txt) (577
   lines; `grep BROKEN`). `proofs/.lake/build/bin/m1 all` makes it again in
   about nine minutes. Each break is one of three things: M1's design is
   wrong (mend [m1.md](m1.md) to d4, the orchestrator's job); a sentence is
   wrong (one more ask to the maths side); or the check is. A first reading
   is in the next section.
2. **Have a builder finish** [6-m1-against-the-theory.md](6-m1-against-the-theory.md):
   the page has what M1 is in Lean, 19 things the builder filled in, and the
   walks, but not the row for each sentence nor its first section. Then
   mend M1 to d4 and run again until nothing breaks. The brief that was
   used: [briefs/run-2/b2-m1.md](briefs/run-2/b2-m1.md).
3. **Prove** what can be proved for all histories. The joint check's last
   section says which sentences go by an invariant (about thirty), which by
   a witness and an invariant, and which are hard (`NothingExposed`).
4. **Packet B**, one short page, and then bring WORK.md's table up to date.

## The breaks on M1: a first reading, not a judgment

From the old session's look at the run's output. Check each against the
output before leaning on it.

| What the search found | Sentences | Reads as |
|---|---|---|
| The first holder lets in a person who has never entered, then leaves: the base is held by nobody who is here | `SomeoneInsideHolds`, `SomeoneInsideMay` | **The design.** Rules 5 and 6 of m1.md: let in only a person who is here, or keep a holder who is here. A real loop: S50 broken on the mend. |
| A give is heard only to a party that is here, and entering is an act on the party's own line. So the verdict on her give tells her whether another has entered, and the order of two lines matters | `SameInAnyOrder`, `NothingExposed`, `AgentCanAnswerFor`, `CanGive` | **The design.** "Is here" is another layer's present (F4). The joint check already says a lend to a party that is not here must be heard. |
| Entering changes what she may in every layer nobody has made (any person who is here may start one) | `ActsChangeOnlyTheirLayer`, `GivenByAHolder` | The design or the sentence: the rule for who may start a made layer should not turn on being here. |
| A give to oneself, and two parties giving each other the right to give | `TiesBackToAPerson` | **The design.** Refuse a give to one who already has it. |
| She cannot write, in her own layer, at the thing that is the bound in G | `CanAddToOwn` | The sentence (it leaves out only what the software decides by in her own layer, which is nothing) or the design (rule 2 refuses it). |
| A layer cannot rest on itself | `CanRestOnAnother` | The sentence: it does not ask that the two parties differ. The blind reader had flagged it. |
| She can raise only an act that was refused, and not to a layer she cannot see that nobody holds | `CanRaiseOwnAct` | The sentence asks it of every act of hers; decide which. |
| An agent that holds the right to give cannot give to a person | `CanGive`, `CanGiveJustThis` | Design against sentence: m1.md lets an agent pass on only by lending, and only to agents and runs. |
| Two states that differ by an act that brings a layer up | `JudgedAtItsPoint` | Not read closely: the check or the sentence. |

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

## Packet B: the items the old session had in mind

A draft of the list, not the packet. Positions are the old session's. Since
this was written, [choices.md](choices.md) gives all of them and more, in
full: packet B is to be made from that page and from what Sid says on it.

1. Two owners cannot remove each other; from three, any two can. One who is
   to be removable by one person is given every permission and not made an
   owner (X102, X103). Position: yes; it follows from his yes to A4.
2. Her own layer can be taken from her by two owners she let in (X116). His
   line of 26 November: who made a lane staying its one owner "is choice not
   a softland made fact". Position: as M1.
3. "Nobody stays behind" when layers share no moment (X104): judged at a
   named point, brought up by an owner of the base, never by one order for
   all. It follows that such a change cannot be tried first (X105), and that
   a first act is out of reach, so a sign-in way works as something read
   before the act is sent. Position: the first way.
4. What a removed owner gave falls with her (X50, X108). Position: falls;
   taking over is something a tool can offer.
5. Letting someone see a layer opens its past; when her seeing ends she
   keeps nothing (X73, X107). Position: as M1 for now.
6. A limit on a lane's total against "as many as she wants" (X71). M1 has
   only a bound on one act. Position: S12 reads "within a limit that the
   owners of the base can always raise".
7. Building on a layer brings what that layer says, not what it was built on
   (X14). Position: as the store has it, with a tool that writes the list.
8. She cannot put a need to a layer she cannot see (X120). Position: yes.

Left for a detail page: a voice that can be taken back (X117); who changes
what the software decides by (X105); what S34 does not yet protect (X124);
and the open questions M1 went round (who may sign in, whoever deploys on
the record, groups, parts, who reads the trail). Sid's own lines on twenty
of these are gathered in [sources-open-questions.md](sources-open-questions.md).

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

## What RUN 2 has spent, by subagents

| Model | Tokens | On what |
|---|---|---|
| Sonnet | 252K | one gatherer: Sid's lines on twenty open questions |
| Fable at max | 564K | one subagent, three asks: forms, theory, map, joint check; the verdict half of S25; the mends after the read-backs |
| Opus | 1,087K | two blind readers (113K, 178K), the comparison (340K), M0 against the theory (457K) |
| Opus | not reported | three starts of the M1 builder: two stopped on `rm` after their reads, the third cut off by the shutdown after most of the build |

The orchestrating session itself grew very large, which is why it is carried
on in a new one. To keep the next one small: read this page, WORK.md,
m1.md, and the run's output; leave the forms, the theory and the findings
to subagents unless a judgment rests on a line of them.
