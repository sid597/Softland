# The cut for act 1: what is mended before it, and where the reviews end

Written on 17 December 2026 by a session (Fable), on Sid's word. He was
shown this: "You already made this cut on 16 December: what is permanent
comes before act 1, what is reversible comes before the second person.
Apply the same cut to the review findings", with seven findings named as
before act 1. He answered: "yes make it fucking stop wit a rule fuck
yeah". The five tests below, the end of the reviews and the sorting of
each finding are the session's wording of that cut, and his to turn.

Why it was needed: each review of new code came back with 7 to 14 real
breaks (RH1 14, RC1 9, RH2 14, RH3 14, RC1b 7), each mend was new code
to review, and nothing said when the series ends.

`R5` is `proposal/waist1-machine-2026-12-15/run-5` (closed intermediate build briefs and raw proof stdout dumps sit under `git show archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-5/<path>`).

## What the cut rests on

At act 1 one person can sign in: Sid. It holds only while these hold,
and each is a line of the deploy's steps:

- nobody else is invited in Auth;
- no part is given to everyone;
- Rama's own ports are behind a firewall (`R5/deploy-report.md` on
  `path2/deploy`: they take no login).

The first of these that is to change is the moment the list "After
act 1" below comes due.

## The five tests

A finding is mended before act 1 when one of these is true of it, with
one person using the store. Otherwise it goes to "After act 1".

1. **Kept for good.** Its mend would change what stays once the first
   act is kept: an act's form and ids, the door's stamps, what the door
   lets in, the number of tasks, what Auth keeps of a person.
2. **Loss or lock.** It can lose or damage what is kept, stop a worker
   on a kept record, or leave the base or her own lane where nobody can
   act.
3. **Wrong in one person's ordinary use.** A lawful act of hers is
   refused or changed, another act is sent than the one she typed, or a
   read gives her wrong rows.
4. **Reachable without signing in**, from the internet.
5. **On the road.** The callers or the deploy cannot run without it.

What does not count: what needs a second party, hundreds of
permissions or lends, many readers at once, or a thing sent past the
door; a time over a limit that only a made-up act reaches; a gap in a
proof of something that is itself after act 1.

Why this is safe to do: the judge is a rules edition and can be
replaced, with old acts keeping their answers (law 6); every table is
made again from the two depots (law 4); the read path, the wire, the
runtime and the command line keep nothing.

## Where the reviews end

- A review reports everything it finds and marks each finding with the
  test it meets, or "later".
- What meets a test is mended once. The mend is held by running that
  review's kept scripts again, and by its own proofs. A mend gets no
  review of its own; the next review that runs anyway reads it.
- Reviews still to come before act 1, and no others: `RH4a` and `RD1`
  (started 17 December); one of the callers' second part; the attack on
  the outer boundary, which the cut of 16 December names.
- A finding that meets no test goes to the list below with what it
  waits on, and is not argued again before act 1.
- After the mend of the attack on the outer boundary, act 1 goes.

## Before act 1

In the store, one session (`R5/H4m-store-mend-act-1.md`):

| What | From | Test |
|---|---|---|
| A keyword the door lets in can be longer than the store can write: the append throws. The ceiling counts UTF-8 bytes | RH2 4 | 1, 2 |
| The index's own reads count against an act's ceiling and can turn a taken act into a refused one | RH2 1, RH3 P0-1 | 3 |
| An edition's copy step, or a read with no number, can throw past the seam and end a worker | RH2 10 | 2 |
| The door's read gives the base's live sign-in ways, each with its word | H3, Sid's call of 17 December | 5 |
| The index orders `:user/a` before `:user`, so a read of a range gives wrong rows | RH3 P1-2 | 3 |

