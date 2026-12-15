#!/usr/bin/env python3
"""Write run-4/core-digest.md: every def, abbrev, structure, inductive, class,
instance and opaque of proofs/Machine/Core.lean and LawsDefs.lean, with the
line it starts at, its signature (up to `:=`, `where` or the first
constructor, on one line, at most 300 characters) and its doc comment (at
most 3 lines). Takes no arguments; run from anywhere; writes the same file
each time."""
import os, re

HERE = os.path.dirname(os.path.abspath(__file__))
R4 = os.path.dirname(HERE)
ROOT = os.path.abspath(os.path.join(R4, '..', '..', '..', '..'))
FILES = ['proofs/Machine/Core.lean', 'proofs/Machine/LawsDefs.lean']
OUT = os.path.join(R4, 'core-digest.md')

KW = r'(def|abbrev|structure|inductive|class|instance|opaque)'
MODS = r'((@\[[^\]]*\]|private|protected|noncomputable|partial|unsafe)\s+)*'
DECL = re.compile(r'^' + MODS + KW + r'\b\s*(.*)$')
NAMEP = re.compile(r'^([^\s:({\[⦃]+)')


def signature(block):
    """Text of the block up to `:=`, `where`, `deriving` or the first
    constructor line, at depth 0."""
    text = ''
    depth = 0
    lines = block
    out = []
    for li, line in enumerate(lines):
        if li > 0 and depth == 0 and (re.match(r'\s*\|', line) or re.match(r'\s*deriving\b', line)):
            break
        i = 0
        stop = False
        while i < len(line):
            c = line[i]
            if c in '([{⦃':
                depth += 1
            elif c in ')]}⦄':
                depth -= 1
            elif depth == 0:
                if line.startswith(':=', i):
                    stop = True
                    break
                if re.match(r'where\b', line[i:]) and (i == 0 or not (line[i-1].isalnum() or line[i-1] in "_'.")):
                    stop = True
                    break
                if line.startswith('--', i):
                    line = line[:i]
                    break
            i += 1
        out.append(line[:i] if stop else line)
        if stop:
            break
    sig = re.sub(r'\s+', ' ', ' '.join(out)).strip()
    if len(sig) > 300:
        sig = sig[:297] + '...'
    return sig


def comment_before(lines, i):
    j = i - 1
    while j >= 0 and re.match(r'\s*@\[', lines[j]):
        j -= 1
    if j < 0 or not lines[j].rstrip().endswith('-/'):
        return ''
    k = j
    while k >= 0 and not lines[k].lstrip().startswith('/--'):
        if lines[k].strip() == '' or lines[k].lstrip().startswith('/-!'):
            return ''
        k -= 1
    if k < 0:
        return ''
    text = '\n'.join(lines[k:j + 1])
    text = re.sub(r'^\s*/--\s?', '', text)
    text = re.sub(r'\s*-/\s*$', '', text)
    ls = [l.strip() for l in text.split('\n') if l.strip()]
    return ' / '.join(ls[:3]) + (' ...' if len(ls) > 3 else '')


def scan(path):
    lines = open(path, encoding='utf-8').read().split('\n')
    ns = []
    entries = []
    in_block_comment = False
    for i, line in enumerate(lines):
        m = re.match(r'^namespace\s+(\S+)', line)
        if m:
            ns.append(m.group(1))
            continue
        m = re.match(r'^end\s+(\S+)', line)
        if m and ns and ns[-1] == m.group(1):
            ns.pop()
            continue
        m = DECL.match(line)
        if not m:
            continue
        kw = m.group(3)
        rest = m.group(4)
        nm = NAMEP.match(rest)
        name = nm.group(1) if nm else '(anonymous)'
        if kw == 'instance' and not nm:
            name = '(anonymous)'
        block = [line]
        j = i + 1
        while j < len(lines) and lines[j].strip() != '' and not DECL.match(lines[j]):
            block.append(lines[j])
            j += 1
        sig = signature(block)
        if name == '(anonymous)':
            name = sig
        full = '.'.join(ns + [name]) if name != sig else name
        entries.append((full, i + 1, sig, comment_before(lines, i)))
    return entries


def main():
    out = ['# Core digest', '',
           'Written by `tools/digest.py` from `proofs/Machine/Core.lean` and `LawsDefs.lean`.',
           'Do not edit by hand: run the script again.', '']
    for f in FILES:
        es = scan(os.path.join(ROOT, f))
        out += ['## ' + f, '']
        for name, line, sig, com in es:
            out.append(f'- `{name}` (line {line}): `{sig}`')
            if com:
                out.append(f'  - {com}')
        out.append('')
    with open(OUT, 'w', encoding='utf-8') as fh:
        fh.write('\n'.join(out))


main()
