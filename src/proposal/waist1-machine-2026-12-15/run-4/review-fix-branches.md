# S4 · The two branches before the first kept act, broken

15 December 2026. A session's review, from the prompt
`run-4/track-s/S4-review-fix-branches.md`. Nothing on either branch was
changed: every fix below is proposed, not made. Each break says how it was
shown: **[run]**, a run printed it; **[read]**, read in the code and not
run. Paths are from `/mnt/data/projects/Softland`; `R3` and `R4` are
`src/proposal/waist1-machine-2026-12-15/run-3` and `run-4`.

## In short

| Branch | Verdict | Worst break |
|---|---|---|
| `fix/store-confirmed-bugs` (`e2aec3b8`) | **Ready after the named changes** N1 and N2 (both in `gate/decision.clj`) and N3 (its page). None is in a file that brief A changes, so S2 need not stop for them. | Mend 1 leaves the slow strip of a decimal open through a set or a map: about 0.9 s for each such decimal in the wire's reader, before the door, about 400 in one signed-in frame [run]. It was there before the branch, and the branch's page calls closing it "a choice, and Sid's". It is the floor (law 49). Of what the branch itself adds, the worst is B5 (below). |
| `fix/auth-before-first-act` (`e3f9f98e`) | **Ready for Sid to merge.** | No break shown. The weakest point: nothing makes `setup` and every copy of `serve` use the same key. A copy with another key quietly splits invitations, and an address can become two persons [run for the consequences; the missing check is read]. |

**For S2.** No break on this page sits in a file that brief A changes
(`act.clj`, `door.clj`, `door/*`, `act_proof.clj`, `door_proof.clj`).
Two points bear on A's own sentences and are not stops:

- A's item 19 ("the door turns away the heaviest thing that fits in a frame
  in less than the time bound") cannot be met by A's files alone, because a
  frame is read before the door. Hold it from a frame's text through
  `softland.wire.frame/read-one`, or say in A's report that the wire's
  reader is not covered. See S-1.
- A's item 18 (nothing appended and no digest taken for a thing over a
  ceiling) already removes the one point found in A's files (S-nit 2).

Both branches merge with `main` and with each other with no conflict. With
the two merged, the runtime's proofs pass (see "Both branches together").

---

## 1. `fix/store-confirmed-bugs`

One commit, `e2aec3b8`, on `48d33ebc`. `main` has no commit under
`src-store/`, `test-store/`, `src-runtime/`, `src-auth/`, `src-wire/` or
`deps.edn` since then, so the diff is the whole change. 25 files: 13 of
source and pages, 12 of checks and the run-again fixture.

### What it changes, mend by mend

1. **A number as it arrives** (`act.clj`, `door/declaration.clj`,
   `door/text.clj`, `door/weight.clj`).
   - `stripped` gives the JDK's `stripTrailingZeros` result, dividing by
     powers of ten that double instead of once per zero.
   - `max-number-bits` (217,706, the bits of 65,536 digits) bounds a big
     whole number or a decimal's unscaled value as it arrived. A value that
     holds one over it is refused `:number-or-keyword-too-long`, read from
     its bit length. The one text writes such a number `#number-too-long`.
   - `parse` no longer looks up a map key that is not a keyword.
2. **The order of two checks** (`gate/decision.clj`,
   `fault-before-the-bound`). Now: a setting not on the lane, then what the
   author may do with each fact, then each `:replaces`, then the whole.
   Before, `:replaces` came first, so a stale fact told one who may not
   write that the fact had moved.
3. **A holder's run** (`gate/decision.clj`, `gate/walk.clj`,
   `module/walk.clj`, `record/*`).
   - The walk reads the keys of a holder's run where it read their count.
   - Where the count alone would refuse, the gate reads each permission of
     the run and its chain. Those that fell do not count, and the accept
     takes their keys out (`fallen-writes`).
   - A new rule: a lend through a permission that everyone holds, which
     gives its holder nothing more than it already borrows from that same
     permission, is refused `:lend-through-everyone-gives-nothing-more`.
