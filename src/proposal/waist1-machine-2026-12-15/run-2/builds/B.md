Model opus, effort high. Waits for nothing: it can start as soon as this file is on disk.

# B · `path2/stands`: whether a permission stands, what it lets its holder do, and who may end it

## The goal

Write, as new pure Clojure files, the part of the store's gate that answers
four questions about permissions in one lane: does this permission stand;
may this sender start that permission (a give, a lend, a release); may this
sender end that one; who is the person at the root of a chain of lends.
Write the proof beside it. You wire nothing into the module and you change
no existing file.

The laws are `proofs/LAWS.md`, section E (laws 24 to 29) with laws 43 to 45
and 47. They are the authority. A computable Lean model of the same rules
exists and is named below; it is a session's proposal and helps you read
the laws, and where the two differ the laws stand and you report the
difference.

## What exists

Read these in the main tree, at these paths. Tonight's pages may not be in
your worktree, so read them here and write only there.

- `/mnt/data/projects/Softland/CLAUDE.md` and
  `/mnt/data/projects/Softland/src-store/CLAUDE.md`: how this repository
  and the store's tree are written. Code says what happens; a check with
  its sentence says what must hold; a short note only for a why, a trap or
  a limit; no README and no map of the tree.
- `/mnt/data/projects/Softland/proofs/LAWS.md`: laws 24 to 29, 43 to 45, 47,
  52, and section L.
- `/mnt/data/projects/Softland/proofs/MACHINE.md`, §3, §5 ("Backed") and
  §11: the machine in words.
