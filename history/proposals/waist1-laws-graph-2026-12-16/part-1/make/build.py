#!/usr/bin/env python3
"""Make ../graph.mira.jsonld: the laws of Waist 1 as a graph in MIRA's kinds.

Run from anywhere:  python3 -I make/build.py [--repo /path/to/a/clean/checkout/of/Softland]
Without --repo it reads the tree it sits in. Other sessions edit that tree, so a graph that is to be
of a commit is made from a clean checkout; checks.txt says which sources differ from the commit, and
whether the core read is still the frozen edition.

What is read from the sources themselves (nothing of it is kept by hand):
  proofs/LAWS.md                       each law's text, section, tags, the laws its text names,
                                       the tables of locks, calls, answers, Q, R and the third sitting
                                       with his words, section L's open and later lines, and the name
                                       of the pass the page is at
  proofs/pages/3-statements.md         the S and F statements, their weight, their "His:" lines
  proofs/pages/findings/histories.md   the histories X40..X58 and what each is against
  proofs/PASS-3.md                     the questions P1..P18
  run-3/sitting-2-answers.md           Q1..Q16 as answered
  src-store/README.md                  the entries behind the tags "Nov n" and the dated tags
  proofs/Machine/Laws/*.lean           each statement, its comment, the laws the comment names
  proofs/Machine/Proofs/LawsCheck.lean each statement's status: proved, proved false, stuck
  run-4/check-neon-3.md                the breaker's last round: weak, holds, settled
  run-3/ledger.md                      the rows of the ten false statements and the other faults
  run-4/next-edition.md                what the core still needs, line by line
  run-4/cause-map.md, red-report.md    run 3's causes and the red guards (kept as attributes)
  run-5/START-sitting-3.md             the eleven questions of the third sitting
  run-5/sitting-3-answers.md           which answer or line took up each question, and what he was shown

What needs a reader's judgment is in make/judgment/*.txt. Each line there points into a
source by file and anchor words; this script finds the line, cuts the quote, and stops
if an anchor is gone. Running it twice on the same sources gives the same file.

It writes ../graph.mira.jsonld and make/out/checks.txt (counts and cross-checks).
"""
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PART = HERE.parent
ROOT = Path(__file__).resolve().parents[5]
if "--repo" in sys.argv:
    ROOT = Path(sys.argv[sys.argv.index("--repo") + 1]).resolve()
MIRA_DIR = Path("/mnt/data/projects/research/softland/waist1-laws-graph/mira-schema-fetched")

RUNS = "src/proposal/waist1-machine-2026-12-15"
ALIAS = {
    "LAWS": "proofs/LAWS.md",
    "MACHINE": "proofs/MACHINE.md",
    "PASS3": "proofs/PASS-3.md",
    "STATEMENTS": "proofs/pages/3-statements.md",
    "HIST": "proofs/pages/findings/histories.md",
    "PACKETA": "proofs/pages/packets/A.md",
    "AANS": "proofs/pages/packets/A-answers.md",
    "NOW": "NOW.md",
    "OPEN": "src/proposal/OPEN-FOR-SID.md",
    "STORE": "src-store/README.md",
    "VISION": "vision/LOG.md",
    "LAWSCHECK": "proofs/Machine/Proofs/LawsCheck.lean",
}
PREFIX = {
    "R2/": RUNS + "/run-2/",
    "R3/": RUNS + "/run-3/",
    "R4/": RUNS + "/run-4/",
    "R5/": RUNS + "/run-5/",
    "LEAN/": "proofs/Machine/Laws/",
}

CORE3 = "core edition 3 (af839ec6)"
STORE_AS_BUILT = "the store as built (src-store at f12eebfb, on main)"
M0_ON = "M0, the Lean model of the store as built (RUN 1)"
AS_BUILT = (STORE_AS_BUILT, M0_ON)
BUILD_A_REVIEWED = "brief A's build as reviewed (path2/act-door at 945f0dda, on a scratch copy, night of 16 December)"

problems = []   # things that stop the build
notes = []      # things the checks file reports


def die_if_problems():
    if problems:
        sys.stderr.write("\n".join(["build.py stops:"] + problems) + "\n")
        sys.exit(1)


# ---------------------------------------------------------------- sources

class Source:
    def __init__(self, rel):
        self.rel = rel
        self.text = (ROOT / rel).read_text(encoding="utf-8")
        self.lines = self.text.split("\n")
        norm, at = [], []
        space = True
        for n, line in enumerate(self.lines, 1):
            for ch in line + "\n":
                if ch.isspace():
                    if not space:
                        norm.append(" ")
                        at.append(n)
                        space = True
                else:
                    norm.append(ch)
                    at.append(n)
                    space = False
        self.norm = "".join(norm)
        self.norm_line = at

    def find(self, anchor, hint=None, where=""):
        a = " ".join(anchor.split())
        hits = []
        i = self.norm.find(a)
        while i >= 0:
            hits.append(i)
            i = self.norm.find(a, i + 1)
        if not hits:
            problems.append(f"anchor not found in {self.rel}: {anchor!r} ({where})")
            return (0, 0)
        if len(hits) > 1:
            if hint is None:
                notes.append(f"anchor found {len(hits)} times in {self.rel}, first taken: {anchor!r} ({where})")
                i = hits[0]
            else:
                i = min(hits, key=lambda h: abs(self.norm_line[h] - hint))
        else:
            i = hits[0]
        a_line = self.norm_line[i]
        b_line = self.norm_line[i + len(a) - 1]
        if hint is not None and abs(a_line - hint) > 3:
            notes.append(f"anchor moved in {self.rel}: hint {hint}, now {a_line}: {anchor!r}")
        return (a_line, b_line)

    def cut(self, a, b, cap=900):
        q = "\n".join(l.rstrip() for l in self.lines[a - 1:b]).strip()
        if len(q) > cap:
            q = q[:cap].rstrip() + " […]"
        return q


_sources = {}


def src(rel):
    if rel not in _sources:
        _sources[rel] = Source(rel)
    return _sources[rel]


def expand(name):
    name = name.strip()
    if name in ALIAS:
        return ALIAS[name]
    for p, full in PREFIX.items():
        if name.startswith(p):
            return full + name[len(p):]
    return name


def ref(rel, a, b=None, quote=None):
    r = {"file": rel, "line": a}
    if b and b != a:
        r["to"] = b
    if quote:
        r["quote"] = quote
    return r


def pointer(text, where="", cap=900, quote=True):
    """'FILE[:line] ~ anchor words' -> a reference with the lines cut from the source."""
    if "~" not in text:
        problems.append(f"pointer without '~': {text!r} ({where})")
        return ref("?", 0)
    left, anchor = text.split("~", 1)
    left = left.strip()
    hint = None
    m = re.match(r"^(.*?):(\d+)$", left)
    if m:
        left, hint = m.group(1), int(m.group(2))
    rel = expand(left)
    if not (ROOT / rel).is_file():
        problems.append(f"no such file: {rel} ({where})")
        return ref(rel, 0)
    s = src(rel)
    a, b = s.find(anchor.strip(), hint, where)
    return ref(rel, a, b, s.cut(a, b, cap) if quote and a else None)


def exact_words(text, where=""):
    """A pointer whose anchor is itself the quoted words: returns (words as in the source, ref)."""
    left, anchor = text.split("~", 1)
    left, hint = left.strip(), None
    m = re.match(r"^(.*?):(\d+)$", left)
    if m:
        left, hint = m.group(1), int(m.group(2))
    rel = expand(left)
    s = src(rel)
    a, b = s.find(anchor.strip(), hint, where)
    return " ".join(anchor.split()), ref(rel, a, b)


# ---------------------------------------------------------------- judgment files

def read_judgment(name):
    """Blocks of 'key: value || k: v || k: v' lines; a line that starts with a blank continues the one above."""
    path = HERE / "judgment" / name
    blocks, cur = [], []
    for n, raw in enumerate(path.read_text(encoding="utf-8").split("\n"), 1):
        if raw.strip().startswith("#"):
            continue
        if not raw.strip():
            if cur:
                blocks.append(cur)
                cur = []
            continue
        if raw[0].isspace() and cur:
            cur[-1][1] += " " + raw.strip()
            continue
        if ":" not in raw:
            problems.append(f"{name}:{n}: no key: {raw!r}")
            continue
        k, v = raw.split(":", 1)
        cur.append([k.strip(), v.strip(), n])
    if cur:
        blocks.append(cur)
    out = []
    for b in blocks:
        entries = []
        for k, v, n in b:
            parts = [p.strip() for p in v.split(" || ")]
            subs = []
            for p in parts[1:]:
                if ":" in p:
                    sk, sv = p.split(":", 1)
                    subs.append((sk.strip(), sv.strip()))
            entries.append({"key": k, "main": parts[0], "subs": subs, "where": f"{name}:{n}"})
        out.append(entries)
    return out


def first(block, key, default=None):
    for e in block:
        if e["key"] == key:
            return e
    return default


def allof(block, key):
    return [e for e in block if e["key"] == key]


def sub(entry, key, default=None):
    for k, v in entry["subs"]:
        if k == key:
            return v
    return default


def subs(entry, key):
    return [v for k, v in entry["subs"] if k == key]


def ats(entry):
    return [pointer(v, entry["where"]) for v in subs(entry, "at")]


def nums(text):
    """'1, 4 and 6', '24–28', '13 to 15' -> numbers."""
    out = []
    text = text.replace("–", "-")
    for m in re.finditer(r"(\d+)\s*(?:-|to)\s*(\d+)|(\d+)", text):
        if m.group(3):
            out.append(int(m.group(3)))
        else:
            out.extend(range(int(m.group(1)), int(m.group(2)) + 1))
    return out


# ---------------------------------------------------------------- the graph

class Graph:
    def __init__(self):
        self.nodes = {}
        self.ties = {}

    def node(self, nid, kinds, title, layer, stated, at, content="", **more):
        if nid in self.nodes:
            problems.append(f"node made twice: {nid}")
        n = {"@id": nid, "@type": kinds, "title": " ".join(title.split()), "layer": layer,
             "stated": stated, "at": at if isinstance(at, list) else [at]}
        if content:
            n["content"] = content
        for k, v in more.items():
            if v is not None:
                n[k] = v
        self.nodes[nid] = n
        return n

    def tie(self, a, pred, b, stated, at, sense=None, on=None, why=None, **more):
        key = (a, pred, b)
        at = at if isinstance(at, list) else [at]
        if key in self.ties:
            t = self.ties[key]
            for r in at:
                if r not in t["at"]:
                    t["at"].append(r)
            if stated and not t["stated"]:
                t["stated"] = True
            return t
        t = {"source": a, "pred": pred, "destination": b, "stated": stated, "at": at}
        if sense:
            t["sense"] = sense
        if on:
            t["on"] = on
        if why:
            t["content"] = why
        for k, v in more.items():
            if v is not None:
                t[k] = v
        self.ties[key] = t
        return t


G = Graph()
WHO_SESSIONS = "w1:who/sessions"
WHO_PART1 = "w1:who/part-1"


def L(n):
    return f"w1:law-{n}"


def loc(r):
    return f"{r['file']}:{r['line']}" + (f"-{r['to']}" if r.get("to") else "")


# ---------------------------------------------------------------- LAWS.md

LAWS = src(ALIAS["LAWS"])
LAWS_REL = ALIAS["LAWS"]


def parse_laws():
    sections, laws = {}, {}
    cur_sec, cur = None, None

    def close():
        nonlocal cur
        if cur:
            while cur["raw"] and not cur["raw"][-1].strip():
                cur["raw"].pop()
            cur["to"] = cur["line"] + len(cur["raw"]) - 1
            laws[cur["n"]] = cur
        cur = None

    for n, line in enumerate(LAWS.lines, 1):
        m = re.match(r"^## ([A-L])\. (.+)$", line)
        if m:
            close()
            cur_sec = m.group(1)
            sections[cur_sec] = {"name": m.group(2).strip(), "line": n}
            continue
        if line.startswith("## "):
            close()
            cur_sec = None
            continue
        if cur_sec is None or cur_sec in "KL":
            continue
        m = re.match(r"^(\d+)\. (.*)$", line)
        if m:
            close()
            cur = {"n": int(m.group(1)), "section": cur_sec, "line": n, "raw": [line]}
        elif cur and (line.startswith(" ") or not line.strip()):
            cur["raw"].append(line)
        else:
            close()
    close()
    for law in laws.values():
        raw = law["raw"]
        body = [re.sub(r"^\d+\. ", "", raw[0])] + [re.sub(r"^ {1,4}", "", l) for l in raw[1:]]
        law["text"] = "\n".join(body).strip()
        law["removed"] = law["text"].startswith("*Removed")
        block = "\n".join(raw)
        groups = []
        for m in re.finditer(r"\*\(([^)]*)\)\*", block, re.S):
            groups.append((law["line"] + block[:m.start()].count("\n"), " ".join(m.group(1).split())))
        law["tag_groups"] = groups
        plain = re.sub(r"\*\(([^)]*)\)\*", " ", block, flags=re.S)
        plain = " ".join(plain.split())
        cited = []
        for m in re.finditer(r"\b[Ll]aws?\s+(\d+(?:(?:\s*,\s*|\s+and\s+|\s+to\s+)\d+)*)", plain):
            for k in nums(m.group(1)):
                if k != law["n"] and k not in cited:
                    cited.append(k)
        law["cites"] = cited
    return sections, laws


def parse_tags(group):
    """One '*( ... )*' group -> list of (kind, value) and a list of what could not be read."""
    out, unknown = [], []
    main = group.split(";")[0]
    extra = group.split(";", 1)[1].strip() if ";" in group else None
    last = None
    for tok in [t.strip() for t in re.split(r",| and ", main) if t.strip()]:
        m = re.match(r"^forced(?::\s*(.*))?$", tok)
        if m:
            out.append(("forced", m.group(1) or ""))
            last = None
            continue
        if tok in ("list", "list 3", "stated", "as built"):
            out.append((tok, ""))
            last = None
            continue
        m = re.match(r"^(\d+) (Oct|Nov|Dec)$", tok)
        if m:
            out.append(("dated", f"{m.group(1)} {m.group(2)}"))
            last = None
            continue
        m = re.match(r"^([SF])(\d+)$", tok)
        if m:
            out.append(("want", tok))
            last = None
            continue
        m = re.match(r"^(locks?|calls?|answers?|Nov) (\d+)$", tok)
        if m:
            last = {"lock": "lock", "locks": "lock", "call": "call", "calls": "call",
                    "answer": "answer", "answers": "answer", "Nov": "nov"}[m.group(1)]
            out.append((last, m.group(2)))
            continue
        m = re.match(r"^(Q|R|FP)(\d+)$", tok)
        if m:
            out.append((m.group(1), m.group(2)))
            last = None
            continue
        m = re.match(r"^3rd ([A-C]\d?)$", tok)
        if m:
            out.append(("3rd", m.group(1)))
            last = None
            continue
        m = re.match(r"^3rd line (\d+)$", tok)
        if m:
            out.append(("3rd line", m.group(1)))
            last = None
            continue
        if re.match(r"^\d+$", tok) and last:
            out.append((last, tok))
            continue
        unknown.append(tok)
    if extra:
        out.append(("note", extra))
    return out, unknown


def table_after(source, heading):
    """Rows of the first table after a heading line: [(line, [cells])], header and rule left out."""
    start = None
    for n, line in enumerate(source.lines, 1):
        if line.strip() == heading:
            start = n
            break
    if start is None:
        problems.append(f"heading not found in {source.rel}: {heading}")
        return []
    rows, seen = [], False
    for n in range(start + 1, len(source.lines) + 1):
        line = source.lines[n - 1]
        if line.startswith("|"):
            seen = True
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if set("".join(cells)) <= set("-: "):
                continue
            rows.append((n, cells))
        elif seen:
            break
    return rows[1:]


