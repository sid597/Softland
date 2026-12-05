#!/usr/bin/env python3
"""Where the read path's pure proof spends its time: the JVM's own sampler.

  python3 -I runs/pass-d/slow_proof_profile.py <samples.txt> <times.txt>

The proof was run once more at the subject, untouched, with the JVM's flight
recorder on (settings "profile", which ask for a sample of each running Java
thread every 10 ms: lib/jfr/profile.jfc of the JDK, jdk.ExecutionSample):

  clojure -J-XX:StartFlightRecording=filename=subject.jfr,settings=profile \
      -J-XX:FlightRecorderOptions=stackdepth=512 \
      -M:store <this folder>/slow-proof-each-test.clj > out.log 2> times.txt
  jfr print --events jdk.ExecutionSample --stack-depth 2048 subject.jfr > samples.txt

A sample is one stack of one thread at one moment. This program counts, over
the samples of the thread that runs the tests:
  - the frame at the top, by its package or namespace, and how many of those
    are the hashing and the comparing of Clojure's maps, vectors and keys;
  - the innermost frame that belongs to Softland (a class under
    softland.store), by namespace and by function;
  - how many stacks have a function of Softland's anywhere in them;
  - where the proof called into the store's source: the store's function
    nearest the proof in the stack. This is the fairer cut. The proof keeps
    its tables in sorted maps whose order is the store's `rows/before?`, so
    when its player looks a world up in its set of worlds seen, the
    innermost frame of Softland's is the store's and the work is the
    player's;
  - what the proof's player `every-order` was calling: `contains?` and
    `conj` there are its set of worlds seen;
  - the same, for each of the slow tests, by the time of the sample.
A share of samples is a share of the time in which the thread was running
Java code; time spent waiting or in the collector's own threads is not in it.
The guess was written first: LOG.md, "Where the slow proof's time goes
(guess 29)". The guess took softland.store.permissions for the store's
source; it is a helper of the proofs under test-store, and the first table
counts it there.

Its first form read `jfr print --json`, which gives five frames of each
stack unless --stack-depth says otherwise. The first output therefore found
no frame of Softland's in 68% of the stacks. That table was wrong and is not
kept; the plain print with whole stacks is read here instead (the deepest
stack of the run has 241 frames).
"""
import collections, datetime, re, sys

samples_path, times_path = sys.argv[1], sys.argv[2]


def read(path):
    """Each jdk.ExecutionSample of jfr's plain print: seconds, thread, frames from the top."""
    events, cur, inside = [], None, False
    for line in open(path, encoding="utf-8", errors="replace"):
        s = line.strip()
        if s.startswith("jdk.ExecutionSample"):
            cur, inside = {"t": None, "thread": "?", "frames": []}, False
        elif cur is None:
            continue
        elif s.startswith("startTime = "):
            m = re.match(r"startTime = (\d\d):(\d\d):(\d\d)\.(\d+) \((\d{4})-(\d\d)-(\d\d)\)", s)
            h, mi, sec, frac, y, mo, d = m.groups()
            cur["t"] = datetime.datetime(int(y), int(mo), int(d), int(h), int(mi), int(sec),
                                         tzinfo=datetime.timezone.utc).timestamp() + float("0." + frac)
        elif s.startswith("sampledThread = "):
            cur["thread"] = re.match(r'sampledThread = "(.*)" \(javaThreadId', s).group(1)
        elif s.startswith("stackTrace = ["):
            inside = True
        elif inside and s == "]":
            inside = False
        elif inside and s:
            m = re.match(r"(.+)\.([^.(]+)\(.*\)(\s+line: -?\d+)?$", s)
            cur["frames"].append((m.group(1), m.group(2)) if m else ("?", s))
        elif s == "}":
            events.append(cur)
            cur = None
    return events


events = read(samples_path)


def when(e):
    return e["t"]


def frames(e):
    return e["frames"]


def clj(cls):
    """A Clojure class name as namespace/function, a Java one as it is."""
    if "$" in cls and (cls.startswith("softland.") or cls.startswith("clojure.")):
        ns, fn = cls.split("$", 1)
        fn = re.sub(r"__\d+$", "", re.split(r"\$", fn)[0])
        return ns.replace("_", "-"), fn.replace("_QMARK_", "?").replace("_BANG_", "!").replace("_STAR_", "*").replace("_", "-")
    return cls.rsplit(".", 1)[0] if "." in cls else cls, cls.rsplit(".", 1)[-1]


by_thread = collections.Counter(e["thread"] for e in events)
main = by_thread.most_common(1)[0][0]
mine = sorted((e for e in events if e["thread"] == main), key=when)
print(f"samples: {len(events):,} in all; {len(mine):,} of the thread that runs the tests (\"{main}\")")
print("samples by thread:", ", ".join(f"{t} {n:,}" for t, n in by_thread.most_common(5)))

