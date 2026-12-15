# Run 2 of the Waist 1 work: for Sid

Written by the main session of run 2, 15 December 2026, and brought up to
date as each part returns. Every line is a session's. Where things stand,
step by step, is in [START.md](START.md).

## The one thing to know first

**The proofs are of the sentences as they were written, and the check by a
second model says that most of the sentences are not good enough yet.**
Neon tried all 138 new or changed statements three ways and reports 95 of
them broken: 6 false of the machine, 19 that let a real hole in the machine
through, 20 that are empty or a toy, and the rest too weak or off their law.
It also reports that 68 of the 175 rows of `statements.md` say more or less
in plain words than their Lean says. Its report is
[check-neon.md](check-neon.md); the first section lists all 95, worst
first. Of the 95, neon checked 43 in Lean, the six false ones among them,
and gives the file it ran for each; the other 52, and its 43 verdicts of
"holds up", it worked by hand and does not mark certain. The main session
has not checked neon's claims one by one.

So "93 of 99 proved" below counts sentences, not laws. The next piece of
work is a mend of the statements and of the core against neon's list, and
then the proofs again.

**Where the run ended, in four lines.**

- **The Lean:** `lake build Machine` is green. The 75 statements of the
  first run, held against the third pass, are all proved. Of gate 1's 99
  statements for the laws, 93 are proved and 6 are shown false, each with a
  checked history; none is stuck. `lake build Fusion` is green.
- **The six false ones:** the machine breaks laws 19, 23 and 43/44, and
  leaks across a part (non-interference); two more are the sentence's
  fault (a second run; erasing bytes). Neon and the proof loop found the
  same six, apart from each other.
- **The store:** five pieces built on five branches and a harness on a
  sixth, none merged. The harness is red: the pieces and the Lean machine
  do not agree yet, first of all on what an act stands on (P18).
- **For you:** five laws that say more or less than you were asked; four
  choices and fourteen list lines in `PASS-3.md`; `shapes.md`, section 16.

## What to read, in this order

1. **[check-laws-v3.md](check-laws-v3.md), its first section.** The laws of
   the third pass held against the record of what was put to you. Five laws
   and five lines of sections K and L fail. They are listed below.
2. **`proofs/PASS-3.md`, the last section, "After the third pass".** Four
   choices and fourteen list lines that turned up when the machine was held
   against the third pass, mended, built from and compared. None was put to
   you.
3. **[statements.md](../statements.md).** Its last section is gate 1's:
   99 new statements, one or more for each law, each marked
   **[new, unread]**, 30 of them pending with the reason. Before that:
   every statement on the machine,
   held against the third pass. Of the 57: 43 stand, 13 were restated and 1
   was retired. 19 are new, so there are 75. Each new or changed one is
   marked **[new, unread]**. Three were false of the third pass as they
   were written and were restated or retired for it: each said "an act that
   would be taken" where law 54 needs "an act that the line takes".
   `proofs/MACHINE.md` follows the Lean, with a new last section, §18 "In
   symbols": the machine on one page of notation, each line naming the
   definition it mirrors.
4. **[shapes.md](shapes.md), section 16 first.** Every stored shape and
   what an act carries, to read once. Section 16 is what is yours in one
   list: eleven open forms, each with a recommended letter and nothing built
   on it, and the places where two laws, or a law and a ruling of yours, do
   not agree. Two are one-way doors, marked ⛔: the bytes of an act id
   (section 14) and the number of tasks (section 15: 64 is recommended, 32
   is the other, and brief H owes you a measurement first).

When you want the math that was left off the machine page:
[seeds-in-symbols.md](seeds-in-symbols.md), 30 entries in symbols with
plain words beside them, each marked forming or seed. It asks nothing of
you. The source passages, word for word from the record, are in
[math-sources.md](math-sources.md).

## The laws that step 0 failed

`LAWS.md` was not changed: it changes only on your word. Until then each of
these is marked pending in the Lean, and the build briefs name it.

- **Law 21 says less than what was stated to you.** P4 was stated as "any
  taken act of hers on the fixed path answers a challenge". The law keeps
  only an "I am here" or a voice of hers, and section L opens again whether
  her own challenge counts. Section K tags the change "(stated)", and no
  such line was stated.