4. **The other gate** (`gate/walk.clj` `begin`, and
   `door/declaration.clj`). A thing for a lane that starts with the other
   gate's depot, where this gate's own record holds no depot row for the
   lane, is a stray `:lane-of-the-other-gate`. It gets no answer, no row of
   the line and no stamp. The run-again fixture was made again for this
   rule. Its page explains the 20 rows of 1,947 that changed, all from this
   rule. I checked that page against the proof's diff: it was remade for
   the rule, not to make the proof pass.

### Breaks, worst first

**S-1. Mend 1 leaves the quadratic strip open through a set or a map.**
**[run at the wire; read for the gate]** Pre-existing: it was there before
the branch, and the branch did not add it.

- **What happens.** Clojure's hash of a decimal strips its zeros with the
  JDK. A set hashes each of its parts as it is built, and so does a map of
  more than eight keys. The wire's reader builds both, and the line runs it
  on every frame, a visitor's too (`line.clj:194`).
- **The run.** `softland.wire.frame/read-one`, run on the branch, on
  decimals written as `k` and 65,533 zeros with an `M` (one token of 65,535
  characters, within `max-token-chars`):

  | What was read | Time |
  |---|---|
  | 4 such decimals in a vector | 183 ms |
  | 4 in a set | 3,669 ms |
  | 9 as the keys of a map | 8,056 ms |
  | 1, 2, 4 and 8 in a set | 988, 1,802, 3,587 and 7,180 ms (about 0.9 s each) |

- **Each value passes the store's checks.** `act/value-fault` gives nil for
  every one of them: their normal text is 9 characters.
- **How far it reaches (by arithmetic, not run).**
  - A signed-in frame (`max-frame-bytes`, 29,884,416) holds about 456 of
    them: some 7 minutes of one thread.
  - A visitor's frame (65,536 bytes, no credential) holds one: about 0.9 s
    for each frame.
  - The door appends what was sent (law 54: the digest covers it). The
    store's own page and the building session say Rama's read of the
    depot's record on the gate's task pays the hash again. That path I read
    and did not run.
- **Law 49** asks for "ceilings on one act and one turn", with "a flood
  turned away before the depot". It is not met for this shape. The branch's
  page files the mend as "a choice, and Sid's". I hold that it is the
  floor: what must hold when a fact is wrong. No lane, person or base could
  rightly want a 7-minute frame.
- **Proposed fix.** In `frame/read-one`, refuse a decimal token whose
  digits end in more than a small number of zeros (64 would do: stripping
  that many costs nothing). Its normal form (`1E+65533M`) is shorter and is
  the same number. The wire's own page already says that a writer can send
  an act in its normal form, so nothing that can be said is lost.
  `src-wire` is in no brief's files. Sid's to place: in A (adding
  `frame.clj` to its files), or as a small mend before A's item 19 is held.

**S-2 (B5). Mend 3's take-out of fallen keys lets a later change put a key
back past the bound.** **[run]** Added by the branch.

- **The run.**
  1. Ben lends his agent 32 permissions.
  2. Asha ends Ben's permission, so the 32 fall. She gives him a new one,
     and he lends again. The gate takes the 32 fallen keys out, as the mend
     means it to.
  3. Ben lends 31 more, so the run holds 32 keys.
  4. The agent changes four of its fallen lends in place, narrowing each
     from seeing and writing to seeing. All four are taken, and the run
     holds 36 keys.
  5. Asha, an owner, does the same to four more: 40 keys.
  6. The read path now answers `:too-many-permissions` for the agent,
     which holds 32 lends that stand.
- **Why.** `permission-writes` puts a key back for any change in place, and
  no bound is checked for a change. The mend's own docstring
  (`fallen-writes`) covers a change only in the act that takes the keys
  out.
- **Who can do it.** Its holder, or any one owner.
- **Law.** Under law 25 a fallen lend has fallen, and law 26 says "ended is
  ended". Changing it means nothing.
