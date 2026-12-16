"""How the laws graph is shown on the canvas: the view's own choices, kept apart from the graph.

Reads part-1's graph (`../part-1/graph.mira.jsonld`, which this script never changes) and writes
`waist1.canvas.mira.jsonld`: the same graph with one `view` block for the whole graph and one `view`
object on each node. The canvas (dg-tldraw-web-view) knows nothing of laws: it reads lanes, a unit kind,
an overview kind, groups, and per node a lane, a tone, a status line and chips. Every rule that turns
a fact of the graph into one of those is in this file, in the tables and functions below.

    python3 -I make/view.py            (from part-2/)

The tones are a small closed set the canvas colours: good, fair, partial, bad, open, none.
"""

import json
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
PART2 = HERE.parent
SOURCE = PART2.parent / "part-1" / "graph.mira.jsonld"
OUT = PART2 / "waist1.canvas.mira.jsonld"

LANES = [
    {"id": "why", "label": "Why we want it", "what": "Sid's words, the statements he approved, the questions put to him and the points still open"},
    {"id": "law", "label": "The law", "what": "the law, as proofs/LAWS.md words it"},
    {"id": "lean", "label": "Lean", "what": "the statements that say it of the frozen core, what was found about them, and what the core still owes it"},
    {"id": "code", "label": "Code", "what": "the builds whose brief names it, and the conformance harness's sentences"},
    {"id": "product", "label": "What it stops or makes possible", "what": "things a person or a bad actor can do, wanted or not, and the findings that show them"},
    {"id": "method", "label": "How we know", "what": "the sittings, runs, methods and files the evidence comes from", "hidden": True},
]

# Kind → how its card looks. `base` is the canvas's own role (Question, Claim, Evidence, Source).
KINDS = {
    "Law": {"label": "Law", "prefix": "LAW", "color": "#166534", "base": "Claim"},
    "Statement": {"label": "Lean statement", "prefix": "STM", "color": "#0F766E", "base": "Claim"},
    "Want": {"label": "Approved statement", "prefix": "WNT", "color": "#4D7C0F", "base": "Claim"},
    "Scenario": {"label": "Scenario", "prefix": "SCN", "color": "#86198F", "base": "Claim"},
    "Word": {"label": "Sid's word", "prefix": "WRD", "color": "#92400E", "base": "Evidence"},
    "Finding": {"label": "Finding", "prefix": "FND", "color": "#A2362E", "base": "Evidence"},
    "Build": {"label": "Build", "prefix": "BLD", "color": "#334155", "base": "Source"},
    "CoreEdition": {"label": "Core edition", "prefix": "EDN", "color": "#4A4640", "base": "Source"},
    "StoreAsBuilt": {"label": "Store as built", "prefix": "STR", "color": "#4A4640", "base": "Source"},
    "SourceDocument": {"label": "File", "prefix": "SRC", "color": "#57534E", "base": "Source"},
    "SectionQuestion": {"label": "Section", "prefix": "SEC", "color": "#8A5A12", "base": "Question"},
    "AskedQuestion": {"label": "Question put to Sid", "prefix": "ASK", "color": "#A16207", "base": "Question"},
    "OpenQuestion": {"label": "Open point", "prefix": "OPN", "color": "#B45309", "base": "Question"},
    "CoreRequest": {"label": "Owed by the core", "prefix": "REQ", "color": "#26309A", "base": None},
    "Study": {"label": "Sitting or run", "prefix": "STU", "color": "#1F5596", "base": None},
    "Protocol": {"label": "Method", "prefix": "PRO", "color": "#793795", "base": None},
}

TONES = [
    {"id": "good", "color": "#15803D", "label": "holds as far as it is checked"},
    {"id": "fair", "color": "#65A30D", "label": "holds, with a reservation"},
    {"id": "partial", "color": "#D97706", "label": "not all checked, or checked and found weak"},
    {"id": "bad", "color": "#DC2626", "label": "proved false, failed, or happens though unwanted"},
    {"id": "open", "color": "#4F46E5", "label": "not decided or not judged"},
    {"id": "none", "color": "#94A3B8", "label": "no check says"},
]

TONE_MEANING = {
    "Law": {
        "good": "stated in Lean, every statement proved on core edition 3",
        "fair": "proved, under a wider statement that is false on another law's point",
        "partial": "stated in Lean, not all proved",
        "bad": "a statement of it is proved false",
        "none": "not stated in Lean",
    },
    "Statement": {"good": "proved on core edition 3", "partial": "stuck", "bad": "proved false on core edition 3"},
    "Scenario": {
        "bad": "unwanted, and shown to happen (on main or on core edition 3)",
        "good": "as wanted, on laws stated and proved",
        "fair": "as wanted, on a law proved under a wider false statement",
        "partial": "as wanted, on laws not all proved; or the laws pull both ways",
        "open": "not judged",
    },
    "SectionQuestion": {
        "bad": "a statement proved false, or an unwanted thing that happens",
        "partial": "stuck or weak statements",
        "good": "every statement proved, nothing unwanted shown",
    },
    "Finding": {"good": "a harness sentence that passed", "bad": "a fault, a false statement, a failed sentence or an attack shown", "partial": "a statement found weak", "fair": "red on edition 2, green on edition 3", "open": "raised, not settled"},
    "Build": {"partial": "built on its branch, not merged", "bad": "its harness sentence failed", "good": "merged"},
}

