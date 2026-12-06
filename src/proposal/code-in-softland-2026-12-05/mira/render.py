"""Render the graph of MIRA records as one page.

Every record that a reader sees on the page is taken from the graph that
`build.py` has just checked: nothing here holds a claim, an observation or a
number of its own. The page's own sentences (what MIRA is, where it fits) are
in `template.html`.
"""
import html
import json

E = html.escape

# MIRA's record, and the schema's own words for it (mira.yaml; mira.ttl where the yaml has none).
WORDS = [
    ("Question", "Scientific unknowns that we want to make known, and are addressable by the systematic application of research methods"),
    ("Claim", "Atomic, generalized assertions about the world that (propose to) answer research questions"),
    ("Evidence", "A specific empirical observation from a particular application of a research method"),
    ("Study", "A scientific study that leads to evidence"),
    ("Protocol", "A Protocol that a Study follows."),
    ("Request", "A request for a Study that may elucidate a Claim"),
    ("SourceDocument", "Some research source document that reports/generates evidence, like a book, conference paper, or journal article"),
]
GROUPS = [
    ("takes", "What the account takes from the runs", "Claims of the account. Each says how firm it is."),
    ("guesses", "Guesses written before the runs", "Each was written before its run. The count under a guess is of observations, and it is no verdict."),
    ("drafted", "Sentences drafted for a next sheet", "Each could turn out false. Sid picks, changes or throws out."),
    ("proposals", "Proposals of the session", "Things to do, written as claims. Each is Sid's to turn."),
]
ROLE = {"sup": "supports", "opp": "opposes", "abt": "speaks to"}
BOILER = ("This is the short form of the account's page; the notebook has it in full.",)


def kind(rec):
    return rec["@type"].replace("mira:", "")


def anchor(rid):
    """A record's id as an id of the page: letters, digits and hyphens."""
    return "r-" + "".join(c if c.isalnum() else "-" for c in rid.lstrip("#"))