# the tests, by time: the first sample is taken as the start of the JVM's running code
tests = []
for line in open(times_path, encoding="utf-8"):
    m = re.match(r"TIME\t(\S.*?)\t\s*([\d.]+)", line)
    if m:
        tests.append((m.group(1), float(m.group(2))))
ends, t = [], when(mine[0]) - 0.0
total = sum(d for _, d in tests)
last = when(mine[-1])
t = last - sum(d for n, d in tests if not n.startswith("("))        # the tests end where the samples end
for n, d in tests:
    if n.startswith("("):
        continue
    ends.append((n, t, t + d))
    t += d


def test_of(ts):
    for n, a, b in ends:
        if a <= ts < b:
            return n
    return "(before the tests)" if ts < ends[0][1] else ends[-1][0]


def table(title, counter, n, top=14, rest=True):
    print()
    print(title)
    print("| | samples | share |")
    print("|---|---:|---:|")
    for k, v in counter.most_common(top):
        print(f"| {k} | {v:,} | {100 * v / n:.1f}% |")
    left = n - sum(v for _, v in counter.most_common(top))
    if rest and left:
        print(f"| everything else | {left:,} | {100 * left / n:.1f}% |")


PROOFS = {"softland.store.read-path-pure-proof", "softland.store.permissions"}    # both under test-store
HASHING = {"hasheq", "dohasheq", "hash", "hashCode", "hashOrdered", "hashUnordered", "mixCollHash", "hashInt",
           "hashLong", "hashCombine", "hashUnencodedChars", "fmix", "mixK1", "mixH1"}
COMPARING = {"equiv", "doEquiv", "equals", "doEquals", "pcequiv"}


W_NONE, W_PROOF, W_SRC = ("no frame of Softland's in the stack", "the proof and its helper (test-store)",
                           "the store's source (src-store)")


def whose_of(ns):
    return W_NONE if ns.startswith("(") else W_PROOF if ns in PROOFS else W_SRC


def top_kind(cls, meth):
    """What the frame at the top is doing, where its name says so."""
    if cls == "clojure.lang.Murmur3" or meth in HASHING:
        return "hashing"
    if meth in COMPARING:
        return "comparing for equality"
    if cls == "clojure.lang.PersistentArrayMap" and meth == "indexOf":
        return "finding a key in a small map (PersistentArrayMap.indexOf)"
    return None


top_ns, inner_ns, inner_fn, top_fn, any_ns, any_fn, chains, kinds, entry, pairs, calling = (collections.Counter() for _ in range(11))
kind_whose = collections.defaultdict(collections.Counter)
per_test_ns = collections.defaultdict(collections.Counter)
per_test_fn = collections.defaultdict(collections.Counter)
per_test_whose = collections.defaultdict(collections.Counter)
per_test_n = collections.Counter()
empty = rights_any = store_any = 0
RIGHTS_IN_SOURCES = {"softland.store.read-path.sources/" + f for f in ("lane-standing", "snapshot-matches?", "entry-matches?")}
for e in mine:
    fr = frames(e)
    if not fr:
        empty += 1
        continue
    ns0, fn0 = clj(fr[0][0])
    top_ns[ns0] += 1
    top_fn[f"{ns0}/{fn0}" if fr[0][0].startswith(("softland.", "clojure.")) and "$" in fr[0][0] else f"{fr[0][0]}.{fr[0][1]}"] += 1
    mine_fr = []                                    # Softland's functions of this stack, from the top, repeats folded
    for c, m in fr:
        if c.startswith("softland."):
            name = "/".join(clj(c))
            if not mine_fr or mine_fr[-1] != name:
                mine_fr.append(name)
    if mine_fr:
        ns, fn = mine_fr[0].split("/", 1)
    else:
        ns, fn = "(no frame of Softland's)", ""
    inner_ns[ns] += 1
    inner_fn[f"{ns}/{fn}"] += 1
    for name in set(mine_fr):
        any_fn[name] += 1
    store_any += any(x.split("/", 1)[0] not in PROOFS for x in mine_fr)
    rights_any += any(x.startswith("softland.store.read-path.lanes/") or x in RIGHTS_IN_SOURCES
                      or ("rights" in x.split("/", 1)[1] and x.split("/", 1)[0] not in PROOFS) for x in mine_fr)
    for name in {x.split("/", 1)[0] for x in mine_fr}:
        any_ns[name] += 1
    chains["  <  ".join(mine_fr[:4]) if mine_fr else "(no frame of Softland's)"] += 1
    pairs["  <  ".join(mine_fr[:2]) if mine_fr else "(no frame of Softland's)"] += 1
    # the store's function nearest the proof: the last of the store's functions that lead the list
    lead = []
    for name in mine_fr:
        if name.split("/", 1)[0] in PROOFS:
            break
        lead.append(name)
    entry["(the proof's own code: no function of the store's above it)" if mine_fr and not lead else
          "(no frame of Softland's)" if not mine_fr else
          lead[-1] + ("" if len(lead) < len(mine_fr) else "  (no function of the proof's below it)")] += 1
    # what the proof's player was calling: the frame just above the innermost frame of every-order
    at = next((i for i, (c, m) in enumerate(fr) if c.startswith("softland.store.read_path_pure_proof$every_order")), None)
    if at is None:
        calling["(the player every-order is not in the stack)"] += 1
    elif at == 0:
        calling["(nothing: every-order itself is at the top)"] += 1
    else:
        c, m = fr[at - 1]
        calling["/".join(clj(c)) if "$" in c and c.startswith(("softland.", "clojure.")) else f"{c}.{m}"] += 1
    k = top_kind(*fr[0])
    if k:
        kinds[k] += 1
        kind_whose[k][whose_of(ns)] += 1
    tname = test_of(when(e))
    per_test_n[tname] += 1
    per_test_ns[tname][ns] += 1
    per_test_fn[tname][f"{ns}/{fn}"] += 1
    per_test_whose[tname][whose_of(ns)] += 1