- **Law 52 says more.** It makes "give a permission" a default, where only
  giving see (P8) was put to you and law 28 says it as a rule. It also calls
  three things from your answer 4 defaults (a change to the policy by T, the
  handing of a piece of it, the revoking of another's key by T), where laws
  22 and 56 say them as rules. So law 52 disagrees with laws 22 and 56.
- **Law 55 says less.** It cites your rulings of 2 December and drops one
  that was put to you at P12: a lane that an agent makes is a draft, and a
  draft is never taken over.
- **Law 57 says more.** You answered "one act, one part". The law says "one
  part of its lane, or the fixed path".
- **Law 58 says more.** "And no gate can check them" was never put to you,
  and for "only a door appends" it is not plainly true: a gate could check a
  door's signature.
- **Section K:** the line of 7 October, "each lane holds its own copy of
  what its gate reads", was left under "Stand", though your answer 11 turns
  it. The line on 2 December drops the draft (as law 55).
- **Section L:** "law 58's bound on a door's lag is the only thing that
  closes that" was never put to you, and the page's own next paragraph says
  that an "I am here" closes it in its lane.

Two more things the check found beside the licences:

- You did not see the wording of the laws before it was committed. Your yes
  covers the session texts that were shown, not the wordings.
- The page's opening says that you "answered all of it". P1, P4, P8 and P13
  were stated to you and not asked: you answered them by not stopping them.

## Laws that clash with each other

- **Laws 22 and 56 against law 52**, above: a rule in two laws, a default in
  the third.
- **Laws 36 and 56, with 57 and 32.** Law 36 says that every control a
  verdict reads is in the owner state or belongs to one part. The base's
  policy and a person's keys are read by verdicts and are neither. And an
  act that adds a first key has no place: not a part (law 56), and on the
  base's fixed path it would need a key signature that it cannot have
  (law 32). This is L22 of `PASS-3.md`, marked [shape]. Step 0 found the
  first half on its own.
- **Law 9's list of what the policy holds** (sign-in ways, caps, global
  rules) is short of what laws 44 and 55 now put in it: the length of a lend
  chain, who may make a lane, and the pace of making lanes.

## What is new in PASS-3.md

- **P15. A person with no key left.** Law 56 does not say whether signing in
  gives a key again once her last one is revoked. If it does, a stolen
  sign-in is enough to give her voice. If it does not, a lost key puts her
  off every fixed path for good.
- **P16. The timer and the door's two distances.** Inside law 58's bounds a
  removal by silence can still come early by the sum of the two distances.
  Should the gate add them to the set time?
- **L20.** An act that does nothing is refused. As the page stood, anyone
  signed in could move a part's clock with one.
- **L21.** Law 49's ceilings also bound what it costs to refuse.
- **L22.** [shape] Where the acts on the policy and on a person's keys sit.
- **L23.** What a closed lane must take for removal by silence to work.
- **L24.** What a hand of a piece of the policy is.
- **L25.** A refused act uses up its id, which touches the words of law 2.
- **L26.** [shape] What the core stamps as the cause of a stored reaction's
  act.

Added when the mend and the builds returned:

- **P17.** A release for a write into another lane: laws 3 and 45 clash. No
  gate can check it.
- **L27.** Laws 55 and 57 clash: the making act cannot lend to the agent
  that asked, as your ruling of 2 December lets it.
- **L28.** Who gives the right to make lanes, and where a person's lend of
  it to her agent sits.
- **L29.** Law 39's "supersedes every earlier row" inside a rule that can
  only refuse (law 13).
- **L30.** [shape] A reaction that sends two acts for one cause.
- **L31.** A gate that meets a rules edition it does not hold stops, and
  does not refuse.
- **P15 gained a cost, found by running the Lean:** under its option A the
  machine's floor breaks. Revoking her last key, which only takes away,
  turns a refused act into a taken one.

Added when the harness returned:

- **P18.** [shape] What an act stands on: does it name the ids, as the
  machine has it, or does the gate find her standing in the line, as two of
  the builds do? The first thing the join of the builds meets.
