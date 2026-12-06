#!/usr/bin/env python3
"""Makes page/index.html from page/template.html and the page's data.

  python3 -I page/build.py        (from the experiment's folder)

The data has two sources. `collected.json` is made by `collect.clj` from the
runs' EDN files (the one file as the store gave it back). Everything else is
typed in `content.py` from the runs' RESULT files, each figure with the file
it came from, and arranged by `frame.py` as an experiment's account: a
question for each line of the sheet. Nothing is computed here but the layout
of what those hold.
"""
import json, os, sys

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
import frame  # noqa: E402  (the questions, over content.py's typed figures)


def one_file(c):
    o = c[":one-file"]
    text = o[":text"]

    def facts_of(read, order):
        places = read[":read"][":places"]
        out = []
        for key, p in places.items():
            k = json.loads("[" + key[1:-1].replace('" "', '", "') + "]")[1]
            v = p[":value"]
            lane_act, i = p[":fact"]
            meta = "stamp %s · fact %s of act %s…" % (p[":stamp"], i, lane_act[1][:8])
            out.append({"k": k, "v": v, "meta": meta,
                        "bytes": len(v.encode("utf-8")) if isinstance(v, str) else None})
        out.sort(key=lambda f: order.index(f["k"]) if f["k"] in order else 99)
        return out

    a = o[":cut-a"]
    cut_a = facts_of(a[":reads"][0], [":file/path", ":file/blob", ":file/bytes", ":file/text"])
    b = o[":cut-b"]
    file_e = b[":facts"][0][":e"]
    parts = []
    for r in b[":reads"]:
        if r[":entity"] == file_e:
            continue
        fs = facts_of(r, [":part/of", ":part/order", ":part/kind", ":part/name", ":part/text"])
        d = {f["k"]: f["v"] for f in fs}
        t = d[":part/text"]
        parts.append({"kind": d[":part/kind"], "name": d.get(":part/name"), "order": d[":part/order"],
                      "bytes": len(t.encode("utf-8")), "text": t, "facts": fs})
    parts.sort(key=lambda p: p["order"])
    assert "".join(p["text"] for p in parts) == text, "the parts do not tile the file"
    pick = next((i for i, p in enumerate(parts) if p["name"] == "next-stamp"), 0)
    return {"path": o[":path"], "blob": o[":blob"], "bytes": len(text.encode("utf-8")), "text": text,
            "cutA": cut_a, "parts": parts, "pick": pick}


def main():
    c = json.load(open(os.path.join(here, "collected.json"), encoding="utf-8"))
    data = frame.data()
    of = one_file(c)
    of.update(data["oneFile"])
    data["oneFile"] = of
    blob = json.dumps(data, ensure_ascii=False).replace("</", "<\\/")
    tpl = open(os.path.join(here, "template.html"), encoding="utf-8").read()
    assert "/*DATA*/" in tpl
    out = tpl.replace("/*DATA*/", blob)
    open(os.path.join(here, "index.html"), "w", encoding="utf-8").write(out)
    open(os.path.join(here, "data.json"), "w", encoding="utf-8").write(json.dumps(data, ensure_ascii=False, indent=1))
    print("index.html", len(out.encode("utf-8")), "bytes;", len(data["experiments"]), "questions;",
          sum(len(p.get("expected") or []) for e in data["experiments"] for p in e["parts"]), "guesses placed;",
          sum(len(p.get("figures") or []) for e in data["experiments"] for p in e["parts"])
          + sum(len(b["figures"]) for b in data["blocks"]), "figures;",
          len(of["parts"]), "parts of the one file")


if __name__ == "__main__":
    main()
