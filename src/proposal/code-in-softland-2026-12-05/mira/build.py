"""Build the experiment as a graph of MIRA records, check it, and render it.

    python3 -I mira/build.py            (from the experiment's folder)

Reads  page/data.json   the experiment's page: its claims, its 29 guesses
       mira/source.py   what a session wrote for this form (see its head)
       mira/template.html the text page's own sentences and its look
       mira/map.html      the picture: its look and its script
Writes mira/graph.mira.jsonld   the records, in MIRA's JSON-LD
       mira/index.html          the picture: the records drawn, by map.html
       mira/ledger.html         the same records as text, by render.py

The schema is MIRA's as it was served on 6 December 2026 at
mira-science.github.io/schema/ (mira.yaml, mira.ttl, mira.jsonld, with the
imports sioc.yaml and discoursegraphs_base.yaml). The table below is taken
from those files by hand. MIRA's own validator (SHACL) is not run here: this
container has no RDF library.

The build refuses when a record breaks a domain, a range or a cardinality,
when a file that an observation points at is not in the tree at the pinned
commit, when a number in an observation is not in that file, or when its
numbers stand more than a few lines apart there.

    python3 -I mira/build.py --lines    prints each observation beside the
                                        lines of its file, to read them once
"""
import json
import os
from decimal import Decimal, ROUND_HALF_UP
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.dont_write_bytecode = True
import source as S  # noqa: E402
import render  # noqa: E402

CONTEXT = "https://purl.org/mira-science/mira.jsonld"
MAKER = "#account-session"

# slot -> (domain types, range types, many?)   from mira.yaml and sioc.yaml
ARGUMENT = {"Claim", "Evidence"}          # mira.ttl: both are subclasses of Argument
ACTIVITY = {"Study", "Protocol"}          # mira.yaml: both mix in Activity
NODE = {"Question", "Claim", "Evidence", "Study", "Protocol", "Request", "SourceDocument"}
SLOTS = {
    "addresses": ({"Claim"}, {"Question"}, True),
    "supports": (ARGUMENT, {"Claim"}, True),
    "opposes": (ARGUMENT, {"Claim"}, True),
    "observationStatement": ({"Evidence"}, {"Claim"}, False),
    "is_grounded_in": ({"Evidence"}, {"Study"}, False),
    "sourceDocument": ({"Evidence"}, {"SourceDocument"}, False),
    "follows": ({"Study"}, {"Protocol"}, True),
    "request_for": ({"Request"}, {"Study"}, True),
    "request_target": ({"Request"}, {"Claim"}, True),
    "describesActivity": ({"SourceDocument"}, ACTIVITY, True),
    "has_container": (NODE, {"Container"}, False),
    "creator": (NODE, {"UserAccount"}, True),
}
# The published context maps the term "Study" to mira:Protocol, so a Study is
# written with the prefixed name, which the same context expands rightly.
TYPE_OUT = {"Study": "mira:Study"}

SPAN = 30          # an observation's numbers stand within this many lines of its file
problems = []


def bad(msg):
    problems.append(msg)


def art(path):
    return S.ART + path


def tree(path):
    return f"{S.REPO}/tree/{S.COMMIT}/{S.FOLDER}/{path}"


# ------------------------------------------------------------------ the page
page = json.load(open(os.path.join(ROOT, "page", "data.json"), encoding="utf-8"))
exps = page["experiments"]

nodes = {}          # id -> record (with a plain "type")
order = []          # ids in the order written


def add(id, type, **fields):
    if id in nodes:
        bad(f"two records with the id {id}")
    rec = {"@id": id, "type": type}
    rec.update({k: v for k, v in fields.items() if v not in (None, "", [], ())})
    if type in NODE:
        rec["creator"] = MAKER
        rec["created"] = S.CREATED
    nodes[id] = rec
    order.append(id)
    return rec


add(MAKER, "UserAccount", accountName="code-in-softland-session-2026-12-05")
add("#session", "Agent",
    name="The session of 5 and 6 December 2026: an AI agent working for Sid on Experiment Sheet 1",
    account={"@id": MAKER})

