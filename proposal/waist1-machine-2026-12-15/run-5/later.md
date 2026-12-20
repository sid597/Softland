# What sitting 3 left for later, each with what it waits on

Written in sitting 3 (16 December 2026), on Sid's word that "later" with
no date is a worry: "whenevere i hear later i don't know it gives me
anxietly like when will we fix this when will this come". Every other
line is a session's. A line is struck here when its work lands.

Nothing on this page is on the road to act 1: each can be added after
it without changing a kept act. Each can be designed now. Paths are from
`/mnt/data/projects/Softland`; `R4` and `R5` are
`archive-2026-12-20:src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

## The second list of fields

One build, beside brief H and the callers. Its design can start today
(`R5/drafts/L-list-of-fields-2.md`); its build starts once brief A's
branch is merged, since it changes the same files. A stored form is
Sid's to approve, so the design ends in a page for him.

| What | From | Waits on | Due |
|---|---|---|---|
| The size of one act as a number of the base and of a lane: further words for what a limit counts, and a piece of the policy for the base's number. In the same release the code's ceiling is raised and today's low number becomes the base's default | Lines 3 and 5 | A2's second part merged; the core's edition 4 saying what a limit counts and over what time (K334, K340, law 51) | Before the second person |
| The place in a permission that lets someone who is not an owner give to everyone | Line 7 | The core holding a party that is everyone (edition 4) | Before the second person |
| A record that keeps the text she signed, so that a kept signature does not rest on how the store prints an act | `R4/H-design.md`, section 9, row 10 | A2's second part (N4 pins the text until then) | Before the store's JVM or Clojure changes, and before the second person |
| A hold on bytes: it keeps its act's sender and what the act stood on; a setting of the part says who its writer is, the agent's person by default | Answer A | Bytes beside the line (K042) | With uploads |
| WebAuthn / Passkey key scheme (`:webauthn-p256` alongside `:ed25519` in `signature.clj` + `act.clj`, verified via JDK `SHA256withECDSA`, plus a browser WebAuthn signing page) so Sid can register phone/device passkeys, revoke the Day-1 Ed25519 keyfile (law 56), and shred it | 17 December (deploy key decision) | Act 1 deployed (and `:hex` widened if long origins exceed 512 bytes) | Early after Act 1 (can land well before the second person) |

## The module

| What | From | Waits on | Due |
|---|---|---|---|
| The copy of the base's rows on every task, for readers | Answer C2; 13 October, entry 4 | Brief H built | Before the base's parts hold what every client reads live, or when live reads of the base pass a quarter of Rama's bound for one table on one task, whichever comes first |
| A piece of the policy by which the base's owners hold a rules edition back | `R4/H-design.md`, "Two things this page does not ask" | Brief H built | Before the base has an owner who does not deploy it |
| A door's signature on a record, and a void by T | `R4/H-design.md`, section 5.3 | His word: it adds a field kept for good | Before a second program appends to a depot |
| A lane that chooses its speed | 28 November; `R4/H-design.md`, section 1 | What says a lane's gate, readable by both gates | Not set |
| How many voices one act can count | `R4/H-design.md`, section 9, row 1 | Brief H's report gives the number (1,023 at `:reads 8192`) | When a lane's T needs more |
| Remove the `256` cap on one person's live keys | 17 December (`H2` report / `H-design-note.md`) | Replace copied `[:keys-of p]` map with a live-key count (the cap is an artifact of H2's stored map shape, not a law) | Before anyone needs >256 keys |
| List everyone who may see a part | 17 December (`H3` report) | Add one rebuildable index run per part on the read path | Before the second person |
| Read base policy details, lane settings, limits, voices, challenges; and follow `:builds-on`, `:marked-keys`, `:who-may-read-acts` | 17 December (`H3` report; note any taken setting act stays in the permanent log) | Read-path queries and setting handlers | Before the second person |

## The machine

| What | From | Due |
|---|---|---|
| No statement proved false of the core; the stuck statements; the breaker's number; carry base key-lockout invariant (`owners with live key >= T`) into edition 4 | The cut of 16 December; 17 December (`H-design-note.md`) | Before the second person (the core's edition 4, `R5/M-edition-4.md`) |
| The fusion proof on the core as it stands, and the store against the machine through the built module | The cut of 16 December | Before the second person (`R5/drafts/W-fusion-red-team.md`) |

## Steps of a deploy, not forms

- Before a new rules edition is deployed, the kept depots are run again
  on a copy and every old answer is compared
  (`R5/H-design-note.md`). First due at the second rules edition.
- ~~The memory outside the heap is set at the launch and at every update (`R4/night/two-nodes.md`). Due at the rehearsal.~~ **Done in `D1`/`D2` (18 Dec):** Store `2048m` (`ops/store-worker.yaml`), Auth `1024m` (`ops/auth-worker.yaml`), enforced by `bin/store-node` and rehearsed in `R5/deploy-steps.md`.

## What the reviews found and the cut left for after act 1

`R5/ACT-1-CUT.md`, "After act 1": 56 rows covering every finding left
after act 1 from `RH1`–`RH4a`, `RC1`–`RC2a`, `RD1`, `ROB`, `H4m`, `C2a`,
and `C2b`, each with where it came from and when it is due, most of them
before the second person. The same page records what the cut moved of
Sid's own calls: reading back an act, "layer" to "part", and refusing
the end of the first key before an owner is seated (1,024 bytes for the
keyword ceiling was confirmed on 17 December).

## Left out of A2's first part, for brief H or after

- The door turns away a thing whose `:who` is not the party who signed
  in, so that no such stray reaches a depot (`R5/A2-report.md`).
- A key whose 32 bytes name no point of the curve is refused.