- **Named change N1.** Refuse a change in place of a permission that does
  not stand. `places-wanted` must then climb the target's chain, as
  `lender-above` already does for an end.

**S-3 (B1). Rule 2 does not hold where everyone may write.** **[run, base
and branch alike]**

- **Where the fill still works.** The branch's own proof builds a lane in
  which anyone signed in sees and writes. There, a stranger fills another
  person's agent's run anyway: lend writing, change that lend in place to
  seeing (allowed to her as its giver), lend writing again. That is 64
  acts, all taken. The agent's run holds 32 keys. Ben, a member, then
  lends his own agent and is refused
  `:holder-would-hold-too-many-permissions`.
- **Why.** The rule looks only at new gives, never at changes.
- **Where it does hold.** In a lane open only to seeing (the
  `open-permission` default), a lend narrowed to no right is refused
  `:permission-fact-not-a-permission`, and the second lend is refused.

**S-4 (B2). Rule 2 lets a stranger pre-empt an agent's own person.**
**[run, base vs branch]** Added by the branch.

1. Zed, a stranger, lends Ben's agent seeing through everyone's
   permission.
2. Ben, who also holds only everyone's permission, lends his own agent
   seeing.
   - On the base: taken.
   - On the branch: refused `:lend-through-everyone-gives-nothing-more`.
3. Zed ends her lend.
   - On the base: the agent still sees.
   - On the branch: `:may-not-see`, until Ben acts again.

**S-5 (B4). Rule 2 refuses an agent's lend to itself.** **[run, base vs
branch]** Added by the branch.

- **The run.** Ben lends his agent seeing through everyone, and the agent
  lends itself seeing from that lend, as in
  `proofs/compare/histories/f3-a-lend-under-anyone-at-all.txt`.
  - On the base: taken.
  - On the branch: refused.
- **Law.** Law 25 allows it, and brief B's build takes it ("a lend to
  herself (taken, law 25)", `path2/stands` `32b304ff`).

**S-6. Law 39 now asks more than mend 2 gives.** **[run: the branch's own
check]** Not a fault of the mend: the law moved after it.

- **What the law says.** Law 39 (third pass, 15 December): "`:replaces` is
  optional, names one row of its cell and needs see."
- **What the branch's own proof shows.** The mends proof shows, and passes,
  that Dee, who may write and not see, is refused
  `:replaced-fact-not-current` for a stale fact and taken for a current
  one.
- **What the law asks.** Both refused for want of seeing, so the word
  tells her nothing of the place. This closes the leak that the branch's
  page lists as "not mended".
- **Carrier.** F (its item 7 holds "needs see" as the default) and H (the
  order in `decision.clj`).

**S-7. Law 59 asks for one word for "not yours" and "not there".**
**[read]** The branch's page lists both as not mended. Neither is in the
branch's scope.

- The checks of a change of permission compare what the act says with the
  permission before they ask who may change it. So their words tell
  someone with standing what another's permission says.
- The words of `standing` tell whether an id was given, ended or used.
- **Carrier.** H, with A's `:stands-on`.

**Nits.**

1. `stripped` matches the JDK on 2,500 more random decimals [run]: value,
   scale and exception class, with up to 4,097 trailing zeros and scales
   near both ends of an int. Where the scale overflows it throws
   "Underflow" and the JDK "Overflow". Only the message differs, and
   nothing reads it.
2. In A's file `text.clj`, a number over the bound is written
   `#number-too-long`. So two things that differ only in such a number have
   one digest, and law 54 says the digest covers what she sent. Both are
   refused, so the second reads the first's answer under the same word. A's
   item 18 (nothing appended, no digest taken) removes it. Not a stop for
   S2.
3. The comparison of M0 with the gate (`proofs/compare/run`) was not run
   again. It needs `lake build m0` and the worktree has no `.lake`. The
   building session expected it to differ on repeated lends through
   everyone. If N2 is made, that difference goes.

### What was run, in its own worktree

