Model opus, effort high. Waits for nothing: it can start as soon as this file is on disk.

# F · `path2/allowed-intents`: the table of kinds, what can refuse an act that has standing, and intents

This brief was `path2/outbox` in the spec of 13 December. Under the laws a
call out is "an intent on a line" (law 15): a row, and no table of the
gate's. What is left of the outbox is two small functions, the last part of
this brief. The larger part is new: the third of the gate's three verdict
functions, which no brief owned.

## The goal

Write, as new pure Clojure files:

- **The table of kinds, as data.** For each kind of thing a lane holds: where
  it sits, who starts it, who ends it, how long it lasts, and its level.
- **Allowed.** An act whose ids are live and whose sender has the standing
  can still be refused by four things: a ceiling of the code, the lane
  being closed, a limit, a stored rule. Each reaches only some acts. An act
  that only takes away is reached by the ceilings alone.
- **Intents.** Which intents of a part are still open, and the id of a
  result, so that a result sent twice is one act.

Write the proofs beside them. You wire nothing into the module and you
change no existing file.

The laws are `proofs/LAWS.md`: laws 9, 13 to 15, 19, 20, 39, 43, 49 to 52
and 55. They are the authority. A computable Lean model exists and is named
below; it is a session's proposal, and where it and the laws differ the
laws stand and you report the difference.

## What exists

Read these in the main tree, at these paths. Tonight's pages may not be in
your worktree, so read them here and write only there.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`: how this repository
  and the store's tree are written. Code says what happens; a check with
  its sentence says what must hold; a short note only for a why, a trap or
  a limit; no README and no map of the tree.
- `/mnt/data/projects/Softland/proofs/LAWS.md`: the laws named above, and
  section L.
- `/mnt/data/projects/Softland/proofs/MACHINE.md`, §6 (refusers and
  levels), §7 (slots) and §11 (the table of kinds).
- `/mnt/data/projects/Softland/proofs/Machine/Core.lean`: `Kind`, `Entry`,
  `Starter`, `Ender`, `Lasts`, `Naming`, `Sits`, `Lvl`, `Power`, `Code`,
  `Table`, `Table.v3`, `Stale`, `Rule`, `Rule.refuses`, `Policy`, `Open`,
  `View`, `limitInForce`, `refuser`, `Allowed`, `endLevel`, `Act.level`,
  `countFor`. Another session is changing this file tonight. If
  `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`
  is not on disk, the file is mid-change: take the table from
  `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/shapes.md`,
  section 7, the rules from the laws and this brief, and say so in your
  report.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/statements.md`,
  items 4 and 8. Each row has a pair of short histories in
  `/mnt/data/projects/Softland/proofs/Machine/Pairs.lean`.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/check-laws-v3.md`:
  law 52 failed the check against what was put to Sid. You build on it, and
  it is an input below.
- `/mnt/data/projects/Softland/proofs/PASS-3.md`, "After the third pass":
  L21 and L23, neither answered.
- Today's store, as what exists and not as a base: the numbers of the
  limits and the ceiling in
  `/mnt/data/projects/Softland/src-store/softland/store/door/declaration.clj`
  (`default-limits` and the ceiling beside it). Today only `:system` writes
  a lane's limits; that ruling is retired (`LAWS.md`, section K).

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/allowed-intents /mnt/data/projects/Softland-path2-allowed-intents main`.
  If the branch or the folder is already there, delete nothing: report it
  and stop.
- Write and commit in that worktree and nowhere else. No push, no merge, no
  rebase onto another branch. No attribution line of any kind in a commit
  message.
- The shell is zsh: an unquoted variable is not split into words.
- Never read `src/app/server/env.clj` or a `.env` file. Name an environment
  symbol; never its value.
- You write no Rama. If you read or explain Rama code, load the `rama`
  skill first. If you ever run a check on a cluster, it runs behind `flock`
  on
  `/mnt/data/projects/Softland/src/proposal/backend-on-rama-2026-10-02/before-real-data/runs/cluster.lock`.
  Nothing in this brief needs a cluster.
- Run the proofs from the worktree's root:
  `clojure -M:store -m softland.store.allowed-proof` and
  `clojure -M:store -m softland.store.intents-proof`.