- **L32.** A challenge is against one ownership, not against a person who
  may be seated again.
- **L33.** Three things an act reads have no ceiling: the rules of a part,
  the owners of a lane, and dead lends. From carbon's fusion, below.

## The machine's own test fired

`MACHINE.md` §14 said the machine falls if a check needs a fourth thing
beside started, ended and reached. Law 54 asks that an act id is used once
in a line, so the line has to keep its act ids: a fourth thing. The three
verdict functions still read only the first three; the record of ids is read
before any of them, to decide whether to judge at all. Whether that counts
as the machine standing is yours to say.

## Yours to do

- **A secret for deploy.** The auth branch (`fix/auth-before-first-act`)
  will not start unless the environment holds `SOFTLAND_EMAIL_KEY`.
- **agy's auto mode is not available on this machine.** AppArmor restricts
  unprivileged user namespaces, so `--mode auto` falls back to agy's default
  mode, with no sandbox. The fix that agy names needs `sudo` and is yours.

## What the loops returned

- **The mend of the core** (fable, xhigh). `proofs/MACHINE.md`,
  `proofs/Machine/{Core,Statements,Pairs}.lean`, `statements.md` and
  `mend-core-report.md`, committed in `74459f92`. A table value for the
  third pass, `Table.v3`, stands beside `Table.page`, which is the same
  text as before and gave the same verdicts as the old core over 400,000
  generated histories. Every check added has a test pair that fails when
  the check is weakened.
  - **Not done, and why:** a lend inside the making act (L27), and a lent
    voice (no page says what is lent).
  - **For you, beyond the questions in `PASS-3.md`** (its report,
    section 5, has all twenty-two):
    - Where signatures are on, every act on the fixed path is signed, so an
      owner act or a close can be sent only by a person with a key in the
      base. That narrows "who may send an act that takes T", which
      section L leaves open.
    - A holder with the right to give can give to a second person, who
      gives the same right back. That copy stands on its own, and the one
      who first gave it can no longer end it. It follows from "a give
      stands", your ruling of 26 to 28 November. On `Table.v3` nobody gives
      to herself; the way round through a second person stays.
    - "One's own agent" (law 24) is not checked: the machine keeps no
      record of whose an agent is.
    - The two 8s in the table (the longest chain of lends, the longest
      chain of causes) are a session's numbers. Nothing is claimed for
      them.
- **Neon's check** (gemini-4-neon-xhigh, through agy; 30 minutes).
  `check-neon.md`, 1,890 lines, and nothing else changed. It tried the 99
  statements of gate 1 and the 39 new or restated ones of the mend.
  - **Six statements are false of the machine, each with Lean that
    checks.** Three were known (laws 19, 23, 43/44). Three are new:
    - *Non-interference.* A real leak in the machine, on a state that can
      be reached: a writer who cannot see a part names her own row there
      as something her act stands on. A row stands while it is the latest
      of its cell, so her verdict tells her whether someone else wrote to
      that cell.
    - *A second run gives the same tables* (laws 3, 4, 5). The same fault
      the proof loop found: two lanes under one number.
    - *Bytes and a vault entry are erased by their person or by T* (laws
      47, 48, 52). A hold placed on the fixed path, with the id of a
      timed-out seat, is erased below T through removal by silence.
  - **Holes in the machine that the statements let through,** checked in
    Lean: `:system` sends an unsigned owner act on the base's fixed path;
    `:system` and an agent hold a hand over the base's policy that does not
    hang; a lane that turns signatures on keeps owners with no key; a
    second challenge is taken, moves the fixed path's clock, and turns a
    refused removal into a taken one; a lender whose own lend has ended
    still ends a lend below it and moves the part's clock.
  - **Three statements that say "there is a history" are proved by a
    history that does not show what they name,** for example a removal
    "below T by a revoked sign-in way" that neon proves with an unrelated
    verifier and an ordinary vote.
  - **Seventeen are a toy or true by definition:** the interpreter's and
    the bytes' statements are about small models of their own that the
    machine does not use.
  - **`statements.md`:** 68 of 175 rows differ from their Lean, 38 in the
    older table and 30 in gate 1's.