SECTIONS, LAWSD = parse_laws()
LIVE = {n: l for n, l in LAWSD.items() if not l["removed"]}

PASS_OF = {"lock": 1, "call": 2, "list": 2, "answer": 3, "list 3": 3, "stated": 3, "Q": 4, "R": 5, "FP": 1,
           "3rd": 6, "3rd line": 6}
PASS_WORD = {1: "first", 2: "second", 3: "third", 4: "fourth", 5: "fifth", 6: "sixth", 7: "seventh",
             8: "eighth", 9: "ninth", 10: "tenth"}
ADDED = {52: 2, 53: 3, 54: 3, 55: 3, 56: 3, 57: 3, 58: 3, 59: 4, 60: 4}
BACKING = {
    "lock": "his decision", "call": "his decision", "answer": "his decision", "Q": "his decision",
    "R": "his decision", "want": "a statement he approved", "nov": "his earlier ruling",
    "dated": "his earlier ruling", "list": "approved in a list", "list 3": "approved in a list",
    "stated": "stated to him, not stopped", "FP": "yes without reading",
    "3rd": "his decision", "3rd line": "stated to him on its own; he let it stand, in words",
}
BACKING_ORDER = ["his decision", "a statement he approved", "his earlier ruling",
                 "stated to him on its own; he let it stand, in words", "approved in a list",
                 "stated to him, not stopped", "yes without reading", "a session's"]


def laws_pass():
    """What the page calls the pass it is at: the last 'in a ... pass' of its opening paragraph."""
    head = []
    for l in LAWS.lines:
        if l.startswith("**What is his"):
            break
        head.append(l)
    found = re.findall(r"\b(second|third|fourth|fifth|sixth|seventh|eighth|ninth|tenth) pass\b", " ".join(head))
    return found[-1] if found else "first"


def forced_in_last_pass():
    """The laws that the last pass's own section lists as holding a forced line of that pass."""
    name = laws_pass()
    start = next((n for n, l in enumerate(LAWS.lines, 1) if l.lower().startswith(f"## the {name} pass")), None)
    if start is None:
        return set()
    text, on = [], False
    for l in LAWS.lines[start:]:
        if l.startswith("## "):
            break
        if l.startswith("- **"):
            on = l.startswith("- **Forced")
        if on:
            text.append(l.strip())
    return {int(x) for x in re.findall(r"\bin law (\d+)", " ".join(text))}


def not_built_line():
    """The last pass's own line that says it is not built and not proved, if it has one."""
    name = laws_pass()
    start = next((n for n, l in enumerate(LAWS.lines, 1) if l.lower().startswith(f"## the {name} pass")), None)
    if start is None:
        return None
    for n in range(start + 1, len(LAWS.lines) + 1):
        l = LAWS.lines[n - 1]
        if l.startswith("## "):
            break
        if l.startswith("- **Not built and not proved"):
            k = n
            while k < len(LAWS.lines) and LAWS.lines[k].startswith("  "):
                k += 1
            return ref(LAWS_REL, n, k, LAWS.cut(n, k))
    return None


def statements_older_than_the_page():
    """(True, the two commits) when the last commit that touched the Lean statements and LawsCheck
    is an ancestor of the last commit that touched LAWS.md: the statements were written before the
    page's last change."""
    def last(*paths):
        return subprocess.run(["git", "-C", str(ROOT), "log", "-1", "--format=%H", "--"] + list(paths),
                              capture_output=True, text=True).stdout.strip()
    st = last("proofs/Machine/Laws", ALIAS["LAWSCHECK"])
    pg = last(LAWS_REL)
    if not st or not pg or st == pg:
        return False, st, pg
    older = subprocess.run(["git", "-C", str(ROOT), "merge-base", "--is-ancestor", st, pg]).returncode == 0
    return older, st, pg


def core_is_the_frozen_edition():
    """True when proofs/Machine/Core.lean in the tree read is byte for byte the core frozen as
    edition 3. Every status in this graph is said of that edition; if the core has moved, the
    statements and LawsCheck may no longer be of it."""
    frozen = re.search(r"\(([0-9a-f]{7,})\)", CORE3).group(1)
    a = subprocess.run(["git", "-C", str(ROOT), "rev-parse", f"{frozen}:proofs/Machine/Core.lean"],
                       capture_output=True, text=True).stdout.strip()
    b = subprocess.run(["git", "-C", str(ROOT), "hash-object", "proofs/Machine/Core.lean"],
                       capture_output=True, text=True).stdout.strip()
    return bool(a) and a == b


def bullets(a, b):
    """The bullets of LAWS.md between two lines: (first line, last line, text)."""
    out, n = [], a
    while n < b:
        l = LAWS.lines[n - 1]
        m = re.match(r"^(\s*)- (.*)$", l)
        if m:
            k, text, ind = n, m.group(2).strip(), len(m.group(1))
            while k < b and LAWS.lines[k].strip() and not re.match(r"^\s*- ", LAWS.lines[k]) \
                    and len(LAWS.lines[k]) - len(LAWS.lines[k].lstrip()) > ind:
                text += " " + LAWS.lines[k].strip()
                k += 1
            out.append((n, k, text))
        n += 1
    return out


# ---------------------------------------------------------------- what stands behind a law: the words

def word_nodes():
    """Locks, calls, answers, Q, R from the tables at the end of LAWS.md."""
    words = {}

    def add(wid, kind, n, title, at, cls, laws_cell=None, his=None, content="", **more):
        words[(kind, str(n))] = wid
        G.node(wid, ["Evidence", "Word"], title, "why", True, at, content=content,
               creator=WHO_SESSIONS, word_kind=kind, backing=cls,
               laws_named=nums(laws_cell) if laws_cell else None, his_words=his, **more)

    for line, c in table_after(LAWS, "## The eleven locks"):
        add(f"w1:word-lock-{c[0]}", "lock", c[0], f"lock {c[0]} · {c[1]}", ref(LAWS_REL, line),
            "his decision",
            content=f"**Lock {c[0]}**, one of his eleven decisions of 13–14 December.\n\n"
                    f"What he decided, in a session's words: {c[1]}\n\nReplaces or answers: {c[2]}\n\n"
                    f"His own words for the locks are not on `LAWS.md`.",
            answers=c[2] if c[2] != "—" else None)

    def his_from(cell, line, prev):
        if cell.strip().lower().startswith("the same") or cell.strip() == "a paste, below":
            return [{"cell": cell, "at": ref(LAWS_REL, line)}] + ([dict(prev[0], carried=True)] if prev else [])
        qs = re.findall(r'"([^"]+)"', cell)
        return [{"text": cell if not qs else None, "quoted": qs or None, "cell": cell, "at": ref(LAWS_REL, line)}]

    prev = None
    for line, c in table_after(LAWS, "## The second pass, 14 December"):
        his = his_from(c[2], line, prev)
        prev = his if his and his[0].get("quoted") else prev
        add(f"w1:word-call-{c[0]}", "call", c[0], f"call {c[0]} · {c[1]}", ref(LAWS_REL, line),
            "his decision", c[3], his,
            content=f"**Call {c[0]}**, second pass, 14 December.\n\nWhat he chose, in a session's words: {c[1]}\n\n"
                    f"His words: {c[2]}\n\nLaws: {c[3]}")
    prev = None
    for line, c in table_after(LAWS, "## The third pass, 15 December"):
        his = his_from(c[2], line, prev)
        prev = his if his and his[0].get("quoted") else prev
        m = re.match(r"^(P\d+)\.", c[1])
        add(f"w1:word-answer-{c[0]}", "answer", c[0], f"answer {c[0]} · {c[1]}", ref(LAWS_REL, line),
            "his decision", c[3], his,
            content=f"**Answer {c[0]}**, third pass, 15 December.\n\nWhat he chose, in a session's words: {c[1]}\n\n"
                    f"His words: {c[2]}" + (f" (carried: {prev[0]['cell']})" if c[2].startswith("the same") and prev else "")
                    + f"\n\nLaws: {c[3]}",
            answers=m.group(1) if m else None)
    s2 = src(expand("R3/sitting-2-answers.md"))
    q_sections = {}
    cur = None
    for n, l in enumerate(s2.lines, 1):
        m = re.match(r"^## Q(\d+)\. (.+)$", l)
        if m:
            cur = {"n": m.group(1), "title": m.group(2), "line": n, "body": []}
            q_sections[m.group(1)] = cur
        elif l.startswith("## "):
            cur = None
        elif cur is not None:
            cur["body"].append(l)
    prev = None
    for line, c in table_after(LAWS, "## The fourth pass, 15 December"):
        his = his_from(c[2], line, prev)
        prev = his if his and his[0].get("quoted") else prev
        qs = q_sections.get(c[0])
        at = [ref(LAWS_REL, line)]
        body = ""
        if qs:
            at.append(ref(s2.rel, qs["line"], qs["line"] + len(qs["body"])))
            body = f"\n\nFrom `{s2.rel}`, \"Q{c[0]}. {qs['title']}\":\n\n" + "\n".join(qs["body"]).strip()
        add(f"w1:word-Q{c[0]}", "Q", c[0], f"Q{c[0]} · {c[1]}", at, "his decision", c[3], his,
            content=f"**Q{c[0]}**, second sitting, 15 December (the fourth pass).\n\n"
                    f"What he chose, in a session's words: {c[1]}\n\nHis words: {c[2]}\n\nLaws: {c[3]}" + body,
            asked=qs["title"] if qs else None)
    for line, c in table_after(LAWS, "## The fifth pass, 15 December"):
        his = his_from(c[2], line, None)
        add(f"w1:word-R{c[0]}", "R", c[0], f"R{c[0]} · {c[1]}", ref(LAWS_REL, line), "his decision", c[3], his,
            content=f"**R{c[0]}**, his reply after run 3, 15 December (the fifth pass).\n\n"
                    f"What he chose, in a session's words: {c[1]}\n\nHis words: {c[2]}\n\nLaws: {c[3]}")
    third_sitting(add, his_from)
    return words


def third_sitting(add, his_from):
    """The sixth pass: his three answers and the seven lines of the third sitting, from the table at
    the end of LAWS.md, with what sitting-3-answers.md says of each."""
    if not any(l.strip() == "## The sixth pass, 16 December" for l in LAWS.lines):
        return
    s3 = src(expand("R5/sitting-3-answers.md"))
    short = {}
    for line, c in table_after(s3, "## The answers, in short"):
        if len(c) >= 5:
            short[c[0]] = {"was": nums(c[1]), "kind": c[3], "his": c[4], "line": line}
    secs, cur = {}, None
    for n, l in enumerate(s3.lines, 1):
        m = re.match(r"^### (Line \d+|[A-C]) \((.*?)\)\. (.+)$", l)
        if m:
            cur = {"title": m.group(3), "line": n, "body": []}
            secs[m.group(1)] = cur
        elif l.startswith("#"):
            cur = None
        elif cur is not None:
            cur["body"].append(l)
    k_to_end = bullets(SECTIONS["K"]["line"], next((n for n, l in enumerate(LAWS.lines, 1)
                                                    if n > SECTIONS["L"]["line"] and l.startswith("## ")), len(LAWS.lines)))
    for line, c in table_after(LAWS, "## The sixth pass, 16 December"):
        m = re.match(r"^3rd (line (\d+)|([A-C]\d?))$", c[0])
        if not m:
            problems.append(f"{LAWS_REL}:{line}: a row of the sixth pass that is not '3rd ...': {c[0]!r}")
            continue
        is_line = m.group(2) is not None
        kind, val = ("3rd line", m.group(2)) if is_line else ("3rd", m.group(3))
        skey = f"Line {val}" if is_line else val
        sec = secs.get(skey) or secs.get(skey[:1])
        sh = short.get(skey)
        his = his_from(c[2], line, None)
        at = [ref(LAWS_REL, line)]
        body = ""
        if sh and " ".join(sh["his"].split()) != " ".join(c[2].split()):
            his.append({"quoted": re.findall(r'"([^"]+)"', sh["his"]) or None, "cell": sh["his"], "at": ref(s3.rel, sh["line"])})
        if sec:
            while sec["body"] and not sec["body"][-1].strip():
                sec["body"].pop()
            at.append(ref(s3.rel, sec["line"], sec["line"] + len(sec["body"])))
            body = f"\n\nFrom `{s3.rel}`, \"{sec['title']}\":\n\n" + "\n".join(sec["body"]).strip()
        cell = c[3]
        none = cell.lower().startswith("none")
        named_elsewhere = []
        for a, b, text in k_to_end:
            if re.search(rf"\b{re.escape(c[0])}\b(?!\d)", text):
                at.append(ref(LAWS_REL, a, b))
                named_elsewhere.append(f"`{LAWS_REL}:{a}`: {text}")
        if named_elsewhere:
            body += "\n\nSections K and L name it:\n\n" + "\n".join(f"- {t}" for t in named_elsewhere)
        how = ("A line put to him with no choice to make, as forced or as a default; he let it stand, and it is his "
               "to turn. The line" if is_line else "What he chose")
        add(f"w1:word-3rd-{'line-' + val if is_line else val}", kind, val, f"{c[0]} · {c[1]}", at, BACKING[kind],
            None if none else cell, his,
            content=f"**{c[0]}**, third sitting, 16 December (the sixth pass).\n\n{how}, in a session's words: {c[1]}\n\n"
                    f"His words: {c[2]}\n\nLaws: {cell}" + body,
            answers_questions=sh["was"] if sh else None, put_as=(sh["kind"] if sh else None),
            laws_cell_text=cell, laws_already=[k for k in nums(cell) if k in LIVE] if none and nums(cell) else None)


def store_words(words):
    """The tags 'Nov n' and the dated tags: entries of src-store/README.md and section K's lines."""
    store = src(ALIAS["STORE"])
    heads = [(n, l) for n, l in enumerate(store.lines, 1)
             if re.match(r"^## (Decisions of|Mends and a decision of) ", l)]
    nov = next((n for n, l in heads if "26 to 28 November" in l), None)
    entries = {}
    if nov:
        end = next((n for n, _ in heads if n > nov), len(store.lines))
        for n in range(nov, end):
            m = re.match(r"^(\d+)\. \*\*(.*)$", store.lines[n - 1])
            if m:
                text, k = m.group(2), n
                while "**" not in text and k < end:
                    k += 1
                    text += " " + store.lines[k - 1].strip()
                entries[m.group(1)] = (n, k, text.split("**")[0].strip())
    used = sorted({v for law in LIVE.values() for _, g in law["tag_groups"]
                   for k, v in parse_tags(g)[0] if k == "nov"}, key=int)
    for n in used:
        if n not in entries:
            notes.append(f"tag 'Nov {n}': no entry {n} in the 26 to 28 November section of {store.rel}")
            continue
        a, b, text = entries[n]
        words[("nov", n)] = f"w1:word-nov-{n}"
        G.node(f"w1:word-nov-{n}", ["Evidence", "Word"], f"Nov {n} · {text}", "why", True,
               [ref(store.rel, a, b), ref(store.rel, nov)], creator=WHO_SESSIONS, word_kind="nov",
               backing="his earlier ruling",
               content=f"**Entry {n} of his decisions of 26 to 28 November 2026** (`{store.rel}:{a}`).\n\n"
                       f"The entry's heading, a session's wording: {text}\n\n"
                       f"His words are in the entry itself, in quotation marks with their record ids.")
    month = {"Oct": "October", "Nov": "November", "Dec": "December"}
    k_lines = []
    in_stand = False
    for n, l in enumerate(LAWS.lines, 1):
        if l.startswith("## K."):
            in_stand = True
        elif l.startswith("## L."):
            in_stand = False
        elif in_stand and l.startswith("- "):
            k = n
            text = l[2:].strip()
            while k < len(LAWS.lines) and LAWS.lines[k].startswith("  "):
                text += " " + LAWS.lines[k].strip()
                k += 1
            k_lines.append((n, k, text))
    dated = sorted({v for law in LIVE.values() for _, g in law["tag_groups"]
                    for k, v in parse_tags(g)[0] if k == "dated"})
    for d in dated:
        day, mon = d.split()
        at, lines_k = [], []
        for a, b, text in k_lines:
            head = text.split(":")[0]
            if re.search(rf"\b{day} {mon}\b", head) or (mon in head and re.search(rf"\b{day}\b", head) and "–" not in head):
                at.append(ref(LAWS_REL, a, b))
                lines_k.append(text)
            else:
                m = re.match(rf"^(\d+)–(\d+) {mon}", head)
                if m and int(m.group(1)) <= int(day) <= int(m.group(2)):
                    at.append(ref(LAWS_REL, a, b))
                    lines_k.append(text)
        for n, l in heads:
            if re.search(rf"\b{day} {month[mon]} 2026", l) or (
                    month[mon] in l and re.search(r"(\d+) to (\d+) " + month[mon], l)
                    and int(re.search(r"(\d+) to (\d+) " + month[mon], l).group(1)) <= int(day)
                    <= int(re.search(r"(\d+) to (\d+) " + month[mon], l).group(2))):
                at.append(ref(store.rel, n))
        slug = d.lower().replace(" ", "-")
        if not at:
            notes.append(f"dated tag '{d}': no line of section K and no section of {store.rel} found")
            at = [ref(LAWS_REL, SECTIONS["K"]["line"])]
        words[("dated", d)] = f"w1:word-ruling-{slug}"
        title = re.sub(r"^[^:]{0,40}: ", "", lines_k[0]) if lines_k else f"his rulings of {d}"
        G.node(f"w1:word-ruling-{slug}", ["Evidence", "Word"], f"{d} · {title}", "why", True, at,
               creator=WHO_SESSIONS, word_kind="dated", backing="his earlier ruling",
               content=f"**His rulings of {d} 2026**, as section K of `LAWS.md` gives them (a session's shortening):\n\n"
                       + "\n".join(f"- {t}" for t in lines_k)
                       + "\n\nHis words are in the sections of `src-store/README.md` named in the sources.")
    return words