LAW_TONE_BY_RANK = {4: "good", 3: "fair", 2: "partial", 1: "bad", 0: "none"}
SECTION_ORDER = list("ABCDEFGHIJ") + ["S", "T", "U"]


def kind(n):
    t = n.get("@type")
    t = t if isinstance(t, list) else [t]
    return t[-1]


def chip(label, tone, title=None):
    c = {"label": label, "tone": tone}
    if title:
        c["title"] = title
    return c


def law_view(n, open_by_law, law_rank):
    lean = n.get("lean") or {}
    code = n.get("code") or {}
    chips = []
    for b in code.get("builds") or []:
        harness = str(b.get("harness") or "")
        tone = "bad" if harness.startswith("failed") else ("good" if b.get("merged") == "yes" else "partial")
        chips.append(chip(f"build {b.get('build')}", tone, f"build {b.get('build')}: built {b.get('built')}, merged {b.get('merged')}, harness {harness or 'not run'}"))
    if not code.get("builds"):
        chips.append(chip("no build", "none", code.get("level")))
    weak = lean.get("found_weak_last_round") or []
    if weak:
        chips.append(chip(f"{len(weak)} weak", "partial", "found weak by the breaker's last round: " + ", ".join(weak)))
    faults = lean.get("faults_of_the_core") or []
    if faults:
        chips.append(chip(f"{len(faults)} core fault{'s' if len(faults) > 1 else ''}", "bad", ", ".join(f.split("find-")[-1] for f in faults)))
    if open_by_law.get(n["@id"]):
        k = open_by_law[n["@id"]]
        chips.append(chip(f"{k} open", "open", "points this law leaves open"))
    return {
        "lane": "law",
        "tone": LAW_TONE_BY_RANK.get(lean.get("rank"), "none"),
        "status": n.get("status_line"),
        "chips": chips,
        "order": n.get("number"),
    }


def statement_view(n):
    check = n.get("check") or {}
    breaker = n.get("breaker") or {}
    status = check.get("status")
    tone = {"proved": "good", "stuck": "partial", "proved false": "bad"}.get(status, "none")
    line = f"{status} on core edition 3" if status else "no status"
    if breaker.get("verdict"):
        line += f" · breaker: {breaker['verdict']}"
    chips = []
    if breaker.get("verdict") == "weak":
        chips.append(chip("weak", "partial", "found weak by the breaker's last round"))
    return {"lane": "lean", "tone": tone, "status": line, "chips": chips}


def scenario_view(n, law_rank):
    st = n.get("standing") or {}
    wanted = n.get("wanted")
    by_law = st.get("by_law") or ""
    weakest = law_rank.get(st.get("weakest_law"))
    rank_tone = {4: "good", 3: "fair"}.get(weakest, "partial")
    shown = st.get("shown_on_the_store_as_built") or st.get("shown_on_the_frozen_core")
    if wanted == "no":
        if shown:
            tone = "bad"
        elif "stop" in by_law:
            tone = rank_tone
        elif "both" in by_law:
            tone = "partial"
        else:
            tone = "bad"
    elif wanted == "yes":
        tone = rank_tone if "possible" in by_law else "partial"
    else:
        tone = "open"
    chips = []
    if st.get("shown_on_the_store_as_built"):
        chips.append(chip("happens on main", "bad", "shown on the store as built (src-store on main)"))
    if st.get("shown_on_the_frozen_core"):
        chips.append(chip("happens on core ed. 3", "bad", "shown on the frozen core, edition 3"))
    if n.get("proposed"):
        chips.append(chip("proposed", "none", "a session's scenario: no finding shows it"))
    return {"lane": "product", "tone": tone, "status": n.get("status_line"), "chips": chips}


def section_view(n, law_rank_by_number):
    r = n.get("rollup") or {}
    s = r.get("statements_in_its_file") or {}
    sc = r.get("scenarios") or {}
    if (s.get("proved_false") or 0) > 0 or (sc.get("unwanted_happening_on_the_store_as_built") or 0) > 0 or (sc.get("unwanted_happening_on_the_frozen_core") or 0) > 0:
        tone = "bad"
    elif (s.get("stuck") or 0) > 0 or (s.get("found_weak_last_round") or 0) > 0:
        tone = "partial"
    else:
        tone = "good"
    chips = []
    numbers = sorted(x for xs in (r.get("laws_by_lean_level") or {}).values() for x in xs)
    for x in numbers:
        chips.append(chip(f"{x}", LAW_TONE_BY_RANK.get(law_rank_by_number.get(x), "none"), f"law {x}"))
    return {"lane": "law", "tone": tone, "status": n.get("status_line"), "chips": chips, "order": SECTION_ORDER.index(n["section"]) if n.get("section") in SECTION_ORDER else 99}


