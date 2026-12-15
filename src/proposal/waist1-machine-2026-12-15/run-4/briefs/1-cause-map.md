# Stage 1: the cause map (fable, xhigh; 45 minutes, 50 tool rounds)

Read `R4/briefs/COMMON.md` first. You write one page and change no Lean.

## Goal

Run 3 found one fault of the core five times over: a hand lent to a
person's own agent turned up in E, F, T, D and H, and a draft lane that
counts an ended right as standing in E, I, D, B and G. Each section paid a
loop for it. This run mends the core **by cause** (rule 1). Your page,
`R4/cause-map.md`, sorts every known fault of the core by its cause, so
that one mend closes each cause once, and so that every later breaker and
prover can tell a known fault from a new one (rule 6).

## What exists

- `R3/next-edition.md`: 37 lines of changes the core still needs. Two
  carry Sid's answer of 15 December (R1, R2).
- `R3/ledger.md`, the table rows K250 to K315 (line of row K*n* is 41 + *n*)
  and the section "Run 3's rows" (line 358 on). The core's 34 faults:
  K252, K255, K256, K263–K265, K267–K271, K273, K275–K277, K280–K282,
  K286, K287, K289–K296, K305–K307, K309, K312, K313; and the rows that
  point at them (K272, K279, K310). K256 is law 18: a person holds one seat
  in a lane. K308 and K311 are faults of `LawsDefs.lean` (`takesT`,
  `standsOnHandOf`), and K268 asks that `State.hides` read the record's
  count: `LawsDefs.lean` freezes with the core, so these are causes too.
- The 39 statements proved false of edition 2: `R3/lawscheck-report.md`
  (by section), `proofs/Machine/Proofs/LawsCheck.lean` (each with its
  `_false` theorem, in `proofs/Machine/Proofs/Laws/<X>_Proofs*.lean`, whose
  proof holds the history), and the section reports
  `R3/sections/<X>-{mend,break,prove}*.md`. `R3/check-neon-2.md` holds
  neon's histories (section 6 its Lean).
- `proofs/LAWS.md` at its fifth pass, the authority. Its last section (line
  848 on) and `R3/replies-after-run-3.md` say what the fifth pass changed:
  laws 3, 26, 54, 59, 60.
- `proofs/Machine/Core.lean` and `LawsDefs.lean` at `d7a609cc`;
  `R4/core-digest.md` gives every definition with its line.

## The page

For each cause, an id (`C1`, `C2`, …) that every later session cites:

- what is wrong, in which definition, at which line of `Core.lean` or
  `LawsDefs.lean`;
- the change, as the text of the new definition or a rule exact enough to
  write it from;
- the laws it rests on (number and words), and what it must not open. The
  two causes named above are read against every change that touches a
  lend, a draft lane or a hand;
- the ledger rows and `next-edition.md` lines it closes;
- which `_false` theorems it must turn, and which guards exist for it (in
  `Edition2Pairs.lean`, `LawsPairs/`, or none yet).

Then:

1. **The 39, one row each:** the statement, its section, and either a cause
   of the core (its id) or "the statement", with the restatement in one
   line. A statement false only at a state no lane reaches is "the
   statement": it is said of reached states (rule 4).
2. **The order of mending,** with why (a cause that changes a type first).
3. **What is left out of this edition, and why:** the interpreters (K274,
   K278), and anything else.
4. **The fifth pass in the model.** An act's id is already its makers' data
   (`ActId`, `.picked` and `.caused`, `Act.idOk`), with no hash in the
   model. An agent's id and an item's id are modelled the same way: an id
   that is what it was made from, so that two ids made from different
   things are never equal. Say, for an item's id, whether `Id` stays as it
   is with a maker the judge checks, or becomes a structure: the one that
   turns fewer proofs, with the count of definitions each touches. The
   bytes are brief A's. An act that names an item not hers and one that
   names an item not there get the same answer (law 59).
5. **For the ledger:** a place where two laws pull apart is a row for the
   ledger, not a choice of the map's. Write each in one line with the two
   laws' words.

## The judge

`proofs/LAWS.md`, for what each change must do. Where you claim a cause
closes a `_false` theorem, name the step of its history the change turns.
A claim you checked in scratch Lean (`proofs/.lake/scratch/map/`, run with
`lake env lean` from `proofs/`) is marked so.

## Files you may write

`R4/cause-map.md`, scratch under `proofs/.lake/scratch/map/`.

## Recorded

Rule 1: at the top of the page, the number of causes, and for each cause
how many of the 39 it must turn.

## Reply

At most ten lines: the number of causes, how many of the 39 go to a cause
and how many to their statement, what is left out, the item-id choice, the
rows for the ledger.