def judged_words(words):
    """The list, the third pass's list, the stated lines, the final pass: one node each, from words.txt."""
    for block in read_judgment("words.txt"):
        head = first(block, "word")
        wid = f"w1:word-{head['main']}"
        his = []
        for e in allof(block, "his"):
            text, r = exact_words(e["main"], e["where"])
            his.append({"quoted": [text], "at": r, "note": sub(e, "note")})
        tag = first(block, "tag")["main"]
        words[(tag, "")] = wid
        G.node(wid, ["Evidence", "Word"], first(block, "title")["main"], "why", True,
               [pointer(e["main"], e["where"]) for e in allof(block, "at")],
               creator=WHO_SESSIONS, word_kind=tag, backing=first(block, "backing")["main"],
               his_words=his or None, content=first(block, "content")["main"] if first(block, "content") else "")
    return words


def law_nodes(words, names):
    passes = {1: "the first writing, 14 Dec", 2: "the second pass, 14 Dec", 3: "the third pass, 15 Dec",
              4: "the fourth pass, 15 Dec", 5: "the fifth pass, 15 Dec", 6: "the sixth pass, 16 Dec"}
    last_pass = {v: k for k, v in PASS_WORD.items()}[laws_pass()]
    forced_last = forced_in_last_pass()
    unknown_tags = []
    for n, law in sorted(LIVE.items()):
        tags, classes, touched, forced, as_built, tag_notes = [], [], {ADDED.get(n, 1)}, [], False, []
        for line, g in law["tag_groups"]:
            parsed, unknown = parse_tags(g)
            unknown_tags += [(n, u) for u in unknown]
            for kind, val in parsed:
                tags.append({"tag": (f"{kind} {val}".strip() if kind not in ("want", "Q", "R", "FP", "dated", "nov") else
                                     {"want": val, "Q": f"Q{val}", "R": f"R{val}", "FP": f"FP{val}",
                                      "dated": val, "nov": f"Nov {val}"}[kind]), "line": line})
                if kind in PASS_OF:
                    touched.add(PASS_OF[kind])
                if kind == "forced":
                    forced.append({"line": line, "by": val or None})
                    touched.add(last_pass if n in forced_last else 4)
                    classes.append("a session's")
                elif kind == "as built":
                    as_built = True
                    classes.append("a session's")
                elif kind == "note":
                    tag_notes.append(val)
                else:
                    classes.append(BACKING[kind])
                target = None
                if kind == "want":
                    target = f"w1:want-{val}"
                elif kind in ("list", "list 3", "stated"):
                    target = words.get((kind, ""))
                elif kind == "FP":
                    target = words.get(("FP", ""))
                elif (kind, val) in words:
                    target = words[(kind, val)]
                if target:
                    G.tie(target, "supports", L(n), True, ref(LAWS_REL, line), sense="stands behind",
                          backing=BACKING[kind], tag=tags[-1]["tag"],
                          why=f"Law {n}'s tag names it ({g}).")
                elif kind not in ("forced", "as built", "note"):
                    notes.append(f"law {n}: tag '{kind} {val}' has no node")
        for (kind, val), wid in sorted(words.items()):
            w = G.nodes[wid]
            if n in (w.get("laws_named") or []) and (wid, "supports", L(n)) not in G.ties:
                not_his = w["title"].split(" · ", 1)[1].startswith("Not his")
                cls = "a session's" if not_his else BACKING[kind]
                classes.append(cls)
                G.tie(wid, "supports", L(n), True, w["at"][0],
                      sense="moved off as forced: not his choice" if not_his else "stands behind",
                      backing=cls, tag=None,
                      why=f"The table of his words names law {n} beside {w['title'].split(' · ')[0]}; "
                          f"law {n} itself carries no such tag.")
            if n in (w.get("laws_already") or []):
                G.tie(wid, "supports", L(n), True, w["at"][0], sense="says this law already holds it", tag=None,
                      why=f"The table of his words says, beside {w['title'].split(' · ')[0]}: \"{w['laws_cell_text']}\". "
                          f"No line of law {n} rests on it.")
        strongest = next((c for c in BACKING_ORDER if c in classes), "a session's")
        data = sorted(set(m.group(0).lower() for m in re.finditer(
            r"\bas data\b|\b(?:is|are) data\b|\bby default\b|\bdefaults?\b|\ba value\b|\bown\s+choice\b|\bopt(?:s|ed)? in\b",
            " ".join(law["text"].split()))))
        name = names.get(n) or law["text"].split(".")[0][:80]
        text = law["text"]
        content = (f"**Law {n}** · section {law['section']}, {SECTIONS[law['section']]['name']} · "
                   f"`{LAWS_REL}:{law['line']}`\n\n" + "\n".join("> " + l for l in text.split("\n")) +
                   "\n\nEvery wording is a session's (`LAWS.md`, \"What is his and what is a session's\"). "
                   "The tags in brackets name what stands behind each line.")
        G.node(L(n), ["Claim", "Law"], f"Law {n} · {name}", "law", True, ref(LAWS_REL, law["line"], law["to"]),
               content=content, creator=WHO_SESSIONS, number=n, section=law["section"], name=name,
               name_stated=False, text=text, tags=tags, added_in=passes[ADDED.get(n, 1)],
               passes=sorted(touched), changed_in_the_last_pass=(last_pass in touched and last_pass > 1) or None,
               forced=forced or None, as_built=as_built or None,
               tag_notes=tag_notes or None,
               backing={"strongest": strongest, "classes": {c: classes.count(c) for c in BACKING_ORDER if c in classes}},
               names_data_or_default=data or None)
        G.tie(L(n), "addresses", f"w1:q-section-{law['section']}", True, ref(LAWS_REL, SECTIONS[law["section"]]["line"]),
              sense="is in this section", why=f"Law {n} sits in section {law['section']} of LAWS.md. The question's wording is this session's.")
        for k in law["cites"]:
            if k in LIVE:
                G.tie(L(n), "textRefersToNode", L(k), True, ref(LAWS_REL, law["line"], law["to"]),
                      sense="its text names", why=f"The text of law {n} names law {k}.")
            else:
                notes.append(f"law {n} names law {k}, which is not a law on the page")
    return unknown_tags


# ---------------------------------------------------------------- the statements he approved (S, F) and D1..D3

def want_nodes():
    s = src(ALIAS["STATEMENTS"])
    lines = s.lines
    wants = {}
    for n, l in enumerate(lines, 1):
        m = re.match(r"^- \*\*(D\d)\*\* — (.*)$", l)
        if m:
            k = n
            text = m.group(2)
            while k < len(lines) and lines[k].startswith("  "):
                text += " " + lines[k].strip()
                k += 1
            q = re.search(r'"([^"]+)"', text)
            G.node(f"w1:word-{m.group(1)}", ["Evidence", "Word"],
                   f"{m.group(1)} · his word on packet A" if m.group(1) != "D1" else "D1 · his word on the paragraph of the machinery",
                   "why", True, ref(s.rel, n, k), creator=WHO_SESSIONS, word_kind="D", backing="his decision",
                   his_words=[{"quoted": [q.group(1)] if q else None, "cell": text, "at": ref(s.rel, n, k)}],
                   content=f"**{m.group(1)}**, as `3-statements.md` holds it:\n\n> {text}")
    i = 0
    while i < len(lines):
        m = re.match(r"^### ([SF]\d+) · (v\d+) · (\w+)(?: \((D\d)\))?$", lines[i])
        if not m:
            i += 1
            continue
        wid, ver, status, d = m.group(1), m.group(2), m.group(3), m.group(4)
        j = i + 1
        while j < len(lines) and not lines[j].startswith("#"):
            j += 1
        block = lines[i + 1:j]
        while block and not block[-1].strip():
            block.pop()
        body = []
        for b in block:
            if b.startswith("- "):
                break
            if b.strip():
                body.append(b.strip())
        text = " ".join(body)
        whole = "\n".join(block)
        his = None
        hm = re.search(r"^- (His|Taken from): (.*?)(?=^- |\Z)", whole, re.S | re.M)
        if hm:
            his = " ".join(hm.group(2).split())
        wm = re.search(r"Weight: ([^.]*)\.", " ".join(whole.split()))
        weight = wm.group(1) if wm else ("foundation" if wid.startswith("F") else None)
        wants[wid] = {"line": i + 1, "to": i + len(block), "text": text, "status": status}
        G.node(f"w1:want-{wid}", ["Claim", "Want"], f"{wid} · {text}", "why", True,
               ref(s.rel, i + 1, i + len(block)), creator=WHO_SESSIONS, want_id=wid, version=ver,
               status=status, weight=weight, approved_by=d, his_line=his,
               content=f"**{wid}** · {ver} · {status}" + (f" ({d})" if d else "") + f" · `{s.rel}:{i + 1}`\n\n"
                       + whole + "\n\nThe wording is a session's; his words are the ones in quotation marks in the line \"His\".")
        if d:
            G.tie(f"w1:word-{d}", "supports", f"w1:want-{wid}", True, ref(s.rel, i + 1), sense="approved",
                  why=f"The entry's heading names {d}: {status} ({d}).")
        i = j
    for block in read_judgment("wants.txt"):
        for e in allof(block, "want"):
            wid = e["main"]
            if wid not in wants:
                problems.append(f"{e['where']}: no statement {wid}")
                continue
            if not sub(e, "no_law") or not sub(e, "kind"):
                problems.append(f"{e['where']}: a want here needs 'kind' and 'no_law'")
                continue
            node = G.nodes[f"w1:want-{wid}"]
            node["no_law"] = f"{sub(e, 'kind')}: {sub(e, 'no_law')}"
            node["no_law_kind"] = sub(e, "kind")
            node["no_law_at"] = ats(e) or None
            node["no_law_by"] = WHO_PART1
            wants[wid]["no_law"] = sub(e, "kind")
    return wants


# ---------------------------------------------------------------- Lean

def lead_and_body(doc):
    d = " ".join(doc.split())
    q = d.find('"')
    region = (d if q < 0 else d[:q])[:900]
    prev = None
    while prev != region:
        prev = region
        region = re.sub(r"\([^()]*\)", " ", region)
    p = region.find("(")
    if p >= 0:
        region = region[:p]
    lead = []
    for m in re.finditer(r"\b[Ll]aws?\s+(\d+(?:(?:\s*,\s*and\s+|\s*,\s*|\s+and\s+)\d+)*)", region):
        lead += nums(m.group(1))
    for m in re.finditer(r"\bwith\s+(?:law\s+)?(\d+)\b", region):
        lead.append(int(m.group(1)))
    body = []
    for m in re.finditer(r"\b[Ll]aws?\s+(\d+(?:(?:\s*,\s*and\s+|\s*,\s*|\s+and\s+|\s+to\s+)\d+)*)", d):
        body += nums(m.group(1))
    lead = [k for i, k in enumerate(lead) if k in LIVE and k not in lead[:i]]
    body = [k for i, k in enumerate(body) if k in LIVE and k not in lead and k not in body[:i]]
    return lead, body


def humanize(name):
    """A Lean name in words: split where a capital starts a word, also after a one-letter word
    ('onlyAPerson' is 'only a person'); 'I' and the number 'T' keep their capital."""
    words = re.sub(r"(?<=[a-z0-9])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])", " ", name).split()
    out = " ".join(w if (w in ("I", "T") or (w.isupper() and len(w) > 1)) else w.lower() for w in words)
    out = out.replace("I am here", '"I am here"')
    return out[:1].upper() + out[1:]


def statement_titles():
    """Titles for the statements whose name cannot carry the law's own words (a possessive, a comma,
    a word of the store's): make/judgment/statement-titles.txt."""
    out = {}
    for block in read_judgment("statement-titles.txt"):
        for e in block:
            out[e["key"]] = e["main"]
    return out


def parse_lean():
    out = {}
    files = sorted((ROOT / "proofs/Machine/Laws").glob("*.lean"))
    for f in files:
        rel = str(f.relative_to(ROOT))
        s = src(rel)
        text = s.text
        for m in re.finditer(r"/--((?:(?!-/).)*?)-/\s*\ndef\s+(\S+) : Prop :=", text, re.S):
            doc = m.group(1).strip()
            name = m.group(2)
            a = text[:m.start()].count("\n") + 1
            d = text[:m.start(2)].count("\n") + 1
            lead, body = lead_and_body(doc)
            pend = re.findall(r"\*\*pending ([^*]+)\*\*", doc)
            out[name] = {"name": name, "file": rel, "letter": f.name.split("_")[0], "doc_line": a,
                         "def_line": d, "doc": doc, "lead": lead, "body": body, "pending": pend}
        bare = len(re.findall(r"^def\s+\S+ : Prop :=", text, re.M))
        got = sum(1 for v in out.values() if v["file"] == rel)
        if bare != got:
            problems.append(f"{rel}: {bare} statements, {got} with a comment read")
    return out


def parse_lawscheck():
    s = src(ALIAS["LAWSCHECK"])
    listed = {}
    for m in re.finditer(r'\(`Machine\.Laws\.(\w+),\s*"((?:[^"\\]|\\.)*)",\s*(?:some `([\w.]+)|none)\)', s.text, re.S):
        line = s.text[:m.start()].count("\n") + 1
        listed[m.group(1)] = {"reason": " ".join(m.group(2).split()), "theorem": m.group(3), "line": line}
    m = re.search(r"let statements : Nat := (\d+)", s.text)
    return listed, int(m.group(1)) if m else None


