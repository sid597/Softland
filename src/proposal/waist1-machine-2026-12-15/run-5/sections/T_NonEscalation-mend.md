# T_NonEscalation: the mend (stage 3), on `Frozen: 28c5f962`

Judge, from `proofs/`: `timeout 900 lake build Machine.Laws.T_NonEscalation
Machine.LawsPairs.T_NonEscalation Machine.Laws.U_NonInterference
Machine.LawsPairs.U_NonInterference`: "Build completed successfully (23 jobs)"
(third run; the only warning is frozen `Reached.lean:283`). Histories first run
with `lake env lean proofs/.lake/scratch/T_NonEscalation/T6.lean` (`#eval`).

## The statement (`proofs/Machine/Laws/T_NonEscalation.lean`)

| Statement | What | Why |
|---|---|---|
| nonEscalation **F** | changed, part 1: `backedByTheirOwners l … (Table.v5.idsOf a)` (was `a`); "carries nothing its content leaves out" by kind, `st.kind != .voice` (was `(bodyOf st).isSome`) | map, K337 (as `R5/tries/nonEscalation.md` checked it); law 53 at the sixth pass (3rd line 4) |
| | changed, part 4: the source is held by her or by everyone (`it.heldBy a.sender.who`, was `it.holder = a.sender.who`); new clause: a give to everyone comes from her own ownership (`it.kind = .ownership ∧ it.holder = a.sender.who`) | sixth pass, law 24 (3rd line 7); D6. The old part 4 is false on the frozen core: person 4 gives person 9 from a give to everyone that carries give, taken (`T6`, checked in Lean); the old text asked the source's holder to be her |
| | unchanged: parts 2, 3, 5 | law 56 (road (b)): the first owner's first key is sent by her (`ReachedExamples.firstKey1`), so part 2 holds as worded; D1's `takesT` (frozen `LawsDefs`) keeps the first owner act out of part 1; doc comment says so |

Rule 4: said of reached lines (`nextActAt`, `Reached.lean`) and `Table.v5`; no
part is said of every state. The header's `Deploy.ok` line now says the line
begins empty (D1).

## False and stuck

- `nonEscalation`: run 4's `T_NonEscalation2.…_false`, the map's verdict K337,
  "the statement". The restatement is the map's; run 4's history no longer
  breaks it (`R5/tries/nonEscalation.md`, `backedHolds`, checked in Lean) and
  the pair `T6` shows the voice naming the kept content and not the content
  as sent. Not shown true of every reached line. No stuck statement in T.
- A lend to everyone is not said: law 24 is silent; the map refuses it (its
  ledger row 1). Pending marks: none dropped (section L is still open).

## Pairs (`proofs/Machine/LawsPairs/T_NonEscalation.lean`, namespace `T6`)

From `firstActs`, lane 5 made at base point 4. Hypotheses together: `ok hV`,
the judging point exists, law 53's defaults, `takesT`, the owner act taken.
Part 1: taken on her voice for the kept act ([T,T,T]); refused with no voice
([T, R backed]); refused when it starts a voice of its own. Part 4: owner gives
everyone, taken; person 4 (holding give) gives everyone, refused; person 4
gives person 9 from everyone's give: taken with give, refused without.

## What the core still needs

Nothing new for T.