- **The proof loop, laws 24 to 51, 56 and 58, the dual game,
  non-escalation and non-interference** (opus, high; section E to the end
  of `Laws.lean`): of 51 statements, **48 are proved, none is stuck and 3
  are false**. Report: `proofs-report-2-EZ.md`.
  - **Non-escalation is proved**, as gate 1 stated it. Neon holds that
    statement too weak (it says nothing of ordinary permissions or of key
    signatures, and a hand is not covered).
  - **Non-interference is false of the machine**, by the same history neon
    found, and found apart from it: a writer who cannot see stands on her
    own row, and whether it is still the latest of its cell tells her of
    another's write.
  - **Erasing bytes below T:** false as stated, on a state that is not well
    made. With "the hold is not on the fixed path" added the sentence is
    proved, under another name.
  - The count of laws 43 and 44: false of the machine, as gate 1 said.
- **One check over all 99** (`proofs/Machine/Proofs/LawsCheck.lean`,
  written by the main session after the pattern of `Check.lean`): the build
  fails unless each statement of `Laws.lean` has a theorem of exactly its
  type on Lean's three axioms, or is in its list with the theorem that
  shows it false. It prints "93 statements of the laws proved, 6 stuck or
  false, of 99".
- **The proof loop, laws 1 to 23 and 52 to 55** (opus, high; sections A
  to D of `Laws.lean`): of 48 statements, **45 are proved, none is stuck
  and 3 are false**, each false one with a checked theorem that holds the
  history against it. Report: `proofs-report-2-AD.md`.
  - Two of the three are the ones gate 1 named: the machine breaks law 19
    and law 23.
  - **The third is new: the statement of laws 3, 4 and 5, "a second run
    gives the same tables", is false as gate 1 wrote it.** The model lets a
    store hold two lanes under one number, and the check that an act's base
    point exists looks at the first of them only. The prover holds the
    statement at fault, not the law: it needs lanes with distinct numbers.
    The corrected sentence is not proved here. Carbon's replay theorem,
    below, is a proof of the same law by another road, on another writing
    of it.
- **Carbon's fusion** (gemini-4-carbon-high, through agy; 5 h 50 min).
  `proofs/Fusion/`, eight files and 16,340 lines of Lean, a library of its
  own (`lake build Fusion`), and `fusion-report.md`. It changed only its
  own files. The main session built it (green) and printed the axioms
  under the seven main theorems: Lean's three and no other. **Nobody but
  carbon has read these statements against what they are meant to say.**
  - **Fusion, proved for every history:** a store of point-keyed tables (27
    kinds of row for a line, 2 for the base by base point) gives the same
    verdicts, the same replies and the same tables as the fold machine
    (`fusion_verdicts`, `fusion_replies`, `fusion_tables`,
    `fusion_runBase`), for any table that passes a stated well-formedness
    check, `Table.v3` and `Table.page` among them.
  - **Replay, proved:** two interleavings of lanes, the base and the
    runner that keep each line's own order give the same base record, the
    same record for every lane and the same tables
    (`replay_interleaving_confluence`), and both match the fold machine.
    What is assumed of the base points is its report's section 6.
  - **Footprints and one frame lemma:** two steps whose rows do not meet
    can be swapped.
  - **Where the machine cannot be met with bounded work, each a checked
    theorem** (its report, section 7). Two are fixed by its tables: open
    challenges (one row holds the earliest), and the walk up a chain of
    lends (bounded by the table's 8, which is a session's number). Three
    are not, on `Table.v3`: dead lends that a party still holds on a part;
    the rules of one part, each in its own slot; the owners of one lane.
    For these no store of point reads can do bounded work for each act.
    That is L33, and the first is one more ground for P18's option A.
  - A theorem here is about these two models. It does not say that the
    store on `main` is that table store.
