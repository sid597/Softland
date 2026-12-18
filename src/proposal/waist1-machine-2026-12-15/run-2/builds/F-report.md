# F · `path2/allowed-intents`: report

Written 15 December 2026 by the session that ran brief F. Every line is a
session's. Nothing here is decided by being written here.

## Done

All seventeen sentences print `PASSED`. Each of 1 to 12 and 14 to 17 is shown
`RED` once. Sentence 13 has no copy, as the brief says. Nothing is wired into
the module, and no existing file is changed.

| File | What it holds |
|---|---|
| `src-store/softland/store/gate/kinds.clj` | the table of kinds, as a map; `problems` and `checked`, which refuse a table whose owner act or close does not take T |
| `src-store/softland/store/gate/allowed.clj` | `level`, the five refusers in order (code, policy, close, limit, rule), `refuser`, `allowed?`, `count-for`, the stale rule of law 39 |
| `src-store/softland/store/intents.clj` | `open-intents` and its fold, `result-act-id`, `fold-indexes` and `take-entry` |
| `test-store/softland/store/allowed_proof.clj` | sentences 1 to 13 |
| `test-store/softland/store/intents_proof.clj` | sentences 14 to 17 |

## What I read

- `CLAUDE.md`, `src-store/CLAUDE.md`, and brief F.
- `proofs/LAWS.md`: all of it, including the laws the brief named and section L.
- `proofs/MACHINE.md`, sections 1 to 12.
- `run-2/shapes.md`: the opening, section 7 (the kinds), section 10 (the
  policy) and section 14 (the act id).
- `proofs/Machine/Core.lean` in the main tree: `Kind` through `Table.staleInLive`,
  the folds, and `Policy` through `levelAt`, `countFor`, `viewOf` and `Table.v3`.
- `statements.md`, items 4 and 8.
- `Pairs.lean` in the main tree: the fixtures, "## 4. Floor" and "## 8. Stale".
- `check-laws-v3.md`, "Laws that fail".
- `PASS-3.md`, L20 to L26.
- `door/declaration.clj`, from `default-limits` to `max-token-text`.

**The core was mid-change.** `run-2/mend-core-report.md` was not on disk.
`Core.lean`, `Pairs.lean` and `Statements.lean` in the main tree held
uncommitted changes. So, as the brief says:
- the table comes from `shapes.md` section 7;
- the rules come from the laws and the brief;
- from Core.lean I took only its words and `Table.v3`'s values, as a reading
  of the laws, not as the authority for them.

The histories of sentences 9 and 13 were copied from that uncommitted
`Pairs.lean`.

## What I ran

From the worktree's root:

- `clojure -M:store -m softland.store.allowed-proof`: 13 of 13 hold, and 12
  are shown red. Exit 0. It prints the table first.
- `clojure -M:store -m softland.store.intents-proof`: 4 of 4 hold, and 4 are
  shown red. Exit 0. Over the 1,000 runs of sentence 16 the line answered
  `:judged` 7,004 times, `:again` 1,102 times and `:used` 1,005 times.
  - A `:used` is a result sent again with a different value. The call out is
    not deterministic: a restarted worker read the line before its own
    result landed, and performed the call again.
  - Sentence 16 also checks that both `:again` and `:used` occurred.

I also ran each red copy once outside the proof, with nothing hidden. Each
one failed its check by giving a wrong answer, and none threw. The first
version of sentence 16's stand-in failed. The stand-in ended a pass whose
read came before the last intents arrived. That was a fault of the stand-in,
not of the code, and I mended the stand-in.

Lean was not run.

## The inputs, not decided

Each is an input of the functions, with this default:

| Matter | Input | Default taken |
|---|---|---|
| How many owners each power takes (law 52 failed step 0) | `:started-by` and `:ended-by` of each entry | law 52's list. Only the owner act (`:owner-state` started by `:owners-by-T`) and the close (`:lane` ended by exactly `#{:owners-by-T}`) are held in code; `kinds/problems` refuses a table that says otherwise |
| The numbers of the ceilings | `:ceilings` | `door/declaration.clj` `ceiling`, copied with a note of where each came from |
| Ceilings bound what refusing costs (L21) | the order of `allowed/steps` | the ceilings are asked first and read only the act and the code's numbers; counts are bounded (`bounded-count`) and checked before bytes |
| What a closed lane takes (L23) | `:close-takes` | `#{:challenge :here :voice-for-removal-by-silence :voice-for-taking-away :removal-by-silence}` |
| What a stored rule is | a rule | `{:refuses? (fn [act rows])}`, where a truthy answer refuses |
| What "stale" means | `:stale` (the input's default, or the part's own value in `given`) | `:latest`. `:not-replaced`, `:all-live` and also `:never` are built |
| What a limit may count | `count-for` | acts done at levels 2 and 3 by the root person in the part. Never things held |
| Which rows are intents and which is whose result | `:intent?`, `:result-of` | a row whose `:holds` has `:intent`; `[:holds :result-of]` |
| The bytes of an act id | `:id-from` | a placeholder: a name-based UUID of `["softland act" sender lane pick]` |
| Who may make a lane | `:who-may-make-a-lane`, `:holds-the-right?` | `:anyone-signed-in`; `(constantly false)` |