def parse_neon():
    s = src(expand("R4/check-neon-3.md"))
    verdicts, breaks = {}, {}
    for n, l in enumerate(s.lines, 1):
        m = re.match(r"^\| (\d+) \| `(\w[\w.]*)`[^|]*\| `(\w+)` \| ([^|]*) \| (.*) \| ([^|]*) \|$", l)
        if m and "duplicate entry" not in m.group(5) and "helper def" not in l.split("|")[2]:
            v = m.group(5).strip()
            kind = "weak" if v.startswith("**weak**") else "settled" if v.startswith("**settled**") else \
                "holds" if v.startswith("holds") else "other"
            verdicts[m.group(2).split(".")[-1]] = {"verdict": kind, "text": v, "mark": m.group(6).strip(), "line": n}
        m = re.match(r"^(\d+)\. \*\*`(\w+)\.(\w+)`\*\* \(([^)]*)\) — (.*)$", l)
        if m:
            breaks[int(m.group(1))] = {"statement": m.group(3), "laws": m.group(4), "text": m.group(5).strip(), "line": n}
    return verdicts, breaks, s.rel


def statement_nodes():
    stm = parse_lean()
    listed, declared = parse_lawscheck()
    neon, breaks, neon_rel = parse_neon()
    if declared is not None and declared != len(stm):
        problems.append(f"LawsCheck names {declared} statements, the files hold {len(stm)}")
    for name in listed:
        if name not in stm:
            problems.append(f"LawsCheck lists {name}, which is no statement of the files")
    cm = src(expand("R4/cause-map.md"))
    run3 = {}
    for n, l in enumerate(cm.lines, 1):
        m = re.match(r"^\| (\d+) \| `(\w+)` \| (\w) \| ([^|]+) \|(.*)\|$", l)
        if m:
            run3[m.group(2)] = {"went_to": m.group(4).strip(), "note": m.group(5).strip() or None,
                                "at": ref(cm.rel, n)}
    titles = statement_titles()
    for nm in titles:
        if nm not in stm:
            problems.append(f"statement-titles.txt: no statement {nm}")
    for name, s in sorted(stm.items()):
        if name in listed:
            e = listed[name]
            status = "proved false" if e["theorem"] else "stuck"
            check = {"status": status, "reason": e["reason"], "theorem": e["theorem"],
                     "at": ref(ALIAS["LAWSCHECK"], e["line"])}
        else:
            status = "proved"
            check = {"status": "proved", "reason": None, "theorem": None,
                     "at": ref(ALIAS["LAWSCHECK"], 1),
                     "how": "not listed in LawsCheck: the build finds a theorem of this type on Lean's three axioms"}
        check["of"] = CORE3
        check["said_by"] = "run 4's last build, R4/gate-2.md"
        nv = neon.get(name)
        if nv:
            breaker = {"round": "neon's check of run 4 (stage 4)", "verdict": nv["verdict"], "text": nv["text"],
                       "mark": nv["mark"], "at": ref(neon_rel, nv["line"])}
            if nv["verdict"] == "weak":
                breaker["since"] = "mended after the round; R4/MORNING.md names no breaker's round after the mends"
        else:
            breaker = {"round": "neon's check of run 4 (stage 4)", "verdict": "not read",
                       "text": "not among the names of R4/neon-3-list.md"}
        s["status"], s["breaker"] = status, breaker["verdict"]
        title = titles.get(name) or humanize(name)
        lead_txt = ", ".join(str(k) for k in s["lead"]) or "none in its opening"
        content = (f"`def {name} : Prop` · `{s['file']}:{s['def_line']}` · said of {CORE3}\n\n"
                   f"**Lean status:** {status}" + (f" — {check['reason']}" if check["reason"] else "")
                   + (f" (`{check['theorem']}`)" if check["theorem"] else "") + "\n\n"
                   f"**Breaker's last round:** {breaker['verdict']}"
                   + (f" — {breaker['text']}" if breaker["verdict"] in ("weak", "settled") else "") + "\n\n"
                   f"**Laws its comment opens with:** {lead_txt}"
                   + (f"; also named in the comment: {', '.join(str(k) for k in s['body'])}" if s["body"] else "")
                   + "\n\nThe comment, a session's:\n\n" + "\n".join("> " + l for l in s["doc"].split("\n")))
        G.node(f"w1:st-{name}", ["Claim", "Statement"], title, "lean", True,
               ref(s["file"], s["doc_line"], s["def_line"]), content=content, creator=WHO_SESSIONS,
               lean_name=f"Machine.Laws.{name}", file=s["file"], section=s["letter"], check=check,
               title_from=("the Lean name, with the law's own words where the name cannot carry them "
                           "(make/judgment/statement-titles.txt)" if name in titles else "the Lean name, split into words"),
               breaker=breaker, laws_lead=s["lead"], laws_also=s["body"] or None,
               pending=s["pending"] or None, run3=run3.get(name))
        at = ref(s["file"], s["doc_line"])
        for k in s["lead"]:
            G.tie(f"w1:st-{name}", "states", L(k), True, at, sense="its comment opens with this law",
                  why=f"The comment of `{name}` opens by naming law {k}.")
        for k in s["body"]:
            G.tie(f"w1:st-{name}", "states", L(k), True, at, sense="its comment also names this law",
                  why=f"The comment of `{name}` names law {k} after its opening.")
        if s["letter"] in "STU":
            G.tie(f"w1:st-{name}", "addresses", f"w1:q-section-{s['letter']}", True, ref(s["file"], 1),
                  sense="is in this file", why=f"`{name}` is a statement of {Path(s['file']).name}.")
    return stm, listed, neon, breaks, neon_rel


# ---------------------------------------------------------------- findings read from the sources

def history_nodes(wants):
    s = src(ALIAS["HIST"])
    lines = s.lines
    out = {}
    i = 0
    while i < len(lines):
        m = re.match(r"^### (X\d+) · against (.*?) · (.*)$", lines[i])
        if not m:
            i += 1
            continue
        j = i + 1
        while j < len(lines) and not lines[j].startswith("#"):
            j += 1
        block = lines[i + 1:j]
        while block and not block[-1].strip():
            block.pop()
        whole = "\n".join(block)
        tm = re.search(r"\*\*(.+?)\*\*", " ".join(whole.split()))
        title = tm.group(1).rstrip(".") if tm else m.group(1)
        read_only = "Read from the runtime's code, not run" in whole or "Read, not run" in whole
        shown = not read_only
        pos = re.search(r"- Position: (.*)", whole, re.S)
        on = ("the store's code as read on 10 December, not run" if read_only else
              STORE_AS_BUILT if "Shown" in whole else M0_ON)
        xid = m.group(1)
        out[xid] = {"on": on, "shown": shown, "title": title}
        G.node(f"w1:find-{xid}", ["Evidence", "Finding"], f"{xid} · {title}", "product", True,
               ref(s.rel, i + 1, i + len(block)), creator=WHO_SESSIONS, finding_kind="history on the store as built",
               on=on, state=m.group(3).strip(), against=m.group(2).strip(),
               position=" ".join(pos.group(1).split()) if pos else None,
               content=f"**{xid}** · against {m.group(2)} · {m.group(3)} · `{s.rel}:{i + 1}`\n\n" + whole
                       + "\n\nRUN 1, 10 December 2026: a history on the store as built. The position is the session's.")
        for sm in re.finditer(r"\b([SF]\d+)@(\d+)", m.group(2)):
            if sm.group(1) in wants:
                G.tie(f"w1:find-{xid}", "opposes", f"w1:want-{sm.group(1)}", True, ref(s.rel, i + 1),
                      sense="breaks it" if shown else "is a note against it", on=on,
                      why=f"The heading of {xid} says: against {sm.group(1)} at version {sm.group(2)}.")
        i = j
    return out


def ledger_nodes(stm):
    s = src(expand("R3/ledger.md"))
    found = {}
    in_ten = in_other = False
    for n, l in enumerate(s.lines, 1):
        if l.startswith("| row | statement | mend"):
            in_ten, in_other = True, False
            continue
        if l.startswith("| row | fault | shown by"):
            in_ten, in_other = False, True
            continue
        if not l.startswith("|"):
            in_ten = in_other = False
            m = re.match(r"^- \*\*(K\d+)\*\* \(([^)]*)\): (.*)$", l)
            if m:
                k = n
                text = m.group(3)
                while k < len(s.lines) and s.lines[k].startswith("  "):
                    text += " " + s.lines[k].strip()
                    k += 1
                found.setdefault(m.group(1), {"rows": [], "kind": "arbiter", "mark": m.group(2),
                                             "text": text, "at": [ref(s.rel, n, k)]})
            continue
        c = [x.strip() for x in l.strip().strip("|").split("|")]
        if set("".join(c)) <= set("-: "):
            continue
        if in_ten and len(c) >= 5:
            name = c[1].strip("`").split(".")[-1]
            name = re.sub(r"_false$", "", name)
            f = found.setdefault(c[0], {"rows": [], "kind": "false", "at": []})
            f["rows"].append({"statement": name, "theorem": c[1].strip("`"), "mend": c[2], "history": c[3], "reach": c[4]})
            f["at"].append(ref(s.rel, n))
        elif in_other and len(c) >= 4:
            found.setdefault(c[0], {"rows": [], "kind": "fault", "text": c[1], "shown_by": c[2], "reach": c[3],
                                    "at": [ref(s.rel, n)]})
    for kid, f in sorted(found.items()):
        if f["kind"] == "false":
            r0 = f["rows"][0]
            names = [r["statement"] for r in f["rows"]]
            G.node(f"w1:find-{kid}", ["Evidence", "Finding"],
                   f"{kid} · proved false on the frozen core: {', '.join(names)}", "lean", True, f["at"],
                   creator=WHO_SESSIONS, finding_kind="a statement proved false", on=CORE3,
                   mend=r0["mend"], reach=r0["reach"], history=r0["history"],
                   content=f"**{kid}**, a row of the ledger (`R3/ledger.md`, \"Run 4's rows\").\n\n"
                           + "\n".join(f"- `{r['theorem']}` · the mend: {r['mend']} · smallest history: {r['history']} · "
                                       f"one person and her agents reach it: {r['reach']}" for r in f["rows"])
                           + "\n\nA statement listed as false says that the sentence does not hold of the frozen core, "
                             "not which of the law, the sentence and the core is at fault (`LawsCheck.lean`).")
            for r in f["rows"]:
                if r["statement"] in stm:
                    G.tie(f"w1:find-{kid}", "opposes", f"w1:st-{r['statement']}", True, f["at"],
                          sense="proves it false", on=CORE3,
                          why=f"`{r['theorem']}`: {r['history']}. The mend is marked: {r['mend']}.")
                else:
                    notes.append(f"ledger {kid}: statement {r['statement']} not found")
        else:
            text = f["text"]
            laws = []
            for m in re.finditer(r"\blaws?\s+(\d+(?:(?:\s*,\s*|\s+and\s+)\d+)*)", text):
                laws += [k for k in nums(m.group(1)) if k in LIVE]
            is_fault = f["kind"] == "fault" or f.get("mark", "").startswith("fault")
            G.node(f"w1:find-{kid}", ["Evidence", "Finding"], f"{kid} · {text[:150]}", "lean", True, f["at"],
                   creator=WHO_SESSIONS,
                   finding_kind="a fault of the core found after the freeze" if is_fault else "a point the law leaves open",
                   on=CORE3, reach=f.get("reach"), shown_by=f.get("shown_by"), mark=f.get("mark"),
                   content=f"**{kid}**, a row of the ledger (`R3/ledger.md`, \"Run 4's rows\").\n\n{text}"
                           + (f"\n\nShown by: {f['shown_by']}. One person and her agents reach it: {f['reach']}." if f.get("shown_by") else ""))
            for k in dict.fromkeys(laws):
                if is_fault:
                    G.tie(f"w1:find-{kid}", "opposes", L(k), True, f["at"], sense="the frozen core does not hold it here",
                          on=CORE3, why=f"The ledger's row {kid} names law {k}: {text[:200]}")
    return found


def break_nodes(stm, breaks, neon_rel):
    for n, b in sorted(breaks.items()):
        if b["statement"] not in stm:
            notes.append(f"break {n}: statement {b['statement']} not found")
            continue
        now = stm[b["statement"]]["status"]
        G.node(f"w1:find-break-{n}", ["Evidence", "Finding"],
               f"break {n} · the statement {b['statement']} is weak", "lean", True, ref(neon_rel, b["line"]),
               creator=WHO_SESSIONS, finding_kind="a statement found weak", on="the statements as neon read them (e00ad786), before the last mends",
               content=f"**Break {n}** of neon's check, run 4, stage 4 (`{neon_rel}:{b['line']}`), checked in Lean.\n\n"
                       f"`{b['statement']}` ({b['laws']}): {b['text']}\n\n"
                       f"A weak statement is one that a wrong machine also passes. The 20 were mended after the round; "
                       f"LawsCheck now lists this statement as **{now}**.")
        G.tie(f"w1:find-break-{n}", "opposes", f"w1:st-{b['statement']}", True, ref(neon_rel, b["line"]),
              sense="found it weak", on="the statement as it stood before its last mend",
              why=f"{b['text'][:400]}")


def request_nodes(stm, words):
    s = src(expand("R4/next-edition.md"))
    k = 0
    for n, l in enumerate(s.lines, 1):
        if not l.startswith("- "):
            continue
        k += 1
        fields = [f.strip() for f in l[2:].split(" · ")]
        who = fields[0]
        laws_field = fields[2] if len(fields) > 2 else ""
        laws = [x for x in dict.fromkeys(nums(re.sub(r"\(.*?\)", "", laws_field))) if x in LIVE]
        cause = fields[3] if len(fields) > 3 else ""
        rm = re.search(r"one person and her agents reach it: (.*)$", l)
        dm = re.search(r"in the readers' diff: (.*?) · one person", l)
        desc = " · ".join(fields[4:-2]) if len(fields) > 6 else (fields[4] if len(fields) > 4 else l[2:])
        closed = who.startswith("mend after the read") or "nothing of them is left for edition 4" in l
        names = [nm for nm in stm if re.search(rf"(?<![A-Za-z0-9_]){nm}(?:_false)?(?![A-Za-z0-9_])", l)]
        for nm in names:
            if stm[nm]["status"] == "proved false":
                stm[nm].setdefault("false_on", [])
                stm[nm]["false_on"] += [x for x in laws if x not in stm[nm]["false_on"]]
        reach = rm.group(1).strip() if rm else None
        G.node(f"w1:req-e4-{k:02d}", ["Request", "CoreRequest"],
               f"edition 4, line {k} · {desc[:140]}", "lean", True, ref(s.rel, n), creator=WHO_SESSIONS,
               asked_by=who, stage=fields[1] if len(fields) > 1 else None, cause=cause, reach=reach,
               reach_short=("not checked" if (reach or "").startswith("not checked") else
                            (reach or "").split(" ")[0].strip("(").lower()) if reach else None,
               in_readers_diff=dm.group(1).strip() if dm else None,
               state="closed before the freeze" if closed else "open for the core's next edition",
               content=f"**Line {k} of what the frozen core still needs** (`{s.rel}:{n}`).\n\n{l[2:]}")
        for x in laws:
            G.tie(f"w1:req-e4-{k:02d}", "request_target", L(x), True, ref(s.rel, n), sense="names this law",
                  why=f"The line's third field names law {x}.")
        for nm in names:
            G.tie(f"w1:req-e4-{k:02d}", "request_target", f"w1:st-{nm}", True, ref(s.rel, n),
                  sense="names this statement", why=f"The line names `{nm}`.")
        G.tie(f"w1:req-e4-{k:02d}", "request_for", "w1:study-core-edition-4", True, ref(s.rel, 1, 3),
              sense="is on the list for it", why="The file is the list of what the frozen core still needs (edition 4).")
    return k + third_sitting_requests(words)