In the callers (`R5/C2a-callers-act-1.md`, then the cluster proofs on
Sid's machine):

| What | From | Test |
|---|---|---|
| The wire takes only the forms its own writer makes; `#:`, `#_`, `##` and unknown tags are refused | RC1b 1 | 4 |
| The command line's journal can change a value, and send an act twice after a crash | RC1b 2, 4 | 3 |
| Auth draws a new pick for her own lane after a definite refusal | RC1 5, Sid's call | 2 |
| An agent's id is made as law 60 says | C1, RC1 9 | 1 |
| The rest of the callers' second part as `R5/C-callers.md` has it: `setup`, `serve`, the sign-in, `run end` | the build itself | 5 |

In the callers, on a cluster (`R5/C2b-callers-on-a-cluster.md`, on
Sid's machine):

| What | From | Test |
|---|---|---|
| The callers' proofs on a cluster do not load against the store, so part C2's sentences 5 and 7 have not run | C2a, owed | 5 |

On the deploy, one session (`R5/D1m-deploy-mend-act-1.md`), from `RD1`
(`R5/reviews/rd1/RD1-report.md` on `cloud/rd1`), sorted on the evening
of 17 December (the last section says by whom):

| What | From | Test |
|---|---|---|
| `bin/store-node`, given a second root, acts on whichever cluster holds this machine's ports: `up` joins it and `destroy` destroys its module. Steps 5, 9 and 11 start a second root beside the live one | RD1 1 | 2, 5 |
| A copy of the depots holds no list of what it should hold. One that was cut off, lacks its first file or a partition, mixes two stores, or is not at the folder named, is put back with no word | RD1 2 | 2 |
| The copy holds up to 20,000 things of each of 32 partitions in memory at once, so it cannot be taken or put back once acts are large | RD1 3 | 2 |
| `put-back` writes the base's depot before it looks at the lanes', and ends before the gates have judged what it put back | RD1 5 | 2 for the first; 5 for the second, as a check the step ends on |
| The worker's options name no stack size, where `act.clj` says the deepest act the door lets in needs one | RD1 8 | 2 |
| The steps do not run on a new machine: the limit on open files, tools that are not installed, the Rama zip not copied, a command with a placeholder where its class path goes | RD1 4 | 5 |

On the callers and outer boundary, one combined mend (`R5/C2m-callers-mend-act-1.md`, `launch C2m` on `path2/callers`, from `RC2a` and `ROB`):

| What | From | Test |
|---|---|---|
| `run end` closes the run's session even when ending lends failed (blocking retry), exits `0` on end/close failures, and drops `{:answer {:could-not …}}` as `nil` | RC2a 1 (remaining parts; refused-`give` cleanup closed in `C2b`) | 3 |
| `send` journal `act-key` strips `:signature` (trapping fixed-path acts on dead refused picks), hashes `:who` before `sent-of` overwrites it, and misses `#unreadable`/`#other` in `as-the-wire-reads` | RC2a 2 | 3 |
| `seam/send-all-now` stamps multi-lane series from the first act's lane alone; `main/start` reads `door-read` twice per send; `:lane nil` queries task 0 | RC2a 3 | 3 |
| `setup --sign-in-way :google` writes unreadable `::google` to `--key-out`, commits acts 1–3, fails 4–5 and blocks recovery; `write-keys!` lacks `fsync`+atomic move; `read-keys` ignores `0644` mode | RC2a 4 | 2, 5 |
| `main/start` swallows `Throwable` when opening `"door-read"`, silently starting a broken runtime | RC2a 6 (first half) | 5 |
| Unbounded pending WebSocket pongs allow one socket to OOM-wedge the runtime | ROB 1 | 4, 2 |
| Unauthenticated `POST /sign-in/program` asks grow Auth permanently, bounded by IP address only (add global window cap + `--trusted-proxy` warning) | ROB 2, 6 | 4, 1, 2 |
| Unauthenticated `/line` upgrades open as visitor by default (reject with `401` behind `:allow-visitors? false`) | ROB 4 | 4 |
| WebSocket `permessage-deflate` accepted by default (disable extensions so frame byte bounds hold on wire bytes) | ROB 5 | 4 |
| No connection limit on Jetty and 200 s HTTP idle timeout (add `ConnectionLimit` + tight idle timeout) | ROB 7 | 4 |

*(Note: `RC2a` Finding 5 — `give!` omitting `:give` for `own-holder?` — was already fixed by `C2b` commit `12392dc6`.)*

On the rehearsal's second half (`R5/D2-rehearsal-full.md`, `launch D2` on `path2/deploy` after Sid merges `path2/module` and `path2/callers` into `path2/deploy`):

| What | From | Test |
|---|---|---|
| Store, Auth and the runtime together under updates and large acts (RocksDB native RSS hit 9.0 GiB on 160 × 16 MiB restore without swap), plus bare-Ubuntu deployable jars (`softland-modules-jar` with Auth + runtime jar); gives Sid the final VM size | RD1 7, D1m | 2, 5 |
| Auth's module direct-memory overrides (`ops/auth-worker.yaml`) and daily Auth backup/restore | RD1 8 | 2 |
| One act at each of the door's ceilings through a real node, the deepest on a task's own thread | H4m, owed | 1, 2 |
| Live real-node `cluster_proof` and `worker_kill_proof` runs | C2b, owed | 5 |
| Explicit IPv4 + IPv6 default-deny firewall commands + external scan, reverse proxy config + `--trusted-proxy` + two-IP rate test, `-XX:+ExitOnOutOfMemoryError` + restart supervision, Google OAuth "Testing" mode, `--key-out` absent before first `setup` and unredirected terminal for spare key | ROB 1, 2, 3, 6, 7, 12, 14 | 4, 2, 5 |

Nothing of `RH4a` meets a test: its eight findings are in the list
below.

## After act 1

Each is due at the first of the three conditions above that changes,
unless its row says otherwise. None changes a kept act.

| What | From | Due |
|---|---|---|
| A level-0 end reads up to 256 chains of lends and can be refused. Since the chain's ceiling is 16 again, 256 chains of 11 refuse it today | RH2 2, RH4a 1 | before the second person |
| One act with 1,024 permissions takes over 3 s | RH2 3 | before the second person |
| More than 256 fallen lends stay counted against a person | RH2 5 | before the second person |
| One slow lane starves the other waiting lanes; a waiting act is read again each look | RH2 6, 13 | before the second person |
| A thing of a wrong form under a waiting act's id gives its sender a false last answer | RH2 7 | before the second person |
| A sender with no standing can have 32 MiB of a refused act kept | RH2 8 | before the second person |
| A refusal for the bytes of a thing takes 27 ms, over the 10 ms of sentence 20 | RH2 9 | before the second person |
| A table of rules editions with a wrong number or a missing part is taken | RH2 11 | before the second rules edition |
| 256 agents in one cell make another person's count wrong | RH2 12 | before the second person |
| Gaps in the three cluster proofs | RH2 14 | with the mend each gap belongs to |
| 256 permissions on a part blind its readers, and tell a stranger that the part exists | RH3 P0-2 | before the second person |
| 25 readers of a part end an owner's live read when rights move | RH3 P0-3 | before the second person |
| A page of cells passes its limit of characters: one answer of 52 MiB | RH3 P0-4 | before a part is given to everyone |
| `:system`, agents and runs see what everyone holds | RH3 P1-1 | before the second person; whether a person's own agent sees what she sees is the lane's owners' choice, as data |
| What someone holds: no page past 255, a leak of `:more`, no right to make lanes | RH3 P1-3 | before the second person |
| An open live read is not told when its part goes stale | RH3 P1-4 | before the second person |
| A lane's question asked past the read path is not checked on its task | RH3 P1-5 | before a second program calls a query |
| A live read whose first callback throws: a dead handle, and the callback twice | RH3 P1-6 | before the second person |
| An act's answer gives today's cap, not the cap it was judged at; wasted reads; a query checked late | RH3 P2-1 to P2-3 | before the second person |
| Gaps in the read path's proofs | RH3 P2-4 | with the read path's next mend |
| `send-her-making` holds an act by Clojure's equality, not by its text | RC1b 3 | before a second caller sends a making act |
| The wire's 300 characters for a number is written twice | RC1b 5 | before the door's number of bits is raised |
| The journal takes a `:who` of nil and extra keys; one write swallows its error | RC1b 6 | before the second person |
| Gaps in the callers' proofs | RC1b 7 | with the callers' next mend |
| A set or a map whose members share one hash costs the reader the square of their count | C1b | before the second person |
| A thing of a wrong form holds no act id, where the Lean holds one | RH1 9 | accepted for act 1 on 17 December; the Lean's next edition |
| An act with thousands of seats, unsigned and from someone with no standing, costs the base's task up to 8,192 reads before it is refused; the end of any key reads every owner's keys | RH4a 2 | before the second person |
| A cover of one exact act that gives no write is used up by a write that stands beside it; a right narrowed to nothing keeps its old cover | RH4a 3 | before the second person |
| A voice is taken as given from the first of her ownerships that the act names, seated or not | RH4a 4 | before the second person; until then her act names the seated one alone |
| The harness, under a rule of the store alone: a wrong refusal word or a judge that throws passes; one rule's check takes every refusal of the code for its own, and fails on another seed with the store right; a row beside another right is left out too widely, and a voice that names no source is not left out | RH4a 4 to 7 | with the harness's next mend, before the second rules edition |
| The drawn histories and the pin of edition 1 do not reach the base's key rule or a chain longer than 8 | RH4a 8 | before the judge's code is next changed after act 1 |
| The verdict's own writes count against the act's ceiling of reads | H4m, the other half of RH2 1 | before the second person |
| `store-node`: an update can be reported done when it did not run; `stop` waits its whole time when the log was rotated; a backup whose copy fails leaves the node down; the memory setting is checked by its name, not its number | RD1 6 | before the second person |
| A second run started with another number of tasks than the store's sends acts to the wrong tasks | RD1 9 | before the first second run on the real node; the steps say so from `D1m` on |
| The rehearsal's report gives numbers that its logs do not hold, and counts one worker too many | RD1 10 | with `D2`'s report; the steps' own numbers are corrected in `D1m` |
| `node-hand hold` holds the tables to the cluster's own depots and to nothing outside; `node-hand ahead` cannot fail; smaller faults of `store-node` and of the copy | RD1 11 | before the second person |
| Nothing starts the node again after the machine restarts | RD1 4 | before the second person |
| The callers do not pace the making of lanes against the base's policy | C2a | before the second person |
| No flow lends an agent the right to make lanes, so an agent's `lane new` is refused | C2a | after act 1, on Sid's reply of 17 December ("agent lane new after the act 1 it would be a nice blob of work that can be done altogether"); before an agent is to make a lane |
| `seam/ownership-of` gives her ownership from birth, not the one that lives | C2a | before an ownership is replaced |
| The Node command line passes a frame as it was typed, so a `#:` typed there is refused by the wire | C2a | before that program is given to anyone |
| A `BigInteger` that fits a long is read back as a long | C2a | before a caller written in Java sends a number |
| Those of the callers' cluster proofs that hold only what is in this list (`make_lane_proof.clj`) | C2b | with the callers' next mend |
| `http/answered` returns HTTP `200` on read-path timeout (`:get-an-answer-within-its-wait` absent from `words/could-nots`) | RC2a 6 (second half) | before the second person |
| `sign-in/enter!` does not turn `:own-lane-pick` on `:not-mine`, and `Auth/own-lane-refused` accepts `:refused == :pick` | RC2a 7 | before the second person |
| `http/yes!` ignores `(:whose got)` failure when creating a new agent | RC2a 8 | before the second person |
| Proof gaps in `C2a`'s pure and Auth proofs | RC2a 9 | with the callers' / Auth's next mend |
| Unsigned `POST /sign-in/google` with a crafted header fetches Google's JWKS keys (30 for 30, paced by address) | ROB 8 | before the second person |
| Unpaced reads of Auth by strangers (`GET /yes?code=`, made-up cookie, made-up bearer) | ROB 9 | before the second person (proxy rate limit covers at act 1) |
| Rate-limiter IP table evicts past 10,000 addresses | ROB 10 | before the second person (global cap in ROB 2 covers asks) |
| Hash-collision reader cost through `POST /sign-in/program` (30 ms/post, paced by address) | ROB 11, C1b | before the second person |
| `write-keys!` opens the key file a second time by path (`first_acts.clj:95-98`; single-handle temp+atomic move in `C2m` also closes this) | ROB 13 | with `C2m` / before the second person |
| Thin HTTP page headers (`CSP`, `X-Content-Type-Options`, HSTS in proxy) and no `__Host-` cookie prefix | ROB 15 | before a sibling host shares the domain |
| A stranger can make an ask and send Sid its `/yes` link (still requires Sid's explicit confirmation and typed name) | ROB 16 | before the second person |
| A stalled visitor socket could hold up to 16 MiB for 30 s (not reproduced on loopback; ROB 4 closes visitors by default) | ROB 17 | before a part is given to everyone |
| Check known CVEs of Jetty 11.0.18 (`ring-jetty-adapter` 1.11.0) | ROB 18 | before the second person |
| Law 24: a CLI approved at `/yes` holds `{:see :write}` without `:give`, so Sid must lend `:give` before it can lend to a run or sub-agent | C2b, RC2a 5 | before the second person (edition 2) |

## What this moves, of what Sid had already said

The cut changes when these are built, not whether. Each is his to turn.

- **Reading back her own act, with its `:based-on`** (his call of
  17 December, for H4b): after act 1, with the read path's next mend.
  Until then `raised` says that it is not built, and does not throw.
- **"Layer" becomes "part"** (his call of 17 December, for H4b): after
  act 1, before a caller names a number of a "layer", and before the
  second person.
- **Refusing the end of the first key before any owner is seated**: not
  built before act 1. Only a base that holds nothing else is lost, and
  the deploy's steps never send that act. It is a new rule of the
  store and waits for his word.
- **The keyword's number.** That the ceiling counts bytes and stays
  under 32,768 is forced by Rama's writer. The number itself is his:
  two sessions have put 1,024 to him and he has not typed it. `H4m`
  builds 1,024 as one named number and says so first. **Answered on the
  evening of 17 December:** to "Do you keep 1,024 bytes for the
  keyword?" his reply, sent as a paste, was "1. yes". After act 1 the
  number can be raised and not lowered: a thing over it is turned away
  at the door, so nothing kept is over it, and a second run would
  refuse a kept thing that is over a lower one.

## The evening of 17 December: four reports sorted

Sid pasted the last replies of `H4m`, `C2a`, `RH4a` and `RD1` into a
session (Fable) with no word of his own. That session sorted them by
the five tests and wrote the rows marked `RH4a`, `RD1`, `H4m` and `C2a`
above. The sort is the session's, and each row is his to turn.

- **`RH4a`** (Gemini; `cloud/RH4a`, `7c027621`) gave "merge after named
  changes" and eight breaks, two of them marked P0. None meets a test.
  Breaks 1 and 2 need hundreds of lends or a sender other than Sid.
  Breaks 3 and 4 are rules of the judge, which a rules edition
  replaces; neither needs a change to the act's form, since law 59 has
  an act name what it stands on and leaves which right to use to her.
  Breaks 5 to 8 are gaps in the harness and the pin. The two rules that
  `H4a` added held against its attacks.
- **`RD1`** (Gemini; `cloud/rd1`, `25a256dc`) gave "deploy after named
  changes" and eleven findings. Two were read again in the code by the
  sorting session and stand: `store-node`'s `destroy` never asks whose
  conductor it speaks to, and `put-back` of a folder that is not there
  appends nothing and ends well. One row was pulled forward on
  judgement: `RD1` 3 is a copy that fails aloud, not a loss, but the
  loop it sits in is rewritten for `RD1` 2, and with one node the copy
  is the store's only second copy.
- **`H4m`** (`claude/sweet-newton-ai4ieo`, `03a31dad`) built the five
  rows of the store. By "Where the reviews end" it gets no review of
  its own. What it left owed was run on Sid's machine by the sorting
  session, from a copy of `03a31dad`, and all of it passed: the eleven
  pure proofs (`door-proof` 49 of 49, its 250 ms among them); the
  reviews' cases, whose output is line for line the one the build kept
  as green; the harness against the Lean (sentence 15, 724 histories,
  and both rules of the store alone); and behind the cluster lock
  `gates-proof` (14 sentences, the new one on `:ways` among them),
  `second-run-proof`, `weight-proof` (sentence 20) and
  `read-path-proof`. Outputs and the script:
  `/mnt/data/projects/research/softland/path2-module/h4m-check/`.
  Still owed, and `D2`'s: one act at each of the door's ceilings
  through a real node.
- **`C2a`** (`cloud/c2a-callers-act-1`, `ca21bf99`) built the callers'
  rows as far as Clojure alone goes. Its review is the one this page
  names: `R5/RC2a-review-C2a.md`.

What is left before act 1, in order: `RC2a` beside `D1m` and `C2b`,
all three on Sid's machine (`launch RC2a`, `launch D1m`, `launch C2b`;
he pushed `main` and made the two merges that `C2b` waited on, the
same evening); what `RC2a` finds that meets a test, mended once; `D2`;
the attack on the outer boundary and its mend; act 1.

On his word ("make all 3 so that they open in pi") the launcher opens
the three in pi, which runs on a Gemini model here and asks nothing
before a tool runs. `R5/tools/pi-guard.ts` refuses there what Sid's
settings refuse in Claude Code, by the text of a command. Since `D1m`
and `C2b` are then built by a Gemini model, the attack on the outer
boundary is for a model other than that one.

## The night of 17–18 December: `D1m`, `C2b`, `RC2a` and `ROB` done — final parallel wave ready

All four sessions ran to completion, and **every review before act 1 is
now done**:

- **`D1m`** (`0ad2aef9` on `path2/deploy`, Gemini): all six deploy items
  shown red and then green, including bare `ubuntu:24.04` cold walk
  (`nofile=65536`, 4,933 worker / 8,750 total FDs on update) and 160 ×
  16 MiB (2.4 GiB) copy/restore under `-Xss2m -Xmx2g`. Added
  `replication.replog.recency.cache.size: 4` in `ops/store-worker.yaml`
  and found RocksDB native RSS hit 9.0 GiB on 160 × 16 MiB restore
  (cgroup-OOM'd 12 GiB without swap; passed in 20 GiB) → tuned and
  measured in `D2` for Sid's VM size pick.
- **`C2b`** (`1636ff6f` on `path2/callers`, Gemini): Sentences 1–7
  passed against `H4m` (`03a31dad`), Auth IPC 200 histories + all 9
  harness modes passed, 7/10 legacy runtime proofs moved & passed, 2
  moved for `D2` (`cluster_proof`, `worker_kill_proof`), 1 waiting after
  act 1 (`make_lane_proof`), plus 9 other IPC proofs passed. Also
  independently closed `RC2a` Finding 5 (`give!` always requires `:give`
  and drops definitively refused lends from `:lent-to-runs`).
- **`RC2a`** (Gemini; `/mnt/data/projects/research/softland/reviews/rc2a/RC2a-report.md`):
  verdict "merge after named changes" — 4.5 callers findings left for
  `C2m` (`run end` retry/exit-code/answer projection, `send` journal
  `:signature`/`:who`/`#unreadable`, per-lane + single atomic `door-read`
  in `seam`/`main`, `--sign-in-way :google` + durable `--key-out`, and
  `main/start` fail-fast on `"door-read"`); Findings 7–9 and HTTP `200`
  half of 6 are `"later"`.
- **`ROB`** (Claude Fable 5.2; `/mnt/data/projects/research/softland/reviews/rob/ROB-report.md`,
  the second and last review before act 1): verdict "mend before act 1"
  — nobody gets in who is not Sid (sign-in, cookies, CSRF, Origin,
  CSWSH, JWT all held); 5 small runtime DoS fixes for `C2m` (pong queue
  cap, disable `permessage-deflate`, `ConnectionLimit` + shorter HTTP
  idle timeout, reject unauthenticated `/line` upgrades by default,
  global window cap on unauthenticated `POST /sign-in/program` asks +
  `--trusted-proxy` warning) and deploy-perimeter checks for `D2`
  (IPv4/IPv6 firewall + external scan, reverse proxy + `--trusted-proxy`
  + two-IP rate test, `-XX:+ExitOnOutOfMemoryError` + restart, Google
  OAuth in "Testing" mode, `--key-out` absent before first `setup` and
  unredirected terminal for spare key). Findings 8–18 are `"later"`.

**Final parallel wave before act 1 — DONE (18 December):**
1. **`C2m`** (`a0806a63` on `path2/callers`, Gemini): all 10 mend items
   (4.5 `RC2a` + 5 `ROB`) shown red against `1636ff6f` and green against
   `03a31dad`'s `src-store`; all `RC2a` probes, all `ROB` attack scripts,
   all 5 pure proofs (`wire` 70, `command` 71, `runtime` 72,
   `auth.reference` 243, `auth.module-check` 51), and all 16 cluster
   proofs passed (`R5/callers-report.md`, "C2m").
2. **`D2`** (`06d6f4d5` on `path2/deploy`, Gemini): all 7 items passed
   on bare `ubuntu:24.04` (zero `.m2`, zero `clojure`) — `softland-modules.jar`
   (250 KB) + `runtime-jar` (243 MB), `ops/auth-worker.yaml` (`1024m`,
   after Auth NMT hit 451 MiB on update) + streaming Auth backup/restore,
   `SoftlandRocksDBOptionsBuilder` cutting 2.4 GiB restore worker RSS
   9.0→6.1 GiB (Store direct cap `2048m`), all 11 `H4m` door ceilings
   41/41 + restored `HELD`, real-node `cluster-proof` 84/84 &
   `worker-kill-proof` 7/7, `nftables` IPv4/IPv6 default-deny + external
   scan, Nginx TLS + two-IP rate test, systemd units, complete
   `R5/deploy-steps.md`, and Test-2 fix in `depots_copy.clj` for
   trailing `refused-unheld` ceiling acts (`R5/deploy-report.md`, "D2").
   VM sizing for Sid (4 vCPU, 100 GB NVMe, 8 GB swap, `nofile=65536`):
   **16 GB + 8 GB swap** minimum viable (12.7 GiB worst-case anon);
   **32 GB + 8 GB swap** recommended.

**Merged & built (`487e5933` on `path2/deploy`):** `C2m` (`path2/callers`)
is merged into `path2/deploy`, and both final jars
(`target/softland-modules.jar` 252 KB, `target/softland-runtime.jar`
243 MB, verified to carry `C2m`'s fixes) are built on disk.

**All engineering before act 1 is complete.** What remains is purely the
live deploy: Sid picks/rents the VM, sets up DNS + Google OAuth (Testing
mode, his email only) + off-machine backup target, follows
`R5/deploy-steps.md` → **act 1** (and merges `path2/deploy` onto `main`
+ pushes whenever he likes).