CONTAINERS = [
    ("#sheet-1", S.SHEET["title"]),
    ("#open", "Questions that the night left open"),
    ("#account", "What the account takes from the runs"),
    ("#guesses", "Guesses written before the runs"),
    ("#drafted", "Sentences drafted for a next sheet"),
    ("#proposals", "Proposals of the session, for Sid to turn"),
    ("#planned", "Studies that are asked for and were not run"),
]
for cid, title in CONTAINERS:
    add(cid, "Container", title=title)

# questions: the sheet's six lines, word for word
for e in exps:
    add(f"#q{e['n']}", "Question", title=e["q"],
        content=(f"Line {e['n']} of Sid's {S.SHEET['title']}, word for word. "
                 f"The sheet's task: {S.SHEET['task']}. {S.SHEET['note']}"),
        has_container="#sheet-1")
for oid, title, content in S.OPEN:
    add(f"#{oid}", "Question", title=title, content=content, has_container="#open")


def addresses(cid, q):
    return [f"#{q}"] + [f"#{x}" for x in S.ALSO_ADDRESSES.get(cid, [])]


# claims: what the account takes
take_ids = {}
for e in exps:
    for j, t in enumerate(e.get("take", []), 1):
        cid = f"t{e['n']}.{j}"
        take_ids[cid] = t
        detail = t["d"]
        if cid in S.REWORD:
            old, new = S.REWORD[cid]
            if old not in detail:
                bad(f"#{cid}: the page no longer says {old!r}")
            detail = detail.replace(old, new)
        add(f"#{cid}", "Claim", title=t["t"],
            content=f"{detail} How firm: {t['how']}",
            addresses=addresses(cid, e["id"]), has_container="#account")

# claims: the 29 guesses, as the page has them
guess_kind = {}
guess_q = {}
for e in exps:
    for p in e["parts"]:
        for g in p.get("expected") or []:
            cid = f"g{g['n']}"
            guess_kind[cid] = g["kind"]
            guess_q[cid] = e["id"]
            text = g["g"][0].upper() + g["g"][1:]
            content = (f"Guess {g['n']} of 29, written before its run. This is the short form of the account's page; "
                       "the notebook has it in full.")
            if g["kind"] == "held-construction":
                content += " It could not have failed: it follows from how the store or git is specified."
            add(f"#{cid}", "Claim", title=text, content=content,
                addresses=addresses(cid, e["id"]), has_container="#guesses")
if len(guess_kind) != 29:
    bad(f"{len(guess_kind)} guesses, not 29")

# claims: the three drafted sentences
test = next(b for b in page["blocks"] if b["id"] == "test")
drafted = next(f for f in test["figures"] if f["title"].startswith("Three sentences drafted"))
for i, (sentence, against, tonight) in enumerate(drafted["rows"], 1):
    cid = f"h{i}"
    add(f"#{cid}", "Claim", title=sentence,
        content=("Drafted from the sheet's whys, to pick from, change or throw out. It could turn out false. "
                 "The numbers in it are the session's guesses, not findings. "
                 f"Against: {against}. Tonight: {tonight}."),
        addresses=addresses(cid, S.DRAFTED_ADDRESS[cid]), has_container="#drafted")

# claims: the four proposals, and the claims each rests on
for i, item in enumerate(page["changes"]["items"][:4], 1):
    cid = f"p{i}"
    add(f"#{cid}", "Claim", title=item["t"],
        content=f"{item['d']} A proposal of the session, for Sid to turn.",
        addresses=["#q5"], has_container="#proposals")
for pid, rests in S.PROPOSAL_RESTS_ON.items():
    for cid in rests:
        nodes[f"#{cid}"].setdefault("supports", []).append(f"#{pid}")

# protocols and documents: the record's id is the file's address
PR = {}
for pid, path, title, content in S.PROTOCOLS:
    PR[pid] = art(path)
    add(art(path), "Protocol", title=title, content=content)