def third_sitting_requests(words):
    """What the third sitting's answers ask of the core's next edition: the lines of
    sitting-3-answers.md under "For the core's fourth edition". A line names the answer or the
    line it comes from, and the laws are the ones the table of LAWS.md gives that answer."""
    s = src(expand("R5/sitting-3-answers.md"))
    start = next((n for n, l in enumerate(s.lines, 1) if l.strip() == "## For the core's fourth edition"), None)
    if start is None or not any(k[0] == "3rd" for k in words):
        return 0
    extra = {}
    for block in read_judgment("open.txt"):
        for e in allof(block, "edition-4"):
            extra[" ".join(e["main"].split())] = (nums(sub(e, "laws", "")), sub(e, "why"))
    used, made = set(), 0
    n = start + 1
    while n <= len(s.lines) and not s.lines[n - 1].startswith("## "):
        l = s.lines[n - 1]
        if not l.startswith("- "):
            n += 1
            continue
        k, text = n, l[2:].strip()
        while k < len(s.lines) and s.lines[k].startswith("  "):
            text += " " + s.lines[k].strip()
            k += 1
        named = [("3rd", x) for x in re.findall(r"\banswer ([A-C]\d?)\b", text)] + \
                [("3rd line", x) for x in re.findall(r"\bline (\d+)\b", text)]
        laws, via = [], []
        for key in named:
            if key in words:
                w = G.nodes[words[key]]
                via.append((w["title"].split(" · ")[0], [x for x in (w.get("laws_named") or []) if x in LIVE]))
                laws += via[-1][1]
        drawn, why = [], None
        for key, (ls, y) in extra.items():
            if key in text:
                used.add(key)
                drawn, why = [x for x in ls if x in LIVE and x not in laws], y
        if not laws and not drawn:
            notes.append(f"{s.rel}:{n}: a line for the core's fourth edition that names no answer and no law, given no node: {text[:70]}")
            n = k + 1
            continue
        made += 1
        rid = f"w1:req-e4-s3-{made:02d}"
        head = re.match(r"^\*\*(.+?)\*\*", text)
        G.node(rid, ["Request", "CoreRequest"], f"edition 4, from the third sitting · {(head.group(1) if head else text)[:140].rstrip(':')}",
               "lean", True, ref(s.rel, n, k), creator=WHO_SESSIONS, asked_by="the third sitting's answers (sitting-3-answers.md)",
               reach="not checked (a line of the third sitting: no history is given)", reach_short="not checked",
               state="open for the core's next edition",
               content=f"**A line for the core's fourth edition, from the third sitting** (`{s.rel}:{n}`).\n\n{text}")
        for name, ls in via:
            for x in ls:
                G.tie(rid, "request_target", L(x), True, ref(s.rel, n, k), sense="names the answer that changed this law",
                      why=f"The line names {name}, and the table of LAWS.md gives law {x} beside {name}.")
        for x in drawn:
            G.tie(rid, "request_target", L(x), False, ref(s.rel, n, k), sense="is a line for this law",
                  why=f"Drawn: {why or 'this session read the line as a point of this law'}.")
        G.tie(rid, "request_for", "w1:study-core-edition-4", True, ref(s.rel, start), sense="is on the list for it",
              why="The section lists what the third sitting's answers ask of the core's fourth edition.")
        n = k + 1
    for key in extra:
        if key not in used:
            problems.append(f"open.txt: no line for the core's fourth edition holds: {key!r}")
    return made


def guards_by_law():
    s = src(expand("R4/red-report.md"))
    out = {}
    for n, l in enumerate(s.lines, 1):
        m = re.match(r"^\| ([^|]+) \| ([^|]+) \| (\w+) : (\d+) \| ([^|]+) \| ([^|]*) \|$", l)
        if m and m.group(1).strip() not in ("ledger id",):
            laws = [k for k in nums(re.sub(r"\(.*?\)", "", m.group(2))) if k in LIVE]
            for k in laws:
                out.setdefault(k, []).append({"guard": m.group(3), "ledger": m.group(1).strip(),
                                              "on_edition_2": m.group(5).strip(), "at": ref(s.rel, n)})
    return out


# ---------------------------------------------------------------- questions

def question_nodes(words):
    # the sections, and the three files that are not sections
    for block in read_judgment("sections.txt"):
        letter = first(block, "section")["main"]
        name = first(block, "name")["main"]
        q = first(block, "question")["main"]
        at = [pointer(e["main"], e["where"], quote=False) for e in allof(block, "at")]
        if letter in SECTIONS:
            at = [ref(LAWS_REL, SECTIONS[letter]["line"])] + at
            if SECTIONS[letter]["name"] != name:
                notes.append(f"sections.txt: section {letter} is named '{SECTIONS[letter]['name']}' on the page, '{name}' here")
        G.node(f"w1:q-section-{letter}", ["Question", "SectionQuestion"], f"{letter} · {name}: {q}", "law", False, at,
               creator=WHO_PART1, section=letter, name=name, question=q, question_kind="section",
               content=f"**{letter}. {name}.** {q}\n\nThe heading is `LAWS.md`'s (or the Lean file's). "
                       f"The question is this session's wording, drawn from the laws under it.")
    # the questions of PASS-3
    p = src(ALIAS["PASS3"])
    cur, ps = None, {}
    for n, l in enumerate(p.lines, 1):
        m = re.match(r"^\*\*(P\d+)\. (.+?)\*\*(.*)$", l)
        if m:
            cur = {"id": m.group(1), "title": m.group(2), "rest": m.group(3), "line": n, "body": []}
            ps[m.group(1)] = cur
        elif l.startswith("#") or re.match(r"^- \*\*L\d+", l):
            cur = None
        elif cur is not None:
            cur["body"].append(l)
    answered = {}
    for (kind, val), wid in words.items():
        if kind == "answer" and G.nodes[wid].get("answers"):
            answered[G.nodes[wid]["answers"]] = wid
    led = src(expand("R3/ledger.md"))
    later = {}
    for n, l in enumerate(led.lines, 1):
        m = re.match(r"^\| (K\d+) \| (.*?) \| ([^|]*) \| (.*) \| (his|fault|theirs|later|same as K\d+) \| (.*) \|$", l)
        if m:
            pm = re.search(r";\s*(P\d+)\b", m.group(3))
            qm = re.match(r"^Q(\d+)", m.group(6).strip())
            if pm and qm and pm.group(1) not in later:
                later[pm.group(1)] = (qm.group(1), m.group(1), n)
    for pid, q in sorted(ps.items(), key=lambda x: int(x[0][1:])):
        body = q["body"]
        while body and not body[-1].strip():
            body.pop()
        whole = "\n".join(body).strip()
        sm = re.search(r"\*Status: (.*?)\*", " ".join(whole.split()))
        asked = [k for k in nums(re.sub(r"`[^`]*`", "", q["rest"])) if k in LIVE]
        state = "answered" if pid in answered else ("stated to him, not stopped" if sm and "stated" in sm.group(1).lower()
                                                   else "folded" if sm else "put after the third pass")
        G.node(f"w1:q-{pid}", ["Question", "AskedQuestion"], f"{pid} · {q['title']}", "why", True,
               ref(p.rel, q["line"], q["line"] + len(body)), creator=WHO_SESSIONS, question_kind="asked",
               state=state, status_line=sm.group(1) if sm else None, laws_asked=asked or None,
               answered_by=answered.get(pid),
               content=f"**{pid}. {q['title']}**{q['rest']} · `{p.rel}:{q['line']}`\n\n{whole}\n\nEvery line is a session's.")
        tied = set()
        if pid in answered:
            w = G.nodes[answered[pid]]
            for k in w.get("laws_named") or []:
                if k in LIVE:
                    G.tie(L(k), "addresses", f"w1:q-{pid}", True, w["at"][0], sense="answers it",
                          why=f"{w['title'].split(' · ')[0]} answers {pid}, and the table names law {k} beside it.")
                    tied.add(k)
        if sm:
            for k in nums(" ".join(re.findall(r"laws? [\d, and]+", sm.group(1)))):
                if k in LIVE and k not in tied:
                    G.tie(L(k), "addresses", f"w1:q-{pid}", True, ref(p.rel, q["line"], q["line"] + 3),
                          sense="answers it", why=f"The status line of {pid} names law {k}: {sm.group(1)}")
                    tied.add(k)
        if pid in later and ("Q", later[pid][0]) in words:
            qn, krow, kline = later[pid]
            w = G.nodes[words[("Q", qn)]]
            G.nodes[f"w1:q-{pid}"]["taken_up_again"] = f"at the second sitting, as Q{qn} (ledger row {krow})"
            G.nodes[f"w1:q-{pid}"]["answered_by_later"] = words[("Q", qn)]
            if state == "put after the third pass":
                G.nodes[f"w1:q-{pid}"]["state"] = "answered at the second sitting"
            for k in w.get("laws_named") or []:
                if k in LIVE and (k in asked or k in tied or not tied):
                    G.tie(L(k), "addresses", f"w1:q-{pid}", True, ref(led.rel, kline), sense="answers it",
                          why=f"The ledger's row {krow} puts {pid} to the second sitting as Q{qn}, and the table of Q{qn} names law {k}.")
                    tied.add(k)
        if not tied:
            for k in asked:
                G.tie(L(k), "addresses", f"w1:q-{pid}", True, ref(p.rel, q["line"]), sense="the question was put about it",
                      why=f"The heading of {pid} names law {k}.")
    # section L: what the page lists as not decided
    opens = {}
    judged, skipped = {}, {}
    for block in read_judgment("open.txt"):
        for e in allof(block, "open"):
            judged[" ".join(e["main"].split())] = (nums(sub(e, "laws", "")), e["where"], sub(e, "why"))
        for e in allof(block, "skip"):
            skipped[" ".join(e["main"].split())] = sub(e, "why")
    used = set()
    head = None
    a, b = SECTIONS["L"]["line"], None
    for n in range(a, len(LAWS.lines) + 1):
        if n > a and LAWS.lines[n - 1].startswith("## "):
            b = n
            break
    n = a
    while n < b:
        l = LAWS.lines[n - 1]
        m = re.match(r"^- \*\*(.+?)\*\*(.*)$", l)
        if m:
            head = m.group(1).rstrip(":").strip()
        item = None
        if re.match(r"^  - ", l):
            item = l[4:].strip()
            k = n
            while k < b and LAWS.lines[k].startswith("    ") and not LAWS.lines[k].strip().startswith("- "):
                item += " " + LAWS.lines[k].strip()
                k += 1
        later = bool(head) and head.startswith("Later")
        skip = next((key for key in skipped if item and key in " ".join(item.split())), None)
        if skip:
            used.add(skip)
            notes.append(f"section L's line \"{skip}\" is given no node: {skipped[skip]}")
        elif item and head and ("not decided" in head or "Path-2 calls" in head or later):
            slug = re.sub(r"[^a-z0-9]+", "-", " ".join(item.lower().split()[:7])).strip("-")
            laws = []
            for mm in re.finditer(r"\b[Ll]aws?\s+(\d+(?:(?:\s*,\s*|\s+and\s+)\d+)*)", item):
                laws += [x for x in nums(mm.group(1)) if x in LIVE]
            via = None
            stated = True
            if not laws:
                for mm in re.finditer(r"\((answer|Q|call)\s?(\d+)\)", item):
                    kind = {"answer": "answer", "Q": "Q", "call": "call"}[mm.group(1)]
                    w = words.get((kind, mm.group(2)))
                    if w:
                        laws += [x for x in (G.nodes[w].get("laws_named") or []) if x in LIVE]
                        via = G.nodes[w]["title"].split(" · ")[0]
            why_j = None
            for key, (ls, where, why) in judged.items():
                if key in " ".join(item.split()):
                    used.add(key)
                    if not laws:
                        laws, stated, why_j = [x for x in ls if x in LIVE], False, why
            qid = f"w1:q-open-{slug}"
            opens[qid] = laws
            G.node(qid, ["Question", "OpenQuestion"], f"{'later' if later else 'open'} · {item[:160]}", "why", True,
                   ref(LAWS_REL, n, k), creator=WHO_SESSIONS, question_kind="open",
                   state="put off: due before a second person" if later else "not decided", listed_under=head,
                   whose=("put off at the third sitting, with what it waits on" if later else
                          "Sid's to decide" if "not decided" in head else "inside an answered call"),
                   content=f"Section L of `LAWS.md`, under \"{head}\" (`{LAWS_REL}:{n}`):\n\n> {item}")
            for x in dict.fromkeys(laws):
                G.tie(L(x), "addresses", qid, stated, ref(LAWS_REL, n, k),
                      sense="leaves it for later" if later else "leaves it open",
                      why=(f"Section L's line names law {x}." if stated and not via else
                           f"Section L's line names {via}, whose laws include law {x}." if via else
                           f"Drawn: {why_j or 'the line names no law; this session read it as a point of law ' + str(x)}."))
            if not laws:
                notes.append(f"open question with no law: {item[:80]}")
        n += 1
    for key in list(judged) + list(skipped):
        if key not in used:
            problems.append(f"open.txt: no line of section L holds: {key!r}")
    # the eleven questions of the third sitting: each was put, and an answer or a line took it up
    s3 = src(expand("R5/START-sitting-3.md"))
    taken_by = {}
    for (kind, val), wid in sorted(words.items()):
        for qn in G.nodes[wid].get("answers_questions") or []:
            taken_by.setdefault(qn, []).append(wid)
    laws_for = {}
    for block in read_judgment("open.txt"):
        for e in allof(block, "sitting-3"):
            laws_for[e["main"]] = (nums(sub(e, "laws", "")), sub(e, "why"))
    for n, l in enumerate(s3.lines, 1):
        m = re.match(r"^\| (\d+) \| ([^|]+) \| ([^|]+) \| ([^|]+) \| ([^|]+) \|$", l)
        if not m:
            continue
        qn = int(m.group(1))
        qid = f"w1:q-sitting3-{qn:02d}"
        wids = taken_by.get(qn, [])
        kinds = {G.nodes[w].get("put_as") for w in wids}
        if not wids:
            state = "waiting for a sitting"
            notes.append(f"question {qn} of the third sitting: no row of sitting-3-answers.md takes it up")
        elif kinds == {"his"}:
            state = "answered at the third sitting"
        elif "his" in kinds:
            state = "answered at the third sitting, in part by a line put to him with no choice to make"
        else:
            state = "put to him at the third sitting as a line with no choice to make; he let it stand"
        names = ", ".join(G.nodes[w]["title"].split(" · ")[0] for w in wids)
        G.node(qid, ["Question", "AskedQuestion"], f"sitting 3, question {qn} · {m.group(2).strip()}", "why", True,
               [ref(s3.rel, n)] + [r for w in wids for r in G.nodes[w]["at"][1:2]], creator=WHO_SESSIONS,
               question_kind="asked", state=state, where=m.group(3).strip(), opens=m.group(4).strip(),
               after_act_1=m.group(5).strip(), answered_by=wids[0] if wids else None, answered_by_all=wids or None,
               content=f"**Question {qn} of the eleven for the third sitting** (`{s3.rel}:{n}`), 16 December.\n\n"
                       f"{m.group(2).strip()}\n\nWhere: {m.group(3).strip()}\n\nOpens: {m.group(4).strip()}\n\n"
                       f"After act 1: {m.group(5).strip()}\n\n"
                       + (f"Taken up by: {names} ({state})." if wids else "Not taken up yet."))
        tied = set()
        for w in wids:
            wn = G.nodes[w]
            name = wn["title"].split(" · ")[0]
            for k in wn.get("laws_named") or []:
                if k in LIVE and k not in tied:
                    G.tie(L(k), "addresses", qid, True, wn["at"][0], sense="answers it",
                          why=f"{name} takes up question {qn} of the third sitting, and the table names law {k} beside it.")
                    tied.add(k)
            for k in wn.get("laws_already") or []:
                if k in LIVE and k not in tied:
                    G.tie(L(k), "addresses", qid, True, wn["at"][0], sense="already answers it",
                          why=f"{name} takes up question {qn} of the third sitting, and the table says: \"{wn['laws_cell_text']}\".")
                    tied.add(k)
        ls, why = laws_for.get(m.group(1), ([], None))
        stated_laws = [x for x in nums(" ".join(re.findall(r"laws? [\d, and]+", l))) if x in LIVE]
        for x in dict.fromkeys(stated_laws + [y for y in ls if y in LIVE]):
            if x in tied:
                continue
            G.tie(L(x), "addresses", qid, x in stated_laws, ref(s3.rel, n), sense="the question was put about it",
                  why=(f"The row names law {x}." if x in stated_laws else f"Drawn: {why or 'this session read the question as a point of this law'}."))
            tied.add(x)
        if not tied:
            notes.append(f"question {qn} of the third sitting has no law: {m.group(2).strip()[:70]}")
    return opens


