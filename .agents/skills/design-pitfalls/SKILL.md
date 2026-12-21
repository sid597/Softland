---
name: design-pitfalls
description: Adversarial pre-freeze review of a concrete design, plan, stored shape, diff, or decision options BEFORE settling a pick or putting it to Sid. Checks for conflated IDs/keys/records, write-time decisions that belong at read, binary framing of a spectrum, code fixing what belongs in Softland data, and scope creep on fixes. Complements rama-pitfalls.
allowed-tools: Read, Grep, Glob, Bash
---

# design-pitfalls

Adversarial check against `CLAUDE.md` ("Defaults, not conflations" and "Who
decides what"). Run before fixing a stored shape/ID/product word, before a plan
becomes a build base, or before settling/presenting a design pick. Its job is
to break the candidate, not invent a replacement.

## 1. Inventory first

List plainly from the target under review:
- **User action & failure case (no code words):** kind (defect, turnable
  default, inhabitant policy, or permanent act/wire form), what forces an
  answer now, and who owns it (Softland inhabitants, Sid, or builder).
- **Every ID, key, word, and record:** each job it does (what reads it, to
  decide what), when decided (write vs. read), mutability, cardinality, and who
  changes it. Any job that cannot be stated in one plain sentence is a finding.
- **What this fixes for good:** permanent depot/act shape or public contract
  (vs. rebuildable PState/index).

## 2. Ten adversarial checks

1. **One ID, key, word, or record doing >1 job?** Name each job separately
   (e.g., write ordering vs. read visibility vs. admin ownership).
2. **Do jobs on one slot differ in decision time, mutability, or count?** If
   yes, split the slots and make "same today" a default value (e.g., `:see`
   checked at every read vs. `:write` judged once at gate).
3. **Size, kind, or limit hardcoded as a distinct schema form where a parameter
   value covers the spectrum?**
4. **Fixed for good now without need?** Does an act passing at this single
   present moment require deciding it, or do existing stamps let a later edition
   or query derive it?
5. **Decided at write when it can be projected at read?** Write-time buckets
   destroy finer read-time regrouping.
6. **Is the finest atomic grain preserved?** You can compose later, never
   decompose committed coarse acts.
7. **Binary either/or hiding a spectrum or shared unexamined premise?** Name
   the full range, the starting default, and what all offered options assume.
8. **Name promising more than the mechanism enforces?** Test with a concrete
   example: if the code is narrower than Sid's word, use a standard/plain term.
9. *(Reserved — keeps Q10–Q11 numbering aligned with historical reviews.)*
10. **Fix, or building on top of the fix?** Keep defect mends separate from
    follow-on features.
11. **Fixed in compiled code when inhabitants could hold/change it as Softland
    data?** Classify explicitly: inhabitant data now, temporary minimal code
    default until `<named trigger>`, or permanent floor (stating what breaks if
    wrong).

## 3. Brake and reporting

- **Brake:** Split only jobs that differ in lifecycle or count; *"these could
  be separate"* without differing lifecycles is not a finding.
- **Report per finding:** the slot, its distinct jobs, lifecycle/count
  difference, cost to split now vs. cost after acts land, and exact line/code
  citations (plus what wasn't read).
- **When settling or presenting a pick:** walk the leading option step-by-step
  through one hostile case (retry, out-of-order push, untrusted party — does it
  fail closed or leak?), and state the exact case where the neighboring option
  wins. Never withhold a cleaner boundary in private reasoning as *"too big"* —
  show it with its concrete cost. *"Wrong question"*, *"not due yet"*,
  *"ours, not Sid's"*, and *"inhabitants' choice as data"* are valid outcomes.
