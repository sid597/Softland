# The stand-in of probe 4 on two nodes with two copies of each task

Made on the night of 16 December 2026 (N3 of
`src/proposal/waist1-machine-2026-12-15/run-4/night/` on `main`). The page
with the numbers, beside S3's, is `run-4/night/two-nodes.md` there. This
folder is how they were made, and how to make them again.

**What it is.** The stand-in module of probe 4 (`../src/probe/gate.clj`,
`../src/probe/p4_tasks.clj`), written again in `src/twonode/module.clj` so
that it runs in the worker processes of a real Rama cluster: a base's gate
that writes a copy on every task, a lanes' gate that reads it, the door's
read, and tables that nothing writes. The namespace says what differs from
the in-process stand-in and why. A probe is not a design.

**The cluster.** `./cluster.sh up` starts four containers on a Docker
network of their own (`n3-rama-net`): `n3-zk` (Rama's development
ZooKeeper), `n3-conductor`, and two supervisors `n3-sup1` and `n3-sup2`,
from the image `n3-rama-node:1` (`image/Dockerfile`: Java 21 and Python 3,
nothing of Rama). The release is not in the image: a copy unpacked at
`/mnt/data/projects/research/softland/path2-module/two-node/release` is
mounted read-only into each container, and each node has a folder under
`.../two-node/nodes/` for its `rama.yaml`, its logs and its data.
`./cluster.sh down` stops the four by name (they remove themselves) and
removes the network. Two supervisors is where Rama's free licence ends.

**A run.** `./run.sh "<probe> <arguments>"`, each run behind the one
cluster lock from its launch to its destroy:

| Probe | What it does |
|---|---|
| `measure <tasks> <threads> <workers> <0 or 7 idle tables> <label> [quiet]` | Probe 4's table for one number of tasks (`src/twonode/measure.clj`) |
| `q11 <tasks> <scenario> <seconds> <label> [<module options>]` | Question 11: the order of a lane's acts when a follower or a leader fails (`src/twonode/q11.clj`) |
| `load <tasks> <label> [<seconds>]` | How many acts one task thread carries in a second (`src/twonode/load.clj`) |

Logs go to `/mnt/data/projects/research/softland/path2-module/logs/` as
`n3-<label>.log` (the probe's own lines) and `n3-<label>-stdout.txt`.

**Traps met here**, beside the four of the in-process probes:

- `rama devZookeeper` refuses a `rama.yaml` with no `conductor.host`, and
  keeps its data in `local-zk` beside the `rama` script, so a release
  mounted read-only needs that folder as a mount of its own.
- `rama deploy` returns when the plan is handed to the conductor, not when
  the module runs. The hand waits for a first record on every task.
- `rama destroy` asks for the module's name on its input.
- The client on the host reaches the workers by the address each
  supervisor reports (`supervisor.host`), so that is set to the
  container's address on the network.