# ---------------------------------------------------------------- builds, studies, judged findings, ties, scenarios

def build_nodes():
    builds = {}
    for block in read_judgment("builds.txt"):
        b = first(block, "build")
        if b:
            bid = b["main"]
            at = ats(b)
            state = first(block, "state")
            laws_impl = []
            for e in allof(block, "laws"):
                r = ats(e)
                for k in nums(e["main"]):
                    if k in LIVE:
                        laws_impl.append((k, r, sub(e, "for"), sub(e, "drawn") is not None))
            builds[bid] = {"laws": [k for k, *_ in laws_impl], "state": state["main"], "built": sub(state, "built", "no"),
                           "merged": sub(state, "merged", "no"), "harness": None}
            G.node(f"w1:build-{bid}", ["Entity", "Build"], f"build {bid} · {first(block, 'title')['main']}", "code", True,
                   at + ats(state), creator=WHO_SESSIONS, build=bid, branch=sub(b, "branch"),
                   head=sub(b, "head"), state=state["main"], built=sub(state, "built", "no"),
                   merged=sub(state, "merged", "no"),
                   content=f"**Build {bid}**, branch `{sub(b, 'branch')}`"
                           + (f", at `{sub(b, 'head')}`" if sub(b, "head") else "") + f".\n\n{first(block, 'title')['main']}\n\n"
                           f"State: {state['main']}\n\nNo branch of the Path-2 builds is merged, and no act is kept for good yet (`NOW.md`).")
            for k, r, what, drawn in laws_impl:
                G.tie(f"w1:build-{bid}", "implements", L(k), not drawn, r,
                      sense="its brief names this law" if not drawn else "its goal says what this law asks",
                      why=(f"Brief {bid} names law {k}" + (f" for {what}" if what else "") + "."))
        srow = first(block, "sentence")
        if srow:
            num = srow["main"]
            bl = [x.strip() for x in sub(srow, "builds", "").split(",") if x.strip()]
            joins = [x.strip() for x in sub(srow, "joins", "").split(",") if x.strip()]
            G.node(f"w1:find-sentence-{num}", ["Evidence", "Finding"],
                   f"harness, sentence {num} · {sub(srow, 'says')}: {sub(srow, 'result')}", "code", True, ats(srow),
                   creator=WHO_SESSIONS, finding_kind="a sentence of the conformance harness",
                   on="the builds on their branches against the Lean machine", result=sub(srow, "result"),
                   joins=joins or None,
                   passed=sub(srow, "result", "").lower().startswith("passed"),
                   content=f"**Sentence {num} of the conformance harness** (`proofs/compare/run conform 20261215`, branch `path2/conformance`).\n\n"
                           f"{sub(srow, 'says')}: **{sub(srow, 'result')}**\n\n"
                           "The harness holds each build against the Lean machine, question by question. "
                           "The builds are held under `Table.v3`; the statements are said of `Table.v5` (`R4/gate-2.md`).")
            for x in bl:
                G.tie(f"w1:find-sentence-{num}", "observationBase", f"w1:build-{x}", True, ats(srow),
                      sense="was observed on this build", why=f"Sentence {num} runs build {x}.")
                if x in builds and sub(srow, "of") == x:
                    builds[x]["harness"] = sub(srow, "result")
    return builds


def study_nodes():
    table = {}
    for block in read_judgment("studies.txt"):
        e = first(block, "study") or first(block, "protocol") or first(block, "entity")
        kind = e["key"]
        nid = {"study": "w1:study-", "protocol": "w1:proto-", "entity": "w1:"}[kind] + e["main"]
        types = {"study": ["Study"], "protocol": ["Protocol"], "entity": ["Entity", sub(e, "kind", "Artifact")]}[kind]
        G.node(nid, types, first(block, "title")["main"], "method", True,
               [pointer(x["main"], x["where"]) for x in allof(block, "at")], creator=WHO_SESSIONS,
               state=first(block, "state")["main"] if first(block, "state") else None,
               content=first(block, "content")["main"] if first(block, "content") else "")
        for f in allof(block, "follows"):
            G.tie(nid, "follows", f"w1:proto-{f['main']}", sub(f, "drawn") is None, ats(f) or G.nodes[nid]["at"],
                  sense="was held by this method", why=sub(f, "why") or "The source names the method at the place given.")
        for u in allof(block, "used"):
            G.tie(nid, "used", f"w1:{u['main']}", True, ats(u) or G.nodes[nid]["at"], sense="was run on",
                  why=sub(u, "why") or "The source says what it was run on at the place given.")
        for g in allof(block, "grounds"):
            table[g["main"]] = nid
    return table


def judged_findings():
    out = {}
    for block in read_judgment("findings.txt"):
        e = first(block, "finding")
        fid = e["main"]
        at = [pointer(x["main"], x["where"], cap=1500) for x in allof(block, "at")]
        on = {"core-edition-3": CORE3, "build-A-reviewed": BUILD_A_REVIEWED}.get(first(block, "on")["main"],
                                                                                 first(block, "on")["main"])
        out[fid] = {"on": on, "kind": first(block, "kind")["main"]}
        G.node(f"w1:find-{fid}", ["Evidence", "Finding"], first(block, "title")["main"],
               first(block, "layer")["main"] if first(block, "layer") else "product", True, at,
               creator=WHO_SESSIONS, finding_kind=first(block, "kind")["main"], on=on,
               title_stated=False,
               content="\n\n".join(f"`{r['file']}:{r['line']}`\n\n> " + (r.get("quote") or "").replace("\n", "\n> ") for r in at)
                       + "\n\nThe title is this session's; the text is the source's.")
    return out


def judged_ties(stm, wants):
    def node_of(word):
        m = re.match(r"^law (\d+)$", word)
        if m:
            if int(m.group(1)) not in LIVE:
                problems.append(f"ties.txt: no law {m.group(1)}")
            return L(int(m.group(1)))
        m = re.match(r"^want ([SF]\d+)$", word)
        if m:
            if m.group(1) not in wants:
                problems.append(f"ties.txt: no statement {m.group(1)}")
            return f"w1:want-{m.group(1)}"
        m = re.match(r"^statement (\w+)$", word)
        if m:
            if m.group(1) not in stm:
                problems.append(f"ties.txt: no Lean statement {m.group(1)}")
            return f"w1:st-{m.group(1)}"
        problems.append(f"ties.txt: cannot read {word!r}")
        return word

    for block in read_judgment("ties.txt"):
        e = first(block, "tie")
        m = re.match(r"^(.+?) (supports|opposes|states) (.+)$", e["main"])
        if not m:
            problems.append(f"{e['where']}: cannot read tie {e['main']!r}")
            continue
        a, pred, b = node_of(m.group(1).strip()), m.group(2), node_of(m.group(3).strip())
        at = ats(e)
        if not at:
            problems.append(f"{e['where']}: a drawn tie needs a place")
        said = sub(e, "stated") == "yes"
        G.tie(a, pred, b, said, at, sense=sub(e, "sense"), why=sub(e, "why"), drawn_by=None if said else WHO_PART1)


SHOWN_SENSE = {
    "history on the store as built": "shown to happen",
    "a statement proved false": "shown to happen",
    "a fault of the core found after the freeze": "shown to happen",
}


def scenario_nodes(wants, xs, judged, ledger):
    scen = {}
    for block in read_judgment("scenarios.txt"):
        e = first(block, "scenario")
        sid = f"w1:sc-{e['main']}"
        wanted = first(block, "wanted")
        at = ats(wanted)
        ties = []
        for key, pred, default_sense in (("stops", "opposes", "stops it"), ("allows", "supports", "makes it possible")):
            for x in allof(block, key):
                n = int(re.match(r"^law (\d+)$", x["main"]).group(1))
                if n not in LIVE:
                    problems.append(f"{x['where']}: no law {n}")
                    continue
                r = ats(x) or [ref(LAWS_REL, LIVE[n]["line"], LIVE[n]["to"])]
                ties.append((L(n), pred, sub(x, "sense", default_sense), sub(x, "why"), r))
        shown, refuted = [], []
        for key, pred in (("shown", "supports"), ("refuted", "opposes")):
            for x in allof(block, key):
                for fid in [p.strip() for p in x["main"].split(",") if p.strip()]:
                    nid = f"w1:find-{fid}"
                    if nid not in G.nodes:
                        problems.append(f"{x['where']}: no finding {fid}")
                        continue
                    f = G.nodes[nid]
                    kind = f["finding_kind"]
                    sense = SHOWN_SENSE.get(kind, {"a trace worked by hand": "traced by hand",
                                                   "a red guard": "happened on edition 2; the guard is green on edition 3",
                                                   "a planned attack": "on the red team's list, not run",
                                                   "a line of the laws": "listed by the laws as open",
                                                   "a row of the ledger": "raised in the ledger",
                                                   "a review finding": "found on main by a review",
                                                   "a review of a build": "found on the build by its review",
                                                   "a seam of the machine": "named by the machine page"}.get(kind, "bears on it"))
                    if pred == "opposes":
                        sense = ("shown not to happen" if f["on"] in AS_BUILT else
                                 "not so on the frozen core" if f["on"] == CORE3 else "bears against it")
                    (shown if pred == "supports" else refuted).append({"finding": nid, "on": f["on"], "sense": sense})
                    G.tie(nid, pred, sid, False, f["at"], sense=sense, on=f["on"],
                          why=sub(x, "why") or f"This session's reading of the finding: {f['title']}",
                          drawn_by=WHO_PART1)
        for x in allof(block, "want"):
            w = x["main"]
            if w not in wants:
                problems.append(f"{x['where']}: no statement {w}")
                continue
            says = sub(x, "says", "must not happen")
            G.tie(f"w1:want-{w}", "opposes" if says == "must not happen" else "supports", sid, False,
                  [ref(ALIAS["STATEMENTS"], wants[w]["line"], wants[w]["to"])], sense=says,
                  why=sub(x, "why") or f"{w}: {wants[w]['text']}", drawn_by=WHO_PART1)
        proposed = not shown and not refuted
        G.node(sid, ["Claim", "Scenario"], first(block, "title")["main"], "product", False, at,
               creator=WHO_PART1, actor=first(block, "actor")["main"], wanted=wanted["main"],
               wanted_by=sub(wanted, "by"), proposed=proposed, note=first(block, "note")["main"] if first(block, "note") else None,
               shown=shown or None, refuted=refuted or None)
        for a, pred, sense, why, r in ties:
            G.tie(a, pred, sid, False, r, sense=sense, why=why, drawn_by=WHO_PART1)
        scen[sid] = block
    return scen


# ---------------------------------------------------------------- what is worked out from the ties