# studies
study_files = {}
for sid, files, title, content, follows in S.STUDIES:
    study_files[sid] = files
    where = tree(files[0]) if files[0].endswith("/") else art(files[0])
    add(f"#{sid}", "Study", title=title, content=f"{content} Results: {where}",
        follows=[PR[p] for p in follows])
for sid, title, content in S.PLANNED:
    add(f"#{sid}", "Study", title=title, content=content, has_container="#planned")
planned = {f"#{sid}" for sid, _, _ in S.PLANNED}

DOC = {}
for did, path, title, content in S.DOCS:
    DOC[did] = art(path)
    add(art(path), "SourceDocument", title=title, content=content,
        describesActivity=[f"#{sid}" for sid, *_ in S.STUDIES])

# ---------------------------------------------------------- the number check
NUM = re.compile(r"\d[\d,]*(?:\.\d+)?")
MONTH = re.compile(r"\s(?:October|November|December)\b")


def plain(s):
    """Thousands separators out, so that 3,551 and 3551 are one number."""
    return re.sub(r"(?<=\d),(?=\d{3}(?!\d))", "", s)


def tokens(text):
    out = []
    for m in NUM.finditer(text):
        tok = m.group(0).rstrip(",.")
        rest = text[m.end():]
        before = text[:m.start()]
        if MONTH.match(rest):                       # a date: 12 October
            continue
        if rest.startswith("th day") or rest.startswith(":") or before.endswith(":"):
            continue                                # the 30th day; 20:40
        out.append(plain(tok))
    return out


def has(blob, tok):
    """The number stands in the text as a number of its own: not inside a longer one, a name or a hash."""
    return re.search(r"(?<![\w.])" + re.escape(tok) + r"(?!\w|\.\d)", blob) is not None


def rounded(x, places):
    """Rounded as a reader rounds, a half going up."""
    q = Decimal(1).scaleb(-places)
    return str(Decimal(repr(x) if isinstance(x, float) else x).quantize(q, rounding=ROUND_HALF_UP))


_text = {}


def text_at_commit(path):
    """A file's text as the pinned commit has it."""
    if path not in _text:
        r = subprocess.run(["git", "show", f"{S.COMMIT}:{S.FOLDER}/{path}"],
                           capture_output=True, cwd=ROOT)
        _text[path] = plain(r.stdout.decode("utf-8", "replace")) if r.returncode == 0 else None
    return _text[path]


def blob_of(obj):
    parts = []

    def walk(x):
        if isinstance(x, dict):
            for v in x.values():
                walk(v)
        elif isinstance(x, list):
            for v in x:
                walk(v)
        elif x is not None:
            parts.append(str(x))
    walk(obj)
    return plain(" \n ".join(parts))


PAGE = blob_of(page)
REPORT = text_at_commit("REPORT.md")
NOTEBOOK = text_at_commit("LOG.md")

def decimals(tok):
    return len(tok.split(".")[1]) if "." in tok else 0


def needs_of(eid, tok):
    """What the file must hold for one number of a sentence: (its numbers, how they give it, the kind)."""
    forms = {plain(k): v for k, v in S.FORMS.get(eid, {}).items()}
    form = forms.get(tok)
    if form is None:
        return [tok], None, "literal"
    if isinstance(form, str):
        return [plain(form)], None, "form"
    parts, how = form
    return [plain(x) for x in parts], how, "worked"


def smallest_window(lines, needs, lo=0, hi=None):
    """The fewest consecutive lines that hold every one of `needs`: (first, last), or None."""
    hi = len(lines) if hi is None else hi
    hits = []
    for k, need in enumerate(needs):
        found = [i for i in range(lo, hi) if has(lines[i], need)]
        if not found:
            return None
        hits += [(i, k) for i in found]
    hits.sort()
    best, count, have, left = None, {}, 0, 0
    for right in range(len(hits)):
        k = hits[right][1]
        count[k] = count.get(k, 0) + 1
        have += count[k] == 1
        while have == len(needs):
            span = (hits[left][0], hits[right][0])
            if best is None or span[1] - span[0] < best[1] - best[0]:
                best = span
            k0 = hits[left][1]
            count[k0] -= 1
            have -= count[k0] == 0
            left += 1
    return best


