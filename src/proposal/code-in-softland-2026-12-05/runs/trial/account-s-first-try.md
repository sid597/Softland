# Account of S, first try (stopped: runtime on 8900 OOM-killed at 20:32 UTC)

## What I read, in order
1. FOR-S.md and TASKS.md, whole. T1 START at 1796502292.
2. `scan '256'` (all lanes; about 100 parts match, most SHA-256/RS256 noise),
   then `scan 'max-facts|too-many-facts|256 facts|facts at most'` (24 parts).
3. `part` of `max-facts` and `max-act-bytes`; `used-by` of both.
4. `out` to out-t1-a and `run-check.sh S 1 <tree> quick`: the check script
   failed to parse ("line 26: unexpected EOF while looking for matching `''",
   `bash -n` confirms). So no check of any kind could run in this try.
5. `part` of: max-frame-bytes, declaration-parts-cases, full-act,
   step-act-at-the-bound, check-bound-cases, limit-rows (6 in parallel).
6. `parts` of declaration.clj; `part` of query/default-numbers and the README
   section "What the gate does not check"; `scan` for 18,874,368 / 16,851,968 /
   257 / 255 / 2^20.
7. Two batches of 10 `part` calls in parallel (pure_proof, read_path_pure_proof,
   door_proof, module_proof, README sections). Then a `scan` and `parts` of
   read_path_pure_proof failed with "could not connect": the runtime was gone.
   My parallel JVMs (10 at once, beside the other agent's proofs) likely added
   to the memory pressure.

## How far task 1 had come
Nothing was written into the store: no set-part/add-part/drop-part ran.
Findings: `max-act-bytes` (18,874,368) is stated as `max-facts` x
(`max-value-bytes` + 8,192), so it depends on the limit; at 300 facts a full
act (300 x 65,828 = 19,748,400) would not fit under the old bound. Also
`:run-start-places 256` in read_path/query.clj is justified by "one act holds
256 facts at most". `max-frame-bytes` follows `max-act-bytes` by code.
Planned (all new texts prepared under scratchpad/trial/s/in/, 28 parts):
- max-facts 256 -> 300; max-act-bytes -> 22,118,400 (300 x 73,728), docstring.
- query default-numbers :run-start-places -> 300, and its docstring.
- pure_proof: declaration-parts-cases, full-act (300 facts, 19,748,400),
  step-act-at-the-bound (337 facts: 335 x 65,536 + 30,000 + 35,436 + 337 x 292
  = 22,118,400), check-bound-cases (retract case at facts 335/336, 65,436),
  order-rows, limit-rows, second-review-cases, not-an-act-cases, at-the-limits,
  weight-cases, acts-setting-cases, the-bounds, the-doors-additions regex.
- read_path_pure_proof: the-form-of-a-query, the-size-of-a-run (300/301).
- door_proof things-that-are-no-act (301; "300 facts" case -> 320).
- module_proof: full-act-at-the-bounds, strays-and-limits, the-bounds-in-the-base.
- READMEs: store "What the gate does not check" (places, values, 19.7 MB,
  600 digests, 39.3 MB, 900 rows), "Engineering choices", the words table;
  read_path README numbers; test-store README "not reach".
- Left alone on purpose: "Decisions of 6 October" ("256 subjects": subjects,
  not facts, and a decisions page is Sid's), and every other 256 (ids, KiB,
  watches, texts).

## What was awkward
- scan is whole-lane and its output is large; 256 drowns in SHA-256 hits.
- Each call is a JVM; I ran them in parallel to save time, which costs memory.
- run-check.sh does not parse, so the loop "change, out, quick check" was
  never possible.

## What I wanted and did not have
- A scan scoped to a path prefix, a word-boundary count, and a batch `part`
  (many ids in one JVM). A working quick check.
- uses/used-by over constants inside docstrings (dependencies stated in prose).