## The files you own

All new. You touch no other file.

- `src-store/softland/store/gate/kinds.clj`: the table, as data.
- `src-store/softland/store/gate/allowed.clj`: levels and refusers.
- `src-store/softland/store/intents.clj`
- `test-store/softland/store/allowed_proof.clj`
- `test-store/softland/store/intents_proof.clj`
- `src/proposal/waist1-machine-2026-12-15/run-2/builds/F-report.md` (make
  the folder if it is not there)

## The forms your functions take

Forms in memory, for your functions and your proofs. They are not stored
forms: brief H maps whatever is stored onto them.

```clojure
;; one entry of the table
{:sits       :part | :fixed-path | :the-policy | :a-persons-record   ; the last two only in the base
 :started-by :write | :give | :lend | :upload | :one-owner | :owners-by-T
             | :owners-by-T-or-handed | :owner-act | :herself | :her-own-key
             | :the-making | :the-door
 :level      0 | 1 | 2 | 3 | :of-the-act-it-names
 :lasts      :once | :while-its-source | :until-replaced | :a-mark
 :naming     :must | :may | :never                 ; does a start into a slot name what it replaces
 :ended-by   #{:holder :giver :lender-above :one-owner :owners-by-T :handed :owner-act}
 :end-level  0 | 1}
;; these are the words of `Starter`, `Ender`, `Lasts`, `Naming`, `Sits` and
;; `Lvl` in Core.lean, in plain form. If the mended core has a word that is
;; not here, add it and say so.

;; an act, as the gate has taken it apart
{:sender <party> :place <place>
 :starts [{:kind … :slot … :replaces … :holds …} …]
 :ends   [<id> …]}

;; what Allowed is given beside the act
{:level      <the act's level>
 :open?      true                    ; false once the lane is closed
 :limit      <the lane's limit for this part, or nil>
 :cap        <the base's cap at the judging point, or nil>
 :count      <what the person at the root of the sender has done in this part>
 :rules      [<rule> …]              ; the part's stored rules
 :global     [<rule> …]              ; the base's global rules at the judging point
 :rows       <a function of no arguments that gives the part's rows>
 :may-see?   <whether the sender may see the part>}

;; a rule, until the interpreter exists: a function that can only say "refuse"
{:refuses? (fn [act rows] …)}        ; `rows` is the function above; a rule that
                                     ; looks only at the act never calls it
```

## The rules, from the laws

1. **The table** (`MACHINE.md` §11). It is the one place where the kinds are
   told apart. It is data: a map, with no rule in a function that the map
   could hold.
2. **Levels** (`MACHINE.md` §6). The level of an act is the highest level of
   what it starts and ends.

   | Level | An act that |
   |---|---|
   | 0 | only ends ids, or leaves a mark on the fixed path that nothing guards: an "I am here", a challenge, a voice for a level-0 act |
   | 1 | changes a control: a rule, a limit, a setting, the owner state, the close, a piece of the base's policy, a signing key |
   | 2 | starts a permission |
   | 3 | starts a row, with or without a hold on bytes |

   A voice has the level of the act it names. The level of an end is the
   end level of the kind it ends. The level of each kind is a field of its
   entry, and the table is the authority for it. `MACHINE.md` §6, as it
   was before tonight's mend, has a challenge at level 1; the table for the
   third pass (`Table.v3`) has it at 0, which is what lets a closed lane
   take one (law 20).
3. **What each refuser reaches** (laws 19, 20, 49).

   | Refuser | Reaches |
   |---|---|
   | The code's ceilings on one act | every level |
   | Close | levels 1 to 3 |
   | Limits | levels 2 and 3 |
   | Stored rules, the part's and the base's global ones | level 3 |

   A limit applies only to ordinary writes into parts and to the giving of
   permissions. A stored rule applies only to ordinary writes into its own
   part. Neither applies to the fixed path, to an act that only takes away,
   or to the setting and lifting of rules, limits and settings. So a rule
   or a limit never blocks its own removal.
