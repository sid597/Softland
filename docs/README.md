# Softland documentation

Choose the entrypoint for the question:

| Question | Start here |
|---|---|
| What are we trying to make possible? | [vision/LOG.md](../vision/LOG.md), the vision in Sid's words. The record (softland-memory) has what he has said since. |
| What has Sid decided, and why? | The record (softland-memory) has his words, dated. What a tree is meant to become stays with its code: the store's "Decisions of …" sections in [src-store/README.md](../src-store/README.md), the client's [intended design](../src/app/client/intended-design.md). |
| Why did our understanding and implementation change? | [How we got here](../history/docs/how-we-got-here.md), with links to the original attempts. |
| What is the verified Waist 1 / Act-1-ready release checkpoint? | [Waist 1 Act-1 Ready Checkpoint (18 Dec 2026)](checkpoints/2026-12-18-waist-1-act-1-ready.md) (git tag `waist-1-act-1-ready-2026-12-18` at `487e5933`). |
| How does the implementation work? | The source-local maps: [store](../src-store/README.md), [auth](../src-auth/README.md), [runtime](../src-runtime/README.md), [wire](../src-wire/README.md), [command line](../src-command/README.md), and [client](../src/app/client/README.md). Each describes its own scope and callers. |
| How do I deploy or operate the Act-1 node? | [Deploy steps](../src/proposal/waist1-machine-2026-12-15/run-5/deploy-steps.md) and [`bin/store-node`](../bin/store-node). |
| What work and open questions are queued after Act 1? | [POST-ACT-1.md](../src/proposal/POST-ACT-1.md), [OPEN-FOR-SID.md](../src/proposal/OPEN-FOR-SID.md), and [ACT-1-CUT.md](../src/proposal/waist1-machine-2026-12-15/run-5/ACT-1-CUT.md). |
| How do I use our browser verification setup? | [Browser verification guide](guides/browser-verification.md). |
| What do our dependencies provide? | [Dependency references](../reference/README.md), separated into documentation and source snapshots. |
| What did an earlier attempt propose or observe? | [History](../history/README.md). |

The vision, a build's intended design, the implemented behavior, and a recorded
test result answer different questions. Keep their scope visible when using
them. Historical instructions and unfinished work do not become current tasks
through a reference link.
