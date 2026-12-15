#!/usr/bin/env python3
"""Write R4/neon-3-list.md: the statements whose text changed in run 4 or
that are new, from stage 3's returns (the `changed` lists of every mend and
second mend, the pilot's among them, which the workflow passed through).

Usage: neonlist.py <stage3-returns.json> <out.md>"""
import json, sys

rows = json.load(open(sys.argv[1]))
names = {}
for o in rows:
    label = o.get('label') or ''
    if not (label.startswith('mend:') or label.startswith('remend:')):
        continue
    v = o.get('result', o.get('value', o.get('output')))
    if not isinstance(v, dict):
        continue
    for n in v.get('changed') or []:
        names.setdefault(n.strip(), set()).add(label)

# E's mend was the pilot's, outside the workflow: its list is in START.md and
# in the workflow's args; it is added here by hand from the pilot's return.
pilot = ['passingARightToAPersonNeedsTheRightToGive', 'agentsRunsAndReactionsOnlyBorrow',
         'anOwnerHoldsEveryPartOfHerLane', 'aPermissionIsEndedByOneOfFour',
         'eachOfTheFourCanEndAPermission', 'whoMayEndAPermissionMaySeeIt',
         'aPermissionIsSeenByTheSameFour', 'anOwnershipIsEndedOnlyByAnOwnerAct',
         'aPermissionIsOnOnePartAndGivesWhatItSays', 'aPermissionKeepsWhoGaveItAndWhatFrom',
         'aNarrowingKeepsTheIdAndCapsWhatWasLent', 'whoMaySee', 'aWriteNeedsTheRightToWrite',
         'onlyAnOwnerSetsARuleALimitOrASetting']
for n in pilot:
    names.setdefault('E_Permissions.' + n, set()).add('mend:E_Permissions (pilot)')

out = ['# Run 4: the statements whose text changed or that are new',
       '', 'For neon\'s check (stage 4). Made by `tools/neonlist.py` from',
       '`stage3-returns.json` (each mend\'s and second mend\'s `changed`) and the',
       'pilot\'s return. A name that is a definition, not a statement, is kept:',
       'a statement that uses it changed with it.', '',
       f'{len(names)} names.', '']
for n in sorted(names):
    out.append(f'- `{n}` ({", ".join(sorted(names[n]))})')
open(sys.argv[2], 'w').write('\n'.join(out) + '\n')
print(len(names))
