# Stage 2: break one section's statements (fable, high)

Read `R3/briefs/COMMON.md`, then `R3/briefs/2-sections.md`. Your section is
named in the sentence that started you. Your only job is to break; you
change no file of the machine.

## Goal

No statement goes to a proof until a session whose only job is to break has
tried it. Find each statement of `proofs/Machine/Laws/X.lean` that says
less than its law, three ways, with `R2/check.md` as the method:

- **too weak:** a core that does what the law forbids still makes it true,
  or the definitions give its conclusion for nothing;
- **empty:** its hypotheses cannot hold together, or hold only of a history
  too narrow to say anything of the store;
- **off target:** it says something other than its law (`proofs/LAWS.md`,
  the lines in `2-sections.md`) or pins a choice the law leaves open.

Read the section's file and its laws. Look definitions up in
`R3/core-digest.md`. Do not read other sections. The mender's report
`R3/sections/X-mend.md` says what was changed and why; read it after
forming your own view.

## The judge

A claim is **checked in Lean** only when a file under
`proofs/.lake/scratch/X/` shows it (run `lake env lean` from `proofs/`): a
history the hypotheses admit that breaks the law, a mutant of the core
under which it still holds, or a proof the hypotheses cannot hold. Otherwise
**worked by hand**, with the steps. Only checked claims go back to the
mender.

## Files you may write

`R3/sections/X-break.md`, scratch under `proofs/.lake/scratch/X/`.

## Done

`R3/sections/X-break.md`: at the top, statements read and the count broken
(checked in Lean / by hand); then one row per statement: holds, or broken
with the way, the mark and the smallest case; then the Lean of each checked
break.

## Budget

The minutes and tool rounds named when you were started.