- `/mnt/data/projects/Softland/proofs/Machine/Core.lean`: `chainLive`,
  `stands`, `ancestors`, `hangsUnder`, `chainLength`, `rootHolder`,
  `rightOn`, `Right.within`, and the arms of `startBacked` and `endBacked`
  for given and lent rights. Another session is changing this file tonight.
  If
  `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/mend-core-report.md`
  is not on disk, the file is mid-change: take the rules from the laws and
  from this brief, and say so in your report.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/statements.md`,
  item 3: the eight sentences that are proved of the Lean model
  (`anEndUnseatsExactlyWhatHangsOnIt`, `endedIsEnded`, `onlyWhatHangsFalls`,
  `whatAnOwnerGaveStands`, `noStartExceedsItsSource`, `noGiveUnderALend`,
  `nothingLentEndsItsSource`, `theCleanEnd`). Each has a pair of short
  histories in `/mnt/data/projects/Softland/proofs/Machine/Pairs.lean`.
- `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-2/shapes.md`,
  sections 7 and 9: the kinds of item, and a permission. The stored form of
  a permission is open and is Sid's. You fix none.
- `/mnt/data/projects/Softland/src-store/softland/store/gate/chain.clj`:
  the walk of today's store. It is what exists, not what should exist:
  today a permission is one row that is written over, and it can be changed
  in place. Under the laws an item starts once and ends at most once.
- `/mnt/data/projects/Softland/src-store/softland/store/act.clj`: how a
  party is written (`:person.<uuid>`, `:agent.<uuid>`, `:run.<uuid>`,
  `:system`).

## Where you work

- From `/mnt/data/projects/Softland` run
  `git worktree add -b path2/stands /mnt/data/projects/Softland-path2-stands main`.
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
- Run the proof from the worktree's root:
  `clojure -M:store -m softland.store.stands-proof`.

## The files you own

All new. You touch no other file.

- `src-store/softland/store/gate/stands.clj`
- `test-store/softland/store/stands_proof.clj`
- `src/proposal/waist1-machine-2026-12-15/run-2/builds/B-report.md` (make
  the folder if it is not there)

## The forms your functions take

These are forms in memory, for your functions and your proof. They are not
stored forms: brief H maps whatever is stored onto them.

```clojure
;; a place
[:part <id>]                         ; :fixed-path is the other place; you only need parts
;; an item, as the act that started it said it
{:id      <id>
 :kind    :given | :lent | :release | :ownership   ; a release is lent from a see (law 45)
 :holder  <party>
 :place   [:part <id>]               ; an ownership sits on :fixed-path and reaches every part
 :holds   {:see true :write true :give #{:see :write}}   ; any of the three can be absent
 :from    <id or nil>                ; the permission it was given or lent from
 :hangs?  <boolean>                  ; true for whatever is lent
 :given-by <party>}
;; what the judge reads (you need two of its four things)
{:started [<item> …]                 ; in the order they were started
 :ended   #{<id> …}}
```

`:give` is the set of rights its holder may pass to another person. The
Lean model has one yes or no there; that is the case where the set is all
or nothing.

## The rules, from the laws

1. **Stands.** A permission stands when it is started, is not ended, and,
   if it hangs, the permission it came from stands too, all the way up
   (laws 25, 26). A give to a person does not hang: it stands whatever
   happens to its giver (law 26). Ended is ended: nothing lent from an
   ended permission comes back when the same right is given again (law 26).
2. **What a party holds on a part.** Her standing permissions on that part.
   An owner holds see, write and the right to give all three on every part
   of her lane (law 28). See and write are separate rights (law 29).
3. **Starting.**
   - A give to a person: the sender stands on a standing permission of
     hers, the new right is no wider than it, and each right in it is in
     her `:give` (law 24). It does not hang, unless what she stands on
     hangs: whatever is passed on from something borrowed is itself lent
     (law 25).
   - A lend to an agent, a run or a stored reaction: the sender stands on a
     standing permission of hers and the new right is no wider. It needs no
     `:give`. It always hangs (laws 24, 25).
   - A release: lent from a see on the source part, to a stored reaction.
     It ends when that see ends (law 45).
   - Nobody raises her own standing (law 24).
   - A chain of lends longer than the maximum is refused (law 44).
4. **Ending.** A permission can be ended by its holder; by its giver, while
   the permission she gave it from still stands; by the holder of a
   permission above it in its chain of lends; and, if it is not an
   ownership, by any one owner (law 28). Nothing lent can end what it was
   lent from (law 25). An ownership is ended only inside an owner act,
   which is not yours to judge: you answer "not by any of these".
5. **Removing an owner** ends her ownership only: what she lent from it
   falls, what she gave stands, and any other permission she holds stays
   (law 27).
6. **The person at the root.** Agents, runs and stored reactions only
   borrow, so every chain of lends ends at a person. Counts, and who "the
   writer" of uploaded bytes is, follow that person (laws 43, 47).

## What is open, and the input you take for it

Nothing below may stop you. Each is an input of your functions with the
default given, and your report lists each as "an input, not decided".

| Matter | Where it is open | Input, and its default |
|---|---|---|
| The stored form of a permission: one id and a mark, or two ids | `LAWS.md`, section L; `shapes.md` 9 | Your functions take the form above (one id and a mark). Add one function that makes it from the two-id form: `:from` is `:lent-from` when that is there and `:given-from` when not, and `:hangs?` says whether `:lent-from` is there |
| The longest chain of lends | law 44: "a number in the policy, under a ceiling in the code"; no number is chosen | `:max-chain`, default 8. `:chain-ceiling`, default 32. The number in force is the lower of the two |
| How many owners it takes to give a permission, and to end an ordinary one | law 52 calls both a default of one owner; law 28 says them as a rule. **Law 52 failed the check of step 0** (`run-2/check-laws-v3.md`): it says more than was put to Sid | `:one-owner-may`, a map `{:give true :end-ordinary true}`. When an entry is false you answer "needs the owners' voices", and judge nothing more |
| Everyone as a holder (`:anyone`, `:anyone-signed-in`) | in Sid's ruling of 26 to 28 November, entry 7; no law names it | `:covered-by?`, a function of a holder and a party. Default: they are equal |
| Whose agent an agent is | no page records it | `:own-agent?`, a function of a person and an agent. Default: always true |

If you find that a rule above cannot be written without a shape or a rule
that this brief does not give, stop that part, write "missing shape" with
what is missing in your report, and go on with the rest.

## What done is

The proof prints each sentence below after `PASSED` or `FAILED`, and ends
with a non-zero exit when one failed.

Each sentence is also **shown red once**. For each, the proof holds a copy
of the function under check with that one rule taken out, runs the same
check on the copy, and prints `RED` and the sentence when the check fails
on it, as it must. A copy on which the check still passes is a failure of
the proof.

1. A permission stands exactly when it is started, is not ended, and
   everything it hangs on, up its chain, is started and not ended.
2. Ending a permission takes down that permission and everything lent from
   it, directly or through further lends, and nothing else.
3. A permission that no longer stands never stands again, whatever is given
   afterwards.
4. When an owner is removed, what she gave to a person still stands and
   what she lent falls.
5. No give and no lend is wider than the standing permission of its sender
   that it comes from.
6. A give to a person needs the right to give each right in it; a lend to
   an agent or a run does not.
7. Whatever is passed on from something borrowed is itself lent.
8. A chain of lends longer than the number in force is refused, and the
   number in force is never above the code's ceiling.
9. A permission is ended only by its holder, by its giver while the
   permission she gave it from stands, by a lender above it, or, if it is
   not an ownership, by one owner; never by a party who holds only
   something lent below it.
10. A release stands only while the see it was lent from stands.
11. Every chain of lends ends at one person, and she is the same from every
    permission in the chain.
12. A missing source, a circle, or a chain past the ceiling does not stand
    and does not throw.
13. The histories of `Pairs.lean` for the eight statements of item 3 give
    the answers the Lean gives. (Write each history out as data in the
    proof, with the answer copied from the Lean file and the name of its
    pair beside it. Do not run Lean: the harness of brief G does that.)
14. On 10,000 generated histories of gives, lends and ends, sentences 1
    to 11 hold after every act.

Done is: all fourteen print `PASSED`, each of 1 to 12 has printed `RED`
once, both files and the report are committed on `path2/stands`, and the
report says what you read, what you ran, what you assumed, each input you
took, and the last commit's id.

## What comes to Sid

Nothing is decided here. Put in your report, under "For Sid": any rule of
laws 24 to 29 that you could not write as it is worded; any place where the
Lean model and the laws differ; anything you had to assume that is not in
the table of inputs.

## What not to touch

- Every file but the three you own. No existing file of `src-store/` or
  `test-store/`, no README, and never a "Decisions of …" section.
- `proofs/`, `NOW.md`, and every page under `src/proposal/` but your
  report.
- The main tree, every other worktree, and the branches
  `fix/store-confirmed-bugs`, `fix/auth-before-first-act` and
  `fix/auth-and-deploy-readiness`. You need none of them.

## The judge

`proofs/LAWS.md` for what must hold. The Lean model for how a rule can be
computed, where it agrees with the laws. `src-store/CLAUDE.md` for how the
code and its proof are written.

## Your last reply

At most 15 lines: done or not; the files you wrote and the last commit's
id; how many sentences passed and how many were shown red; what stopped
you, if anything did. Everything else goes in the report.