- **Gate 1** (fable, max): 99 new statements in
  `proofs/Machine/Laws.lean`, a test pair for each in `LawsPairs.lean` (446
  checks, all passing), and its report, `gate-1-report.md`, with a row for
  every law. **Nothing in it is proved**; the proof loop is on it. It ran
  five and a half hours and was stopped by the main session; its section 10
  says what it left undone.
  - **Three statements say what their law says and are false of the core:
    the machine breaks laws 19, 23 and 43/44 as it stands.** Each has a
    history that runs.
    - *Laws 43 and 44.* A lends D write on a part whose limit is 2. D
      writes four rows, all taken: they are counted to A, and D is held
      against her own count, which stays 0. A's own row is then refused. D
      is never limited and uses up A's count, which is law 44's "pool that
      one party can drain for the others".
    - *Law 23.* A holder lends a right to `:system`, as to any agent, and
      an act sent under `:system` then writes a row.
    - *Law 19.* A voice takes the level of the act it names. With the
      base's cap at 0, a voice that names a give is refused in a limit's
      name, on the fixed path.
    The core was not mended for them: two sessions are proving against it.
    They are the first three things for the next mend.
  - **Two more clashes between laws:** laws 32 and 56 (every act off the
    fixed path is unsigned; a further key is signed by a key she has, and
    that act is not on the fixed path), and laws 13 and 39 (a stored rule
    can only refuse; a part that stores its own rule on a stale write
    replaces the default, and so lets through a write that was refused).
  - **Nine questions the laws do not answer,** in its report, section 4.
    The ones not said elsewhere on this page: whose count a person's own
    write on a borrowed right goes to; a lane that turns signatures on and
    keeps an owner with no key; ids are plain numbers, so naming an id in a
    part she may not see tells her whether it exists; what else a verdict
    on her act depends on that she may not see (the chain of lends above
    her, the owner state), and who may read the fixed path; a hand of the
    policy given to an agent; what a rule's run over its budget does, refuse
    or pass.
  - **Single sentences of twenty laws cannot be stated on this core,** each
    with what the core would need (its report, section 2).
  - Non-escalation and non-interference are stated. Both were restated
    after a broken core was found to satisfy the first writing.
- **The reprove** (opus, high). **All 75 statements are proved on the
  mended core**, none stuck and none false, on no axiom but Lean's three.
  `lake build Machine` is green, here and in a fresh copy; the main session
  ran it again and read the count. Its report is `reprove-report.md`. A
  theorem here is about this model: it does not say that the store does
  what the model does.
  - Law 54 makes a line read its record before it judges, so every proof
    that walks a history was rewritten over runs from a line.
  - **The level-0 lemma rests on P15's stricter reading** ("first key" is
    first ever) at exactly one step. Your answer to P15 decides whether it
    stands.
  - The two statements that a change to the base's policy and to another's
    key take T hold only because an act sits in one place (law 57, which
    step 0 failed for its "or the fixed path").
  - The retired statement is kept under another name for tables that do
    not read the record first, the old laws' among them.

- **The reconcile** (fable, xhigh). `reconcile-report.md`, `shapes.md`, and
  the eight briefs written again under `builds/`. It was not held against
  the mend's report, which was not on disk when it ended; it was held
  against the Lean core as it stood mid-mend.
  - **Brief F is not the outbox any more.** Under law 15 a call out is an
    intent on a line, a row, so the outbox as a table of the gate is gone.
    No brief of the spec owned the third verdict function (the table of
    kinds, the levels, the refusers), and F now builds that, with a fold of
    open intents. Its branch is `path2/allowed-intents`. That is the
    reconciling session's choice, and yours to turn.
  - **Five places where two laws, or a law and a ruling of yours, do not
    agree, beyond step 0's:** law 5's four stamps against law 31's sign-in
    outcome, a fifth thing only the door can put on an act; law 54's
    "sender's half" that the gate checks against its "shows no sender" (both
    hold only for a hash); 2 December's making act sent as `:system` against
    laws 54 and 55; 13 October's copy of the base for readers against
    answer 11; and three things in your rulings on permissions that no law
    names (a permission for one exact act, everyone as a holder, a
    permission changed in place).
  - **Two shapes nobody had asked about:** whose agent an agent is when it
    makes a lane, and what a base point counts (`shapes.md` 2a, 2b).
  - **The `rama-pitfalls` verdict on the design is NEEDS-REVISION** on two
    items: ceilings with no number, and a stamp ahead of a task's copy of
    the base, which rests on law 58's "only a door appends".
  - A and H are written and not run: they wait for you.