4. **Limits** (laws 43, 50, 51). Any one owner sets a lane's limits. The
   limit in force is the lower of the lane's limit and the base's cap at
   the point the act is judged at. A setting above the cap is kept and not
   refused. The count is of what the person at the root of the sender has
   done in that part. The code holds no lifetime total for a lane.
5. **Close** (law 20). A closed lane stays readable and still takes acts
   that only take away. Removal by silence still works in it.
6. **Stored rules** (laws 9, 13). A rule can only refuse. A rule that looks
   only at the act runs for every sender. A rule reads its part only
   through what the act's sender may see: an act on which it reads outside
   that is refused, and on every other act it runs for every sender. A
   global rule judges rows only, and looks only at the act.
7. **A stale write** (law 39). `:replaces` names one row of its cell and
   needs see. Whether a write with it is refused as stale is a rule of its
   part, as data. The default: it is refused unless the row it names is the
   latest of its cell. The code holds this default only until stored rules
   run.
8. **The making of a lane** is judged by the base's policy: by default any
   person who has signed in may make one, and the base's owners can narrow
   it to persons who hold a right given in the base. Nothing else on a
   fixed path is judged by the policy (laws 19, 55).
9. **Must take** (laws 19 to 21). An act that only takes away, or an "I am
   here", from a sender with the standing for it and within the code's
   ceilings, is taken whatever rules, limits or close the lane has.
10. **An index fold never refuses or delays a write.** A fold that fails
    marks only its own index stale (law 14).
11. **Intents** (law 15). The gate makes no calls out. A call out is an
    intent on a line; a worker outside performs it and writes the result
    back as an act. So: an intent is open while no taken row names it as
    its result. The result's act id is made from the intent's id, so a
    result that is sent again is the same act and is answered, not judged
    twice (law 54).

## What is open, and the input you take for it

Nothing below may stop you. Each is an input of your functions with the
default given, and your report lists each as "an input, not decided".

| Matter | Where it is open | Input, and its default |
|---|---|---|
| How many owners each power takes | **Law 52 failed step 0** (`run-2/check-laws-v3.md`): it calls defaults what laws 22, 28 and 56 say as rules. Section L leaves a number for each power open | The `:started-by` and `:ended-by` of each entry say `:one-owner` or `:owners-by-T`, with law 52's list as the values. The owner act and the close are `:owners-by-T` and your code refuses a table that says otherwise |
| The numbers of the code's ceilings | law 49 names none | `:ceilings`, a map. Default: the numbers of today's ceiling in `door/declaration.clj`, copied as data with a note of where each came from |
| That the ceilings also bound what it costs to refuse | `PASS-3.md`, L21 | The ceilings are checked before every other refuser, and nothing is read for them but the act |
| What a closed lane takes so that removal by silence works | `PASS-3.md`, L23 | `:close-takes`, a set of kinds. Default: a challenge, an "I am here", a voice for a removal by silence or for an act that only takes away, the removal itself |
| What a stored rule is | section L: the operations are chosen when the interpreters are merged | The function form above |
| What "stale" means | law 39: a rule of the part, as data | `:stale`, one of `:latest` (the default), `:not-replaced` and `:all-live`. Build all three (`Core.lean`, `Stale`) |
| What a limit may count | section L | Acts done. Never things held |
| Which rows are intents, and which row is the result of which | data of the part; no law names a form | `:intent?`, a function of a row. `:result-of`, a function of a row that gives an intent's id or nil |
| The bytes of an act id | `shapes.md` 14 | `:id-from`, a function of a sender, a lane and a pick. For your proof, any function that gives equal ids for equal inputs and no others |
| Who may make a lane | the base's policy, as data (law 55) | `:who-may-make-a-lane`, one of `:anyone-signed-in` (the default) and `:holders-of-the-right`, with `:holds-the-right?` a function of a person |

If you find that a rule cannot be written without a shape or a rule that
this brief does not give, stop that part, write "missing shape" with what
is missing in your report, and go on with the rest.

## What done is

Each proof prints each of its sentences after `PASSED` or `FAILED`, and
ends with a non-zero exit when one failed.

