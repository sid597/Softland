Model opus, effort high. Start it with its launcher: `/mnt/data/projects/Softland/src/proposal/waist1-machine-2026-12-15/run-5/launch A2c` (`launch A2c --print` shows the command and starts nothing). The launcher starts Claude Code in auto mode, with the act door's worktree among its working directories and with settings for this session alone that refuse a question nobody answers (`denyInsteadOfPrompting`), and sends the line `Read and execute src/proposal/waist1-machine-2026-12-15/run-5/A2c-review-changes.md`. Waits on `A2 part 2 done:` on `path2/act-door` (done at `c65e9157`).

# A2c · RA2's six named changes to the act and its door

## The goal

`RA2` read `git diff 945f0dda..path2/act-door` (`R5/A2-read.md`) and gave the
verdict: **Merge after the named changes.** Make all six named changes on
`path2/act-door`, in the order below (change 1 first, before change 2 touches
`compare-by-pieces`), so Sid can merge `path2/act-door` onto `path2/store`
and brief H and the callers can build on it.

Paths are from `/mnt/data/projects/Softland`; `R4` and `R5` are
`src/proposal/waist1-machine-2026-12-15/run-4` and `run-5`.

Work in this one session. Start no subagent.

## What Sid confirmed (16 December 2026, on `R5/A2-read.md` questions 1–3)

1. **`:thing-bytes` stays at 24 MiB (`25,165,824` bytes)** — do not lower to
   16 MiB.
2. **`:parts` = `65,536`** and **`:number-bits` = `256`** — confirmed.
3. **Pacing's two free-pass numbers: `64` per window and `8,192` bytes** —
   confirmed, with change 3 fixing the ceiling bug.

## What exists

- The review: `R5/A2-read.md`. Read "What comes to Sid", "Breaks 1 to 7",
  and "The named changes" (lines 21 to 362 and 489 to 522) before editing
  anything. Its scripts are at the end of that file.
- The worktree: `/mnt/data/projects/Softland-path2-act-door`, branch
  `path2/act-door` at `c65e9157` (`A2 part 2 done:`).
- Its report: `R5/A2-report.md` on that branch (append Part 3 to it).
- `src-store/CLAUDE.md`, to read before changing that tree.
- The proofs: `clojure -M:store -m softland.store.act-proof` and
  `clojure -M:store -m softland.store.door-proof`, run in the worktree. Both
  are pure.

## The six changes (in this order)

1. **Change 1 — Pin the missing literals FIRST (Break 2).**
   - Expand the fixed act's value in `door_proof.clj` to include a set of two
     vectors, a set of two sets, a set of two maps, and a map keyed by a
     vector and by a map, each with a text longer than 64 characters and
     alike through the 64th character (so the `made-of` / `compare-by-pieces`
     path is pinned by literals *before* change 2 edits it).
   - Add a second fixed thing (which no gate takes) holding a list, a symbol,
     a ratio, bytes, `Double/NaN`, and an unreadable keyword, pinning its
     text and law 54 digest as literals.
   - Add one sentence pinning all eleven ceilings (`:thing-bytes` 25,165,824,
     `:parts` 65,536, `:number-bits` 256, etc.), `:value-bytes` (1,048,576),
     `:act-bytes` (18,874,368), and pacing's two numbers (`64`, `8,192`) to
     literal values, and tighten the double byte-count check so counting a
     double as 23 fails it.
   - Commit change 1 before starting change 2.

2. **Change 2 — Speed up `text/compare-by-pieces` (Break 1).**
   - In `text/compare-by-pieces`, compare the shared run between two pieces
     with `String.compareTo` (bulk comparison) and advance past it, moving
     zero bytes of any text.
   - Verify that every literal from change 1 stays identical AND test 3,000
     generated nested collections longer than 64 characters against the
     pre-change output (zero differences).
   - Expand the door-timing sentence in `door_proof.clj` to include a set of
     32,718 vectors of one string each (alike but for the end), a map of
     21,812 such vector keys, and the 17-row act that passes the gate's check.
     Measure door and gate-check times (3 runs after 1 warm-up) and record
     them alongside system load in `A2-report.md`.
   - Clarify sentence 19's text so it accurately says "over a ceiling" (not
     promising 100 ms for things turned away after the digest).