## What I assumed beyond the brief's inputs

I added each of these and did not decide it:

- **A voice's start carries `:names`.** This is the act the voice names. The
  brief's start form has no field for it, and a voice's level needs it.
- **Starts carry `:id`.** Intents and results need row ids.
- **`given` gains four fields:**
  - `:root`, the person at the root of the sender. The policy judges the
    maker by her (law 55: "the person whose agent made it").
  - `:stale`, the part's value.
  - `:rests-on-silence?`, set by Backed. Only Backed knows whether an owner
    act rests on silence (MACHINE.md §6).
  - `:silent-shape?`, a function that says whether the act a voice names is
    a removal by silence, by its shape.
- **Missing shape.** The last two of those fields stand for the owner
  state's form, which is open (section L). Without them, close cannot tell a
  removal by silence, or a voice for one, from any other owner act. A
  removal by silence and its voice are level 1, so only `:close-takes` lets
  them through.
- **A rule that throws refuses.** A global rule is given `nil` for its
  rows, so a global rule that tries to read the rows throws, and refuses.
- **The base's own acts.** An act whose place is `:the-policy` or
  `[:record person]` is at level 1 in this table. No limit or rule reaches
  it.
- **One code check is left out.** MACHINE.md §6 also lists these checks of
  the code: at most one item into a slot, and laws 16 to 18 on an owner state
  that an act starts. They are not here: they read the owner state's form.
- **L20 is left out.** Core.lean's `Table.v3` refuses an act that starts
  nothing and ends nothing. That is not here either: it is not among the
  brief's refusers.
- **Two ceilings bound nothing.** `:builds-on` and `:marked-keys` are copied,
  but this act form has no field for them.
- **No depth ceiling.** L21 speaks of depth, and today's ceiling has no
  number for it.

## For Sid

1. **Laws 22, 28, 52 and 56 disagree.** The table follows law 52's list:
   - one owner ends a given or a lent permission;
   - pieces of the policy are started by T or by whoever T handed them to;
   - a hand is started by T;
   - another's key, hold or vault entry is ended by T.

   Laws 22 and 56 still say some of these as rules, and law 28 says "can give"
   as a rule. Law 52's "give a permission" by one owner has no column in the
   entry's form: it rides on `:give`. Core.lean keeps it apart, as
   `ownerGive`.
2. **The table's sources differ in four places.** In each I took the mended
   Core.lean (`Table.v3`):
   - **A vault entry.** MACHINE.md §11 puts it on the fixed path,
     `shapes.md` §7 beside the lines, and Core.lean in a person's record. I
     took the person's record.
   - **A challenge.** It is at level 1 in MACHINE.md §6 and at level 0 in
     `Table.v3`. I took 0. Sentence 6 also passes on a table with a
     challenge at level 1, through `:close-takes`.
   - **A sign-in way.** `shapes.md` has it replaced by a new value.
     `Table.v3` has it as an item ended by T or by its handed holder, at end
     level 1. I took `Table.v3`.
   - **A row's `:lasts`.** MACHINE.md has "—" and Core.lean has "until
     replaced". I took "until replaced".
3. **A right to make lanes (law 55).** Who gives it, and at what level, is
   not said. Core.lean takes one owner, at level 1, so no limit reaches it,
   though it is "a right given". I took the same.
4. **Two kinds and two numbers.**
   - **A release is a kind of its own**, as in Core.lean. `shapes.md` folds
     it into a lent permission.
   - **Two numbers of the policy have no kind:** the pace of making lanes,
     and a door's distances. No verdict reads either.
5. **Core.lean and the brief count differently for a limit.** Core.lean's
   `countFor` counts items started (rows and rights), and the act adds
   `starts.length`. The brief says "acts done", and I count one per act.
   The two agree on every act that starts one item, which covers the Lean's
   pairs, and differ on an act that starts several.
6. **One result per intent holds per worker.** By law 54 a result's id comes
   from its sender and the intent. Two workers that perform the same intent
   get two ids, and the line takes both results. No law makes the result
   unique across workers. A rule of the part could refuse a second result,
   or the data could fix which worker performs an intent. Brief H or Sid
   should know this before workers are written.
7. **Law 20 does not say how close tells a removal by silence.** "Removal by
   silence still works in it" cannot be written from the act alone: close
   has to be told by Backed, or by the owner state's form (the missing shape
   above).

## The last commit

On `path2/allowed-intents`:
- `7937ab08` adds the five code and proof files. Both proofs were run on it.
- The commit after it adds this report alone. Its id is in the reply to the
  caller, and is the tip of the branch.
