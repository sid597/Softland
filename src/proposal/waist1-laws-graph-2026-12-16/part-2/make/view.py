"""How the laws graph is shown on the canvas: the view's own choices, kept apart from the graph.

Reads part-1's graph (`../part-1/graph.mira.jsonld`, which this script never changes) and writes
`waist1.canvas.mira.jsonld`: the same graph with one `view` block for the whole graph and one `view`
object on each node. The canvas (dg-tldraw-web-view) knows nothing of laws: it reads lanes, a unit kind,
an overview kind, groups, and per node a lane, a tone, a status line and chips. Every rule that turns
a fact of the graph into one of those is in this file, in the tables and functions below.

    python3 -I make/view.py            (from part-2/)

The tones are a small closed set the canvas colours, listed worst first: bad, partial, open, fair,
good, none. The canvas sorts the cards of a cell of the lanes in the order the view lists them.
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

# Worst first: the canvas sorts a cell's cards in this order, and the legend lists them so.
TONES = [
    {"id": "bad", "color": "#DC2626", "label": "proved false, failed, or happens though unwanted"},
    {"id": "partial", "color": "#D97706", "label": "not all checked, or checked and found weak"},
    {"id": "open", "color": "#4F46E5", "label": "not decided or not judged"},
    {"id": "fair", "color": "#65A30D", "label": "holds, with a reservation"},
    {"id": "good", "color": "#15803D", "label": "holds as far as it is checked"},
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
        "bad": "unwanted, and shown to happen (on main, on core edition 3, or on a build as reviewed)",
        "good": "as wanted, on laws stated and proved",
        "fair": "as wanted, on a law proved under a wider false statement",
        "partial": "as wanted, on laws not all proved, or not yet so on the frozen core; or the laws pull both ways",
        "open": "not judged",
    },
    "Want": {
        "partial": "inside waist 1, and no law carries it: a gap",
        "open": "whether a law carries it is not settled",
        "none": "a law carries it, or it is outside waist 1, held by others or struck",
    },
    "AskedQuestion": {"open": "not decided, or put off", "none": "answered, or put to him and let stand"},
    "OpenQuestion": {"open": "not decided, or put off", "none": "answered, or put to him and let stand"},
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

# The bands of the overview: which groups the canvas sets apart together, under what heading.
BAND_OF_SECTION = {**{x: "The sections of the laws, A to J" for x in "ABCDEFGHIJ"},
                   **{x: "The three theorems that cut across the sections" for x in "STU"}}

# The view's own group for what no section holds (part 1 gives such a node no `groups`), so that no
# card of a lane that is shown is left out of every lanes view. Its overview card is made here, not in
# part 1's graph, and says so.
OUTSIDE = {"id": "outside", "label": "Not in a section",
           "question": "What is in no section of the laws and in no theorem?",
           "band": "Outside the sections"}


def kind(n):
    t = n.get("@type")
    t = t if isinstance(t, list) else [t]
    return t[-1]


def chip(label, tone, title=None):
    c = {"label": label, "tone": tone}
    if title:
        c["title"] = title
    return c


def law_view(n, open_by_law, law_rank, laws_pass):
    lean = n.get("lean") or {}
    code = n.get("code") or {}
    chips = []
    if n.get("changed_in_the_last_pass"):
        said = (lean.get("law_changed_after_its_statements") or {}).get("says")
        chips.append(chip(f"changed in the {laws_pass or 'last'} pass", "open",
                          said or "its text changed after its Lean statements were written"))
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
    shown = st.get("shown_on_the_store_as_built") or st.get("shown_on_the_frozen_core") or st.get("shown_on_a_build_as_reviewed")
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
        tone = rank_tone if "possible" in by_law and not st.get("not_so_on_the_frozen_core") else "partial"
    else:
        tone = "open"
    chips = []
    if st.get("shown_on_the_store_as_built"):
        chips.append(chip("happens on main", "bad", "shown on the store as built (src-store on main)"))
    if st.get("shown_on_the_frozen_core"):
        chips.append(chip("happens on core ed. 3", "bad", "shown on the frozen core, edition 3"))
    if st.get("shown_on_a_build_as_reviewed"):
        chips.append(chip("happened on a build", "bad" if wanted == "no" else "none", "shown on a build as its review found it; see the scenario's status line"))
    if st.get("not_so_on_the_frozen_core"):
        chips.append(chip("not yet on core ed. 3", "partial", "wanted, and not yet so on the frozen core, edition 3"))
    if n.get("proposed"):
        chips.append(chip("proposed", "none", "a session's scenario: no finding shows it"))
    return {"lane": "product", "tone": tone, "status": n.get("status_line"), "chips": chips}


def section_view(n, law_rank_by_number, stated_laws, laws_pass):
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
    status = n.get("status_line")
    if not numbers and stated_laws:
        # A theorem's group holds no law: its chips are the laws its statements state, and its status
        # line says so in place of part 1's "0 laws".
        numbers = sorted(stated_laws)
        k = s.get("all") or 0
        status = (f"{k} statement{'s' if k != 1 else ''}: {s.get('proved') or 0} proved, {s.get('proved_false') or 0} false, "
                  f"{s.get('stuck') or 0} stuck · {'they state' if k != 1 else 'it states'} {len(numbers)} laws of the sections")
    for x in numbers:
        chips.append(chip(f"{x}", LAW_TONE_BY_RANK.get(law_rank_by_number.get(x), "none"), f"law {x}"))
    changed = r.get("laws_changed_in_the_last_pass") or []
    if changed:
        chips.append(chip(f"{len(changed)} changed in the {laws_pass or 'last'} pass", "open",
                          "laws " + ", ".join(str(x) for x in changed) + ": changed after their Lean statements were written"))
    return {"lane": "law", "tone": tone, "status": status, "chips": chips, "order": SECTION_ORDER.index(n["section"]) if n.get("section") in SECTION_ORDER else 99}


def finding_view(n):
    fk = n.get("finding_kind") or ""
    if fk == "a sentence of the conformance harness":
        tone = "good" if n.get("passed") else "bad"
    elif fk in ("a statement proved false", "a fault of the core found after the freeze", "history on the store as built",
                "a review finding", "a review of a build", "a trace worked by hand", "a seam of the machine"):
        tone = "bad"
    elif fk == "a statement found weak":
        tone = "partial"
    elif fk == "a red guard":
        tone = "fair"
    elif fk in ("a row of the ledger", "a point the law leaves open", "a planned attack", "a line of the laws"):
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
        no_law = n.get("no_law_kind")
        tone = {"a gap": "partial", "not settled": "open"}.get(no_law, "none")
        if no_law and no_law != "struck":
            chips.append(chip(f"no law: {no_law}", tone, n.get("no_law")))
        status = " · ".join(x for x in (n.get("weight"), n.get("status"), f"no law: {no_law}" if no_law else None) if x)
        return {"lane": lane, "tone": tone, "status": status, "chips": chips}
    if k in ("AskedQuestion", "OpenQuestion"):
        state = n.get("state") or ""
        settled = (state.startswith("answered") or state == "folded" or "he let it stand" in state
                   or state.startswith("stated to him, not stopped"))
        return {"lane": lane, "tone": "none" if settled else "open", "status": state}
    if k == "CoreRequest":
        return {"lane": lane, "tone": "open", "status": f"owed by the core's next edition · reached by one person and her agents: {n.get('reach_short')}"}
    return {"lane": lane, "tone": "none"}


def outside_group(g, nodes):
    """Put each node that is in no group, and whose lane is shown, in the view's own group, and make
    that group's overview card. Returns the card, or None when every such node has a group."""
    hidden = {lane["id"] for lane in LANES if lane.get("hidden")}
    members = [n for n in nodes if not n.get("groups") and kind(n) != "SectionQuestion"
               and (n.get("view") or {}).get("lane") not in hidden]
    if not members:
        return None
    for n in members:
        n["groups"] = [OUTSIDE["id"]]
    laws = {n["@id"] for n in g if kind(n) == "Law"}
    ids = {n["@id"] for n in members}
    tied = set()
    for r in g:
        t = r.get("@type")
        if isinstance(t, list) and t[0] == "RelationInstance":
            if r.get("source") in ids and r.get("destination") in laws:
                tied.add(r["source"])
            elif r.get("destination") in ids and r.get("source") in laws:
                tied.add(r["destination"])
    counts = {}
    for n in members:
        counts[KINDS[kind(n)]["label"]] = counts.get(KINDS[kind(n)]["label"], 0) + 1
    parts = " · ".join(f"{label}: {count}" for label, count in sorted(counts.items(), key=lambda kv: -kv[1]))
    reasons = {}
    for n in members:
        if n.get("no_law_kind"):
            reasons[n["no_law_kind"]] = reasons.get(n["no_law_kind"], 0) + 1
    status = f"{len(members)} cards in no section ({parts}). {len(tied)} of them {'ties' if len(tied) == 1 else 'tie'} to a law."
    if reasons:
        status += (f" {sum(reasons.values())} say why no law carries them: "
                   + " · ".join(f"{k} {v}" for k, v in sorted(reasons.items(), key=lambda kv: -kv[1])) + ".")
    rest = len(members) - len(tied) - sum(reasons.values())
    if rest > 0:
        status += f" The other {rest} tie to no law here: a tie may be missing, or a law."
    card = {
        "@id": "w1:view-outside",
        "@type": ["Question", "SectionQuestion"],
        "title": f"{OUTSIDE['label']}: {OUTSIDE['question']}",
        "question": OUTSIDE["question"],
        "stated": False,
        "made_by": "part-2/make/view.py, not part 1: the view's group for what no section holds",
        "groups": [OUTSIDE["id"]],
        "view": {"lane": "law", "tone": "none", "status": status, "order": len(SECTION_ORDER)},
    }
    return card, len(members)