15 December, 19:08 to 19:15 IST, on Sid's desktop. The four cluster proofs
ran behind `flock` on the cluster lock.

| Proof | Passed | Failed |
|---|---:|---:|
| `act-proof` | 162 | 0 |
| `pure-proof` | 865 | 0 |
| `read-path-pure-proof` | 305 | 0 |
| `permission-proof` | 85 | 0 |
| `mends-proof` | 22 | 0 |
| `module-proof` | 529 | 0 |
| `door-proof` | 299 | 0 |
| `read-path-proof` | 1,808 | 0 |
| `run-again-proof` | 51 | 0 |
| **All nine** | **4,126** | **0** |

These are the counts the branch reported. The mends proof printed the
following:

- a decimal of a million zeros decided whole in 0.077 ms;
- one of 65,533 zeros in 10.2 ms;
- the act of 8 December (2,383 decimals of 10,000 zeros) in 1,128 ms;
- Clojure's own hash of one decimal of 65,533 zeros in 854 ms.

Besides the nine, the breaks above ran from scratch scripts with the
branch's `:store` alias. The same scripts ran on the base `48d33ebc`,
extracted with `git archive` (see the appendix).

### Against the laws at their fifth pass

| Mend | Laws | Holds? |
|---|---|---|
| 1 | Law 49 | The store's walks now hold to the order of the bytes. The read before the door does not: S-1. |
| 1 | Law 9 | The bound is the code's ceiling. A base number under it is for when law 9's numbers are data. |
| 2 | Law 39 | Asks more: S-6. |
| 2 | Law 59 | Asks more of the checks around it: S-7. |
| 3 | Laws 24 and 60 (fourth pass, Q5, after the branch) | Decide the fault behind rule 2 another way: passing a right to someone else's agent needs the right to give it. "Until it is kept for an agent, a lend to that agent is a lend to someone else's agent." So a stranger who holds only everyone's permission cannot lend to Ben's agent at all, and S-3, S-4 and S-5 do not arise. |
| 3 | Law 25 | Lets the lend that rule 2 refuses (S-5). |
| 3 | Laws 25 and 26 | Make the take-out of fallen keys sound. The change in place that S-2 uses is the gap. |
| 3 | Law 44 | Makes the longest chain of lends data, under a ceiling in the code. If that number is ever lowered and raised again, a permission that "fell" for being too deep would stand again with its key taken out. [read, not reachable today: no build lowers the depth] |
| 4 | Law 58 | "Only a door appends to a depot", so the case is assumed away. The mend is a defence beside it. |
| 4 | Law 54 | Holds: one answer under one act-id. |
| 4 | Law 4 | Holds: the test reads the gate's own record, so a second run gives it again. |

### The three session rules

The building session named them: "the new lend rule, the stray rule and the
raw number bound" (its report of 13 December, «88e40fb5»). The take-out of
fallen keys and the order of checks are mends of faults, not rules.

**Rule 1. The bound of a number as it arrived.**

- **What it chooses.** A number whose bits pass 217,706 is no value. That
  is the length of a 65,536-digit number, tied by definition to
  `max-token-text`.
- **Who could want otherwise.** A lane of exact large numbers might want
  more. A base might want less, and law 9 lets the base set numbers under
  the code's ceilings once they are data.
- **My position: keep it as a ceiling of the code (law 49).** No lane can
  lift it. It is the floor, and its other half is S-1.

**Rule 2. A lend through everyone that gives nothing more is refused.**

- **What it chooses.** No second key in a run from the same permission of
  everyone's, unless the lend adds a right.
- **Who could want otherwise.**
  - The agent's own person, who is pre-empted (S-4).
  - An agent that lends to itself (S-5, law 25).
  - Any lane where everyone writes, which it does not protect (S-3).
- **My position: turn it, and take it out (N2).** Laws 24 and 60 (Q5,
  15 December, after this rule) settle the fault it was made for, by the
  right to give. Brief B's build holds that (`own-agent?`, false until law
  60's fact is kept). H wires it, and A builds law 60's fact.