def finding_view(n):
    fk = n.get("finding_kind") or ""
    if fk == "a sentence of the conformance harness":
        tone = "good" if n.get("passed") else "bad"
    elif fk in ("a statement proved false", "a fault of the core found after the freeze", "history on the store as built", "a review finding"):
        tone = "bad"
    elif fk == "a statement found weak":
        tone = "partial"
    elif fk == "a red guard":
        tone = "fair"
    elif fk in ("a row of the ledger", "a point the law leaves open", "a planned attack"):
        tone = "open"
    else:
        tone = "none"
    return {"lane": n.get("layer") or "lean", "tone": tone, "status": f"{fk} · on: {n.get('on')}" if n.get("on") else fk}


def build_view(n):
    merged = n.get("merged") == "yes"
    return {
        "lane": "code",
        "tone": "good" if merged else ("partial" if n.get("built") == "yes" else "none"),
        "status": f"{n.get('branch')} at {n.get('head')} · built {n.get('built')}, merged {n.get('merged')}",
    }


def simple_view(n):
    k = kind(n)
    lane = n.get("layer") or ("method" if k in ("Study", "Protocol", "SourceDocument", "CoreEdition", "StoreAsBuilt") else "why")
    if k == "Word":
        return {"lane": lane, "tone": "none", "status": n.get("backing")}
    if k == "Want":
        chips = [chip("struck", "none")] if n.get("status") == "struck" else []
        return {"lane": lane, "tone": "none", "status": " · ".join(x for x in (n.get("weight"), n.get("status")) if x), "chips": chips}
    if k in ("AskedQuestion", "OpenQuestion"):
        state = n.get("state") or ""
        return {"lane": lane, "tone": "none" if state.startswith("answered") or state == "folded" else "open", "status": state}
    if k == "CoreRequest":
        return {"lane": lane, "tone": "open", "status": f"owed by the core's next edition · reached by one person and her agents: {n.get('reach_short')}"}
    return {"lane": lane, "tone": "none"}


def main():
    doc = json.loads(SOURCE.read_text())
    g = doc["@graph"]
    nodes = [n for n in g if kind(n) in KINDS]
    law_rank = {n["@id"]: (n.get("lean") or {}).get("rank") for n in g if kind(n) == "Law"}
    law_rank_by_number = {n.get("number"): (n.get("lean") or {}).get("rank") for n in g if kind(n) == "Law"}
    open_by_law = {}
    for r in g:
        t = r.get("@type")
        if isinstance(t, list) and t[0] == "RelationInstance" and t[-1] == "addresses" and r.get("sense") == "leaves it open":
            open_by_law[r["source"]] = open_by_law.get(r["source"], 0) + 1

    for n in nodes:
        k = kind(n)
        if k == "Law":
            v = law_view(n, open_by_law, law_rank)
        elif k == "Statement":
            v = statement_view(n)
        elif k == "Scenario":
            v = scenario_view(n, law_rank)
        elif k == "SectionQuestion":
            v = section_view(n, law_rank_by_number)
        elif k == "Finding":
            v = finding_view(n)
        elif k == "Build":
            v = build_view(n)
        else:
            v = simple_view(n)
        n["view"] = {key: val for key, val in v.items() if val not in (None, [], "")}

    sections = sorted((n for n in g if kind(n) == "SectionQuestion"), key=lambda n: SECTION_ORDER.index(n["section"]))
    made = doc.get("made_from") or {}
    commit = (made.get("commit") or "")[:8]
    doc["view"] = {
        "title": f"Laws of Waist 1 · fifth pass · {commit}",
        "made_from": {"commit": made.get("commit"), "by": "src/proposal/waist1-laws-graph-2026-12-16/part-2/make/view.py", "graph": "part-1/graph.mira.jsonld"},
        "lanes": LANES,
        "unit": {"kind": "Law", "order": "number", "label": "law"},
        "overview": {"kind": "SectionQuestion", "label": "Sections of the laws"},
        "groups": [{"id": n["section"], "label": f"{n['section']} · {n.get('name')}", "question": n.get("question")} for n in sections],
        "kinds": KINDS,
        "tones": TONES,
        "tone_meaning": TONE_MEANING,
        "ties": {"label": "sense", "drawn": "stated is false: a session drew the tie; the source does not state it"},
    }
    OUT.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    print(f"wrote {OUT.relative_to(PART2)}: {len(nodes)} nodes with a view, {len(sections)} groups")


if __name__ == "__main__":
    sys.exit(main())