n = sum(top_ns.values())
print(f"stacks with no frame at all, left out: {empty}; counted: {n:,}")
depths = sorted(len(frames(e)) for e in mine)
print(f"frames in a stack: the fewest {depths[0]}, the median {depths[len(depths) // 2]}, the most {depths[-1]}")
span = when(mine[-1]) - when(mine[0])
print(f"from the first sample to the last: {span:.0f} s, so one sample for each {1000 * span / len(mine):.1f} ms")

# whose the innermost frame of Softland's is: the store's source, or the proof and its helper
whose = collections.Counter()
for ns, v in inner_ns.items():
    whose[whose_of(ns)] += v
table("Whose the innermost frame of Softland's is", whose, n)
src = whose[W_SRC]
print()
print("Of the samples whose innermost frame of Softland's is the store's source, by namespace")
print("| | samples | share of those |")
print("|---|---:|---:|")
for ns, v in inner_ns.most_common():
    if whose_of(ns) == "the store's source (src-store)":
        print(f"| {ns} | {v:,} | {100 * v / src:.1f}% |")
table("The frame at the top of the stack, by namespace or package", top_ns, n)
table("The frame at the top of the stack, by function or method", top_fn, n, 20)
softland_top = sum(v for k, v in top_ns.items() if k.startswith("softland."))
print()
print(f"The frame at the top is Softland's own in {softland_top:,} samples ({100 * softland_top / n:.1f}%), "
      f"and Clojure's or Java's in {n - softland_top:,} ({100 * (n - softland_top) / n:.1f}%).")
print()
print("What the frame at the top is doing, where its name says so, and whose the innermost frame of Softland's is")
print("| | samples | share of all | the store's source | the proof and its helper | no frame of Softland's |")
print("|---|---:|---:|---:|---:|---:|")
for k, v in kinds.most_common():
    w = kind_whose[k]
    print(f"| {k} | {v:,} | {100 * v / n:.1f}% | {w[W_SRC]:,} | {w[W_PROOF]:,} | {w[W_NONE]:,} |")
both = kinds["hashing"] + kinds["comparing for equality"]
print(f"| hashing and comparing together | {both:,} | {100 * both / n:.1f}% | | | |")
table("The innermost frame of Softland's, by namespace", inner_ns, n)
table("The innermost frame of Softland's, by function", inner_fn, n, 24)
table("Stacks with a function of this namespace anywhere in them (a stack counts once for each namespace)", any_ns, n, 20, rest=False)
table("Stacks with this function anywhere in them (a stack counts once for each function)", any_fn, n, 40, rest=False)
print()
print(f"Stacks with a function of the store's source anywhere in them: {store_any:,} ({100 * store_any / n:.1f}%).")
print(f"Stacks with the store's code that works out rights anywhere in them (a function of the namespace lanes; "
      f"lane-standing, snapshot-matches? or entry-matches? of sources; or a function of the store's with \"rights\" "
      f"in its name): {rights_any:,} ({100 * rights_any / n:.1f}% of all, {100 * rights_any / store_any:.1f}% of the line above).")
table("Where the proof called into the store's source: the store's function nearest the proof in the stack", entry, n, 16)
table("What the proof's player every-order was calling: the frame just above its innermost frame", calling, n, 14)
table("Softland's innermost function and the one of Softland's that called into it", pairs, n, 24)
table("Softland's functions of the stack, from the innermost outward, the first four", chains, n, 24)
for tname, cnt in per_test_n.most_common(4):
    table(f"In the test {tname} ({cnt:,} samples): whose the innermost frame of Softland's is", per_test_whose[tname], cnt, 3)
    table(f"The same test: the innermost frame of Softland's, by namespace", per_test_ns[tname], cnt, 8)
    table(f"The same test, by function", per_test_fn[tname], cnt, 10)