# evidence
stats = {"literal": 0, "form": 0, "worked": 0, "bare": 0}
bare = []
lines_of = {}       # evidence id -> the lines of its file that hold its numbers, from 1
for ev in S.E:
    eid = f"#{ev['id']}"
    base = ev["base"]
    body = text_at_commit(base)
    if body is None:
        bad(f"{eid}: {base} is not in the tree at {S.COMMIT[:7]}")
        continue
    if not any(base == f or (f.endswith("/") and base.startswith(f)) for f in study_files[ev["study"]]):
        bad(f"{eid}: {base} is not among the results of {ev['study']}")
    other = ""
    for path in S.ALSO.get(ev["id"], []):
        more = text_at_commit(path)
        if more is None:
            bad(f"{eid}: {path} is not in the tree")
        else:
            other += "\n" + more
    toks = tokens(ev["text"])
    kinds = set()
    in_base = []                # what the base file itself must hold
    for tok in toks:
        if not has(PAGE, tok):
            bad(f"{eid}: {tok} is not on the experiment's page")
        needs, how, kind = needs_of(ev["id"], tok)
        kinds.add(kind)
        missing = [n for n in needs if not has(body, n)]
        if missing and all(has(other, n) for n in missing):
            missing = []
        else:
            in_base += [n for n in needs if has(body, n)]
        if missing:
            bad(f"{eid}: {', '.join(missing)} (for {tok}) is not in {base}")
            continue
        if kind != "literal":
            got = needs[0] if how is None else how(*[float(n) for n in needs])
            if rounded(got, decimals(tok)) != tok:
                bad(f"{eid}: the file's {', '.join(needs)} give {got}, and the sentence says {tok}")
    for tok in tokens(ev["note"]):
        if not has(PAGE, tok):
            bad(f"{eid}: {tok}, in its note, is not on the experiment's page")
    if not toks:
        stats["bare"] += 1
        bare.append(ev["id"])
    else:
        stats["worked" if "worked" in kinds else "form" if "form" in kinds else "literal"] += 1
    # where in the file: the lines that hold its numbers
    lines = body.split("\n")
    needs = sorted(set(in_base))
    found = None
    at = S.AT.get(ev["id"])
    if at:
        found = at
        for n in needs:
            if not any(has(lines[i - 1], n) for i in at):
                bad(f"{eid}: {n} is on none of the lines {at} of {base}")
        for i in at:
            if not any(has(lines[i - 1], n) for n in needs):
                bad(f"{eid}: line {i} of {base} holds none of its numbers")
    elif needs:
        where_is = {n: [i for i, ln in enumerate(lines) if has(ln, n)] for n in needs}
        if all(len(v) == 1 for v in where_is.values()):
            found = sorted({v[0] + 1 for v in where_is.values()})     # each stands once: no other place
        else:
            span = smallest_window(lines, needs)
            if span[1] - span[0] >= SPAN:
                bad(f"{eid}: its numbers stand {span[1] - span[0] + 1} lines apart in {base} "
                    f"(lines {span[0] + 1} to {span[1] + 1})")
            else:
                found = [i + 1 for i in range(span[0], span[1] + 1) if any(has(lines[i], n) for n in needs)]
    if found:
        lines_of[eid] = found
    # the document that reports it
    if all(has(REPORT, t) for t in toks):
        doc = DOC["doc-report"]
    elif all(has(NOTEBOOK, t) for t in toks):
        doc = DOC["doc-notebook"]
    else:
        doc = None
        bad(f"{eid}: its numbers are neither in the report nor in the notebook")
    where = ""
    if found:
        a, b = found[0], found[-1]
        if a == b:
            where = f"In the file: line {a}."
        elif b - a < SPAN:
            where = f"In the file: lines {a} to {b}."
        else:
            where = "In the file: lines " + ", ".join(str(i) for i in found[:-1]) + f" and {b}."
    add(eid, "Evidence", title=ev["text"], content=" ".join(x for x in (ev["note"], where) if x),
        observationStatement=f"#{ev['about']}", observationBase=art(base),
        is_grounded_in=f"#{ev['study']}", sourceDocument=doc,
        supports=[f"#{c}" for c in ev["sup"]], opposes=[f"#{c}" for c in ev["opp"]])

