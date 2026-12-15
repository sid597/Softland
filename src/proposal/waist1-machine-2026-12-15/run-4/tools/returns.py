#!/usr/bin/env python3
"""Keep stage 3's workflow returns and count them.

Usage: returns.py <journal.jsonl> <out.json> <out.md>
Reads the workflow's journal (one {"type":"result",...} line per agent),
writes every agent's return value whole to <out.json>, and to <out.md> one
line per agent: its label, how many statements it left, changed and checked,
with the breakers' "weak"/"core" marks counted where its `checked` entries
carry them."""
import json, sys

src, out_json, out_md = sys.argv[1:4]
rows, labels = [], {}
for line in open(src):
    try:
        o = json.loads(line)
    except Exception:
        continue
    if o.get('type') == 'started':
        labels[o.get('key')] = o.get('label')
    if o.get('type') != 'result':
        continue
    o['label'] = labels.get(o.get('key'), o.get('label'))
    rows.append(o)

json.dump(rows, open(out_json, 'w'), indent=1, ensure_ascii=False)

def val(o):
    v = o.get('result', o.get('value', o.get('output')))
    return v if isinstance(v, dict) else {}

lines = ['# Stage 3: the workflow\'s returns, counted', '',
         'Written by `tools/returns.py` from the journal of run `wf_470aa77f-5ce`;',
         'the whole returns are in `stage3-returns.json`.', '',
         '| Agent | left | changed | checked | weak | core |', '|---|---:|---:|---:|---:|---:|']
for o in rows:
    v = val(o)
    label = o.get('label') or o.get('agent', {}).get('label') or o.get('id', '?')
    ck = v.get('checked') or []
    weak = sum(1 for c in ck if 'weak' in c.lower())
    core = sum(1 for c in ck if 'core' in c.lower())
    lines.append(f"| {label} | {len(v.get('left') or [])} | {len(v.get('changed') or [])} | {len(ck)} | {weak} | {core} |")
open(out_md, 'w').write('\n'.join(lines) + '\n')
print(len(rows), 'results')