- **What taking it out costs.** On today's gate, the stranger's fill stays
  open in lanes open to seeing, as it is on `main`. Today's gate judges no
  kept act: act 1 is kept after run 5 and gate 2 (`R3/ROADMAP.md`).

**Rule 3. A thing for a lane of the other gate is a stray.**

- **What it chooses.** No answer, no row of the line, no stamp.
- **Who could want otherwise.**
  - The maker, whose door sent her act to the wrong depot. She would
    rather read a refusal than wait. No door does that today.
  - Whoever builds a change of a lane's speed. Speed stays a lane's choice
    (28 November; `LAWS.md` section K). The gate that takes the lane over
    must hold the lane's depot row before its first act there, and only a
    decision of that gate writes such a row. This was so before the mend
    too, through `standing`'s word, so a move must write that row by a way
    `begin` lets through.
- **My position: keep it.** It holds laws 54 and 4. The note on the move
  goes to whoever builds it.

### Which brief carries each mend when the store is built again

| Mend | Carried by | What must not be lost |
|---|---|---|
| 1 | **A** (`act.clj`, `door/declaration.clj`, `door/text.clj`, `door/weight.clj`; A says "keep it, do not build it again") | `stripped` and `max-number-bits`. The wire's half (S-1) has no brief: Sid's to place. |
| 2 | **H** (order in `gate/decision.clj`) with **F** (law 39's stale rule as data) | What an author may do comes before what a fact replaces, and "needs see" comes before staleness (S-6). |
| 3 | **H** (`gate/decision.clj`, `gate/walk.clj`, `module/walk.clj`, `record/in_memory.clj`, `rows.clj`, `tables.clj`) | The run read as its keys, not their count. Fallen keys out where the count would refuse. N1. Rule 2 **not** carried: laws 24 and 60 take its place, through **B** (`gate/stands.clj`) and **A** (law 60's fact). |
| 4 | **H** (`begin` in `gate/walk.clj`) and **A** (`stray-reasons` in `door/declaration.clj`) | The test of the gate's own depot row before any answer is written, and the fifth stray word. |

S3 is writing brief H again. The rows for H above are what H must say, so
that mends 2 to 4 are not lost when H rewrites those files.

### Named changes (proposed, not made)

- **N1.** In `gate/decision.clj`, refuse a change in place of a permission
  that does not stand (S-2), with a check in `mends-proof` that replays
  S-2.
- **N2.** Take out `lends-nothing-more` and
  `:lend-through-everyone-gives-nothing-more`, with the checks that hold
  them. This is Sid's to turn; I propose it. Keep the take-out of fallen
  keys.
- **N3.** In `src-store/README.md`, "Mends of 13 December 2026", entry 1:
  call the hash of a decimal in a set or a map the floor (law 49), not a
  choice, and say where its fix goes (S-1).

If Sid would rather merge the branch as it is: nothing kept is at risk,
and S2 can start. H must then carry N1 and leave rule 2 out.

---

## 2. `fix/auth-before-first-act`

Two commits on `dc51b0e5`:

- `ea89b3b8`: A9, "only a run needs a session".
- `e3f9f98e`: B3a, the keyed hash, and nothing from Google handed on.

31 files. Sid's word for both is in the record: "both A ... a9 -> A, b3a ->
A" (‹541cb59b›, 14 December, 19:15 UTC). He was answering a session's
three options for each («50562452»). I checked both lines.

### What it changes

- **A9.**
  - Auth's `enter` takes and gives one id, `:making-uuid`, where it took
    `:making {:uuid :session}`. The session nobody read is gone from
    `EnterEvent`, `RootEntered`, `AccountLinking` and `AccountLinked`.
  - Pages no longer open a session (`:session-for` and
    `cookie-caller` are gone).
  - `:send` and `:send-all` are no longer marked `:in-a-session`.
  - A connection to the line that names no session is still given one, so
    in practice only a page's cookie caller sends without one.
  - Page posts stay paced by address (`ration-sign-in!`). Only the pacing
    by sessions opened is gone for them.
- **B3a.**
  - `email-hash` is HMAC-SHA-256 under the runtime's key, of
    `softland/email/` and the address lower-cased.
  - `:says` reaches Auth empty. Google's name goes only into the name
    page's address, as `offer`.
  - The runtime will not open without a key.

### Breaks and weak points, worst first

No break was shown. Each point below is a proposal, and none is a stop.

**A-1. Nothing holds the key to be the same across `setup` and every copy
of `serve`.** **[read; the consequences run]**

- **What the branch has.** Each copy prints the key's 8-character mark on
  a conductor's cluster, for an operator to compare. Nothing refuses a copy
  with another key.
- **What a different key costs.** The runtime proof's lost-key check
  passes and shows it:
  - an invitation that waits under one key lets nobody in through a copy
    with another;
  - an address bound under one key can be invited as a second person.
- **The worst case at birth.** A `serve` with a key other than `setup`'s
  turns the first person away `:not-invited`.
- **Proposal.** `setup` keeps the key's mark in Auth, and `serve` refuses
  to start under another mark. The mark is 32 bits of an HMAC of a fixed
  text, so it does not give back a 256-bit key.

**A-2. The first person's address is a program argument.** **[read]**
(`--first-person-email`, `main.clj:28`). The branch keeps the key out of
the arguments because "a program's arguments can be read by others on its
machine". The same holds for the address, once, at `setup`. **Proposal:**
take it from the environment or standard input. Low.

**A-3. Her Google name passes through an address.** **[read]**
(`/sign-in/name?...&offer=<name>`). It lands in her browser's history and
in the log of any proxy in front of the runtime (deploy has
`--trusted-proxy`). This is pre-existing: before the branch, the offer came
from `:says`. **Proposal:** put the offer into the page itself, or drop
it. Low.

**A-4. Auth's records change form now.** **[read]** Law 54 makes an act's
id one hash of sender, lane and pick, and law 55 makes a lane's id the
same. So what Auth keeps for her own lane and its making act
(`:own-lane`, `:making-uuid`) becomes a pick from which ids are made
(brief A). **Proposal:** name it so now. Before any Auth is kept that costs
nothing, and it saves a third change of Auth's form. A note for A's report
on its callers.

**A-5. Law 48 is not met in Auth's log.** **[read]** This is
pre-existing, and the branch's `SPEC.md` says so.

- Her account number and her email's hash stay in the log until a
  migration is built.
- So do those of someone who was turned away, and she has no link to
  unlink.
- The session that put B3a to Sid proposed to mend this before the second
  person.

### What was run, in its own worktree

15 December, 19:20 to 19:26 IST. The cluster proofs ran behind the cluster
lock.

| Proof | Passed | Failed |
|---|---:|---:|
| `softland.auth.reference-proof` | 238 | 0 |
| `softland.auth.module-check` | 51 | 0 |
| `softland.runtime.pure-proof` | 40 | 0 |
| `softland.runtime.proof` (in-process cluster) | 80 | 0 |
| `softland.runtime.command-proof` | 28 | 0 |
| `softland.runtime.open-session-proof` | 5 | 0 |
| `softland.runtime.review-faults-proof` | 6 | 0 |
| `softland.runtime.two-lines-proof` (in-process) | 3 | 0 |
| `softland.runtime.attacks.lost-replacement` | 1 | 0 |

The runtime proof's new checks printed PASSED:

- "A page that sends an act opens no session".
- "Auth is handed nothing that names her but her account's number". This
  covers no address, no name, no plain hash of the address, and `:says`
  empty in every enter.
- "A runtime that is given no key for addresses, or a text that is none,
  opens nothing and says so".
- "What a lost key costs".

**Not run:** `cluster-proof`, `worker-kill-proof` and `two-lines-proof`
on a real cluster. They need a conductor's cluster that stays up; none was
up, and starting one is beyond a review.

### Against the laws at their fifth pass

- **Law 31** (no token or email in a line): holds. No act carries either,
  and Auth is not a line.
- **Law 8** (a verdict reads nothing outside a line): holds. The key is
  read by the runtime and by no verdict of a gate. Only the outcome
  enters, stamped (laws 5 and 31).
- **Law 30** (a sign-in way is stored code in the base): not built before
  or after. When it is, the email claims must stay out of a line (law 1
  never erases) and sit in the vault that law 48 names.
- **Laws 32, 33 and 56** (keys and signatures): nothing built before or
  after.
- **Law 60:** untouched. Whose agent an agent is is brief A's.
- **Law 48:** A-5.
- **Sessions:** no law names them. A9 finishes the decision of 2 December.

### A first sign-in after the change, step by step

From `http.clj` `signed-in!` and `sign_in.clj`. The runtime proof drives it
with the stand-in for Google.

1. `POST /sign-in/google`, paced by the sender's address.
2. Google's ID token is checked against Google's keys, and gives the
   claims.
3. `enter!` hands Auth:
   - the account `[:google sub]`;
   - `:says {}`;
   - the email's hash under the key, only when Google says the email is
     verified;
   - the hash of an invitation code, if the link carried one;
   - a random own-lane id and a random making UUID;
   - the time.
4. Auth finds no link for the account. It probes the code claim and the
   email claim, finds an invitation waiting under the hash, and makes her
   its person. It fixes her own lane id and the making UUID (the first
   enter's offer wins) and links the account.
   - With no invitation: `:not-invited`, and a 403 page. The enter's
     event stays in the log with the account and the hash.
5. The runtime sends, as the system, the act that makes her own lane,
   under the act-id `[own lane, making UUID]`. The act is built only from
   what Auth gave, so every copy sends the same thing. It waits for the
   answer.
6. On accepted, Auth's `own-lane-made` is called. After a break, the next
   enter sends the act again.
7. `begin-browser!` makes a secret, of which Auth holds the hash, and a
   sign-in of kind `:browser`. The cookie carries the credential.
8. The cookie gives a caller in no session. With no name yet, she is sent
   to `/sign-in/name` with Google's name as `offer`.
9. The name page carries a fresh UUID for its one act.
10. Her post sends her own act into her own lane, under her first
    permission, act-id `[own lane, the page's UUID]`, in no session. Then
    she is sent on.

No step opens a session. A program that signs in later connects to the
line and is given one.

### What still names a person

- **In Auth's log and tables:**
  - her Google account number (`sub`) with each enter, and in the link;
  - her email's hash under the key, in the invitation's claim and in
    every enter;
  - the times of her sign-ins;
  - the label of each program's sign-in and what each program says of
    itself (`:asks`, `:driven-by`).
- **In Auth's log, for someone turned away:** her account number and her
  email's hash.
- **In the store:**
  - her person id, her own lane and her acts;
  - her name as she typed it in the box. The box offers Google's name.
    The name is a fact in her own lane, and no line erases it (law 1).
- **On the way:** Google's name in the name page's address (A-3), and the
  first person's address on `setup`'s command line (A-2).

### The key

- **Its name.** `SOFTLAND_EMAIL_KEY`, taken from the environment only. Its
  form is 43 characters of base64url. `main.clj` says how to make one. I
  did not read its value anywhere.
- **When it is not set.**
  - On a conductor's cluster, `serve` and `setup` end with status 2, and a
    line that says to set it.
  - On the in-process cluster, which is thrown away, a key is made for that
    process.
- **When it is set but malformed.** The runtime ends with status 2:
  "SOFTLAND_EMAIL_KEY is set and is no key".
- **When `main/start` or `seam/open` get no key.** They give
  `{:could-not :open-the-seam :why :no-email-key}` [run].
- **When it is changed or lost** [run, the lost-key check]:
  - people who entered sign in as before, matched by their account number;
  - invitations that wait under the old key let nobody in until made
    again;
  - an address bound under the old key can be invited as another person.
- **No way to rotate it.** Moving the hashes to a new key needs each
  address.
- **Two copies with two keys** are not refused: A-1.

---

## Both branches together

- **Merges (`git merge-tree`, read-only).** Each branch with `main`, the
  two with each other, and the auth branch with
  `fix/auth-and-deploy-readiness`: no conflict.
- **Proofs on the two merged** (tree `d12f65ff`, extracted to scratch, the
  cluster proofs behind the lock):
  - `softland.runtime.pure-proof`: 40 passed, 0 failed.
  - `softland.runtime.proof`: 80 passed, 0 failed.
  - `softland.runtime.command-proof`: 28 passed, 0 failed.
  - `softland.store.mends-proof`: 22 passed, 0 failed.
- So the store branch's changes to words and strays break none of the
  runtime's checks.

## What I checked and what I assumed

- **Checked.**
  - Each diff, against its base, file by file, apart from the regenerated
    fixture's rows, which I checked through its page and the proof's diff.
  - Both branches' proofs, run again.
  - The breaks above, run on the branch and the base.
  - Sid's two answers for the auth branch, in the record.
  - The building session's naming of the three rules, in the record.
  - The laws at their fifth pass.
  - The roadmap, and the new brief A for what S2 builds on.
- **Assumed.**
  - That a decimal in a set costs the same on Rama's read of a depot's
    record as in the wire's reader. That is the store's page and the
    building session's word; I did not run it.
  - That act 1 is kept only after run 5 and gate 2, as `R3/ROADMAP.md`
    draws it. The weight I give S-2 to S-5 rests on it.

## Appendix: running the breaks again

All of these are scratch files of this session
(`/tmp/claude-1000/s/283510483930/scratchpad/`), lost at a restart. Run
them from the branch's worktree:

```sh
clojure -M:store attack_store.clj
clojure -Sdeps '{:aliases {:s4 {:extra-paths ["src-wire"]}}}' -M:store:s4 attack_hash.clj
```

For the base, run the same from a `git archive 48d33ebc` of `src-store`,
`test-store`, `src-wire` and `deps.edn`. The core of each:

```clojure
;; helpers as in test-store/softland/store/mends_proof.clj
(defn lend [holder parent giver allows salt]
  (perm/given-permission holder lane parent {:allows allows :given-by giver :salt salt}))
(defn changed [p allows] (assoc-in p [:value :allows] allows))

;; S-3: anyone signed in sees and writes; Zed lends writing, then changes it to seeing, 32 times
(let [signed-in (perm/first-permission :anyone-signed-in lane
                  {:given-by asha :id (uuid 500) :allows {:see true :write :all} :under ashas-own})
      w (fn [i] (lend bens-bot signed-in zed {:write :all} i))]
  (mapcat (fn [i] [(act zed signed-in (perm/permission-fact (w i)))
                   (act zed signed-in (perm/permission-fact (changed (w i) {:see true})))])
          (range 32)))          ; all 64 :accepted; the agent's run holds 32 keys

;; S-4: [making, Zed lends bens-bot {:see} through everyones, Ben does the same]
;;      branch: [:accepted :accepted :lend-through-everyone-gives-nothing-more];
;;      then Zed ends hers: (memory/may-see rec lane bens-bot) => :may-not-see

;; S-5: Ben lends bens-bot {:see} through everyones; bens-bot lends itself {:see} under that lend
;;      base :accepted, branch :lend-through-everyone-gives-nothing-more

;; S-2: Ben lends bens-bot 32 {:see :write} under p1; Asha ends p1, gives p2; Ben lends 32 under p2
;;      (the first take-out); then bens-bot, under one lend of p2, changes 4 fallen lends to {:see},
;;      Asha changes 4 more: all :accepted; run 32 -> 36 -> 40; may-see => :too-many-permissions

;; S-1: (frame/read-one (str "#{" (k followed by 65,533 zeros, then M) ... "}")) ~0.9 s per part;
;;      the same parts in a vector, 4 of them: 183 ms
```
