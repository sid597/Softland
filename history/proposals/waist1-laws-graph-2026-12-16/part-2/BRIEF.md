# Part 2 · The laws graph on the tldraw canvas

Build brief for one Opus session, 16 December 2026. Part 1 (one Fable session) made the
graph; this part shows it on the canvas of Sid's PR 23 on `oasisresearchlab/dg-tldraw-web-view`.

## The goal

Sid asked for a visual of the laws of Waist 1 that shows, for any law: why we want it, what it
supports and what it pulls against, whether it is verified and how far, and what becomes possible
on the product side if it is built, wanted or not. Part 1 designed the representation and made the
graph (`../part-1/ontology.md`; read sections 1, 4, 5 and 6 before you start).

Done means: Sid runs the canvas, opens `/?graph=waist1`, and sees

1. **an overview**: the 13 sections of the laws (A to J, and the theorems S, T, U), one large card
   each, with its status line and one chip per law coloured by how far that law is verified;
2. **a section in lanes**: one row per law, and left to right the lanes *why → law → Lean → code →
   product*, so that reading along a row answers his questions for that law;
3. on every card its **status line and tone** (a colour from a closed set), and its chips;
4. **ties labelled by their sense** ("stands behind", "pulls against it", "stops it", …), dashed
   where a session drew the tie and the source does not state it;
5. a **legend**: the kinds, the tones and what each means per kind, and the tie styles;
6. clicking a law spotlights everything tied to it, as the canvas already does, with sense labels.

The canvas stays generic: no file of it names a law, a section, a lane or Softland. All of that
comes from the graph's `view` block and the nodes' `view` objects. LIVES and the Experiment 1 graph
keep working as they do now.

## What exists

- **The worktree**: `/mnt/data/projects/dg-tldraw-web-view-waist1`, branch `feat/waist1-laws-graph`,
  made from Sid's PR branch `feat/swimlane-initial-views` (`4c27c59`). It has one commit of this
  work, `59d8832`: a graph beside the default one. A room whose id begins with `<id>--` reads
  `/graphs/<id>.json`, every other room reads `/graph.json` (`web/lib/graphs.ts`); the home page
  reads `?graph=<id>` and lists the graphs from `/graphs/index.json`; `tools/import-jsonld.mjs
  --graph <id> [--title T]` writes `web/public/graphs/<id>.json` and lists it. Dependencies are
  installed. A dev server of this worktree runs on port 3017 (started by the orchestrating session;
  leave it running, it reloads on change; start your own on another port if you need one).
- **The canvas's code**, with file and line: `canvas-map.md` in this folder.
- **The input**: `waist1.canvas.mira.jsonld` in this folder (2 MB), made by `make/view.py` from
  `../part-1/graph.mira.jsonld`. MIRA JSON-LD: 612 nodes, each with `@type` `[<MIRA kind>, <grown
  kind>]` (e.g. `["Claim", "Law"]`), and 1,747 ties as `RelationInstance` records with
  `@type: ["RelationInstance", <relation>]`, `source`, `destination`, and the attributes `sense`
  (plain words), `stated` (false: a session drew it), `on`, `at`, `content`. Nodes also carry some
  ties inline as MIRA slots (`supports: [...]`); the same tie may be in both forms. Relations used:
  supports, opposes, addresses, states, implements, textRefersToNode, sourceDocument, grounds,
  request_target, request_for, observationBase, follows, used.
  - The top-level `view` block: `title`, `made_from`, `lanes` (ordered, one `hidden`), `unit` (kind
    `Law`, ordered by `order`), `overview` (kind `SectionQuestion`), `groups` (13, each `id`, `label`,
    `question`), `kinds` (per grown kind: `label`, `prefix`, `color`, `base` ∈ Question, Claim,
    Evidence, Source or null), `tones` (six: good, fair, partial, bad, open, none, each a colour and
    a label), `tone_meaning` (per kind), `ties`.
  - Each node's `view`: `lane`, `tone`, `status`, `chips` (`label`, `tone`, `title`), `order`.
  - Each node's `groups` (section ids) says which groups it belongs to.
  Do not change the input or `make/view.py`. If the canvas needs something the input lacks, say so
  in your report; the orchestrating session changes the view script.
- **Sid's earlier word on such a map** (13 November 2026, typed): "the ledend should show node
  types and different relation types between them so that we know what maps to what. Another point
  of feedback at the top zoomed out view do we need to show everything or just the zoomed out
  semantic groups of information what is underneath but even at that level we are using the mira
  graph to communicate that this level is talkign about these nodes and relations ... because it
  does matter how much i am seeing at each layer so that it is not hard to understand and grasp
  what is going on".

## The work

