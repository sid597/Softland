#!/usr/bin/env python3
"""Where the read path's pure proof spends its time: the JVM's own sampler.

  python3 -I runs/pass-d/slow_proof_profile.py <samples.json> <times.txt>

The proof was run once more at the subject, untouched, with the JVM's flight
recorder on (settings "profile": a sample of each running Java thread about
every 10 to 20 ms):

  clojure -J-XX:StartFlightRecording=filename=subject.jfr,settings=profile \
      -J-XX:FlightRecorderOptions=stackdepth=512 \
      -M:store <this folder>/slow-proof-each-test.clj > out.log 2> times.txt
  jfr print --json --events jdk.ExecutionSample subject.jfr > samples.json

A sample is one stack of one thread at one moment. This program counts, over
the samples of the thread that runs the tests:
  - the frame at the top, by its package or namespace;
  - the innermost frame that belongs to Softland (a class under
    softland.store), by namespace and by function;
  - the same, for each of the slow tests, by the time of the sample.
A share of samples is a share of the time in which the thread was running
Java code; time spent waiting or in the collector's own threads is not in it.
The guess was written first: LOG.md, "Where the slow proof's time goes
(guess 29)". The guess took softland.store.permissions for the store's
source; it is a helper of the proofs under test-store, and the first table
counts it there.
"""
import collections, datetime, json, re, sys

samples_path, times_path = sys.argv[1], sys.argv[2]
events = json.load(open(samples_path, encoding="utf-8"))["recording"]["events"]


def when(e):
    s = e["values"]["startTime"]
    m = re.match(r"(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)(\.\d+)?([+-]\d\d:\d\d|Z)", s)
    base = datetime.datetime.fromisoformat(m.group(1) + (m.group(3) if m.group(3) != "Z" else "+00:00"))
    return base.timestamp() + float(m.group(2) or 0)


def frames(e):
    st = e["values"].get("stackTrace") or {}
    out = []
    for f in st.get("frames", []):
        meth = f.get("method") or {}
        cls = (((meth.get("type") or {}).get("name")) or "?").replace("/", ".")
        out.append((cls, meth.get("name") or "?"))
    return out


def clj(cls):
    """A Clojure class name as namespace/function, a Java one as it is."""
    if "$" in cls and (cls.startswith("softland.") or cls.startswith("clojure.")):
        ns, fn = cls.split("$", 1)
        fn = re.sub(r"__\d+$", "", re.split(r"\$", fn)[0])
        return ns.replace("_", "-"), fn.replace("_QMARK_", "?").replace("_BANG_", "!").replace("_STAR_", "*").replace("_", "-")
    return cls.rsplit(".", 1)[0] if "." in cls else cls, cls.rsplit(".", 1)[-1]


by_thread = collections.Counter(e["values"]["sampledThread"]["javaName"] for e in events)
main = by_thread.most_common(1)[0][0]
mine = sorted((e for e in events if e["values"]["sampledThread"]["javaName"] == main), key=when)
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


def table(title, counter, n, top=14):
    print()
    print(title)
    print("| | samples | share |")
    print("|---|---:|---:|")
    for k, v in counter.most_common(top):
        print(f"| {k} | {v:,} | {100 * v / n:.1f}% |")
    rest = n - sum(v for _, v in counter.most_common(top))
    if rest:
        print(f"| everything else | {rest:,} | {100 * rest / n:.1f}% |")


top_ns, inner_ns, inner_fn, top_fn = (collections.Counter() for _ in range(4))
per_test_ns = collections.defaultdict(collections.Counter)
per_test_fn = collections.defaultdict(collections.Counter)
per_test_n = collections.Counter()
for e in mine:
    fr = frames(e)
    if not fr:
        continue
    ns0, fn0 = clj(fr[0][0])
    top_ns[ns0] += 1
    top_fn[f"{ns0}/{fn0}" if fr[0][0].startswith(("softland.", "clojure.")) and "$" in fr[0][0] else f"{fr[0][0]}.{fr[0][1]}"] += 1
    inner = next(((c, m) for c, m in fr if c.startswith("softland.")), None)
    if inner:
        ns, fn = clj(inner[0])
    else:
        ns, fn = "(no frame of Softland's)", ""
    inner_ns[ns] += 1
    inner_fn[f"{ns}/{fn}"] += 1
    tname = test_of(when(e))
    per_test_n[tname] += 1
    per_test_ns[tname][ns] += 1
    per_test_fn[tname][f"{ns}/{fn}"] += 1

n = sum(top_ns.values())

# whose the innermost frame of Softland's is: the store's source, or the proof and its helper
PROOFS = {"softland.store.read-path-pure-proof", "softland.store.permissions"}    # both under test-store
whose = collections.Counter()
for ns, v in inner_ns.items():
    whose["no frame of Softland's in the stack" if ns.startswith("(") else
          "the proof and its helper (test-store)" if ns in PROOFS else
          "the store's source (src-store)"] += v
table("Whose the innermost frame of Softland's is", whose, n)
table("The frame at the top of the stack, by namespace or package", top_ns, n)
table("The frame at the top of the stack, by function or method", top_fn, n, 16)
table("The innermost frame of Softland's, by namespace", inner_ns, n)
table("The innermost frame of Softland's, by function", inner_fn, n, 24)
for tname, cnt in per_test_n.most_common(4):
    table(f"In the test {tname} ({cnt:,} samples): the innermost frame of Softland's, by namespace", per_test_ns[tname], cnt, 8)
    table(f"The same test, by function", per_test_fn[tname], cnt, 10)
