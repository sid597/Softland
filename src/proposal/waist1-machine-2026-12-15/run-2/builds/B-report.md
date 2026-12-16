# B · `path2/stands`: the report

Written 15 December 2026 by the session that carried out brief B. Every line
is a session's. Nothing here is decided.

## Done

Done. On branch `path2/stands`, in the worktree
`/mnt/data/projects/Softland-path2-stands`, made from `main` at `a882f38a`:

- `src-store/softland/store/gate/stands.clj`: `stands?`, `holds`,
  `released?`, `may-start`, `may-end`, `root-person`, `chain-length`,
  `chain-in-force`, `from-two-ids`, and `defaults`, the inputs. Pure, and
  wired into nothing.
- `test-store/softland/store/stands_proof.clj`: the proof.
- This report.

The code and its proof are commit `9c46e7d4`. This report is committed after
it; the reply gives that commit's id.

## What was run

From the worktree's root, `clojure -M:store -m softland.store.stands-proof`:
exit 0, "All held."

- All fourteen sentences PASSED, and two checks beside them: what a party
  holds on a part, and the form with two ids.
- Each of sentences 1 to 12 printed RED once. Each copy, with the rule it
  takes out, and what the check found on it:

| # | Rule taken out | Found on the copy |
|---|---|---|
| 1 | only the permission itself must be unended, not what it hangs on | 302 stands after 301 is ended |
| 2 | what is lent does not fall with its source | ending 301 took down 301 only, not 302 and 303 |
| 3 | an end is undone when the same holder gets the same right on the same part, as today's written-over row is | 301 stands again after the give again |
| 4 | a give hangs on what it was given from | 321, C's give, fell when she was removed |
| 5 | no right is held against its source | 306 was given wider than 304 |
| 6 | passing on needs no right to give | 311 was given from a see with no right to give |
| 7 | what is passed on from a borrow may be a give | 307 was given, not lent, from agent 9's borrow |
| 8 | the policy's number is not read, only the ceiling | the number in force with no input was 32, not 8 |
| 9 | "above" loses its direction: a holder below may end too | agent 9 ended 301 |
| 10 | a start need not hang as its kind says | release 313, said not to hang, stood after its see ended |
| 11 | the root is the holder of the permission itself | the root of 302 came out as agent 9 |
| 12 | a missing source reads as a top | a lend with a missing source stood |

- The copies run on the same histories as the sentences: the fixed ones
  of the proof and 300 generated ones. Sentence 14 ran 10,000 generated
  histories, 145,100 acts, with every check of 1 to 11 after each act. The
  proof prints how each act was answered. Among them: 26,075 starts taken,
  63 refused for a chain too long, 829 for no right to give, 718 for a give
  from a borrow; 1,056 ends by a lender above, 10,160 by a giver, 2,588 by
  one owner; 6,085 owners removed. Chains of up to four lends were taken.
- A check of the exit: with `within?` broken by hand, four lines FAILED and
  the exit was 1.

How the checks work. Each sentence is held against the proof's own reading
of it (the `o-` functions), written from the sentence and not from the
code. A small driver in the proof starts an item when `may-start` says yes
and ends an id when `may-end` says yes. An owner act that ends an ownership
is judged elsewhere. The driver applies it as taken. The histories are
generated act by act from what is started so far, under nine sets of
inputs. Among them: a policy number of 2 or 3, a ceiling of 4, one owner
not enough to give or to end, a strict `:own-agent?`, and a
`:covered-by?` under which `:anyone` covers every person.

Sentence 13. Of `Pairs.lean` section 3, every history for the eight
statements is written out as data, with the Lean's line and its answer
beside it, and the two lines on the giver's end that follow them. Not run
against Lean. Two parts are outside this namespace and are left out, as
the proof says: the voices and the T of the owner act that removes C
(`whatAnOwnerGaveStands`), and the refusal of that removal with one voice.
For the refusal, the proof shows that with no removal all four stand.

## What was read

- `CLAUDE.md`, `src-store/CLAUDE.md`.
- `proofs/LAWS.md` in full, laws 24 to 29, 43 to 45, 47 and 52, and
  section L.
- `proofs/MACHINE.md` §1 to §11.
- `proofs/Machine/Core.lean`: `Party`, `Right`, `Right.within`, `Kind`,
  `chainLive`, `stands`, `ancestors`, `hangsUnder`, `chainLength`,
  `rootHolder`, `rightOn`, `released`, `lendMax`, `payloadOk`,
  `startBacked`, `endBacked`, `Backed`, the table's rows for given, lent
  and release. **`run-2/mend-core-report.md` was not on disk**, so the file
  was mid-change. The rules were taken from the laws and the brief. The
  Lean was read only as a reading aid, in its working copy, which
  differs from `HEAD` by about a thousand lines.
- `proofs/Machine/Pairs.lean` section 3, in the working copy. Its histories
  and answers match those of `HEAD`. Only the table's name and the chain
  lines differ.
- `proofs/Machine/Statements.lean`: `liveRights`, `lentUnder`, `aLane`.
- `statements.md` item 3; `run-2/shapes.md` sections 7 and 9.
- `src-store/softland/store/gate/chain.clj`, `act.clj` (how a party is
  written, `party-kind`, `everyone`), and the `:permission-value` note in
  `door/declaration.clj`. That note shows today's `:give` holds `:give`
  itself when its holder may pass the right to give. This code reads the
  set the same way.