if "--lines" in sys.argv:
    for ev in S.E:
        eid = f"#{ev['id']}"
        print(f"\n{eid}  [{ev['base']}]  {ev['text']}")
        if eid not in lines_of:
            print("      (no line)")
            continue
        body = text_at_commit(ev["base"]).split("\n")
        for i in lines_of[eid]:
            print(f"   {i:>5}: {body[i - 1].strip()[:230]}")

# requests
for rid, title, content, targets, studies in S.REQUESTS:
    add(f"#{rid}", "Request", title=title, content=content,
        request_target=[f"#{c}" for c in targets], request_for=[f"#{s}" for s in studies])

# -------------------------------------------------------------- schema check
for rid, rec in nodes.items():
    for slot, (dom, rng, many) in SLOTS.items():
        if slot not in rec:
            continue
        if rec["type"] not in dom:
            bad(f"{rid}: a {rec['type']} cannot carry {slot}")
        val = rec[slot]
        vals = val if isinstance(val, list) else [val]
        if not many and len(vals) != 1:
            bad(f"{rid}: {slot} takes one value")
        for v in vals:
            if v not in nodes:
                bad(f"{rid}: {slot} points at {v}, which is no record here")
            elif nodes[v]["type"] not in rng:
                bad(f"{rid}: {slot} points at a {nodes[v]['type']}")
for rid, rec in nodes.items():
    if rec["type"] == "Evidence":
        for slot in ("observationStatement", "observationBase"):   # mira.ttl: exactly one of each
            if slot not in rec:
                bad(f"{rid}: no {slot}")
        if rec.get("is_grounded_in") in planned:
            bad(f"{rid}: grounded in a study that was not run")
        both = set(rec.get("supports", [])) & set(rec.get("opposes", []))
        if both:
            bad(f"{rid}: supports and opposes {both}")
    if rec["type"] == "SourceDocument" and not rec.get("describesActivity"):
        bad(f"{rid}: a source document describes at least one activity")
    if rec["type"] == "Request":
        if not rec.get("request_target"):
            bad(f"{rid}: a request with no claim to test")
        if not set(rec.get("request_for", [])) <= planned:
            bad(f"{rid}: asks for a study that already ran")

# ------------------------------------------------- guesses against the page
bearing = {}        # claim -> {"sup": [...], "opp": [...], "about": [...]}
for rid, rec in nodes.items():
    if rec["type"] != "Evidence":
        continue
    for c in rec.get("supports", []):
        bearing.setdefault(c, {"sup": [], "opp": [], "about": []})["sup"].append(rid)
    for c in rec.get("opposes", []):
        bearing.setdefault(c, {"sup": [], "opp": [], "about": []})["opp"].append(rid)
    c = rec["observationStatement"]
    if c not in rec.get("supports", []) and c not in rec.get("opposes", []):
        bearing.setdefault(c, {"sup": [], "opp": [], "about": []})["about"].append(rid)
tally = {"supported": 0, "opposed": 0, "mixed": 0, "construction": 0}
for cid, kind in guess_kind.items():
    b = bearing.get(f"#{cid}", {"sup": [], "opp": [], "about": []})
    ns, no, na = len(b["sup"]), len(b["opp"]), len(b["about"])
    if ns + no + na == 0:
        bad(f"#{cid}: a guess with no observation")
    ok = {"held-yes": ns > 0 and no == 0 and na == 0,
          "held-construction": ns > 0 and no == 0 and na == 0,
          "held-no": no > 0 and ns == 0,
          "held-partly": no > 0 or na > 0}[kind]
    if not ok:
        bad(f"#{cid}: the page says {kind}, the records say {ns} for, {no} against, {na} neither")
    tally[{"held-yes": "supported", "held-no": "opposed", "held-partly": "mixed",
           "held-construction": "construction"}[kind]] += 1

