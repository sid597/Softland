#!/usr/bin/env python3
"""Verify quantitative claims in R5/deploy-report.md and R5/deploy-steps.md against R5/reviews/d1-logs/."""
import glob, os, re, sys

LOGS = sys.argv[1] if len(sys.argv) > 1 else "src/proposal/waist1-machine-2026-12-15/run-5/reviews/d1-logs"
files = sorted(glob.glob(os.path.join(LOGS, "*.log")))
all_text = {os.path.basename(f): open(f).read() for f in files}

print(f"Log count: {len(files)}")

# 1. Check direct memory ("Other") at rest & peak across all memory logs
print("\n[1] NativeMemoryTracking 'Other' (direct buffers) in *memory*.log:")
for name, txt in all_text.items():
    if "memory" in name:
        m = re.search(r"-XX:MaxDirectMemorySize=(\S+)(.*)", txt)
        if m:
            limit, rest = m.group(1), m.group(2).strip()
            res = re.search(r"Other \(reserved=(\d+)KB", rest)
            pk = re.search(r"peak=(\d+)KB", rest)
            res_mib = f"{int(res.group(1))/1024:.1f} MiB" if res else "NOT RECORDED (no NMT flag)"
            pk_mib = f"{int(pk.group(1))/1024:.1f} MiB" if pk else ("at peak" if "(at peak)" in rest else "NOT RECORDED")
            print(f"  {name:16s} limit={limit:6s} reserved={res_mib:28s} peak={pk_mib}")

# 2. Check resident memory sum vs cgroup peak vs peak.sh reported values
print("\n[2] Memory logs (RSS sum, worker RSS, cgroup current/peak, self-matched QuorumPeerMain):")
for name, txt in all_text.items():
    if "memory" in name:
        procs = re.findall(r"(QuorumPeerMain|daemon\.\w+) pid (\d+): resident (\d+) MiB, heap in use (\d+) MiB", txt)
        real_procs = [(n, p, int(r), int(h)) for n, p, r, h in procs if not (n == "QuorumPeerMain" and int(r) <= 10 and int(h) == 0)]
        self_match = [p for n, p, r, h in procs if (n == "QuorumPeerMain" and int(r) <= 10 and int(h) == 0)]
        rss_sum = sum(r for _, _, r, _ in real_procs)
        cg = re.search(r"the whole machine: (\d+) MiB with the page cache, (\d+) MiB without; at its most (\d+) MiB", txt)
        cg_s = f"cg_cache={cg.group(1)}MiB cg_anon={cg.group(2)}MiB cg_peak={int(cg.group(3))/1024:.2f}GiB ({cg.group(3)}MiB)" if cg else "?"
        print(f"  {name:16s} real_RSS={rss_sum/1024:.2f}GiB ({rss_sum}MiB) self_match_pids={self_match} | {cg_s}")

print("\n[3] peak.sh reported peaks:")
for name, txt in all_text.items():
    for m in re.finditer(r"at the most, resident: (\d+) MiB in all Rama processes, (\d+) MiB of it in (\d+) workers", txt):
        print(f"  {name:30s} all={int(m.group(1))/1024:.2f}GiB ({m.group(1)}MiB) workers_rss={m.group(2)}MiB reported_workers={m.group(3)} (note: peak.sh self-matches bash -c as +1 worker!)")

# 3. Check claims with NO log evidence in d1-logs/
print("\n[4] Specific quoted/claimed facts checked across all 99 logs:")
checks = [
    ("deploy-steps.md:82-85 status example pid 711 / 2247 MiB", r"\b2247\b"),
    ("deploy-report.md:50 jar build (57 files / 600 KB)", r"softland-modules-jar"),
    ("deploy-report.md:82 06-update OOM 'allocated: 523792643'", r"523792643"),
    ("deploy-report.md:85 'Data transfer stalled'", r"Data transfer stalled"),
    ("deploy-report.md:103 700m 'limit 734003200'", r"734003200"),
    ("deploy-report.md:104 '45 starts'", r"45 starts"),
    ("deploy-report.md:105 '10:10:55'", r"10:10:55"),
    ("deploy-report.md:163 '7 MB' depots copy size", r"\b7\s*[MG]B|\b7M\b"),
    ("deploy-report.md:191 'Streaming offset verification failed'", r"Streaming offset"),
    ("deploy-report.md:191 ':current-offset 1555'", r"1555"),
    ("deploy-report.md:336 '134 GB'", r"134\s*G"),
]
for label, pat in checks:
    hits = [n for n, t in all_text.items() if re.search(pat, t)]
    print(f"  {label:62s} -> {len(hits)} log hits: {hits[:5]}")

# 4. Check hold durations vs report claim "11 to 43 s"
hold_durs = []
for name, txt in all_text.items():
    if "hold" in name:
        m = re.search(r"== exit (\d+), (\d+) s", txt)
        if m:
            hold_durs.append((int(m.group(2)), name))
hold_durs.sort()
print(f"\n[5] hold durations (report claims '11 to 43 s'): min={hold_durs[0]}, max={hold_durs[-1]} (count={len(hold_durs)})")
