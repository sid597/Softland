#!/usr/bin/env python3
"""The runner's routine at a return of a section's worker: run the judge,
check the tree against the paths any worker of the run may write, commit the
worker's files by name, append one line to START.md.

    ret.py mend|remend|break|prove <Section> "<one-line summary>"
    ret.py note "<line for next-edition.md>"
    ret.py log "<line for START.md>"

Prints the judge's last lines and any changed path outside the run's lanes.
Commits only when the judge is clean (a break has no Lean judge)."""
import sys, subprocess, datetime, glob, os, re

ROOT = "/mnt/data/projects/Softland"
R3 = "src/proposal/waist1-machine-2026-12-15/run-3"
LANES = [r"^proofs/Machine/Laws/", r"^proofs/Machine/LawsPairs/", r"^proofs/Machine/Proofs/",
         r"^proofs/Fusion/", r"^" + re.escape(R3) + "/", r"^proofs/Softland/M1/Scratch\.lean$"]


def sh(cmd, cwd=ROOT):
    p = subprocess.run(cmd, cwd=cwd, shell=True, capture_output=True, text=True, executable="/bin/bash")
    return p.returncode, p.stdout + p.stderr


def now():
    return datetime.datetime.now().strftime("%H:%M")


def log(line):
    with open(os.path.join(ROOT, R3, "START.md"), "a") as f:
        f.write(f"- {now()} {line}\n")


def strays():
    _, out = sh("git status --porcelain")
    bad = []
    for l in out.splitlines():
        path = l[3:].strip().strip('"')
        if not any(re.search(p, path) for p in LANES):
            bad.append(path)
    return bad


def judge(kind, x):
    if kind in ("mend", "remend"):
        mods = f"Machine.Laws.{x} Machine.LawsPairs.{x}"
    elif kind == "prove":
        files = sorted(glob.glob(os.path.join(ROOT, f"proofs/Machine/Proofs/Laws/{x}_Proofs*.lean")))
        if not files:
            return False, "no proof file"
        mods = " ".join("Machine.Proofs.Laws." + os.path.basename(f)[:-5] for f in files)
    else:
        return True, "no Lean judge"
    code, out = sh(f"timeout 900 lake build {mods} 2>&1 | grep -E 'error|Build completed|sorry' | head -5", cwd=ROOT + "/proofs")
    ok = "Build completed successfully" in out and "error" not in out and "sorry" not in out
    return ok, out.strip()


def files_of(kind, x):
    if kind in ("mend", "remend"):
        fs = [f"proofs/Machine/Laws/{x}.lean", f"proofs/Machine/LawsPairs/{x}.lean", f"{R3}/sections/{x}-mend.md"]
    elif kind == "break":
        fs = [f"{R3}/sections/{x}-break.md"]
    else:
        fs = [os.path.relpath(f, ROOT) for f in glob.glob(os.path.join(ROOT, f"proofs/Machine/Proofs/Laws/{x}_Proofs*.lean"))]
        fs.append(f"{R3}/sections/{x}-prove.md")
    return [f for f in fs if os.path.exists(os.path.join(ROOT, f))]


def main():
    kind = sys.argv[1]
    if kind == "note":
        with open(os.path.join(ROOT, R3, "next-edition.md"), "a") as f:
            f.write(f"- {sys.argv[2]}\n")
        print("noted"); return
    if kind == "log":
        log(sys.argv[2]); print("logged"); return
    if kind == "point":
        with open(os.path.join(ROOT, R3, "new-points.md"), "a") as f:
            f.write(f"- {sys.argv[2]}\n")
        print("point kept"); return
    x, summary = sys.argv[2], sys.argv[3]
    ok, out = judge(kind, x)
    print("judge:", "clean" if ok else "NOT CLEAN", "|", out.replace("\n", " / ")[:400])
    bad = strays()
    if bad:
        print("PATHS OUTSIDE THE RUN'S LANES:", bad)
    if not ok:
        log(f"{x} {kind} returned: {summary} Runner's judge NOT clean; not committed.")
        print("not committed"); return
    fs = files_of(kind, x)
    log(f"{x} {kind} returned: {summary} Runner's judge clean. Committed.")
    code, out = sh("git add " + " ".join(fs + [f"{R3}/START.md"]) +
                   f" && git commit -q -m \"Run 3, stage 2, section {x}: {kind} ({summary.replace(chr(34), chr(39))[:180]})\" && git log --oneline -1")
    print(out.strip())


main()
