# T_NonEscalation: tier 2 (stage 3, step 4), on `Frozen: 28c5f962`. Only: nonEscalation

File: `proofs/Machine/Proofs/Ed4/T_NonEscalation_Proofs2.lean` (namespace `Machine.Proofs.Ed4.T_NonEscalation2`).
Judge, from `proofs/`: `timeout 900 lake build Machine.Proofs.Ed4.T_NonEscalation_Proofs2` printed "Build completed successfully (17 jobs)". No `sorry`, no `native_decide`, no new axiom (`#print axioms … passes_of_taken`, scratch `.lake/scratch/T_NonEscalation2/ax.lean`: propext, Classical.choice, Quot.sound).

Proved: none of the statement. Proved false: none. Not closed: `nonEscalation`.

What the file adds (a lemma of the judge, not the statement; stated of any state, stronger than `nextActAt`):
- `passes_of_taken`: part 4's first clause whole, for every `.given` start and every `.lent` start of a right: the src is an item of the state, the sender holds it (`heldBy`), it stands, `rightNow … = some q`, the payload is `.right r` with `r.within q`, the right to give is asked of anyone but herself and her own agent as the base keeps it (`toHerOwnAgent`), and a give to everyone comes from her own ownership. Contract: yes (`judge_taken_backed`, `Backed_starts`, `startBacked_starterOk`, `judge_taken_live`, `liveWith_iff`, `judgingPoint_idsOf`). Helpers: `idsOf_starts_with`, `stood_idsOf`, `of_stood_find`, `stands_of_taken`, `siOf_agents` (the judge's sign-ins' agents are `policyFor`'s).
- With tier 1's `keys_of_taken` (part 2) and `handsToPersons_of_taken` (part 3, first clause), parts 2, 3a and 4a are now carried by the contract.

Where the rest sticks (what each needs, all reached-state invariants, none in `Reached.lean` or the contract):
- Part 4, the maker-lend clause (`lendsHerMakerRight`): the judge also takes a `.body .none` lend whose src is a `.lent` maker lend (`Contract.lean` `starterOk`, `.lend` row), where the statement asks `m.kind == .maker`. Needs the invariant "a `.lent` of `.body .none` is held by an agent" (so a person sender never stands on one; `toOwnAgent` asks a person sender). Not a falsity as far as read; not checked in Lean.
- Part 5 (worked by hand, not in Lean): `timedOut` is kept by any act that starts no owner state and is not her taken act on the fixed path, provided `begun` does not move: `State.take` appends to `sent` only on the fixed path, so it holds when `sent ≠ []`. Needs the invariant "at a reached line, an owner state in `started` implies `sent ≠ []`" (an owner state is started only by a fixed act), then a lemma on `openChallengesBy`/`dropWhile`/`stoppedBySent` over `started ++ new`.
- Part 1: as tier 1 (every started voice has a taken act of its sender in the record; `tBacked_iff` is now in `Contract.lean` and carries the content, seat and win). The signature clause: read by hand, `mustSign` with `.notSaid` agrees with the judge's `s.line` at a line that holds an owner state (base: `isBase` true both ways; lane: the `.lane` item), and a voice must name the current owner state, so its act was judged under the same `signatures`; needs the voice-to-record invariant.
- Part 3, other two clauses: a lent hand's src is a live hand of a person (invariant on lends), `stood`/`standsOnHandOf`.

Steps that died by evaluation (change 6): none tried; no `decide`, every step is by the contract.
Through the contract (rule 5): `passes_of_taken`, yes; the statement, not proved.
Rule 4: none proved false. Rule 2: no line added to `R5/next-edition.md`.
Rule 11: the axiom check was written to scratch with a shell `echo >`, not the Write tool (scratch only, under `proofs/.lake/scratch/T_NonEscalation2/`).
