#!/usr/bin/env python3
"""The read path's pure proof as it stood at earlier commits: its time, test
by test, and the worlds that it says it met.

  python3 -I runs/pass-d/slow_proof_history.py     (from the experiment's folder)

The proofs' page says of this proof "It takes a few seconds"; on 5 December
it took four and a half minutes. The guess was written first: LOG.md, "The
slow proof against its own page (guess 28)".

Reads, and runs nothing:
  runs/pass-d/history/rows.tsv            one row for each run: commit, exit,
                                          seconds of the whole command, the
                                          1-minute load before and after,
                                          lines PASSED / FAILED
  runs/pass-d/history/<commit>.times.txt  what slow-proof-each-test.clj
                                          printed: seconds for each test
  runs/pass-d/history/<commit>.shown.txt  the proof's own lines that count
                                          the worlds it met ("states" in one
                                          test, "worlds" in three)
  git                                     each commit's date and subject

Each run: a tree of the commit made with `git archive <commit> src-store
test-store deps.edn`, and from its root
  clojure -M:store <this folder>/slow-proof-each-test.clj > out.log 2> times.txt
one after another, nothing else running. The load before each run is the
tail of the run before it. A world is one state that a play of every order
of the moves met; the counts are the proof's own, summed from its lines.
"""
import re, subprocess

H = "runs/pass-d/history/"
ROOT = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True).stdout.strip()


def git(*args):
    return subprocess.run(["git", "-C", ROOT] + list(args), capture_output=True, text=True, check=True).stdout.strip()


SLOW = [("every-order-of-the-callbacks", "every order of the callbacks"),
        ("the-reviews-probe-of-the-read-path-written-again", "the review's probe, written again"),
        ("an-asker-whose-own-permission-does-not-stand-is-told-nothing", "an asker whose own permission does not stand"),
        ("a-row-above-hers-is-read-after-her-own", "a row above hers is read after her own")]


def worlds_of(shown):
    """The worlds that the proof's own lines count, for each of the four tests that print a count."""
    got = {name: 0 for name, _ in SLOW}
    for line in shown.splitlines():
        states = sum(int(n.replace(",", "")) for n in re.findall(r"([\d,]*\d) states", line))
        worlds = sum(int(n.replace(",", "")) for n in re.findall(r"([\d,]*\d) worlds", line))
        for inside in re.findall(r"\[([\d ]+)\] worlds", line):
            worlds += sum(int(n) for n in inside.split())
        if states:                                              # only every-order-of-the-callbacks says "states"
            got[SLOW[0][0]] += states
        elif line.startswith("SHOWN the review's probe"):
            got[SLOW[1][0]] += worlds
        elif line.startswith("SHOWN an asker whose"):
            got[SLOW[2][0]] += worlds
        elif line.startswith("SHOWN a row above hers"):
            got[SLOW[3][0]] += worlds
    return got


rows = [l.rstrip("\n").split("\t") for l in open(H + "rows.tsv", encoding="utf-8") if l.strip()]
tests, worlds = {}, {}
print("| commit | date | tests | checks | the whole command, s | in the tests, s | load before |")
print("|---|---|---:|---:|---:|---:|---:|")
for sha, code, wall, l0, l1, _ in rows:
    times = []
    for line in open(H + sha + ".times.txt", encoding="utf-8"):
        m = re.match(r"TIME\t(\S+)\t\s*([\d.]+)\tassertions (\d+)\tfail (\d+)", line)
        if m:
            times.append((m.group(1), float(m.group(2)), int(m.group(3)), int(m.group(4))))
    tests[sha] = times
    worlds[sha] = worlds_of(open(H + sha + ".shown.txt", encoding="utf-8").read())
    failed = sum(f for _, _, _, f in times)
    print(f"| {sha} | {git('show', '-s', '--format=%ad', '--date=format:%d %b', sha)} | {len(times)} | "
          f"{sum(a for _, _, a, _ in times)}{'' if not failed else f' ({failed} failed)'} | {wall} | "
          f"{sum(t for _, t, _, _ in times):.1f} | {l0} |")

print()
print("The four tests that play every order and print how many worlds they met: seconds, checks,")
print("the worlds that the proof's own lines count for the test, and milliseconds for each of those.")
print("A test may play more than it counts in print (the second and third play some worlds again")
print("with a rule taken out, to show that the player can fail), so the last number is a ceiling.")
for name, short in SLOW:
    print()
    print(f"{short}  ({name})")
    print("| commit | seconds | checks | worlds counted | ms for each |")
    print("|---|---:|---:|---:|---:|")
    for sha, *_ in rows:
        by = {n: (t, a) for n, t, a, _ in tests[sha]}
        if name not in by:
            print(f"| {sha} | not yet | | | |")
            continue
        t, a = by[name]
        w = worlds[sha][name]
        print(f"| {sha} | {t:.1f} | {a} | {w:,} | {1000 * t / w:.2f} |" if w else f"| {sha} | {t:.1f} | {a} | none printed | |")

print()
print("Every other test together, seconds:")
names = {n for n, _ in SLOW}
print("  " + "   ".join(f"{sha} {sum(t for n, t, _, _ in tests[sha] if n not in names):.1f}" for sha, *_ in rows))

print()
print("What each commit says of itself:")
for sha, *_ in rows:
    print(f"  {sha}  {git('show', '-s', '--format=%ad  %s', '--date=format:%d %b %H:%M', sha)[:118]}")
