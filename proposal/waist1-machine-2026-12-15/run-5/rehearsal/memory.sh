#!/usr/bin/env bash
# What each process of the rehearsal's machine holds: memory.sh <root name>
# Uses exact /proc/*/cmdline argv matching (skipping shells and self) so it
# never logs a phantom QuorumPeerMain or worker (RD1 #10).
set -uo pipefail
name="$1"
container="${BOX_CONTAINER:-d1-$name}"

docker exec -i "$container" python3 - <<'PY'
import glob, os, re, subprocess

skip = {os.getpid(), os.getppid()}
shells = {"sh", "bash", "dash", "zsh"}
classes = [
    ("quorum.QuorumPeerMain", "QuorumPeerMain"),
    ("daemon.conductor", "daemon.conductor"),
    ("daemon.supervisor", "daemon.supervisor"),
    ("daemon.worker", "daemon.worker"),
]

total_fds = 0
for p in sorted(glob.glob("/proc/[0-9]*/cmdline"), key=lambda x: int(x.split("/")[2])):
    pid = int(p.split("/")[2])
    if pid in skip:
        continue
    try:
        args = [a.decode("utf-8", "replace") for a in open(p, "rb").read().split(b"\x00") if a]
    except OSError:
        continue
    if not args or os.path.basename(args[0]) in shells:
        continue

    label = None
    is_worker = False
    if any(a.startswith("-Drama.home=") for a in args):
        for pat, nm in classes:
            if any(pat in a for a in args):
                label = nm
                if nm == "daemon.worker":
                    is_worker = True
                    for a in args:
                        m = re.search(r'softland[^/ ]+(?:/|%2F)(Store|Auth|SecondRun)', a)
                        if m:
                            label = f"daemon.worker({m.group(1)})"
                            break
                break
    elif any("softland.runtime.main" in a for a in args):
        label = "softland.runtime"
    elif os.path.basename(args[0]) == "nginx":
        label = "nginx"

    if not label:
        continue

    rss = 0
    try:
        for line in open(f"/proc/{pid}/status"):
            if line.startswith("VmRSS:"):
                rss = int(line.split()[1]) // 1024
                break
    except OSError:
        continue
    try:
        nfds = len(os.listdir(f"/proc/{pid}/fd"))
    except OSError:
        nfds = 0
    total_fds += nfds

    heap_mb = ""
    if label != "nginx":
        try:
            out = subprocess.check_output(["jcmd", str(pid), "GC.heap_info"], stderr=subprocess.DEVNULL, text=True, timeout=5)
            m = re.search(r"used (\d+)K", out)
            if m:
                heap_mb = f", heap in use {int(m.group(1)) // 1024} MiB"
        except Exception:
            pass

    print(f"{label:24s} pid {pid:6d}: resident {rss:5d} MiB{heap_mb}, open_fds {nfds:5d}")
    if is_worker or label == "softland.runtime":
        flags = [a for a in args if a.startswith(("-XX:MaxDirectMemorySize=", "-Xmx", "-Xss", "-Dsoftland.rocksdb."))]
        nmt = ""
        try:
            out = subprocess.check_output(["jcmd", str(pid), "VM.native_memory", "summary"], stderr=subprocess.DEVNULL, text=True, timeout=5)
            lines = out.splitlines()
            for i, line in enumerate(lines):
                if re.match(r"^- +Other ", line):
                    nmt = " ".join(l.strip() for l in lines[i:i+3])
                    break
        except Exception:
            pass
        if flags or nmt:
            print(f"  flags: {' '.join(flags)}" + (f" | NMT: {nmt}" if nmt else ""))

def read_int(path):
    try:
        return int(open(path).read().strip())
    except OSError:
        return 0

cg_cur = read_int("/sys/fs/cgroup/memory.current") // 1048576
cg_peak = read_int("/sys/fs/cgroup/memory.peak") // 1048576
cg_swap = read_int("/sys/fs/cgroup/memory.swap.current") // 1048576
cg_anon = 0
try:
    for line in open("/sys/fs/cgroup/memory.stat"):
        if line.startswith("anon "):
            cg_anon = int(line.split()[1]) // 1048576
            break
except OSError:
    pass
print(f"the whole machine: {cg_cur} MiB with page cache, {cg_anon} MiB anon, swap {cg_swap} MiB; cgroup memory.peak {cg_peak} MiB; tracked open_fds {total_fds}")
PY