def render(graph, view, template, art):
    recs = {r["@id"]: r for r in graph["@graph"]}
    order = [r["@id"] for r in graph["@graph"]]
    lines = view["lines"]

    # how each observation bears on each claim
    bearing = {}
    grounded = {}
    for rid in order:
        r = recs[rid]
        if kind(r) != "Evidence":
            continue
        grounded[r["is_grounded_in"]] = grounded.get(r["is_grounded_in"], 0) + 1
        sup, opp = r.get("supports", []), r.get("opposes", [])
        for c in sup:
            bearing.setdefault(c, []).append((rid, "sup"))
        for c in opp:
            bearing.setdefault(c, []).append((rid, "opp"))
        c = r["observationStatement"]
        if c not in sup and c not in opp:
            bearing.setdefault(c, []).append((rid, "abt"))
    rests = {}           # a claim -> the claims that support it
    for rid in order:
        r = recs[rid]
        if kind(r) == "Claim":
            for c in r.get("supports", []):
                rests.setdefault(c, []).append(rid)

    def path_of(url):
        return url[len(art):] if url.startswith(art) else url

    def where(eid):
        """The file an observation rests on, as a link to its lines."""
        url = recs[eid]["observationBase"]
        ls = lines.get(eid)
        label = path_of(url)
        href = url
        if ls:
            a, b = ls[0], ls[-1]
            href = url + ("?plain=1" if url.endswith(".md") else "") + f"#L{a}"
            if a == b:
                label += f", line {a}"
            elif b - a < 30:
                href += f"-L{b}"
                label += f", lines {a} to {b}"
            else:
                label += ", lines " + ", ".join(str(i) for i in ls[:-1]) + f" and {b}"
        return f'<a href="{E(href)}">{E(label)}</a>'

    def note_of(eid):
        """An observation's note, without the pointer to its lines (the link carries it)."""
        text = recs[eid].get("content", "")
        cut = text.find("In the file: line")
        return (text[:cut] if cut >= 0 else text).strip()

    def evidence_li(eid, role):
        r = recs[eid]
        note = note_of(eid)
        study = recs[r["is_grounded_in"]]["title"]
        out = [f'<li><span class="mark {role}">{ROLE[role]}</span><div class="body">',
               f'<p>{E(r["title"])}</p>']
        if note:
            out.append(f'<p class="note">{E(note)}</p>')
        out.append(f'<p class="src"><span class="rel">is_grounded_in</span> {E(study)} · '
                   f'<span class="rel">observationBase</span> {where(eid)} · <span class="id">{E(eid)}</span></p>')
        out.append("</div></li>")
        return "".join(out)

    def qname(qid):
        r = recs[qid]
        if r.get("has_container") == "#sheet-1":
            return f"line {qid[2:]} of the sheet"
        return f"the open question “{r['title']}”"

    def claim_card(cid, group):
        r = recs[cid]
        bears = bearing.get(cid, [])
        out = [f'<article class="claim{"" if bears else " bare"}" id="{anchor(cid)}">',
               '<div class="meta"><span class="tag">Claim</span>'
               f'<span class="id">{E(cid)}</span>'
               f'<span class="sub"><span class="rel">addresses</span> '
               + E(" and ".join(qname(q) for q in r["addresses"])) + "</span></div>",
               f'<h4>{E(r["title"])}</h4>']
        content = r.get("content", "")
        if group == "takes":
            detail, _, how = content.partition(" How firm: ")
            out.append(f'<p class="detail">{E(detail)}</p>')
            out.append(f'<p class="how"><b>How firm.</b> {E(how)}</p>')
        elif group == "guesses":
            rest = content.split("written before its run.", 1)[-1]
            for b in BOILER:
                rest = rest.replace(b, "")
            if rest.strip():
                out.append(f'<p class="how">{E(rest.strip())}</p>')
            n = {k: sum(1 for _, role in bears if role == k) for k in ROLE}
            out.append('<div class="tally">'
                       f'<span><span class="mark sup">{n["sup"]} support</span></span>'
                       f'<span><span class="mark opp">{n["opp"]} oppose</span></span>'
                       f'<span><span class="mark abt">{n["abt"]} settle nothing</span></span></div>')
        else:
            out.append(f'<p class="how">{E(content)}</p>')
        if cid in rests:
            out.append('<p class="how"><span class="rel">supportedBy</span> '
                       + "; ".join(f'<span class="id">{E(c)}</span> {E(recs[c]["title"])}' for c in rests[cid]) + "</p>")
        if bears:
            out.append('<ul class="ev">' + "".join(evidence_li(e, role) for e, role in bears) + "</ul>")
        elif group == "takes":
            out.append('<p class="none">No observation stands under this claim.</p>')
        out.append("</article>")
        return "".join(out)

    # ------------------------------------------------------------ sections
    sections = []
    for sec in view["sections"]:
        q = recs[sec["q"]]
        n_ev = len({e for g, *_ in GROUPS for c in sec[g] for e, _ in bearing.get(c, [])})
        counts = [f'{len(sec["takes"])} claims of the account', f'{len(sec["guesses"])} guesses']
        if sec["drafted"]:
            counts.append(f'{len(sec["drafted"])} drafted')
        if sec["proposals"]:
            counts.append(f'{len(sec["proposals"])} proposals')
        counts.append(f"{n_ev} observations")
        out = [f'<section class="q" id="line-{sec["n"]}">',
               '<div class="qhead">'
               f'<div class="tag">Question · line {sec["n"]} of Sid\'s sheet, word for word · '
               f'<span class="id">{E(sec["q"])}</span></div>'
               f'<h2>{E(q["title"])}</h2>'
               f'<p class="sub">{E(" · ".join(counts))}</p></div>']
        for g, title, sub in GROUPS:
            if not sec[g]:
                continue
            out.append(f'<div class="group"><h3>{E(title)} <small>{E(sub)}</small></h3>')
            out += [claim_card(c, g) for c in sec[g]]
            out.append("</div>")
        out.append("</section>")
        sections.append("".join(out))

    # --------------------------------------------------------------- chain
    e = recs["#e-share"]
    guess = recs[e["opposes"][0]]
    q = recs[guess["addresses"][0]]
    study = recs[e["is_grounded_in"]]
    proto = recs[study["follows"][0]]
    also = recs[e["supports"][0]]

    def node(tag, rid, text, hit=False):
        return (f'<div class="node{" hit" if hit else ""}"><div class="tag">{E(tag)} · <span class="id">{E(rid)}</span></div>'
                f'<p>{text}</p></div>')

    def edge(name, way):
        return f'<div class="edge"><span class="rel">{name}</span> <span class="sub">{E(way)}</span></div>'

    chain = "".join([
        '<div class="chain">',
        node("Question", guess["addresses"][0], E(q["title"])),
        edge("addresses", "the claim below addresses this question"),
        node("Claim, a guess written before the run", e["opposes"][0], E(guess["title"])),
        edge("opposes", "the observation below opposes this claim"),
        node("Evidence", "#e-share", E(e["title"]), hit=True),
        edge("observationBase", "the data it rests on"),
        node("A file of the run", "", where("#e-share")),
        edge("is_grounded_in", "the study that the observation came from"),
        node("Study", e["is_grounded_in"], E(study["title"])),
        edge("follows", "the protocol that the study followed"),
        node("Protocol", "", f'<a href="{E(study["follows"][0])}">{E(proto["title"])}</a>'),
        "</div>",
        f'<p class="sub">Also: <span class="rel">supports</span> <span class="id">{E(e["supports"][0])}</span> {E(also["title"])}</p>',
    ]).replace(' · <span class="id"></span>', "")

    # --------------------------------------------------------- the mapping
    c = view["counts"]
    here = {
        "Question": "The six lines of Sid's sheet, word for word, and seven questions that the night left open.",
        "Claim": (f"Four groups, kept apart: what the account takes from the runs ({view['takes']}), the guesses written "
                  "before the runs (29), sentences drafted for a next sheet (3) and the session's proposals (4)."),
        "Evidence": "One observation each, in the past tense, with the file it rests on and the lines.",
        "Study": f"A run, a count or a reader's check. {view['run']} ran; {len(view['planned'])} are asked for and were not run.",
        "Protocol": "What was written before a run: the procedure, each builder's brief, the trial's tasks.",
        "Request": "What comes next, each naming the claim that it would test.",
        "SourceDocument": "The report and the notebook.",
    }
    maprows = "".join(
        f'<tr><td><b>{E(t)}</b></td><td class="words">“{E(w)}”</td><td class="here">{E(here[t])}</td>'
        f'<td class="num">{c[t]}</td></tr>' for t, w in WORDS)

    # ------------------------------------------------------------ requests
    reqs = []
    for rid in view["requests"]:
        r = recs[rid]
        out = [f'<article class="claim bare" id="{anchor(rid)}">',
               f'<div class="meta"><span class="tag">Request</span><span class="id">{E(rid)}</span></div>',
               f'<h4>{E(r["title"])}</h4>', f'<p class="detail">{E(r.get("content", ""))}</p>']
        for t in r["request_target"]:
            out.append(f'<p class="how"><span class="rel">request_target</span> <span class="id">{E(t)}</span> {E(recs[t]["title"])}</p>')
        for s in r.get("request_for", []):
            out.append(f'<p class="how"><span class="rel">request_for</span> <span class="id">{E(s)}</span> '
                       f'{E(recs[s]["title"])}. {E(recs[s].get("content", ""))}</p>')
        out.append("</article>")
        reqs.append("".join(out))

    # ------------------------------------------------------ open questions
    opens = []
    for qid in view["open"]:
        r = recs[qid]
        by = [cid for cid in order if kind(recs[cid]) == "Claim" and qid in recs[cid]["addresses"]]
        out = [f'<article class="claim bare" id="{anchor(qid)}">',
               f'<div class="meta"><span class="tag">Question</span><span class="id">{E(qid)}</span></div>',
               f'<h4>{E(r["title"])}</h4>', f'<p class="detail">{E(r.get("content", ""))}</p>']
        if by:
            out.append('<p class="how"><span class="rel">addressedBy</span> '
                       + "; ".join(f'<span class="id">{E(cid)}</span> {E(recs[cid]["title"])}' for cid in by) + "</p>")
        else:
            out.append('<p class="none">No claim addresses it.</p>')
        out.append("</article>")
        opens.append("".join(out))

    # ------------------------------------------------------------- studies
    rows = []
    for sid in view["studies"]:
        r = recs[sid]
        text, _, results = r["content"].partition(" Results: ")
        follows = "<br>".join(f'<a href="{E(p)}">{E(path_of(p))}</a>' for p in r.get("follows", []))
        rows.append(f'<tr id="{anchor(sid)}"><td class="here"><b>{E(r["title"])}</b><br><span class="id">{E(sid)}</span></td>'
                    f'<td class="here">{E(text)} <a href="{E(results)}">Results</a></td>'
                    f'<td class="follows">{follows}</td><td class="num">{grounded.get(sid, 0)}</td></tr>')

    sample = {k: v for k, v in recs["#e-share"].items()}
    navlines = "".join(f'<button type="button" data-to="line-{s["n"]}">Line {s["n"]}</button>' for s in view["sections"])
    t = view["tally"]
    fill = {
        "records": view["records"], "claims": c["Claim"], "evidence": c["Evidence"], "run": view["run"],
        "asked": len(view["planned"]), "protocols": c["Protocol"], "requests": c["Request"],
        "navlines": navlines, "maprows": maprows, "chain": chain, "sections": "\n".join(sections),
        "requests_html": "".join(reqs), "open_html": "".join(opens), "studyrows": "".join(rows),
        "g_sup": t["supported"], "g_opp": t["opposed"], "g_mixed": t["mixed"], "g_con": t["construction"],
        "without_n": {1: "One", 2: "Two", 3: "Three", 4: "Four"}.get(len(view["without"]), str(len(view["without"]))),
        "takes": view["takes"], "commit": view["commit"],
        "literal": view["checked"]["literal"], "form": view["checked"]["form"],
        "worked": view["checked"]["worked"], "bare": view["checked"]["bare"], "lined": len(lines),
        "sample": E(json.dumps(sample, ensure_ascii=False, indent=1)),
    }
    page = template
    for k, v in fill.items():
        page = page.replace("{{" + k + "}}", str(v))
    if "{{" in page:
        raise SystemExit("the template has a field that the page does not fill: " + page[page.index("{{"):][:40])
    return page.replace("/*GRAPH*/", json.dumps(graph, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/"))
