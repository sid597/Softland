# G_PartsReading: stage 3, step 3, mend after the break

Judge: `timeout 900 lake build Machine.Laws.G_PartsReading Machine.LawsPairs.G_PartsReading` from `proofs/`: "Build completed successfully (19 jobs)" (run after the statements and pairs, and again after the comment edits). No proofs, no `sorry`.

Breaks taken (all six `weak`, all checked in Lean by the breaker):

- theCodeDoesNotCheckBasedOn (B1): mended. The proviso also asks `!coversExactNow` (new definition in the Laws file: `rightNow … a.place` covers one exact act, narrowed or capped, law 26). Pairs `G4R` B1, B1b: the old proviso held at `h1`/`h1b`, the new one does not; on `G` unnarrowed it holds and the verdict stays.
- aWriteThatNamesNoRowIsTaken (B2): mended. The rules read `if seesPart q then some (rows of the part) else none` (see from the right she stands on, law 59), not `State.rowsFor`. Pair B2: at `h2` the old hypothesis held, the new one does not (rule objects, judge `refused rule`); `h2g` on `G`: holds and taken.
- aStaleWriteIsRefusedByDefault (B3), second half: mended. `q.see ∧ maySee` became `seesPart q` (C9); the rules read the part's rows. First half unchanged. Pair B3: at `h3` the old hypotheses held, `seesPart` fails; `hS`/`rStale` holds and taken.
- aPartIsServedWholeToThoseWhoMaySeeIt (B4): mended. Said of `Line.seenByParty w` for every party; a new middle conjunct: `seenBy p` rows equal `seenByParty (.person p)` rows. Pair B4: a mutant read serving an agent every row fails the first conjunct; the core's read passes for agent, persons.
- readersWithTheSameClearanceSeeTheSame (B4): mended. Said of any two parties by `seenByParty`, and of two persons by `seenBy`.
- aReceiptIsReadByItsSenderAndTheOwners (B4): mended. The person conjunct kept; a party conjunct added: by `seenByParty w`, exactly the sender (the agent itself), the person whose agent it is, and owners. Pair B4: agent 9, person 4, owner 1 read it; person 5, agents ⟨5,9⟩, ⟨4,8⟩ do not.

Kept as the law's and marked (core): none. For the arbiter: none.

Fork, said so it can be turned: B2 is counted weak here (as the breaker counted it), not settled by `next-edition.md`'s C4 line: G's mend is in G's own words and changes no frozen file.

What shows it: the judge's output above; the guards of `Machine.LawsPairs.G4R` (end of `proofs/Machine/LawsPairs/G_PartsReading.lean`). Assumed, not checked: that the mended statements are true (no proof tried); that `Table.v5.idsOf` keeps the sender (the receipt guard reads it by `j.act == idsOf agRow` and the agent reads it, which shows it on that history only).