- **Build D, the line** (opus, high): done, on branch
  `path2/line-editions` (worktree
  `/mnt/data/projects/Softland-path2-line-editions`, code in `7e4859cb`).
  Five new files, no existing file changed. Its 16 sentences pass, and each
  of the first 14 was shown red on a copy with one rule taken out. Its
  report is on its branch, `run-2/builds/D-report.md`. Not merged: merging
  is yours.
  - **A missing shape:** the line's record keeps no chain for an act, so
    "the cause's chain was one shorter" is not checked. The gate checks
    that the cause was taken and sat where the stamp says.
  - **The Lean differed from law 45:** it believed a cause from another
    lane without a release. The build followed the law. The point went to
    the session mending the core.
  - **A choice the builder made, yours to turn:** an act stamped with a
    rules edition that the gate does not hold is refused. After a later
    deploy that could break law 4 (a second run gives the same tables), so
    the other way may be right.
  - Its check against the Lean uses a stand-in for Backed, which is another
    build's work: it checks D's own parts, not Backed.
- **Build B, whether a permission stands** (opus, high): done, on branch
  `path2/stands` (worktree `/mnt/data/projects/Softland-path2-stands`, code
  in `9c46e7d4`). Two new files and its report, `run-2/builds/B-report.md`
  on its branch, which has a section "For Sid". 14 sentences pass, 12 were
  shown red once, and one ran 10,000 generated histories. Not merged.
  - **Two missing shapes:** no page says how a stored reaction is written
    as a party, and a release names no target.
  - **Three places where the Lean differed from the laws,** each followed
    as the law says in the build, and each sent to the session mending the
    core: the Lean lends to any agent without the right to give (law 24
    says her own agent); it does not ask that a release comes from a person
    (law 45); it lets a person give to herself from her own permission
    (law 24).
  - **Two sentences of the laws that could not be built as worded:**
    law 25's "capped by what its lenders hold now" adds nothing when an item
    never changes after it starts, and would need a cap read at each
    decision if a permission could be narrowed in place, as today's store
    allows; law 28's "the same four can see it" was not one of the build's
    questions.
  - **A reading you have not been asked about (law 43):** D lends to E, a
    person, and E lends on to E's agent. The build counts that agent's acts
    against D, the top of the chain, as the Lean does. Law 43's words, "what
    a person's agents do counts against her", could mean E.
- **Build C, owners and voices** (opus, high): done, on branch
  `path2/voices` (worktree `/mnt/data/projects/Softland-path2-voices`, code
  in `56bede8d`). Four new files (`gate/voices.clj`, `gate/silence.clj`,
  `gate/signing_keys.clj`, the proof) and its report,
  `run-2/builds/C-report.md` on its branch. 14 sentences pass and each was
  shown red. Not merged.
  - **A finding for you, traced by the builder in a scratch run:** a
    challenge sent while the timer is off counts from the moment the owners
    switch the timer on. In its trace an owner's time had run out one unit
    after the switch. The laws allow it and so does the Lean. Worked by
    hand by the main session and not run: those who can switch the timer on
    can already pass any owner act, and a voice of hers on the switch
    answers the old challenge, so no case was found in which it gives
    anyone a power they lacked.
  - **Three missing shapes:** no sender is kept for an owner act or a
    close, so under the wider reading of what answers a challenge (the one
    that was stated to you, law 21 above) neither can answer; whether a
    voice is lent, and whether the line is the base, each had to come in
    from the caller.
  - **Two places where it left the brief's letter:** an act's content
    leaves out the owner state, as law 53 keeps the two apart; and the rule
    for a closed lane has to read inside a voice's content to tell what the
    voice is for.
