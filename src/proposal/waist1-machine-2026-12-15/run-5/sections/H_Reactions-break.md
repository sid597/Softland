# H_Reactions, stage 3 break (run 5, edition 4, frozen 28c5f962)

Fable, 16 December 2026. I changed no file of the machine. Scratch:
`proofs/.lake/scratch/H_Reactions/count_probe.lean`.

**Read:** `oneCountAppliesToEveryParty` and the two definitions it reads that
this run wrote, `heldCount` and `stillCounted` (one statement). Laws 43, 44,
51 (`LAWS.md` 466-477, 517), law 19 (210-220), section L's line on counts
(653-654).

**Counts (rule 7):**

| | count | checked in Lean | by hand |
|---|---|---|---|
| holds | 1 | — | 1 (with five histories checked in Lean as support) |
| the statement is weak | 0 | 0 | 0 |
| the core is wrong | 0 | 0 | 0 |
| settled by the map (not counted) | 2 | 2 shown in Lean | 0 |

Nothing goes back to the mender.

## One row per name

| Name | Verdict | The way | Mark | Smallest case |
|---|---|---|---|---|
| `stillCounted` | holds | read against law 39 ("a write with `:replaces` supersedes every earlier row of its cell; without it both writes are kept") and laws 25 to 28; and against the core's count (`countFor`, `Core.lean` 2388-2402, with `countHeld` on, 3034) | by hand | it is the core's test word for word: a row while it is among `liveRows` of its cell, any other counted thing while `stands`. A core that kept a lifetime total (`countHeld := false`) breaks the statement on the mender's own twin (`hKept`, refused `.limit` with count 0 + 1 ≤ 1 would break clause 2), so the definition does not give the conclusion for nothing |
| `heldCount` | holds | the same filter as `countFor`: place, `countedKind` (= `Kind.counted`, `Core.lean` 285: row, given, lent, release), the item's `root`, `stillCounted` | by hand | — |
| `oneCountAppliesToEveryParty` | holds | by hand, below; then the statement's body run as a check (`chk`) on every act of five histories | by hand; the five histories checked in Lean (`chkAll … = true`) | none found |

## Worked by hand: why I could not break it

1. *The limit in force.* The statement reads `policyFor`, which takes the
   judging point of `Table.v3`; the core judges with `Table.v5`'s. They are
   the same point: `blindAtOwnStamp` is off in `Table.v3` (`Core.lean` 3035)
   and `Table.v5` is `{ Table.v3 with madeIds := true }` (3061), and
   `judgingPoint` reads only the place, the sender and the stamp, which
   `idsOf` leaves. The limit is the last `.limit` of the place in both.
2. *The root.* `Line.step` stamps `actRoot a started agents` on what a taken
   act starts (2697-2698); `agents` is the base's at the judging point in
   both. `actRoot` is in `lawRoots` in each case: a person herself; an agent
   by the same `find?`; a run or a stored reaction by the head of `stood`,
   which is one of the list `lawRoots` maps over. So clause 3 holds, and with
   a counted start the root of clauses 1 and 2 is the core's.
3. *Clause 2.* `.refused .limit` comes only from the refuser's limit line
   (2286-2293): `n < v.count + (counted starts)`, and `v.count` is
   `countFor`, which is `heldCount` at the core's root (rows 1, 2 of the
   table).
4. *Clause 1.* A taken act passed the refuser. The limit line is skipped
   only below level 2 or off a part. Each counted kind is at level 2 or 3
   (2956-2962), and `Act.level` is the highest of what the act starts. The
   level is lowered to 0 only for an owner act resting on silence or the
   timer-on shape (`levelAt`, 2356): both are acts on the fixed path, where
   clause 1 asks nothing (`a.place.isPart`). **Assumed, not checked:** that
   `bySilence` and `timerOnShape` are never true of an act in a part; I read
   their callers, not their bodies.
5. *Not empty.* The mender's guard shows the hypotheses together (reached,
   taken, limit in force 1, count 0); my `chkAll` runs both clauses on taken
   and on refused acts.

## Checked in Lean (support, and the two settled cases)

`cd proofs && lake env lean .lake/scratch/H_Reactions/count_probe.lean`:
exit 0, every `#guard` passes; the three `#eval`s print `hAgent`'s verdicts,
`true` and the roots of its items.

- `chkAll` is the statement's body as a Boolean, asked of every act of a
  history at the line before it (the machine begun empty, `firstActs`,
  `Table.v5`, `okE` true). True of: the mender's `hEnded ++ [row4 60 1]`,
  `hKept ++ [row4 60 1]`, `hRep ++ [row4 62 2]`; my `hAtLimit ++ [rep61]`;
  my `hAgent` (nine acts, two refused `.limit`).

**Settled 1: a replacing write at the limit is refused** (the map's section
6, "Theirs … what a limit counts (K218: items started, and by D11 those that
stand)"; D11; `LAWS.md` 653, "what a limit may count" is open in section L;
the statement carries the pending mark). Limit 1; person 4 writes a row into
cell (1, 1); her next write, which replaces that row, is refused `.limit`:
the count is read before the act (1) and the act's start is added (2 > 1),
though what she would hold after it is 1 (the same two writes under a limit
of 2 are taken and leave her count at 1). Clause 1 asks exactly this
(`heldCount` before + k ≤ n), so the statement and the core agree, and a
core that netted the act's own replacing would break clause 1. With every
cell of hers full, a person at the limit can change none of them. One person
reaches it: yes. It wrongly takes an act or touches a stored form: no (it
refuses one). Shown by the guards under "1. A replacing write at the
limit".

**Settled 2: an agent the base keeps for nobody draws on its own count**
(the map's section 6, ledger line 3: "Its count goes to itself (C12)"; law
60 against law 43). Limit 2 in part 5; person 4 lends write to agent ⟨1, 9⟩,
which the base keeps for nobody. The agent's first two rows are taken and
its third refused; person 4's own row is then still taken (her count is her
lend, 1), her second refused. So four counted things stand under a limit of
2 on person 4's one give. `lawRoots` says the same (`[.agent n]`), so the
statement holds. Shown by `#eval verdictsOf hAgent` (six taken, refused,
taken, refused) and the roots printed after it.

## For Sid's page (rule 13)

| Claim | What shows it |
|---|---|
| the statement's body holds on 5 histories, 31 acts | `count_probe.lean`: `#guard chkAll …` (four) and `#eval chkAll hAgent` printing `true` |
| a replacing write at the limit is refused | `count_probe.lean`: `#guard verdictsOf (hAtLimit ++ [rep61]) == […, .refused .limit]` |
| an unkept agent's rows are counted to the agent | `count_probe.lean`: the last `#eval`, roots `agent { person := 1, value := 9 }` |
| `bySilence` / `timerOnShape` never true in a part | assumed |

## Recorded (rule 7)

H, fable: weak 0 (0 in Lean), core wrong 0 (0 in Lean), settled by the map 2
(both shown in Lean).
