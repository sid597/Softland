#!/usr/bin/env python3
"""Which source files each of the store's pure proofs loads, and how many
commits changed code in a file that the slow one loads.

  python3 -I runs/relations/reach.py          (from the experiment's folder)

One of the four pure proofs, the read path's, takes four and a half minutes
(runs/pass-d/slow-proof-times.txt). A proof can be moved by a change only in
a file that it loads. The guess was written first: LOG.md, "Which changes can
reach the slow proof (guess 25)".

Reads, and runs nothing:
  runs/relations/edges.edn.gz       the `require` edges of the kept trees at
                                    the subject (builder 2, from clj-kondo)
  runs/change-rate/changes.tsv.gz   one row for each change (builder 4)
  runs/trial/diffs/*.diff           what each agent changed in each task
  git                               the source files at the subject; which
                                    files each commit moved; when the proof
                                    was added

"Loads" is the proof's `require`s and theirs, as the subject has them. A
commit "can reach" a proof when it adds, removes or changes a part, other
than in its docstring or comments alone, in a source file that the proof
loads; a file moved since is followed to its name at the subject, and a file
that is gone at the subject counts as not loaded. What the proof loaded at
the time of an old commit is not known from what is kept: this holds old
commits against what the proof loads today.
"""
import collections, datetime, glob, gzip, re, subprocess

SUBJECT = "26937a0e"
SCOPE = ["src-store", "src-auth", "src-wire", "src-runtime", "src-command"]
PROOFS = [("the act's proof", "test-store/softland/store/act_proof.clj"),
          ("the pure proof", "test-store/softland/store/pure_proof.clj"),
          ("the read path's pure proof", "test-store/softland/store/read_path_pure_proof.clj"),
          ("the permission proof", "test-store/softland/store/permission_proof.clj")]
SLOW = PROOFS[2][1]
ROOT = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True).stdout.strip()


def git(*args):
    return subprocess.run(["git", "-C", ROOT] + list(args), capture_output=True, text=True, check=True).stdout


source = [p for p in git("ls-tree", "-r", "--name-only", SUBJECT, "--", *SCOPE).splitlines()
          if re.search(r"\.clj[cs]?$", p)]

requires = collections.defaultdict(set)
edge = re.compile(r'\{:as :requires, :from \{:path "([^"]+)", :ns [^}]+\}, :to \{:ns [^,}]+, :path "([^"]+)"\}\}')
with gzip.open("runs/relations/edges.edn.gz", "rt", encoding="utf-8") as f:
    for line in f:
        m = edge.match(line)
        if m:
            requires[m.group(1)].add(m.group(2))


def loads(start):
    seen, todo = set(), [start]
    while todo:
        for nxt in requires[todo.pop()]:
            if nxt not in seen:
                seen.add(nxt)
                todo.append(nxt)
    return seen


loaded = {path: loads(path) for _, path in PROOFS}
print(f"source files of the kept trees at the subject: {len(source)}")
print()
print("| proof | source files it loads | by tree | other files it loads (proofs' helpers) |")
print("|---|---:|---|---:|")
for name, path in PROOFS:
    src = sorted(p for p in loaded[path] if p in source)
    by_tree = collections.Counter(p.split("/")[0] for p in src)
    print(f"| {name} | {len(src)} of {len(source)} | {', '.join(f'{t} {n}' for t, n in sorted(by_tree.items())) or 'none'} | "
          f"{len(loaded[path]) - len(src)} |")
union = set().union(*loaded.values())
print(f"| the four together | {len([p for p in source if p in union])} of {len(source)} | | |")
by_tree_all = collections.Counter(p.split("/")[0] for p in source)
print()
print("the kept source by tree:", ", ".join(f"{t} {n}" for t, n in sorted(by_tree_all.items())))
slow_src = sorted(p for p in loaded[SLOW] if p in source)
print("store files that the read path's pure proof does not load:",
      ", ".join(sorted(p.split("softland/store/")[1] for p in source if p.startswith("src-store") and p not in loaded[SLOW])))