Each sentence is also **shown red once**. For each, the proof holds a copy
of the function under check with that one rule taken out, runs the same
check on the copy, and prints `RED` and the sentence when the check fails
on it, as it must. A copy on which the check still passes is a failure of
the proof.

In `allowed-proof`:

1. Every kind of `MACHINE.md` §11 has exactly one entry, every field of an
   entry is one of its declared words, and the owner act and the close take
   T. (The proof prints the table.)
2. The level of an act is the highest level of what it starts and ends: 0
   for an act that only ends ids, for an "I am here", for a challenge and
   for a voice for such an act; 1 for a control; 2 for a permission; 3 for
   a row.
3. A limit refuses only an ordinary write into a part or the giving of a
   permission, a stored rule only an ordinary write into its own part, and
   neither refuses anything on the fixed path, an act that only takes away,
   or the setting or lifting of a rule, a limit or a setting.
4. The limit in force is the lower of the lane's limit and the base's cap;
   a setting above the cap is kept and the cap is what refuses; the count
   is of the person at the root of the sender, in that part.
5. Ending a permission frees no room under a limit: the count is of acts
   done and not of things held.
6. A closed lane takes an act that only takes away and what removal by
   silence needs, and refuses every other act of levels 1 to 3.
7. A stored rule can only refuse. A rule that looks only at the act runs
   the same for a sender who may see the part and one who may not. A rule
   that reads its part refuses a sender who may not see it only on an act
   on which it reads.
8. A global rule is given the act alone.
9. By default a write with `:replaces` is refused unless the row it names
   is the latest of its cell; under the other two values of `:stale` the
   two histories of `staleLatestOrNotReplaced` and `staleLatestOrAllLive`
   give the answers the Lean gives.
10. The making of a lane is refused in the policy's name when the base's
    policy does not allow its maker, and no other act on a fixed path is
    judged by the policy.
11. An act that only takes away, and an "I am here", within the ceilings,
    are allowed whatever limits, rules and close the lane has.
12. An act over a ceiling of the code is refused at every level, before any
    other refuser is asked and with nothing read but the act.
13. The histories of `Pairs.lean` for `mustTake` and
    `levelZeroNeedsLimitsThatCountActs` give the answers the Lean gives.
    (Write each history out as data in the proof, with the answer copied
    from the Lean file and the name of its pair beside it. Do not run Lean:
    the harness of brief G does that.)

In `intents-proof`:

14. An intent is open exactly when no taken row names it as its result, and
    the fold reads only taken rows of its own part.
15. A result's id is made from its intent's id: the same intent gives the
    same id, another intent another one.
16. A stand-in worker that is stopped and started again at every step, over
    1,000 random runs, leaves exactly one taken result for each intent, and
    a second run over the same line sends nothing for an intent that has a
    taken result.
17. An index fold that throws marks its own index stale, changes no other
    index, and neither refuses nor delays the write.

Done is: all seventeen print `PASSED`, each of 1 to 12 and 14 to 17 has
printed `RED` once, the files and the report are committed on
`path2/allowed-intents`, and the report says what you read, what you ran,
what you assumed, each input you took, and the last commit's id.

## What comes to Sid

Nothing is decided here. Put in your report, under "For Sid": any entry of
the table where two laws say different things (laws 22, 28, 52 and 56 are
known); any rule of the laws named above that you could not write as it is
worded; any place where the Lean model and the laws differ; anything you
had to assume that is not in the table of inputs.

## What not to touch

- Every file but the six you own. No existing file of `src-store/` or
  `test-store/`, no README, and never a "Decisions of …" section.
- `proofs/`, `NOW.md`, and every page under `src/proposal/` but your
  report.
- The main tree, every other worktree, and the branches
  `fix/store-confirmed-bugs`, `fix/auth-before-first-act` and
  `fix/auth-and-deploy-readiness`. You need none of them.

## The judge

`proofs/LAWS.md` for what must hold. The Lean model for how a rule can be
computed, where it agrees with the laws. `src-store/CLAUDE.md` for how the
code and its proofs are written.

## Your last reply

At most 15 lines: done or not; the files you wrote and the last commit's
id; how many sentences passed and how many were shown red; what stopped
you, if anything did. Everything else goes in the report.