def derive(stm, builds, guards, scen, opens):
    by_law = {n: {"lead": [], "also": []} for n in LIVE}
    for name, s in stm.items():
        if s.get("false_on"):
            G.nodes[f"w1:st-{name}"]["check"]["false_on_laws"] = sorted(s["false_on"])
            G.nodes[f"w1:st-{name}"]["check"]["false_on_laws_said_by"] = "the lines of R4/next-edition.md that name it"
        for k in s["lead"]:
            by_law[k]["lead"].append(name)
        for k in s["body"]:
            by_law[k]["also"].append(name)
    impl = {n: [] for n in LIVE}
    for bid, b in builds.items():
        for k in b["laws"]:
            if bid not in impl[k]:
                impl[k].append(bid)
    incoming = {}
    for (a, pred, b), t in G.ties.items():
        incoming.setdefault(b, []).append(t)
    rank = {"not stated": 0, "a statement of it is proved false": 1, "stated, not all proved": 2,
            "proved, under a wider statement that is false on another law's point": 3, "stated and proved": 4}
    pass_name = laws_pass()
    not_built = not_built_line()
    older, st_commit, page_commit = statements_older_than_the_page()
    for n in sorted(LIVE):
        node = G.nodes[L(n)]
        lead = by_law[n]["lead"]
        c = {"proved": 0, "proved false": 0, "stuck": 0}
        false_here, false_elsewhere = [], []
        for nm in lead:
            c[stm[nm]["status"]] += 1
            if stm[nm]["status"] == "proved false":
                on = stm[nm].get("false_on")
                (false_here if (not on or n in on) else false_elsewhere).append(nm)
        weak = sorted(nm for nm in lead if stm[nm]["breaker"] == "weak")
        also_bad = sorted(nm for nm in by_law[n]["also"] if stm[nm]["status"] != "proved")
        level = ("not stated" if not lead else "a statement of it is proved false" if false_here else
                 "stated, not all proved" if c["stuck"] else
                 "proved, under a wider statement that is false on another law's point" if false_elsewhere else
                 "stated and proved")
        core_faults = sorted(t["source"] for t in incoming.get(L(n), [])
                             if t["pred"] == "opposes" and G.nodes[t["source"]].get("finding_kind", "").startswith("a fault of the core"))
        reqs = sorted(t["source"] for t in incoming.get(L(n), []) if t["pred"] == "request_target"
                      and G.nodes[t["source"]]["state"].startswith("open"))
        node["lean"] = {"of": CORE3, "level": level, "rank": rank[level], "opens_with_it": len(lead),
                        "proved": c["proved"], "proved_false": c["proved false"], "stuck": c["stuck"],
                        "false_on_this_law": sorted(false_here) or None,
                        "false_on_another_laws_point": sorted(false_elsewhere) or None,
                        "found_weak_last_round": weak or None, "also_named_by": len(by_law[n]["also"]),
                        "also_named_by_not_proved": also_bad or None, "faults_of_the_core": core_faults or None,
                        "lines_for_next_edition": reqs or None, "guards": guards.get(n)}
        if node.get("changed_in_the_last_pass") and older:
            node["lean"]["law_changed_after_its_statements"] = {
                "says": f"The {pass_name} pass changed this law after its Lean statements were last changed: "
                        f"they, and the frozen core, are of the law as it stood before.",
                "statements_last_changed_at": st_commit[:8], "page_last_changed_at": page_commit[:8],
                "the_pages_line_on_what_is_not_built": not_built}
        bs = []
        for bid in impl[n]:
            b = builds[bid]
            bs.append({"build": bid, "built": b["built"], "merged": b["merged"], "harness": b["harness"], "state": b["state"]})
        if not bs:
            clevel = "no build's brief names it"
        elif any(b["built"] == "yes" for b in bs):
            clevel = "built on a branch, not merged"
        else:
            clevel = "designed, not built"
        node["code"] = {"level": clevel, "builds": bs or None, "kept": "no act is kept for good yet (NOW.md)"}
        qs = sorted(t["destination"] for (a, p, b2), t in G.ties.items()
                    if a == L(n) and p == "addresses" and G.nodes[b2].get("question_kind") == "open")
        node["open_questions"] = qs or None
        node["status_line"] = (f"Lean: {level}" + (f" ({c['proved']} proved, {c['proved false']} false, {c['stuck']} stuck)" if lead else "")
                               + f" · code: {clevel} · behind it: {node['backing']['strongest']}"
                               + (f" · open: {len(qs)}" if qs else "")
                               + (f" · changed in the {pass_name} pass, after its statements"
                                  if node["lean"].get("law_changed_after_its_statements") else ""))
    # scenarios
    for sid in scen:
        node = G.nodes[sid]
        stops = sorted({t["source"] for t in incoming.get(sid, []) if t["pred"] == "opposes" and t["source"].startswith("w1:law-")},
                       key=lambda x: int(x.split("-")[-1]))
        allows = sorted({t["source"] for t in incoming.get(sid, []) if t["pred"] == "supports" and t["source"].startswith("w1:law-")},
                        key=lambda x: int(x.split("-")[-1]))
        gov = stops if node["wanted"] == "no" else allows if node["wanted"] == "yes" else stops + allows
        weakest = None
        if gov:
            weakest = min(gov, key=lambda x: G.nodes[x]["lean"]["rank"])
        on_main = any(s["on"] in AS_BUILT for s in node.get("shown") or [])
        not_on_main = any(s["on"] in AS_BUILT for s in node.get("refuted") or [])
        on_core = any(s["on"] == CORE3 for s in node.get("shown") or [])
        not_on_core = any(s["on"] == CORE3 for s in node.get("refuted") or [])
        on_build = any(s["on"] == BUILD_A_REVIEWED for s in node.get("shown") or [])
        by_law_word = ("no law bears on it" if not stops and not allows else
                       "the laws stop it" if stops and not allows else
                       "the laws make it possible" if allows and not stops else
                       "laws pull both ways")
        node["standing"] = {
            "by_law": by_law_word, "stopped_by": stops or None, "made_possible_by": allows or None,
            "shown_on_the_store_as_built": on_main, "shown_not_to_happen_on_the_store_as_built": not_on_main,
            "shown_on_the_frozen_core": on_core,
            "not_so_on_the_frozen_core": not_on_core,
            "shown_on_a_build_as_reviewed": on_build,
            "weakest_law": weakest,
            "weakest_law_lean": G.nodes[weakest]["lean"]["level"] if weakest else None,
            "weakest_law_code": G.nodes[weakest]["code"]["level"] if weakest else None,
        }
        w = {"no": "unwanted", "yes": "wanted", "open": "not judged"}[node["wanted"]]
        node["status_line"] = (f"{w} · {by_law_word}"
                               + (" · happens on the store as built" if on_main and node["wanted"] != "yes" else "")
                               + (" · not possible on the store as built" if not_on_main and node["wanted"] == "yes" else "")
                               + (" · shown not to happen on the store as built" if not_on_main and node["wanted"] != "yes" else "")
                               + (" · happens on the frozen core" if on_core else "")
                               + (" · not yet so on the frozen core" if not_on_core and node["wanted"] == "yes" else "")
                               + (" · happened on brief A's build as reviewed" if on_build and node["wanted"] != "yes" else "")
                               + (f" · weakest law: {weakest.split('-')[-1]} ({G.nodes[weakest]['lean']['level']})" if weakest else "")
                               + (" · proposed by this session" if node["proposed"] else ""))
        lines = [f"**{node['title']}**", f"Who does it: {node['actor']}.",
                 f"Wanted: {node['wanted']}" + (f" — {node['wanted_by']}" if node.get("wanted_by") else "") + ".",
                 f"By the laws: {by_law_word}."]
        if stops:
            lines.append("Stopped by: " + ", ".join("law " + x.split("-")[-1] for x in stops) + ".")
        if allows:
            lines.append("Made possible by: " + ", ".join("law " + x.split("-")[-1] for x in allows) + ".")
        for s in node.get("shown") or []:
            lines.append(f"{G.nodes[s['finding']]['title'].split(' · ')[0]}: {s['sense']} ({s['on']}).")
        for s in node.get("refuted") or []:
            lines.append(f"{G.nodes[s['finding']]['title'].split(' · ')[0]}: {s['sense']} ({s['on']}).")
        if node.get("note"):
            lines.append(node["note"])
        lines.append("The scenario's wording is this session's" + (", and no finding grounds it: it is proposed." if node["proposed"] else "."))
        node["content"] = "\n\n".join(lines)
    # groups: the sections a node belongs to, through its ties
    groups = {nid: set() for nid in G.nodes}
    for nid, node in G.nodes.items():
        if "Law" in node["@type"] or "SectionQuestion" in node["@type"]:
            groups[nid].add(node["section"])
        if "Statement" in node["@type"] and node["section"] in "STU":
            groups[nid].add(node["section"])
    changed = True
    passes = 0
    spread = {"supports", "opposes", "states", "addresses", "implements", "request_target", "observationBase"}
    while changed and passes < 4:
        changed = False
        passes += 1
        for (a, pred, b), t in G.ties.items():
            if pred not in spread:
                continue
            ta, tb = G.nodes[a]["@type"], G.nodes[b]["@type"]
            # a law keeps its own section; everything else takes the sections of what it is tied to
            for x, y, tx in ((a, b, ta), (b, a, tb)):
                if "Law" in tx or "SectionQuestion" in tx or G.nodes[x]["layer"] == "method":
                    continue
                ty = G.nodes[y]["@type"]
                if passes == 1 and not ("Law" in ty or "SectionQuestion" in ty):
                    continue
                if passes > 1 and ("Word" in tx or "Want" in tx or "Build" in tx) and "Law" not in ty:
                    continue
                if pred == "states" and t.get("sense", "").startswith("its comment also"):
                    continue
                new = groups[y] - groups[x]
                if new and not (passes > 1 and groups[x]):
                    groups[x] |= new
                    changed = True
    for nid, node in G.nodes.items():
        node["groups"] = sorted(groups[nid])
    # roll-ups for the top of the map
    for letter in list(SECTIONS) + ["S", "T", "U"]:
        qid = f"w1:q-section-{letter}"
        if qid not in G.nodes:
            continue
        laws = [n for n in sorted(LIVE) if LIVE[n]["section"] == letter]
        sts = [nm for nm, s in stm.items() if s["letter"] == letter]
        sc = [sid for sid in scen if letter in G.nodes[sid]["groups"]]
        roll = {
            "laws": len(laws),
            "laws_by_lean_level": {lv: [n for n in laws if G.nodes[L(n)]["lean"]["level"] == lv] for lv in rank
                                   if any(G.nodes[L(n)]["lean"]["level"] == lv for n in laws)} or None,
            "statements_in_its_file": {"all": len(sts), "proved": sum(stm[x]["status"] == "proved" for x in sts),
                                       "proved_false": sum(stm[x]["status"] == "proved false" for x in sts),
                                       "stuck": sum(stm[x]["status"] == "stuck" for x in sts),
                                       "found_weak_last_round": sum(stm[x]["breaker"] == "weak" for x in sts)},
            "scenarios": {"all": len(sc),
                          "unwanted": sum(G.nodes[x]["wanted"] == "no" for x in sc),
                          "unwanted_happening_on_the_store_as_built": sum(
                              G.nodes[x]["wanted"] == "no" and G.nodes[x]["standing"]["shown_on_the_store_as_built"] for x in sc),
                          "unwanted_happening_on_the_frozen_core": sum(
                              G.nodes[x]["wanted"] == "no" and G.nodes[x]["standing"]["shown_on_the_frozen_core"] for x in sc),
                          "wanted": sum(G.nodes[x]["wanted"] == "yes" for x in sc),
                          "not_judged": sum(G.nodes[x]["wanted"] == "open" for x in sc)},
            "open_questions": len({q for n in laws for q in (G.nodes[L(n)].get("open_questions") or [])}),
            "laws_changed_in_the_last_pass": [n for n in laws if G.nodes[L(n)].get("changed_in_the_last_pass")] or None,
        }
        G.nodes[qid]["rollup"] = roll
        s_ = roll["statements_in_its_file"]
        G.nodes[qid]["status_line"] = (f"{len(laws)} laws · {s_['all']} statements: {s_['proved']} proved, "
                                       f"{s_['proved_false']} false, {s_['stuck']} stuck · {roll['scenarios']['all']} scenarios · "
                                       f"{roll['open_questions']} open")
    return by_law, impl


# ---------------------------------------------------------------- the grown vocabulary, and writing the file

KINDS = [
    ("Law", "Claim", "One numbered law of `proofs/LAWS.md`: what the compiled code is to hold whatever any data says.",
     "MIRA's Claim is an assertion about the world; a law is an assertion about what one layer of Softland must hold, with a number, a section and tags that name what stands behind it. A view has to tell a law from the Lean sentence that states it and from a product scenario, which are Claims too."),
    ("Statement", "Claim", "One `Prop` of `proofs/Machine/Laws/*.lean`: a sentence in Lean about the frozen core.",
     "MIRA has no kind for a formal sentence that restates another claim. Its status (proved, proved false, stuck; found weak) belongs to it alone and to one edition of the core."),
    ("Want", "Claim", "One statement S or F of `proofs/pages/3-statements.md` that Sid approved on 11 December: what is wanted of Softland, in prose.",
     "It is a Claim with a weight he set (must hold, on trial, example) and his own words under it. A law's tag points to it."),
    ("Scenario", "Claim", "A thing someone can do with the store: a short history, with who does it and whether we want it.",
     "MIRA has nothing for the product side. A scenario is a claim that a thing can happen; a law stops it or makes it possible, a finding shows it."),
    ("Word", "Evidence", "A record of what Sid decided or approved: a lock, a call, an answer, a Q, an R, an answer or a line of the third sitting, an earlier ruling, a list he approved whole, lines stated to him.",
     "MIRA's Evidence is an observation from one application of a method. Here the observation is what he said at one sitting; the wording of what he chose is a session's and his own words are quoted beside it."),
    ("Finding", "Evidence", "Something a run showed: a history on the store as built, a statement proved false, a statement found weak, a fault of the core, a sentence of the harness, a trace worked by hand.",
     "Evidence, with what it was shown on (`on`) so that a finding about the store of 9 December is never read as one about the frozen core."),
    ("Build", "Entity", "One of the Path-2 builds A to H: code on a branch.",
     "MIRA takes PROV's Entity for artifacts. A build is the artifact a law is built in."),
    ("CoreEdition", "Entity", "One frozen edition of `proofs/Machine/Core.lean`.",
     "A statement's status is about one edition of the core, so the edition is a thing of its own."),
    ("StoreAsBuilt", "Entity", "The store on `main`, as RUN 1 held it on 10 December.", "What the X histories were run on."),
    ("SectionQuestion", "Question", "The question a section of the laws answers. The wording is this session's.",
     "It is the top of the map: MIRA's Question, used as the anchor of a group."),
    ("AskedQuestion", "Question", "A question that was put to Sid on a page (P1 to P18 of PASS-3; the eleven of the third sitting).", "MIRA's Question, with where it was put and how it was answered."),
    ("OpenQuestion", "Question", "A point the laws list as not decided, or as put off with a time it is due by.", "MIRA's Question, with `state`."),
    ("CoreRequest", "Request", "One line of what the frozen core still needs.", "MIRA's Request: a unit of work, with the laws it targets."),
]
RELATIONS = [
    ("states", ["Statement"], ["Law", "Want"],
     "The Lean statement says this law (or this approved statement), or part of it, of the machine.",
     "MIRA ties two claims only by supports and opposes. A sentence that restates a law in Lean does neither: it is the same claim in another language, and whether it is proved says nothing yet about whether the law is right or wanted."),
    ("implements", ["Build"], ["Law"],
     "The build's brief names this law as what its code must hold.",
     "MIRA has no tie from an artifact to a claim it is built to hold. PROV's used and generated tie an activity to an artifact, not an artifact to a law."),
]
ATTRIBUTES = [
    ("layer", "every node", "Which of the layers the node is in: why, law, lean, code, product, method. The lanes of a view, left to right."),
    ("groups", "every node", "The sections (A to J, S, T, U) the node belongs to, through its ties. A view shows one group at a time."),
    ("stated", "every node and tie", "true: the source states it. false: this session drew it."),
    ("at", "every node and tie", "Where it comes from: file, line, and for a judged pointer the lines cut from the source."),
    ("sense", "every tie", "What the relation means on this tie, in a few plain words (stands behind, forces, pulls against, stops it, proves it false, ...)."),
    ("on", "ties from findings, and findings", "What the finding was shown on: the store as built, the frozen core, an earlier edition, by hand."),
    ("status_line", "laws, statements, scenarios, section questions", "One line of status for a card."),
    ("backing", "laws and words", "How firmly his word stands behind it: his decision, a statement he approved, his earlier ruling, stated to him on its own and let stand in words, approved in a list, stated to him and not stopped, yes without reading, a session's."),
    ("no_law", "wants", "Why no law of Waist 1 carries this approved statement, in one line that starts with its kind: outside waist 1, a gap, held by its three, struck, not settled. A session's reading."),
    ("changed_in_the_last_pass", "laws", "true when the page's last pass changed this law. `lean.law_changed_after_its_statements` is set when the Lean statements were last changed before the page was: they are then of the law as it stood before."),
    ("lean", "laws", "The law's standing in Lean, worked out from its statements: level, counts, what was found weak, faults of the core, lines for the next edition, guards."),
    ("code", "laws", "The law's standing in code: which builds name it, built or not, merged or not, what the harness said."),
    ("check", "statements", "Proved, proved false or stuck, with LawsCheck's reason, for one edition of the core."),
    ("breaker", "statements", "What the breaker's last round said of the statement: weak, holds, settled, not read."),
    ("wanted", "scenarios", "yes, no or open: whether we want the thing to be possible, and who says so."),
    ("standing", "scenarios", "Worked out: stopped or made possible by which laws, shown on what, and the weakest of those laws."),
    ("rollup", "section questions", "Counts for the top of the map."),
    ("his_words", "words", "His words as the source holds them, with their place. `quoted` is what sits in quotation marks there."),
]


