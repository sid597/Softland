# The store's checks

[Verification entry](../../README.md) · [What is checked](../../../src-store/softland/store/README.md).

Each file's docstring gives its command and how it works. What a check holds is the
sentence that it prints; this page does not tell them again.

| Proof | About | Runs on |
|---|---|---|
| [act_proof.clj](act_proof.clj) | The act's form and its ids | Clojure |
| [door_proof.clj](door_proof.clj) | What the door does before the depot | Clojure |
| [stands_proof.clj](stands_proof.clj), [voices_proof.clj](voices_proof.clj), [editions_proof.clj](editions_proof.clj), [allowed_proof.clj](allowed_proof.clj), [intents_proof.clj](intents_proof.clj), [cover_fence_proof.clj](cover_fence_proof.clj) | One build each, B to F, alone | Clojure |
| [seam_proof.clj](seam_proof.clj) | The builds joined: one arrival judged against the record in memory | Clojure |
| [pins_proof.clj](pins_proof.clj), [editions/](editions/) | That a shipped rules edition judges its fixture as it did | Clojure |
| [step_conform.clj](step_conform.clj), [step_draw.clj](step_draw.clj) | That the same step agrees with the Lean on drawn histories | Clojure, and the machine built from the Lean |
| [read_path_pure_proof.clj](read_path_pure_proof.clj) | Reads, held to the same read worked out from all acts; the live read under any order of its pushes | Clojure |
| [gates_proof.clj](gates_proof.clj) | The two gates with 32 tasks, every table held to the pure step | Cluster |
| [second_run_proof.clj](second_run_proof.clj) | A second run of the gates, two rules editions | Cluster |
| [weight_proof.clj](weight_proof.clj) | The time of the heaviest acts and refusals | Cluster |
| [read_path_proof.clj](read_path_proof.clj) | The calls of the read path, 200 races of an end against a write, bounds and failures | Cluster |

[hand.clj](hand.clj) makes the acts that the proofs send, and
[cluster_hand.clj](cluster_hand.clj) launches, sends and reads whole tables.
[node_hand.clj](node_hand.clj) does the last two on a store that already runs on
a real node.

## How they lean on each other

The gates are held to the pure step, and the pure step to the Lean. The read path
on the cluster is held to the record in memory, and the read of that record to a
read worked out from the acts. So a fault in the pure step would pass a cluster
proof alone; it has to be caught one floor down.

## What none of them reaches

- A real cluster. Two workers in one process are not two machines, and nothing
  here loses a node, a disk or the network. One real node was run by hand with
  `node_hand.clj` (`R5/deploy-report.md`, 17 December 2026).
- A store with years of data in it. Every table was warm and small, so no time
  that a proof prints holds a disk.
- A push that Rama itself ends under load. The read path's proof hands the read
  path that callback, and does not bring Rama to make it.
- A read while its lane's task moves to another worker.
- That the lanes' gate declares `:all-after` as its retry mode: in process another
  mode gave the same rows.
- The numbers of a maker's wait at the door (`softland.store.door.wait`).
- How a caller uses the store: the runtime and the server have their own checks.