## Each input, not decided

| Input | Default | Where it is open |
|---|---|---|
| The stored form of a permission | the functions take one id and a mark; `from-two-ids` makes it from the two-id form | `LAWS.md` section L; `shapes.md` 9 |
| `:max-chain` | 8; a value that is not a natural number leaves the ceiling in force | law 44 |
| `:chain-ceiling` | 32 (`code-ceiling`); the number in force is the lower of the two | law 44 |
| `:one-owner-may` | `{:give true :end-ordinary true}`; false answers `:needs-owners-voices` | laws 28, 52; law 52 failed step 0 |
| `:covered-by?` | equality | Sid's ruling of 26 to 28 November, entry 7 |
| `:own-agent?` | always true | no page |

## What I assumed, beyond the table

1. **`:give` and the right to give.** `:give` is a set drawn from `:see`,
   `:write` and `:give`. A permission whose own `:give` is not empty passes
   on a right to give, so a give of it needs `:give` in the sender's set.
   An ownership's set is all three. "No wider" means the new set is a
   subset of the source's. The Lean's one yes or no is the case where the
   set is all three or empty.
2. **Nobody raises her own standing (law 24).** Read as three rules: no
   start is wider than its source; what is passed on from a borrow hangs;
   and no start is to its own sender. The third is mine. A give to herself
   would outlive the end of what she gave it from, at the hands of its
   giver.
3. **A lend to an agent that is not hers** needs the right to give, as a
   give to another person does. Law 24 covers her own agent and another
   person, and says nothing of another's agent. The person asked about is
   the sender, or for a borrower the person at the root of its source.
4. **`:covered-by?` is read only for holding:** standing on a permission,
   what she holds, being an owner. The four who may end a permission are
   matched by plain equality. Otherwise a permission held by `:anyone` would
   let every person end it, or end what was lent from it.
5. **`:one-owner-may :give` reaches only a start that passes a right on**
   from an ownership: to a person, everyone, or another's agent. A lend to
   her own agent comes with holding (law 24) and needs no voices.
6. **A release** sits on its source part and holds see, and it must hang.
   Its sender is a person (law 45: "a release from a person who may see the
   source"). Its holder is a borrower. A release is never a source of a
   further start. `holds` does not count it; `released?` answers for it.
7. **The person at the root** is the holder of the top of the chain. Where
   everyone holds the top (possible only with a `:covered-by?` that lets
   `:anyone` cover a person), it is the `:given-by` of the first lend from
   it.
8. **Only these kinds are judged:** `:given`, `:lent`, `:release`. A start
   of an ownership answers `:only-in-an-owner-act`. An end of one answers
   `:only-by-an-owner-act`.
9. **Sentence 1 and sentence 12 meet at the ceiling.** A chain of 40 lends
   with every link started and unended meets sentence 1's words but does
   not stand by sentence 12. A circle is the same. No act can make either:
   a start needs a standing source, and its chain is within the number in
   force. So the proof holds sentence 1 on the states that acts make, and
   sentence 12 on states built by hand.

## Missing shape

- **A stored reaction as a party.** `act.clj` writes `:person.<id>`,
  `:agent.<id>`, `:run.<id>` and `:system`. No page writes a stored
  reaction. The code takes any keyword that is not a person, everyone or
  `:system` to be a borrower. So a release cannot be told to go to a stored
  reaction rather than an agent. The proof's reaction is `:reaction.1`.
- **What a release lets out, and where to.** Law 45 lets stored code write
  to another part, another lane or the network on a release. The form
  names no target, so a release from part 5 lets out to anywhere.
  `released?` answers only "she holds a standing release from this part".

## For Sid

Where the Lean model and the laws differ (the model as it stood in the
working copy):

- **Law 24, her own agent.** The Lean lends to any agent, run or reaction
  with no right to give. The law says that for "one's own agent or run".
  This code asks `:own-agent?`, default yes, so by default the two agree.
- **Law 45, the release.** The Lean does not check that a release is sent
  by a person, nor that its holder is a stored reaction: an agent may send
  one, and a person may hold one where the sender has the right to give.
  The law says "a release from a person who may see the source". This code
  asks both.
- **Law 24, to herself.** The Lean lets a person give herself a give from
  her own permission. This code refuses it (assumption 2).

Rules of laws 24 to 29 that could not be written as worded:

- **Law 25, "is capped by what its lenders hold now".** An item never
  changes after it starts. So a lend is capped by its source for as long
  as it stands, and "now" adds nothing. If a permission could ever be
  narrowed in place, as today's store allows, this needs a cap read at
  each decision. Today's `allows-now` does that.
- **Law 28, "the same four can see it".** Not written: seeing a permission
  is not one of the four questions of the brief.

What this code holds that you have not been asked:

- **Law 43, a person in the middle of a chain.** D is given 301. She lends
  it to E, a person, and E lends on to E's agent. The person at the root is
  D, the top of the chain. That is the Lean's and the brief's reading, and
  it is the reading under which sentence 11 holds. Law 43 says "what a
  person's agents … do counts against her". By that sentence, E's agent's
  acts might be meant to count against E.
- Assumptions 1 to 5 above, each a reading of law 24 or of an input.