def emit(stats):
    order = ["SectionQuestion", "Law", "Want", "Word", "AskedQuestion", "OpenQuestion", "Statement", "Finding",
             "CoreRequest", "Build", "CoreEdition", "StoreAsBuilt", "Scenario", "Study", "Protocol", "SourceDocument"]

    def natural(s):
        return [int(x) if x.isdigit() else x for x in re.split(r"(\d+)", s)]

    def kind_of(n):
        for k in order:
            if k in n["@type"]:
                return order.index(k)
        return len(order)

    # source documents for evidence
    docs = {}
    for nid, n in list(G.nodes.items()):
        if "Evidence" in n["@type"] and n["at"] and n["at"][0]["file"] != "?":
            f = n["at"][0]["file"]
            did = "w1:doc-" + re.sub(r"[^A-Za-z0-9]+", "-", f).strip("-")
            docs.setdefault(did, f)
            G.tie(nid, "sourceDocument", did, True, n["at"][0], sense="is written in", why=f"The evidence is read from {f}.")
    for did, f in sorted(docs.items()):
        data = (ROOT / f).read_bytes()
        G.node(did, ["SourceDocument"], f, "method", True, ref(f, 1), creator=WHO_SESSIONS, locator=f,
               sha256=hashlib.sha256(data).hexdigest(), lines=data.count(b"\n"))
        G.nodes[did]["groups"] = []
    for (a, pred, b) in list(G.ties):
        for x in (a, b):
            if x not in G.nodes:
                problems.append(f"tie to a node that does not exist: {a} {pred} {b}")
    die_if_problems()
    for (a, pred, b), t in sorted(G.ties.items()):
        G.nodes[a].setdefault(pred, [])
        if b not in G.nodes[a][pred]:
            G.nodes[a][pred].append(b)
    for n in G.nodes.values():
        for single in ("observationBase", "sourceDocument"):
            if single in n:
                if len(n[single]) != 1:
                    problems.append(f"{n['@id']}: {single} must be one value, has {len(n[single])}")
                n[single] = n[single][0]
        n.setdefault("groups", [])
        if "locator" not in n and n["at"]:
            n["locator"] = loc(n["at"][0])
    head = subprocess.run(["git", "-C", str(ROOT), "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    dirty = subprocess.run(["git", "-C", str(ROOT), "status", "--porcelain", "--"] + sorted(_sources),
                           capture_output=True, text=True).stdout.strip().split("\n")
    mira = (MIRA_DIR / "FETCHED-AT-COMMIT.txt").read_text().split()[0] if (MIRA_DIR / "FETCHED-AT-COMMIT.txt").is_file() else None
    ctx = {"@vocab": "urn:softland:mira-grown#", "sl": "urn:softland:mira-grown#", "w1": "urn:softland:waist1/",
           "dgb": "https://discoursegraphs.com/schema/dg_base#", "prov": "http://www.w3.org/ns/prov#"}
    for name, *_ in KINDS:
        ctx[name] = f"sl:{name}"
    for name, *_ in RELATIONS:
        ctx[name] = {"@id": f"sl:{name}", "@type": "@id"}
    for name in ("textRefersToNode",):
        ctx[name] = {"@id": f"dgb:{name}", "@type": "@id"}
    for name in ("used", "generated"):
        ctx[name] = {"@id": f"prov:{name}", "@type": "@id"}
    schema = []
    for name, parent, what, why in KINDS:
        schema.append({"@id": f"sl:{name}", "@type": "NodeSchema", "label": name, "subClassOf": [parent],
                       "description": what, "why_grown": why})
    for name, dom, rng, what, why in RELATIONS:
        schema.append({"@id": f"sl:{name}", "@type": "RelationDef", "label": name,
                       "domain": [f"sl:{d}" for d in dom], "range": [f"sl:{r}" for r in rng],
                       "description": what, "why_grown": why})
    accounts = [
        {"@id": "w1:who/sid", "@type": "UserAccount", "accountName": "Sid"},
        {"@id": WHO_SESSIONS, "@type": "UserAccount", "accountName": "sessions (the source's wording)"},
        {"@id": WHO_PART1, "@type": "UserAccount", "accountName": "the session that made this graph (16 December 2026)"},
    ]
    nodes = sorted(G.nodes.values(), key=lambda n: (kind_of(n), natural(n["@id"])))
    ties = []
    for (a, pred, b), t in sorted(G.ties.items(), key=lambda kv: (natural(kv[0][0]), kv[0][1], natural(kv[0][2]))):
        r = {"@id": f"w1:tie/{a.split(':', 1)[1]}/{pred}/{b.split(':', 1)[1]}", "@type": ["RelationInstance", pred]}
        r.update({k: v for k, v in t.items() if k != "pred"})
        ties.append(r)
    doc = {
        "@context": ["https://purl.org/mira-science/mira.jsonld", ctx],
        "@id": "urn:softland:waist1/graph",
        "title": f"The laws of Waist 1 at their {laws_pass()} pass, as a graph in MIRA's kinds",
        "made_from": {
            "repository": "Softland", "commit": head, "laws_pass": laws_pass(),
            "core_edition": CORE3, "core_is_that_edition": core_is_the_frozen_edition(),
            "sources_changed_since_that_commit": [d for d in dirty if d] or None,
            "mira_schema_commit": mira,
            "made_by": "src/proposal/waist1-laws-graph-2026-12-16/part-1/make/build.py",
            "sources": [{"file": f, "sha256": hashlib.sha256((ROOT / f).read_bytes()).hexdigest()} for f in sorted(_sources)],
        },
        "grown": {
            "kinds": [{"name": n, "under": p, "what": w, "why": y} for n, p, w, y in KINDS],
            "relations": [{"name": n, "from": d, "to": r, "what": w, "why": y} for n, d, r, w, y in RELATIONS],
            "attributes": [{"name": n, "on": o, "what": w} for n, o, w in ATTRIBUTES],
        },
        "counts": stats(nodes, ties),
        "@graph": schema + accounts + nodes + ties,
    }
    (PART / "graph.mira.jsonld").write_text(json.dumps(doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    return doc, nodes, ties, head


def main():
    names = {}
    for block in read_judgment("law-names.txt"):
        for e in block:
            names[int(e["key"])] = e["main"]
    for n in LIVE:
        if n not in names:
            notes.append(f"law {n} has no short name in law-names.txt: its first sentence is used")
    words = word_nodes()
    words = store_words(words)
    words = judged_words(words)
    wants = want_nodes()
    grounds = study_nodes()
    opens = question_nodes(words)
    unknown_tags = law_nodes(words, names)
    stm, listed, neon, breaks, neon_rel = statement_nodes()
    xs = history_nodes(wants)
    ledger = ledger_nodes(stm)
    break_nodes(stm, breaks, neon_rel)
    n_req = request_nodes(stm, words)
    builds = build_nodes()
    judged = judged_findings()
    judged_ties(stm, wants)
    scen = scenario_nodes(wants, xs, judged, ledger)
    guards = guards_by_law()
    die_if_problems()
    # each piece of evidence is grounded in the sitting or the run that made it
    for nid, n in G.nodes.items():
        key = None
        if "Word" in n["@type"]:
            key = "word:" + n["word_kind"]
        elif "Finding" in n["@type"]:
            key = "finding:" + n["finding_kind"]
        if key and key in grounds:
            G.tie(grounds[key], "grounds", nid, False, G.nodes[grounds[key]]["at"], sense="is where it was said or shown",
                  why="Drawn by kind: every node of this kind comes from this sitting or run.")
        elif key and f"no study grounds {key}" not in notes:
            notes.append(f"no study grounds {key}")
        if "Finding" in n["@type"]:
            base = {STORE_AS_BUILT: "w1:store-as-built", M0_ON: "w1:store-as-built", CORE3: "w1:core-edition-3",
                    BUILD_A_REVIEWED: "w1:build-A"}.get(n.get("on"))
            if base:
                G.tie(nid, "observationBase", base, True, n["at"][0], sense="was shown on",
                      why=f"The finding was shown on {n['on']}.")
    by_law, impl = derive(stm, builds, guards, scen, opens)

    def stats(nodes, ties):
        kinds, rels = {}, {}
        for n in nodes:
            t = n["@type"]
            k = (t[1] if len(t) > 1 else t[0]) + (" (" + t[0] + ")" if len(t) > 1 else "")
            kinds[k] = kinds.get(k, 0) + 1
        for t in ties:
            p = t["@type"][1]
            rels.setdefault(p, {"all": 0, "stated": 0, "drawn": 0})
            rels[p]["all"] += 1
            rels[p]["stated" if t["stated"] else "drawn"] += 1
        return {"nodes": len(nodes), "ties": len(ties), "by_kind": dict(sorted(kinds.items())),
                "by_relation": dict(sorted(rels.items()))}

    doc, nodes, ties, head = emit(stats)
    write_checks(doc, stm, listed, neon, breaks, words, wants, unknown_tags, by_law, impl, scen, builds)


def write_checks(doc, stm, listed, neon, breaks, words, wants, unknown_tags, by_law, impl, scen, builds):
    out = []
    w = out.append
    c = doc["counts"]
    w(f"graph.mira.jsonld, made from commit {doc['made_from']['commit']}; the laws at their {doc['made_from']['laws_pass']} pass")
    dirty = doc["made_from"]["sources_changed_since_that_commit"]
    w("sources that differ from that commit: " + (", ".join(dirty) if dirty else "none"))
    w(f"nodes {c['nodes']}, ties {c['ties']}")
    w("")
    w("By kind:")
    for k, v in c["by_kind"].items():
        w(f"  {v:5d}  {k}")
    w("")
    w("By relation (all / the source states it / drawn by this session):")
    for k, v in c["by_relation"].items():
        w(f"  {v['all']:5d} / {v['stated']:5d} / {v['drawn']:5d}  {k}")
    w("")
    w("CHECKS")
    live = sorted(LIVE)
    w(f"1. Laws on the page: {len(live)} ({live[0]} to {live[-1]}, without {sorted(set(range(1, 61)) - set(live))}); "
      f"removed and given no node: {sorted(n for n, l in LAWSD.items() if l['removed'])}.")
    w(f"2. Tags that could not be read: {unknown_tags or 'none'}.")
    st = {"proved": 0, "proved false": 0, "stuck": 0}
    for s in stm.values():
        st[s["status"]] += 1
    w(f"3. Statements in Laws/*.lean: {len(stm)}; by LawsCheck: {st['proved']} proved, {st['proved false']} proved false, "
      f"{st['stuck']} stuck. R4/gate-2.md prints: 95 proved, 10 proved false, 16 stuck, of 121. "
      f"{'Agrees.' if (st['proved'], st['proved false'], st['stuck'], len(stm)) == (95, 10, 16, 121) else 'DOES NOT AGREE.'}")
    per = {}
    for s in stm.values():
        per.setdefault(s["letter"], [0, 0, 0])
        per[s["letter"]][["proved", "proved false", "stuck"].index(s["status"])] += 1
    w("   Per file (proved/false/stuck): " + " · ".join(f"{k} {v[0]}/{v[1]}/{v[2]}" for k, v in sorted(per.items())))
    nv = {}
    for s in stm.values():
        nv[s["breaker"]] = nv.get(s["breaker"], 0) + 1
    w(f"4. The breaker's last round (R4/check-neon-3.md): {nv}; its summary says 109 read, 20 weak, 74 hold, 15 settled. "
      f"Breaks read: {len(breaks)}.")
    no_lead = sorted(n for n in live if not by_law[n]["lead"])
    no_any = sorted(n for n in live if not by_law[n]["lead"] and not by_law[n]["also"])
    w(f"5. Laws that no statement's comment opens with: {no_lead}.")
    w(f"   Laws that no statement's comment names at all: {no_any}. R4/forms.md gives as not stated: 8, 14, 15, 31, 41 "
      f"(and law 27 as stated only in Statements.lean, outside LawsCheck).")
    nolead = sorted(nm for nm, s in stm.items() if not s["lead"])
    w(f"6. Statements whose comment opens with no law: {nolead}.")
    diffs = []
    for nm, v in sorted(neon.items()):
        pass
    w("7. The tables of his words against the tags on the laws (a law in the table's column but without the tag, or the other way):")
    for (kind, val), wid in sorted(words.items(), key=lambda kv: (kv[0][0], int(kv[0][1]) if kv[0][1].isdigit() else 0)):
        node = G.nodes[wid]
        if node.get("laws_named") is None:
            continue
        tagged = sorted(int(t["destination"].split("-")[-1]) for (a, p, b), t in G.ties.items()
                        if a == wid and p == "supports" and b.startswith("w1:law-"))
        named = sorted(x for x in set(node["laws_named"]) if x in LIVE)
        if tagged != named:
            w(f"   {node['title'].split(' · ')[0]}: table {named}; tags {tagged}; "
              f"only in the table {sorted(set(named) - set(tagged))}; only in tags {sorted(set(tagged) - set(named))}")
    def lawties(wid, way):
        me = f"w1:want-{wid}"
        return [t for (a, p, b), t in G.ties.items()
                if (way in ("out", "any") and a == me and b.startswith("w1:law-"))
                or (way in ("in", "any") and b == me and a.startswith("w1:law-"))]
    nat = lambda x: (x[0], int(x[1:]))
    carried = sorted((wid for wid in wants if lawties(wid, "out")), key=nat)
    only_against = sorted((wid for wid in wants if not lawties(wid, "out") and lawties(wid, "in")), key=nat)
    reasons = {}
    for wid, x in wants.items():
        if x.get("no_law"):
            reasons.setdefault(x["no_law"], []).append(wid)
    neither = sorted((wid for wid in wants if not lawties(wid, "any") and not wants[wid].get("no_law")), key=nat)
    both = sorted((wid for wid in wants if lawties(wid, "out") and wants[wid].get("no_law")), key=nat)
    w(f"8. The {len(wants)} approved statements and the laws: {len(carried)} have a law that serves them or that they stand behind; "
      f"{len(only_against)} more have only a law that turns, retires, bounds or pulls against them: {' '.join(only_against)}.")
    w(f"   With a reason why no law of Waist 1 carries them: {sum(len(v) for v in reasons.values())}: "
      + "; ".join(f"{k}: {' '.join(sorted(v, key=nat))}" for k, v in sorted(reasons.items())) + ".")
    w(f"   With neither a law nor a reason: {' '.join(neither) or 'none'}. With a law that serves them and a reason as well: {' '.join(both) or 'none'}.")
    nob = sorted(n for n in live if not impl[n])
    w(f"9. Laws that no build's brief names: {nob}.")
    weakb = sorted(n for n in live if G.nodes[L(n)]["backing"]["strongest"] not in ("his decision", "a statement he approved", "his earlier ruling"))
    w(f"10. Laws with no decision, approved statement or earlier ruling of his behind them: {weakb}.")
    lv = {}
    for n in live:
        lv.setdefault(G.nodes[L(n)]["lean"]["level"], []).append(n)
    w("11. Laws by Lean level:")
    for k, v in lv.items():
        w(f"    {k}: {len(v)}: {v}")
    sc = [G.nodes[s] for s in scen]
    w(f"12. Scenarios: {len(sc)}; unwanted {sum(x['wanted'] == 'no' for x in sc)}, wanted {sum(x['wanted'] == 'yes' for x in sc)}, "
      f"not judged {sum(x['wanted'] == 'open' for x in sc)}; proposed (no finding) {sum(x['proposed'] for x in sc)}; "
      f"unwanted and shown on the store as built {sum(x['wanted'] == 'no' and x['standing']['shown_on_the_store_as_built'] for x in sc)}; "
      f"unwanted and shown on the frozen core {sum(x['wanted'] == 'no' and x['standing']['shown_on_the_frozen_core'] for x in sc)}.")
    nosc = sorted(n for n in live if not any((a == L(n) and b.startswith("w1:sc-")) for (a, p, b) in G.ties))
    w(f"13. Laws with no scenario: {nosc}.")
    w(f"14. Every tie has a place: {all(t['at'] for t in G.ties.values())}. Every node has a place: {all(n['at'] for n in G.nodes.values())}.")
    changed = sorted(n for n in live if G.nodes[L(n)].get("changed_in_the_last_pass"))
    now = " ".join(src(ALIAS["NOW"]).text.split())
    m = re.search(r"is at its \*\*(\w+) pass\*\*, no law added, laws ([\d, and]+) changed", now)
    said = (m.group(1), sorted(nums(m.group(2)))) if m else None
    w(f"15. The page is at its {laws_pass()} pass. Laws that carry a tag of that pass, or a forced line its section lists: {changed}. "
      + (f"NOW.md says: {said[0]} pass, laws {said[1]}. {'Agrees.' if said == (laws_pass(), changed) else 'DOES NOT AGREE.'}"
         if said else "NOW.md names no list to hold this against."))
    opened = sorted(nm for nm, x in stm.items() if any(k in changed for k in x["lead"]))
    older, st_c, pg_c = statements_older_than_the_page()
    w(f"    Statements whose comment opens with one of those laws: {len(opened)} of {len(stm)}. The statements were last changed at "
      f"{st_c[:8]}, the page at {pg_c[:8]}: {'the statements are older than the pass.' if older else 'the statements are not older than the page.'}")
    frozen = core_is_the_frozen_edition()
    w(f"16. proofs/Machine/Core.lean in the tree read is the frozen {CORE3}, byte for byte: {frozen}."
      + ("" if frozen else " THE CORE HAS MOVED: the statuses of LawsCheck and the statements may be of another edition. "
                           "Do not read this graph's Lean lane as edition 3's."))
    w("")
    w("NOTES")
    for n in notes:
        w("  - " + n)
    (HERE / "out").mkdir(exist_ok=True)
    (HERE / "out" / "checks.txt").write_text("\n".join(out) + "\n", encoding="utf-8")
    print("\n".join(out[:4]))
    print(f"... {len(out)} lines in make/out/checks.txt")


if __name__ == "__main__":
    main()