- **Build E, what a read gives** (opus, high): done, on branch
  `path2/read-cover-fence` (worktree
  `/mnt/data/projects/Softland-path2-read-cover-fence`, code in
  `0663b086`). Two new files, the proof, and its report,
  `run-2/builds/E-report.md` on its branch, with a section "For Sid".
  12 sentences pass and each was shown red once. Not merged.
  - **Reading through a layer she cannot see has a cost either way.** If
    the read goes past that layer, she still sees a row that a hide in it
    was put there to withhold. If the read stops there, she loses
    everything beneath it, even when the layer holds only inherits.
    Law 37 does not say which.
  - **A missing shape:** nothing says which of a part's rules "look only at
    the act" (law 36). The build takes it as an input, and by default tells
    a writer who cannot see no rule at all.
  - **The Lean against the laws' words:** law 40 gives a refused act to its
    sender, the Lean to the person at the root of the sender's lend; law 36
    does not list a writer's own count in the part among what is hers to
    learn, the machine page does. Both went to the session mending the
    core.
  - **The word "layer".** `src-store/CLAUDE.md` keeps it out of the store's
    tree. The brief's forms use it, and so do this build's files. To settle
    before a merge.
  - The law that a repeated layer changes nothing holds only for a copy
    below the one it repeats. The builder's first check also put the copy
    above, and failed; the check was mended, not the code.
- **Build F, what can refuse an act, and intents** (opus, high): done, on
  branch `path2/allowed-intents` (worktree
  `/mnt/data/projects/Softland-path2-allowed-intents`, code in `7937ab08`).
  Three new files, two proofs, and its report, `run-2/builds/F-report.md`
  on its branch. 17 sentences pass and 16 were shown red. Not merged.
  - **A finding for you (law 15):** one result for each intent holds only
    with a single worker. Two workers that perform the same intent write
    two results with two ids, and the line takes both.
  - **A missing shape:** in a closed lane, the refusers cannot tell a
    removal by silence, or a voice for one, from the act alone. The build
    takes two inputs for it, to be filled by the function that checks
    standing or read from the owner state, whose stored form is open.
  - Its report also holds where laws 22, 28, 52 and 56 pull apart in the
    table of kinds, and how the Lean and its brief count differently for a
    limit.

- **The harness G** (opus, max): done, on branch `path2/conformance`
  (worktree `/mnt/data/projects/Softland-path2-conformance`, harness in
  `6beb786e` and `ffa144b5`). It ran the five builds against an executable
  made from the Lean core, function by function and then as one step put
  together from them. Its report, `run-2/builds/G-report.md` on its branch,
  holds every difference with its smallest case, the law, and the side the
  law backs. **It is red, and that is its finding: the builds and the Lean
  machine do not agree yet. Nothing was fixed.**
  - **Passed:** the old gate and M0 still agree on the run of 10 and 11
    December, so the harness itself still works; the 18 copied files match
    their commits; neither side reads the other's code.
  - **Failed, on real differences:** each of the five builds against the
    Lean, and the whole step on the histories of `Pairs.lean` (36 first
    differences) and on generated ones (546).
  - **The largest cause is not a bug but a question:** what an act stands
    on (P18).
  - **Where the law backs the Lean and a build lacks a rule:** B takes a
    release to an agent (law 45); D does not check the length of a chain of
    causes (law 44) and refuses a new lane's first owner state (law 55); F
    does not check a new lane's first owner (law 55).
  - **Where the law backs a build and not the Lean:** E withholds an
    agent's refused act from the person at its root, as law 40's "its
    sender" says.
  - **Nobody built:** an upload; the rule that judges the shape of a making
    act; the sign-in way at the judging point and a key signature, which
    are brief A's and A was not run.
  - **Nine differences where the laws do not say which side is right,** in
    its section "For Sid": what an act stands on; a lend to herself; an
    empty right passed on; a challenge against a person seated again (L32);
    the order of the checks, which sets whose name a refusal goes under; the
    order of a cell's rows; two levels; what a limit counts (open in
    section L); two "I am here"s in one act.
  - **The store branch of this run stops here.** The next step is a mend of
    each build against its list of differences, and of the Lean where the
    law backs a build. P18 comes first.

**All five builds, B to F, are done, each on its own branch in its own
worktree, and none is merged.** Each was built while the Lean core was
still being mended, so each took its rules from the laws and its brief and
says so in its report.