3. **Change 3 — Fix `pacing/room?` ceiling bug, bad inputs, and signature form (Break 3).**
   - A free-pass kind (taking-away or "I am here") has room under its own
     number (`64`), **or else** under `:acts` (so her 65th ending in a window
     still passes when `:acts` has room; the caller counts it under `:acts`
     when taken that way).
   - Any pace limit or sent count that is present and is not a fixed-width
     whole number (e.g. `64.0`, `64N`, a string) — or a missing pace/count
     where required — gives **no room** (`false`), never `true`.
   - `of-its-kind?` validates `:signature`'s form when present, so 8,000
     bytes of junk under `:signature` cannot ride as a free-pass kind.

4. **Change 4 — Rename own items strictly by schema role in `act/content` (Break 6).**
   - Declare in the act form which parts hold an item's id; `act/content`
     renames those parts **and** a row's `:e` and `:k` alike, and does
     **not** rename a `:pick` (such as `whose-agent`'s `:pick`).
   - Add a proof sentence testing each place (seat, lend `:from`, narrowing,
     row `:e`, row `:k`, and a `:pick` equal to an own item's id staying
     unchanged). Note any `R4/shapes.md` §5 wording update in your report
     (do not edit `R4/shapes.md`).

5. **Change 5 — `declaration/check` runs stray check first and excludes the five door stamps from ceilings (Breaks 4 & 5).**
   - `declaration/check` calls `stray-reason` itself first and returns a
     distinct stray result (`{:stray word}`) before running any other check,
     so a gate calling `check` cannot accidentally accept a stray as valid.
   - `declaration/check` walks the ceilings over the record **without** the
     door's five stamps (whose own form bounds them), closing the 16-part /
     ~200-byte edge band where the door appended a thing and the gate refused
     it for the same ceiling.

6. **Change 6 — Check JDK double formatting at load time (Break 7).**
   - In `door/text.clj`, assert at namespace load time that
     `(= "2.0E23" (Double/toString 2.0E23))` and throw an informative
     `ex-info` if not, so JDK 17/18 cannot silently load the store and sign
     divergent digests.

## How each change is made

- Red first. Show each break failing in a proof (or run `RA2`'s script on the
  pre-change tree) before changing code, then commit the code and its proof
  sentence together.
- A change from `RA2` that you find wrong is not made: say why in the report.

## What done is

- Commits on `path2/act-door`, in `/mnt/data/projects/Softland-path2-act-door`,
  by concern. Nothing merged, nothing pushed.
- Both proofs (`act-proof` and `door-proof`) pass with 0 failures and every
  new sentence shown red once.
- Append **Part 3: RA2's six named changes** to `R5/A2-report.md` on
  `path2/act-door`: each change with its red line and commit; `git diff
  --stat c65e9157..HEAD`; before/after timings for change 2 with system load;
  any `R4/shapes.md` §5 note; and confirm zero bytes moved for Act 1 or IDs.
- Final commit on `path2/act-door` begins **`A2c done:`**.
- Your last reply: changes made, proof counts, change 2's before/after worst
  door time, and the final commit id, in at most ten lines.

## What not to touch

- The gates, the tables and the module: brief H's. The files of builds B to G.
  Every other branch and worktree.
- `proofs/`, `NOW.md`, `R3/ROADMAP.md`, `R4/shapes.md`, `R5/A2-read.md`, and
  any other file on `main`.
- No "Decisions of …" section of `src-store/README.md`.
- No push, no merge, no attribution line of any kind in a commit.
- No `rm`, `rmdir`, `unlink`, `git checkout`, `git restore`, `git reset`,
  `git clean`, `git branch -d` or `-D`, `git stash drop` or `clear`. A
  scratch file is left or written over. Nothing you want kept goes under
  `/tmp`.
- The shell is zsh: an unquoted variable is not split into words. Edit no
  source while a sequence of proofs still has one to start. Never open a file
  under a `runs/` folder whose name begins `raw-`. Never read
  `src/app/server/env.clj` or a `.env` file; name an environment symbol,
  never its value.
