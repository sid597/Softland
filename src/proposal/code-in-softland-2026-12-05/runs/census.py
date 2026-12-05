import subprocess, sys, os, collections
root = sys.argv[1]
files = subprocess.run(["git","-C",root,"ls-files","-z"],capture_output=True).stdout.split(b"\0")
files = [f.decode() for f in files if f]
LIMIT = 65536
ESC = set(b'\n\t\r"\\\f\b')
rows = []
for f in files:
    p = os.path.join(root, f)
    if os.path.islink(p):
        rows.append((f, "link", 0, 0, False)); continue
    b = open(p, "rb").read()
    try:
        b.decode("utf-8"); text = (b"\0" not in b)
    except UnicodeDecodeError:
        text = False
    store = len(b) + 2 + sum(1 for c in b if c in ESC) if text else None
    ext = os.path.splitext(f)[1].lstrip(".").lower() or "(none)"
    rows.append((f, ext, len(b), store, text))
def kind(ext):
    if ext in ("clj","cljc","cljs"): return "clojure"
    if ext == "md": return "markdown"
    if ext == "edn": return "edn"
    return "other"
tot = collections.defaultdict(lambda: [0,0,0,0,0,0])  # files, bytes, text files, text bytes, fit files, fit bytes
for f, ext, n, store, text in rows:
    for key in ("ALL", kind(ext) if text or ext in ("clj","cljc","cljs","md","edn") else "binary", "top:" + f.split("/")[0]):
        t = tot[key]; t[0]+=1; t[1]+=n
        if text:
            t[2]+=1; t[3]+=n
            if store <= LIMIT: t[4]+=1; t[5]+=n
print(f"{'group':28} {'files':>6} {'MB':>8} {'text':>6} {'fit<=64KiB':>10} {'fit% files':>10} {'fit% bytes':>10}")
for key in sorted(tot, key=lambda k: (k.startswith('top:'), -tot[k][1])):
    t = tot[key]
    if key.startswith("top:") and t[0] < 15: continue
    print(f"{key:28} {t[0]:6d} {t[1]/1e6:8.2f} {t[2]:6d} {t[4]:10d} {100*t[4]/t[0]:9.1f}% {100*t[5]/max(t[1],1):9.1f}%")
big = sorted([r for r in rows if r[4] and r[3] > LIMIT and kind(r[1]) in ("clojure",)], key=lambda r:-r[2])
print("\nclojure files over the limit as one value:", len(big))
for r in big[:12]: print(f"  {r[2]:8d}  {r[0]}")
bigmd = [r for r in rows if r[4] and r[3] > LIMIT and r[1]=="md"]
print("markdown files over the limit as one value:", len(bigmd))
nontext = collections.Counter(r[1] for r in rows if not r[4])
print("not text (no value form):", sum(nontext.values()), dict(nontext.most_common(12)))
