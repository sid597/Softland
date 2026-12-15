# J_Limits after neon (stage 4)

## After neon

- Break 15, `aSettingAboveTheCapIsKept` (neon, checked in Lean, `Break_G_H_I_J_T_U.lean` `judgeM_J`): **3, the statement is weak.** Not on the map, not in `next-edition.md`, not LawsCheck's (its J line is about part 3's proof). Law 50: "Any one owner sets the lane's limits"; part 5 was met by a lane of one owner, so a judge asking T for a limit in a lane of two owners or more met all five parts. Mended part 5: the witness lane's owner state has at least two seats and asks at least two (`∃ i os, ownerState l.state.started = some (i, os) ∧ 2 ≤ os.seats.length ∧ 2 ≤ os.T`), and the act names no voice (`∀ i ∈ a.standsOn, ∀ it ∈ l.state.started, it.id = i → it.kind ≠ .voice`). A judge asking T only in lanes of three owners or more still passes; I took two as the smallest case that catches neon's history and that a prover can build.
- Pair: `LawsPairs/J_Limits.lean`, namespace `JAfterNeon`, neon's history with a row on part 5 added (lane made by person 1, her voice, owner 4 added, seats 2, T 2, her row): owner state (2, 2), the part holds a row, the act names no voice, the core takes owner 1's limit alone. That neon's `judgeM_J` refuses this act is neon's checked run (`#guard judgeM_J ... == .refused .backed`), not copied here.
- The prover: part 5's witness now needs a two-owner lane under a base with cap `c` (neon's `hTwoOwn` with a row, under a base whose record holds the cap).

## Changed text

- `Machine.Laws.aSettingAboveTheCapIsKept` (part 5, two new conjuncts; comment).

## Judge

`timeout 900 lake build Machine.Laws.J_Limits Machine.LawsPairs.J_Limits`: "Build completed successfully (19 jobs)."

## Recorded (rule 7)

Of neon's checked breaks in J: settled 0, core wrong 0, weak 1, neon wrong 0.
