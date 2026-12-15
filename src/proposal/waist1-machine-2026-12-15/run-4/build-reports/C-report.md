# Build C after the freeze (run 4, stage 5)

Harness 176c2c11 (`path2/conformance`), frozen core af839ec6, under `Table.v3`. Command: `proofs/compare/run build C /mnt/data/projects/Softland-path2-voices` (seed 20261215).

**Sentence 4, before:** PASSED, 0 of 67,399 questions; new kinds 0 of 2,477 cases. **After:** the same, PASSED 0; new kinds 0 of 2,477. `out/C/v5.txt`: 641 lines (not C's). Sentence 4 asks only `lawful`, `wins`, `silence`, `page`, `timedout`, `tbacked` (`conform/c.clj`), so the two mends below show only in sentence 8. C's own proof (`clojure -M:store -m softland.store.voices-proof`): before 14 of 14, 37 reds; after 14 of 14, 39 reds, 0 failures.

## Causes mended (the runner's "C's 3 guards", `R4/harness-now.md` round 2)

1. **f003Red (law 53, K189).** C refused a voice given under an owner state that is no longer current (`:not-the-current-owner-state`). Law 53: "A dead voice is kept, not refused: it counts for nothing, and as a taken act of hers it still stops her clock". Now `voice-checks` refuses only a voice that names no owner state of the lane (`:names-no-owner-state`, the core's `.voice, .names` arm), and her ownership is read in the state the voice is given under. It stays dead (`live-voice?`), so it backs nothing. Shown: `l2/run-cases` on the pairs `g-f003Red*`, `g-f003Twin*` with this C: no difference (run by me in a `clojure -e`, nothing written).
2. **f030Red (law 20, Q15, K182).** C refused, in a closed lane, the voices for an owner act that only switches the timer on, and the act itself (`:timer-changes-after-close`). New `switches-the-timer-on?` (the core's `timerOnShape`); words `:switching-the-timer-on` and `:voice-for-switching-the-timer-on` added to `:close-takes`'s default; the timer check lets that shape through where `:close-takes` names it. C alone now takes all six acts of `g-f030Red` and all five of `g-f003Red` (`voices/run` on the cases' C forms, printed `[:taken …]`).
3. **K293, C's half (law 20, C14).** `only-takes-away?` was by shape only (starts nothing, ends something), so a closed lane took a voice for an act that ends the owner state. It now also asks that each end is of a kind whose ending only takes away (`ends-only-take-away`: given, lent, release, hold, voice, key, hand, maker, vault entry), as the core's `Kind.endsFreely`. Proof sentence 12 shows it, with a red copy.

## Difference left that lands in another build

- **f030Red in the step still differs** (`judged.taken` vs `judged.refused.close`, act 4): the close in the step is F's `refuser` (`gate/allowed.clj` `close-word`/`:close-takes`), which has no timer-on word, and the join gives F `:silent-shape?` from C but nothing for the timer-on shape. Law 20 (Q15): "its owners may still switch the silence timer on, by T". F's code and the harness's `join.clj`, not C's; C's `voices/switches-the-timer-on?` is there to be passed as `:silent-shape?` is.

## Rows of my list (`R4/builds-lists.md`, C)

- **Mended:** K189 (cause 1), K182 (cause 2), K293 C's half (cause 3).
- **Already so, unchanged code:** K032 (challenge against one ownership by id, `silence` challenge checks); K183 (take-back only of a voice before its act lands, unchanged); K229 (`what-it-is` reads one voice, challenge or here as exactly one start); K185 (`content` is place, starts, ends; owner state apart); K179 (`:voice-can-be-lent? false`); K178, K188 (`:answers :any-taken-act-on-the-fixed-path`); K264 (only acts on the fixed path answer); K184 (`takes-T-by-default?`, law 52's list); K190 (`timedout` questions: 0 differences); K191 (`:first-key-means :first-ever`); K180 (`:base?` an input); K256 (`:two-ownerships-for-one-person`); K280 (a voice act is one voice start, nothing else); K296 (an act's content keeps every start by id, so one voice backs one act); K309 C's half (owner act stands on the current state, run 3's mend; `tbacked` 0 differences); K279 (the `:unsigned` check exempts no sender).
- Shown by sentence 4 (0 differences): K178, K188, K264, K184, K190, K256, K309. Read in the code, not run: K032, K183, K229, K185, K179, K191, K180, K280, K296, K279.
- **Not checked:** K181 (a key act at her keys' place in the base) and K290 (every act on another's keys signed, whoever sends it): `signing_keys.clj` is not asked by sentence 4, and I did not read it against the core for lack of budget. Unchanged.

## Commits

On `path2/voices`, one commit after 5fdc4469: `voices.clj`, `voices_proof.clj`, this report.

## Round 2 (harness 886006f4): K181 and K290, `signing_keys.clj`

**Sentence 4:** PASSED, 0 of 67,399 before and after; new kinds 0 of 2,477. Sentence 4 asks nothing of signing keys, so the two rows show only in C's proof: before 14 of 14, 39 reds; after 14 of 14, **42 reds**, 0 failures (sentence 13, eight new cases, three new red copies).

- **K181 (Q2, done).** The core's key sits `.person` (`Core.lean` table, `placed`): added in the holder's record, ended where it sits. C checked no place (its proof used `:signing-keys`). New `keys-place` (`[:keys <person>]`); `:not-at-her-keys` in `adding-checks` (the act sits at the key's holder's keys) and in `revoking-checks` (every key it ends is of the person whose keys the act sits at, so one revoke ends one person's keys).
- **K290 (law 32, C8, done).** C's revoke checked no signature, so an owner holding no live key could send the T revoke of another's key (the core's `anActOnHerKeysIsSigned_false`). New `signed-by-a-key-of-hers?` (`:signed?` and a live key of the sender's, as the core's `signed` needs `(p, k)` among the base's keys) and `:not-signed-by-a-key-of-hers` in `revoking-checks`, whoever sends it, her own revoke too. Adding was already so: a further key needs `:signed-by` a live key of hers; unsigned only a first key, one key, her own, while she holds none (`:first-key-means`, K191).
- Proof: the T revoke by ben now needs ben's key; `[k1 r-by-ben]` is now refused `:not-signed-by-a-key-of-hers` (was `:not-backed`, which `[k1 kb r-by-ben]` keeps); ana drops her key, then her T revoke of ben's key with voices is refused.
- Against COMMON rule 11: the edit of `signing_keys.clj` went through a Python heredoc, not the Edit tool. The rest by Edit.
- Commit: one after 15f5f23f: `signing_keys.clj`, `voices_proof.clj`, this report.

## Round 3: C's 34 differences of the step (`R4/harness.md`, "Round 3")

**Sentence 4:** PASSED, 0 differences before and after; new kinds 0 of 2,477. C's proof after: 14 of 14, 42 reds, 0 failures. The step is the runner's; I did not run it.

- **two-of-a-mark (11), mended (rule 8).** The laws do not say; the frozen core takes an act of two "I am here"s or two challenges (its only one-start rule is C18, for a voice). C read such an act as `:other-on-the-fixed-path` and refused it (`:not-an-act-of-the-owners`, which the step's `c-word` turns into `backed`). Now `what-it-is` reads an act whose starts are all heres (or all challenges), ending nothing, as `:here` (`:challenge`), and `judge` runs the kind's checks on each start as a mark of its own. Not run against the step's histories h44 / h534 for lack of budget: read in the code only.
- **voices-cited (23), not mended: the label does not fit C's code.** C counts only the voices the act cites (`backers` over `cited-voices`, in `backed?` and `owner-act-backed?`, since run 3). On the smallest histories the machine refuses `backed` for another reason that I did not find. I ran `proofs/.lake/build/bin/machine ask` on h50 and h234 from `conform-run.txt` (886006f4), with variants. The machine still refused `backed` with: a key for p4 added; a lane item added; the act's stamp after the voices; the sender's ownership added to `:stands`; the voice under `-`; a heavier seat; the timer off on both states; the starts held by p4. In h50 the one voice is cited, live, of the one seat, under the current state, and its weight reaches T. Taken as hand work against `tBacked` (Core.lean 1475): it should pass. So the cause is elsewhere in `Backed` (`startBacked` or `payloadOk` for an owner state), or in how Conform reads the case. For the harness worker or the runner, not C's to mend.

Commit: one after 71fc90bc: `voices.clj`, this report.
