# H_Reactions: stage 3, mend

Judge: `timeout 900 lake build Machine.Laws.H_Reactions Machine.LawsPairs.H_Reactions` from
`proofs/`, first run: "Build completed successfully (19 jobs)". No proofs.

Form: a verdict is said of the next act at a reached line, `nextActAt` (`proofs/Machine/NextAct.lean`,
imported; no other defined). Table: `Table.v5`; law 44's ceiling a parameter over it (`v5WithMaxChain c`,
new in the section file, as `LawsDefs`' `v3WithMaxChain` is for `.v3`).

| Statement | Row |
|---|---|
| aPersonIsNeverHeldBack | changed: `Table.v5` (and `.v5` with causes off) for `.v3`. Said of every line: law 45's "a person is never held back" is said of every state the act meets |
| oneCountAppliesToEveryParty | changed: of `nextActAt .v5 b l a`, not `run .v3 base s h` from any `s`; words kept (39: C13); the "false of the core" note gives way to the map's cause; pending section L kept (law 43: "finer counts stay open") |
| aChainOfLendsHasAMaximum | changed: of `nextActAt (v5WithMaxChain c) b l a`, not any state; words kept (39: C2); pending mark dropped (law 44 says where the number is and what bounds it) |
| storedCodeWritesOnlyWhereItsCauseSat | changed: of `nextActAt .v5 b l a`; the hypothesis on the begun state's releases dropped (a reached line holds only releases a taken act started); words kept (39: C10) |

Said of every state (rule 4): aPersonIsNeverHeldBack only ("never", law 45).

The 39 of H (rule 6), by `R4/cause-map.md` rows 32-34: oneCountAppliesToEveryParty C13;
storedCodeWritesOnlyWhereItsCauseSat C10; aChainOfLendsHasAMaximum C2. All on a cause of the core:
each keeps its words; only its domain and table changed.

Faults: K262 in every statement. No fifth-pass change falls in H.

New statements: none. New definition: `Laws.v5WithMaxChain`.

Pairs (`LawsPairs/H_Reactions.lean`): run 3's guards kept on `.v3` (the C10 guard at `hExfil` already
turned). New namespace `Machine.LawsPairs.H4`: each statement a taken and a refused history at lane 5
from a `Deploy.ok` deploy, `ok t h` and `point t h a` (the Bool halves of `ReachedWhole` and of
`nextActAt` at a lane), under `.v3` and `.v5`:
- never held back: person 4's row on `G` taken, person 5's refused `.live`; both answers equal with causes off;
- one count: limit 1 on part 5; person 4's first row taken, second refused `.limit`; the hypotheses
  together (taken, a part, limit in force `some 1`, count 0, then 1);
- chain: person 4 lends person 5 from `G`: taken under ceiling 8, refused `.backed` under 0;
- stored code: reaction 1 on its lend writes into part 5 after person 1's row there: taken; fired by a
  row the line lacks: `.code`; into part 6 without a release: `.backed`.
Probe: `proofs/.lake/scratch/H_I/probe.lean` (`lake env lean`, values as guarded).

What the core still needs: nothing new from H.

Assumed, not checked: that a reached line holds only releases that hang and that a person gave (why the
hypothesis went); the vault and base cases of a stored reaction are not paired at the base.
