---
name: decision-sitting
description: MANUAL-ONLY — use ONLY when Sid explicitly invokes /decision-sitting or asks to run a sitting over a packet of open questions/laws/calls. Audits every row (folded/dropped rows included) against floor-vs-data, one-way-door, forced-by-laws, author-frame, human-failure, and design-pitfalls checks before re-sorting and asking remaining questions one at a time in plain words.
---

# decision-sitting

Pre-gate for any sitting where session-authored questions are put to Sid and
his answers become binding rules. Questions arrive in their author's frame; an
unaudited "yes" locks in false premises or steals choices that belong to
Softland's inhabitants.

## 1. Audit EVERY row before sorting (folded rows included)

Run `design-pitfalls` (Q1–Q11, spectrum Q3/Q7/Q11 first) **and** the sitting
tests below across the entire input set — including rows the packet's author
marked *"no choice"*, *"plumbing"*, *"deferred"*, or folded into another row.
Report the re-sort (which test moved which row) before asking Sid question #1.

Every row lands in one of five buckets:
- **Forced:** Existing laws or rulings leave one sound answer (cite them; Sid
  can still override) — **unless** that governing law line itself fuses `O(1)`
  floor state with `O(N)` user/agent/lane state or forces `O(tasks)` fan-out,
  in which case re-bucket to **Wrong premise**.
- **Theirs (inhabitants' data):** Users/lanes could rightly want different
  answers (`CLAUDE.md`, "Defaults, not conflations"). State the spectrum,
  default, where it lives, and what is unbuilt — do not ask Sid to pick for them.
- **One question in several:** Entries of one table or points on one range ->
  ask once.
- **Wrong premise:** Fix the premise first; check if any question remains.
- **His:** Genuine irreversible floor/vision/stored-form calls that remain.

## 2. Sitting tests (beyond `design-pitfalls` Q1–Q11)

1. **Floor vs. inhabitant harm:** Who gets hurt if set wrong, and can they undo
   it? Only irreversible cross-party harm (data leak, unopenable lockout,
   cross-lane breach, non-deterministic replay) belongs in fixed floor code.
2. **Containment:** When option A contains option B as a setting or stored rule
   on top, build A and make B a default/policy.
3. **Already said:** Do existing mechanisms (e.g. weights + threshold `T`)
   already express it without a new switch?
4. **Another legal road:** Can what a proposed rule forbids still be reached via
   another legal act? (Either drop the hollow rule or close the bypass on a
   real floor invariant.)
5. **One-way vs. two-way door:** Does this freeze permanent depot/act form or
   public sight, or can a later rules edition / PState rebuild change it? Only
   one-way doors block Act 1 / current cut.
6. **Patch vs. root hole:** Is an option papering over a flaw elsewhere (e.g.
   door clock skew)? Ask about the root site instead.
7. **Cascade order:** Ask *"does this belong in Waist 1 / floor at all?"*
   first, naming which downstream rows vanish under each answer.
8. **Author's convenience bias:** Did the session that built the proof/module
   recommend an option merely to keep its own model small rather than to serve
   inhabitants?
9. **Human failure, not just malice:** Test lost keys, departed teammates,
   legal erasure, interrupted large retries, and late pushes — does it fail by
   refusing or by leaking?
10. **Sid's own record (`softland-memory`):** Search `memtool` for his actual
    typed lines (`memtool who`) before asking; prose summaries routinely
    truncate or misattribute earlier rulings.

## 3. Running and recording the sitting

- **One question at a time, answerable in a word:** State what is asked and why
  now -> quote governing law lines -> one plain-English case with named people ->
  what each option does and costs + shared premise -> recommendation last, with
  the case where the neighboring option wins.
- If Sid asks a clarifying question back, a test was missed: re-audit remaining
  rows before continuing. If run across parallel sessions, finish your own sort
  before reading another session's.
- **No private effort-censoring:** Never silently drop a cleaner architectural
  option in private reasoning because it looks like *"a bigger design"*; show it
  in the visible options with its concrete diff/time cost.
- **Fatigue & opacity brake:** If Sid says he is sleepy/tired, asks to bundle
  all remaining questions at once, replies `"yes to all"`, or says the options
  aren't clear yet, **stop or record `[unreviewed default]`** — never stamp
  `[Sid decided]` or lock a one-way contract/stored shape on a bundled or opaque
  answer.
- **Record verbatim:** Keep his exact typed words beside what he was shown. Mark
  forced items and session defaults explicitly — never label session inferences
  as Sid's decision. Show the final answer table before writing the contract.