without = [c for c in take_ids if f"#{c}" not in bearing]

if problems:
    print(f"{len(problems)} problems:")
    for p in problems:
        print("  ", p)
    sys.exit(1)

# ------------------------------------------------------------------- output
KEYS = ["@id", "@type", "title", "content", "name", "accountName", "account", "has_container",
        "addresses", "observationStatement", "observationBase", "is_grounded_in", "sourceDocument",
        "supports", "opposes", "follows", "describesActivity", "request_target", "request_for",
        "creator", "created"]


def out(rec):
    r = dict(rec)
    r["@type"] = TYPE_OUT.get(r.pop("type"), rec["type"])
    return {k: r[k] for k in KEYS if k in r}


graph = {"@context": CONTEXT, "@graph": [out(nodes[i]) for i in order]}
with open(os.path.join(HERE, "graph.mira.jsonld"), "w", encoding="utf-8") as f:
    json.dump(graph, f, ensure_ascii=False, indent=1)
    f.write("\n")

count = {}
for rec in nodes.values():
    count[rec["type"]] = count.get(rec["type"], 0) + 1
n_run = count["Study"] - len(planned)

view = {
    "counts": count,
    "sections": [],
    "open": [f"#{o[0]}" for o in S.OPEN],
    "studies": [f"#{s[0]}" for s in S.STUDIES],
    "planned": sorted(planned),
    "requests": [f"#{r[0]}" for r in S.REQUESTS],
    "docs": list(DOC.values()),
    "commit": S.COMMIT[:7],
    "tally": tally,
    "checked": stats,
    "lines": lines_of,
    "without": [f"#{c}" for c in without],
    "records": len(order),
    "takes": len(take_ids),
    "run": n_run,
}
for e in exps:
    q = f"#{e['id']}"
    sec = {"q": q, "n": e["n"], "takes": [], "guesses": [], "drafted": [], "proposals": []}
    for i in order:
        rec = nodes[i]
        if rec["type"] != "Claim" or rec["addresses"][0] != q:
            continue
        sec[{"#account": "takes", "#guesses": "guesses", "#drafted": "drafted",
             "#proposals": "proposals"}[rec["has_container"]]].append(i)
    view["sections"].append(sec)

template = open(os.path.join(HERE, "template.html"), encoding="utf-8").read()
html = render.render(graph, view, template, S.ART)
with open(os.path.join(HERE, "ledger.html"), "w", encoding="utf-8") as f:
    f.write(html)

# The picture draws the records in the reader's browser, from the file itself:
# the graph goes in whole, with the lines that the check above found.
def embed(o):
    return json.dumps(o, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")


picture = open(os.path.join(HERE, "map.html"), encoding="utf-8").read()
for field in ("/*GRAPH*/", "/*VIEW*/"):
    if picture.count(field) != 1:
        raise SystemExit(f"map.html: {field} must stand in it once")
picture = picture.replace("/*GRAPH*/", embed(graph)).replace(
    "/*VIEW*/", embed({"commit": S.COMMIT[:7], "art": S.ART, "lines": lines_of, "records": len(order)}))
with open(os.path.join(HERE, "index.html"), "w", encoding="utf-8") as f:
    f.write(picture)

print(f"{len(order)} records:", ", ".join(f"{v} {k}" for k, v in sorted(count.items())))
print(f"studies: {n_run} run, {len(planned)} asked for")
print(f"observations: {stats['literal']} with every number in their file as written, "
      f"{stats['form']} rounded from the file's, {stats['worked']} worked out from the file's, "
      f"{stats['bare']} with no number; {len(lines_of)} with their lines found")
print("no number:", " ".join(bare))
print("guesses:", tally)
print("claims of the account with no observation:", " ".join(without))
print(f"graph.mira.jsonld {os.path.getsize(os.path.join(HERE, 'graph.mira.jsonld'))} bytes; "
      f"index.html {len(picture.encode('utf-8'))} bytes; ledger.html {len(html.encode('utf-8'))} bytes")