# other ways of loading code, by a search of the text at the subject
found = subprocess.run(["git", "-C", ROOT, "grep", "-n", "-E",
                        r"requiring-resolve|\(load |load-file|ns-resolve|find-var|\(resolve ", SUBJECT, "--",
                        "src-store", "test-store"], capture_output=True, text=True).stdout.splitlines()
print()
print(f"lines in src-store and test-store that name another way to load or find code: {len(found)}")
for line in found[:12]:
    print("   ", line.split(":", 1)[1][:150])

# a proof can also depend on a file that it reads as text, or on a namespace that it looks into
print()
for name, path in PROOFS:
    hits = subprocess.run(["git", "-C", ROOT, "grep", "-c", "-E",
                           r"slurp|io/resource|io/file|io/reader|ns-publics|ns-interns|all-ns|find-ns|the-ns",
                           SUBJECT, "--", path], capture_output=True, text=True).stdout.strip()
    print(f"{name}: lines that read a file as text or look into a namespace: {hits.rsplit(':', 1)[-1] if hits else 0}")


# the commits
def moves_of(sha):
    parent = subprocess.run(["git", "-C", ROOT, "rev-parse", "--verify", "-q", sha + "^"], capture_output=True, text=True)
    if parent.returncode != 0:
        return []
    out = git("diff-tree", "-r", "-M", "--name-status", "-z", "--no-commit-id", parent.stdout.strip(), sha, "--", *SCOPE)
    toks, i, acc = out.split("\0"), 0, []
    while i < len(toks):
        st = toks[i]
        if not st:
            i += 1
        elif st[0] in "RC":
            if st[0] == "R":
                acc.append((toks[i + 1], toks[i + 2]))
            i += 3
        else:
            i += 2
    return acc


commits, touched = [], collections.defaultdict(set)      # commit -> paths with a change that is not prose alone
with gzip.open("runs/change-rate/changes.tsv.gz", "rt", encoding="utf-8") as f:
    head = f.readline().rstrip("\n").split("\t")
    for line in f:
        r = dict(zip(head, line.rstrip("\n").split("\t")))
        if not commits or commits[-1][0] != r["commit"]:
            commits.append((r["commit"], datetime.datetime.fromisoformat(r["date"])))
        if r["what"] != "changed" or r["which"] == "code":
            touched[r["commit"]].add(r["path"])

later_name = {}                                           # a path -> its name after the next move
for sha, _ in commits:
    for old, new in moves_of(sha):
        later_name[old] = new


def name_at_subject(path):
    hops = 0
    while path in later_name and hops < 20:
        path, hops = later_name[path], hops + 1
    return path


added = git("log", "--diff-filter=A", "--format=%aI", "--", SLOW).split()
proof_added = datetime.datetime.fromisoformat(added[-1])
print()
print(f"the read path's pure proof was added on {proof_added.date()}")
print()
print("| commits | all | change code in a file the slow proof loads | change code only elsewhere | change prose alone |")
print("|---|---:|---:|---:|---:|")
for label, keep in (("all 96", lambda d: True), ("since the proof was added", lambda d: d >= proof_added)):
    n = reach = other = prose = 0
    for sha, when in commits:
        if not keep(when):
            continue
        n += 1
        paths = {name_at_subject(p) for p in touched[sha]}
        if not paths:
            prose += 1
        elif paths & loaded[SLOW]:
            reach += 1
        else:
            other += 1
    print(f"| {label} | {n} | {reach} ({100 * reach / n:.0f}%) | {other} | {prose} |")

# the trial
print()
print("| the trial's task | agent | code files changed | of them loaded by the slow proof | by any of the four |")
print("|---|---|---|---:|---:|")
for path in sorted(glob.glob("runs/trial/diffs/*.diff")):
    agent, task = re.match(r".*/([fs])-t(\d)\.diff", path).groups()
    files = sorted({m for m in re.findall(r"^\+\+\+ b/(\S+)", open(path, encoding="utf-8").read(), re.M)
                    if re.search(r"\.clj[cs]?$", m)})
    src = [p for p in files if p in source]
    print(f"| {task} | {'files' if agent == 'f' else 'store'} | {', '.join(p.split('/')[-1] for p in files)} | "
          f"{sum(p in loaded[SLOW] for p in src)} of {len(src)} source | {sum(p in union for p in src)} of {len(src)} |")