1. **The converter** (`tools/mira-to-dg-jsonld.mjs`) reads any MIRA JSON-LD:
   - a node's kind is its grown kind when it has one, else its MIRA kind; a node schema per kind,
     with label, prefix, colour and `subClassOf` from `view.kinds` when given, else the defaults it
     has now;
   - ties are the union of inline slots and `RelationInstance` records, one tie per (relation,
     source, destination), the record's attributes kept on the tie (`sense` → its label, `stated:
     false` → drawn, `on` and `content` kept); relation defs for every relation present, grown ones
     included, labels from the graph's `grown.relations` when given;
   - `view.status` → the node's status; `view.tone`, `view.chips`, `view.lane`, `view.order` → its
     extras; `groups` → `task/<group>` tags, task labels from `view.groups`; the graph's `view`
     block is carried to the output;
   - the graph's own ids are kept (`w1:law-21` stays readable as `law-21` in the store);
   - a claim's standing is counted from supports and opposes only when the graph gives no status
     (the count is false on this graph: `ontology.md`, section 6, point 6);
   - Experiment 1's step tasks and renaming stay as they are for a graph that has no `groups` and
     no `view` (the regression check below).
   Write the output to `data/waist1.jsonld` in the worktree.
2. **The store**: `GraphRelation` gains optional `label` and `drawn` (and an `extras` map if you
   need one); `GraphData` gains an optional `view`. The importer carries both from the JSON-LD.
3. **The card**: the status line under the label, a tone mark in the tone's colour, and the chips
   as small pills in their tones (each with its `title` as a tooltip). The eyebrow shows the kind's
   label. Readable at the zoom where a row of the lanes view fits the screen width.
4. **Ties**: the label is the tie's own label when it has one (with the Labels toggle, and in the
   spotlight's pills); a drawn tie is dashed; a relation name the canvas does not know is drawn in
   a preset that asks for it, in the default style.
5. **Two presets**, offered only when the graph's `view` block names them (`getAvailablePresets`):
   - **Overview**: the `view.overview.kind` nodes as large cards in a grid, in the order of
     `view.groups` (A to J, then S, T, U set apart as the three theorems), with status and chips;
     one frame titled with `view.title`. No arrows. From an overview card (its card or its node
     pane), one action opens that group in the lanes view, in a room of its own.
   - **Lanes**: scoped to one group (the task). Columns are the lanes that are not `hidden`, with a
     header each. Rows are the group's unit nodes, sorted by `order`. Every other node of the group
     sits in its lane's column, in the row of the first unit (by `order`) it is tied to, either
     direction, any relation; nodes tied to no unit of the group go in a last row. Inside a cell,
     sort by tone (bad, partial, open, fair, good, none), then title; wrap a tall cell into two or
     three sub-columns. One frame for the group, titled with its label and question. Arrows drawn
     by default: ties between two unit nodes; every other tie is secondary (spotlight and All
     links). Keep the canvas's 160-node cap from hiding nodes here: a group has up to about 190.
   - The home page lists these two first when the graph has a `view`; the lanes link carries a
     `task`. The toolbar's task dropdown shows the groups by their labels.
6. **The legend**: a toolbar button. It shows the kinds present in the graph (swatch, label, count),
   the tones with their label and, for the kind of the selected card or for each kind, their
   meaning from `view.tone_meaning`, and the tie styles (solid: a source states it; dashed: a
   session drew it; the label is the tie's sense). Built from `graph.json`, nothing hardcoded.
7. **The side panel**: linked nodes grouped by the tie's label when it has one (incoming and
   outgoing told apart); drawn ties marked.
8. **Docs**: `README.md` ("Bring your own graph") and `schema/README.md`: `--graph`, the MIRA
   converter on any graph, tie attributes, the `view` block and what each of its keys does.
9. **The data**: `node tools/mira-to-dg-jsonld.mjs <input> --out data/waist1.jsonld`, then
   `node tools/import-jsonld.mjs data/waist1.jsonld --graph waist1 --title "<view.title>"`. Commit
   `data/waist1.jsonld`, `web/public/graphs/waist1.json` and `web/public/graphs/index.json` on the
   branch, so that the branch runs as it is.

Where the canvas's existing presets (Inquiry Map, Disputes, Atlas) behave badly on this graph, make
them not fail; do not redesign them.

## What done is

- `npm run typecheck && npm run lint && npm run build` pass in the worktree.
- Screenshots, headless, into `shots/` in this folder: the home page at `/?graph=waist1`; the
  overview; the lanes of section D and of section A; section D with law 21 clicked (the spotlight);
  the legend open; the LIVES home page and one LIVES room, as they were (regression). Use a fresh
  room name for each shot, since a room keeps its first layout.
- Regression: the converter on the Experiment 1 graph
  (`/home/sid/Downloads/experiment_1_softland.jsonld` is that graph's converted output; its MIRA
  input is not on disk, so check instead that the converter's code path for a graph without `view`
  and `groups` is unchanged, and say how you checked).
- Commits on `feat/waist1-laws-graph`, one per concern, each message saying what and why.
- `canvas-report.md` in this folder: what was built (from `git diff --stat 59d8832..HEAD`), each
  choice you made and where it lives, what the canvas cannot yet show, what the input lacks, and
  the screenshots with one line each. Your last message: at most 30 lines, the same in short.

## Bounds

- Work only in the worktree, on its branch, and write only `shots/` and `canvas-report.md` in this
  folder. Do not touch Sid's checkout `/mnt/data/projects/dg-tldraw-web-view/dg-tldraw-web-view` or
  its branch, or any other file of the Softland repository.
- Never push, never open a pull request. No attribution line in a commit.
- No subagents.
- Do not stop the dev server on port 3017.
- The shell is zsh: quote paths. Never read `src/app/server/env.clj` or a `.env` file.