def main():
    doc = json.loads(SOURCE.read_text())
    g = doc["@graph"]
    nodes = [n for n in g if kind(n) in KINDS]
    law_rank = {n["@id"]: (n.get("lean") or {}).get("rank") for n in g if kind(n) == "Law"}
    law_rank_by_number = {n.get("number"): (n.get("lean") or {}).get("rank") for n in g if kind(n) == "Law"}
    number_of = {n["@id"]: n.get("number") for n in g if kind(n) == "Law"}
    stated_laws = {}  # group -> law numbers that a statement of the group states
    group_of = {n["@id"]: n.get("groups") or [] for n in nodes}
    for r in g:
        t = r.get("@type")
        if isinstance(t, list) and t[0] == "RelationInstance" and t[-1] == "states" and r.get("destination") in number_of:
            for grp in group_of.get(r.get("source"), []):
                stated_laws.setdefault(grp, set()).add(number_of[r["destination"]])
    open_by_law = {}
    for r in g:
        t = r.get("@type")
        if isinstance(t, list) and t[0] == "RelationInstance" and t[-1] == "addresses" and r.get("sense") == "leaves it open":
            open_by_law[r["source"]] = open_by_law.get(r["source"], 0) + 1

    laws_pass = (doc.get("made_from") or {}).get("laws_pass")
    for n in nodes:
        k = kind(n)
        if k == "Law":
            v = law_view(n, open_by_law, law_rank, laws_pass)
        elif k == "Statement":
            v = statement_view(n)
        elif k == "Scenario":
            v = scenario_view(n, law_rank)
        elif k == "SectionQuestion":
            v = section_view(n, law_rank_by_number, stated_laws.get(n.get("section"), set()), laws_pass)
        elif k == "Finding":
            v = finding_view(n)
        elif k == "Build":
            v = build_view(n)
        else:
            v = simple_view(n)
        n["view"] = {key: val for key, val in v.items() if val not in (None, [], "")}

    sections = sorted((n for n in g if kind(n) == "SectionQuestion"), key=lambda n: SECTION_ORDER.index(n["section"]))
    outside, n_outside = outside_group(g, nodes) or (None, 0)
    made = doc.get("made_from") or {}
    commit = (made.get("commit") or "")[:8]
    groups = [{"id": n["section"], "label": f"{n['section']} · {n.get('name')}", "question": n.get("question"),
               "band": BAND_OF_SECTION.get(n["section"])} for n in sections]
    if outside:
        g.append(outside)
        groups.append({k: OUTSIDE[k] for k in ("id", "label", "question", "band")})
    doc["view"] = {
        "title": " · ".join(x for x in ("Laws of Waist 1", f"{laws_pass} pass" if laws_pass else None, commit) if x),
        "made_from": {"commit": made.get("commit"), "by": "src/proposal/waist1-laws-graph-2026-12-16/part-2/make/view.py", "graph": "part-1/graph.mira.jsonld"},
        "lanes": LANES,
        "unit": {"kind": "Law", "label": "law"},
        "group": {"label": "section", "plural": "sections"},
        "overview": {"kind": "SectionQuestion", "label": "Sections of the laws"},
        "groups": groups,
        "kinds": KINDS,
        "tones": TONES,
        "tone_meaning": TONE_MEANING,
        "ties": {"label": "sense", "drawn": "stated is false: a session drew the tie; the source does not state it"},
    }
    OUT.write_text(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    print(f"wrote {OUT.relative_to(PART2)}: {len(nodes)} nodes with a view, {len(groups)} groups"
          + (f", one of them the view's own, for the {n_outside} cards in no section" if outside else ""))


if __name__ == "__main__":
    sys.exit(main())
