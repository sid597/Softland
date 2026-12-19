# Part 2 · The laws graph on the canvas: report

16 December 2026, one Opus session, on the brief `BRIEF.md` in this folder.

- **Where:** worktree `/mnt/data/projects/dg-tldraw-web-view-waist1`, branch `feat/waist1-laws-graph`,
  12 commits on `59d8832`, last `c6ad4e0`. Nothing pushed, no pull request, the tree is clean.
- **To see it:** the dev server on port 3017 serves the branch: `http://localhost:3017/?graph=waist1`
  (or `npm run dev` in the worktree, port 3000). Overview and Lanes are listed first. A room keeps
  its first layout (it lives in the browser), so open a fresh room name or press Re-layout.
- **Generic:** no file of the canvas names a law, a section, a lane or Softland. The words on screen
  ("law", "Sections of the laws", "Groups with no law", lane names, tone names and meanings) come
  from the graph's `view` block and the nodes' `view` objects.

## What was built

`git diff --stat 59d8832..HEAD`: 23 files, 68,880 lines added, 247 removed. Of the added lines,
66,242 are data (`data/waist1.jsonld` and the one-line store `web/public/graphs/waist1.json`).

| Commit | What, and why |
|---|---|
| `4f05d8a` | Store: a tie can carry `label`, `drawn` and `extras`, and a graph can carry its `view` block. The importer carries them and takes task labels and order from `view.groups`. |
| `f564dbc` | Converter: a second path for any MIRA graph that has a `view` block or `groups`. Experiment 1's path is kept as it was. |
| `8240feb` | Card: status line, tone mark and chips, when the graph's view gives them. |
| `0c7d0d4` | Ties: a tie's own label (its sense) replaces the relation's name. A tie is dashed when a session drew it and solid when the source states it. |
| `9071c5a` | Card: type sizes for each role, so that a lanes row can be read where it fits the screen width. The eyebrow shows the kind alone. |
| `61e71a7` | Presets: Overview and Lanes, offered only when the view names them. |
| `240e23f` | Legend: a toolbar button. It shows kinds, tones with their meaning for each kind, tie styles and relations, all read from the graph. |
| `bc717ad` | Side panel: linked nodes grouped by each tie's sense, with the two directions told apart and drawn ties marked. |
| `34171b7` | Docs: `README.md` ("Bring your own graph") and `schema/README.md` (tie keys, the view block, "From MIRA", `--graph`). |
| `1f1103d` | Data: `data/waist1.jsonld`, `web/public/graphs/waist1.json`, `web/public/graphs/index.json`, so the branch runs as it is. |
| `6ae675e` | Lanes: a group's link shows that group, even when the room last showed another group. |
| `c6ad4e0` | Docs and converter comment: the view block's example names no graph of ours. |

| File | Lines | File | Lines |
|---|---|---|---|
| `web/lib/viewLayouts.ts` (new) | 605 | `web/components/NodePane.tsx` | 146 |
| `web/lib/epiflowLayout.ts` | 586 | `web/components/LayoutControls.tsx` | 133 |
| `tools/mira-to-dg-jsonld.mjs` | 330 | `schema/README.md` | 85 |
| `web/components/ViewNodeCard.tsx` (new) | 323 | `shared/src/graph.ts` | 64 |
| `web/components/Legend.tsx` (new) | 232 | `web/lib/graph.ts` | 51 |
| `web/lib/view.ts` (new) | 204 | `tools/import-jsonld.mjs` | 35 |

Smaller files: `CustomTldrawUtils.tsx` 16, `web/app/page.tsx` 15, `DiscourseNodeShapeUtil.tsx` 13,
`focusState.ts` 13, `README.md` 13, `CanvasUiContext.tsx` 9, `graphs/index.json` 9, `Canvas.tsx` 2,
`schema/context.jsonld` 1.

## The choices, and where each lives

**Converter** (`tools/mira-to-dg-jsonld.mjs`)

- **Which path.** A graph with a top-level `view` or any node with `groups` takes the new path
  (`convertGraph`, at the end of the file). Every other graph takes Experiment 1's path. Of that
  path, only the argument loop changed (it now records whether `--out` was given). The new path is
  an early exit before it.
- **Kind.** A node's kind is its last `@type`, so `["Claim", "Law"]` gives Law and a single type
  gives itself. A node schema is made for each kind present. Its label, prefix, colour and base come
  from `view.kinds`, else from the defaults of MIRA's own kinds (`miraKindDefaults`).
- **Ids.** The graph's own ids are kept, with the prefix cut (`w1:law-21` becomes `law-21`).
  `miraId` and `miraType` go in the node's extras.
- **Ties.**
  - One tie per (relation, source, destination): inline slots and `RelationInstance` records
    together. Where both give the same tie, the record's attributes count.
  - The attribute named by `view.ties.label` (default `sense`) becomes the tie's label.
  - `stated: false` gives `drawn: true` and `stated: true` gives `drawn: false`. A tie with no
    `stated` leaves `drawn` unset and keeps its relation's own style.
  - The other attributes go in the tie's `extras`: `on`, `at`, `content`, `drawn_by`, `backing`,
    `tag`.
  - `observationBase` is renamed `observation_base`, the name the canvas already knows.
- **Relation labels.** In this order: the canvas's label for a relation it knows, then the label
  in `grown.relations`, then a `RelationDef`'s label, then the name. Inverse definitions are made
  only for the relations the canvas already knows.
- **Status and standing.** `view.status` becomes the node's status, and `tone`, `chips`, `lane` and
  `order` go in its extras. Standing is counted from supports and opposes only when no node of the
  graph gives a status. That makes it a switch for the whole graph, so on this graph it is off
  (ontology §6, point 6).
- **Groups and output.** Each value of `groups` becomes a `task/<group>` tag, and the `view` block
  is carried to the output. When `--out` is not given, the new path writes
  `data/<input name>.jsonld`.

**Store** (`shared/src/graph.ts`, `tools/import-jsonld.mjs`, `schema/context.jsonld`)

- `GraphRelation` gains optional `label`, `drawn` and `extras`. `GraphData` gains an optional
  `view`, typed loosely: lanes, unit, overview, groups, kinds, tones, tone_meaning, ties.
- The importer writes a tie's keys only when they have a value. So the LIVES and Experiment 1
  stores come out identical to before (see Checks).
- `drawn` gets a term in the context (`dgv:drawn`).

**Card** (`web/components/ViewNodeCard.tsx`, `web/lib/view.ts`, `DiscourseNodeShapeUtil.tsx`)

- **Which card.** On a graph with a view, a node that has a tone, a lane, chips or a status gets
  the view card (`isViewNode`). Every other node, and every node of LIVES, keeps the old card.
- **Eyebrow.** The kind's label, with the id in its tooltip.
- **Tone.** Shown twice: a stripe in the tone's colour down the card's left edge, and a dot before
  the status line. The dot's tooltip gives the tone's label and what it means on a card of this
  kind.
- **Status and chips.** The status line is clamped to a few lines. Chips are pills in their tone's
  colours, with their `title` as a tooltip. "More" opens the clamp.
- **Type sizes**, for each role (`VIEW_CARD_TYPE`):
  - overview: label 21, status 16
  - lanes header: label 19, status 15
  - law: label 18.5, status 14
  - other cards in the lanes: label 16.5, status 13
- **Link to the lanes.** An overview card ends with "Open in lanes →". It opens room
  `<graph>--lanes-<group>` with `?preset=lanes&task=<group>` (`lanesHref`), so each section keeps a
  room of its own.

**Ties** (`styleForRelation` and `relationArrowLook` in `epiflowLayout.ts`;
`relationOverlayStyle` in `focusState.ts`)

- A tie's own label replaces the relation's label everywhere: on arrows with Labels on, in the
  spotlight's pills, and in the side panel.
- On a tie that says whether it is stated, the dash means one thing only: dashed means drawn,
  solid means stated. This overrides the relation's own dash. For example, a stated `opposes` is
  solid red here, where the canvas draws `opposes` dashed by default.
- A relation the canvas does not know is drawn in the default grey style (the switch's existing
  `default` branch). This happens only in a preset that asks for it: in the lanes with All links,
  and in the spotlight.

**Presets** (`epiflowLayout.ts`: `viewPresetsFor`, `defaultPresetFor`, `viewRelationPolicy`,
`createPlanDecor`, `fitViewCamera`; `web/lib/viewLayouts.ts`)

- **When offered.** Overview needs `view.overview`. Lanes needs `view.lanes` and `view.unit`. Both
  are listed first, and Overview is the default on such a graph. Their labels and descriptions are
  in the view's words. The canvas's 160-node cap does not apply to them.
- **Overview** (`computeOverviewPlan`)
  - Cards are 400 wide. The number of columns (1 to 6) is the one that gives the largest zoom on a
    1180 × 860 budget, which is 4 here. Cards in a row share the row's height.
  - Groups in `view.groups` order. A group with no unit node (S, T and U here) is set apart in a
    grey band headed "Groups with no <unit>".
  - One frame titled `view.title`. No arrows.
  - The camera fits the frame inside the space the toolbar and style panel leave free.
- **Lanes, the layout** (`computeLanesPlan`)
  - The group's overview card heads the frame. One column per lane that is not hidden, each headed
    with the lane's label and its `what`. A "No lane" column is added only if some node has no
    lane, or one the view does not list.
  - One row per unit, in `view.order` order. Every other node goes to the row of the first unit by
    order that it is tied to, either direction, any relation. The rest go in a last row, "Tied to
    no <unit> of this group" (or "No <unit> in this group" when there are no units, as in S).
  - Within a cell, the unit comes first, then tone (bad, partial, open, fair, good, none), then
    label.
- **Lanes, sizes and drawing**
  - Laws are 270 wide, other cards 200.
  - **Sub-columns, which depart from the brief.** The brief asks for a tall cell to wrap into two or
    three sub-columns. Here a row is kept to one card width more than it has lanes. So at most one
    lane of a section wraps into two sub-columns of 8 cards (counted from the law rows), and the
    other lanes run taller. Where several lanes would wrap, the one with the shorter cells gives
    way.
    - Why: a row must fit the screen's width at a zoom where the cards can be read. Before this cap
      and the narrower cards, lanes D on a 1600 px screen sat at 48 to 54%. It is 62% now, and 83%
      at 1920 px.
    - Where to turn it: `budget` and `PER_SUBCOLUMN` in `computeLanesPlan`.
  - Cards are placed masonry-style. Rows have alternating grey bands, and the last row is tinted
    violet.
  - One frame titled "<label>: <question>". The camera fits the frame's width, from its top.
- **Lanes, arrows** (`unitTieSpecs`, `computeViewArrowSpecs`)
  - Drawn by default: only ties between two laws of the group. They are arcs in a gutter to the left
    of the law lane, fanned out, with arcs whose spans overlap put on separate tracks.
  - Every other tie appears in the spotlight and with All links.
  - Nodes of the hidden lane ("How we know") are not placed.

**Toolbar and home page** (`LayoutControls.tsx`, `web/app/page.tsx`)

- In the lanes, the task picker lists the groups by their labels with their node counts, without
  "Top hubs". In the overview it is hidden, and the algorithm picker is hidden for both view presets.
- When a room opens with `?preset=…&task=…` and that differs from what the room holds, the asked
  layout is applied. A bare room reads its preset and group back from its frame.
- The home page links Lanes to the first group, and gives Overview no task.

**Legend** (`web/components/Legend.tsx`)

- **Kinds** in `view.kinds` order, with swatch, label, prefix and count. A kind whose nodes all sit
  in the hidden lane says so.
- **Tones** with their label and their meaning for one kind, from `view.tone_meaning`. The kind is
  the selected card's, else the open node's, else the unit's, and a picker changes it.
- **Ties:** solid "the source states it" and dashed `view.ties.drawn`, each with a count, and a
  note that a tie's label is its own sense.
- **Relations:** colour, label, count, and their senses in a tooltip.
- **Closing:** Escape closes it; a click elsewhere does not.

**Side panel** (`linkedTies` in `web/lib/graph.ts`; `ViewStatus` and `TieNotes` in `NodePane.tsx`)

- **Linked nodes** are grouped by direction and sense: "sense →" for ties from this node, "← sense"
  for ties into it, with the relation beside. A tie with no label keeps the old grouping.
- **Each tie** shows a dashed "drawn" badge, whose tooltip gives `view.ties.drawn` and who drew it.
  It also shows the tie's `on`, and its note with file:line.
- **The node** shows its status, tone and chips. A section card has "Open <section> in lanes →".

**Existing presets** (Inquiry Map, Disputes, Execution spine, Atlas, SMACOF): no change was needed.
On this graph they run without errors (see Checks). They pick nodes by the role the canvas works
out for each kind (question, claim, evidence and so on), capped at 160 cards. So they show a part
of this graph. They were not redesigned.

## Checks

- **Build checks.** `npm run typecheck`, `npm run lint` and `npm run build` each exit 0 on
  `c6ad4e0`, with no error or warning in their logs. After the build the tree is clean. The dev
  server on 3017 kept running and serves `/?graph=waist1` (200).
- **Converter regression on Experiment 1.** Its MIRA input is not on disk, so I rebuilt one from
  the converted output (`/home/sid/Downloads/experiment_1_softland.jsonld`) with a scratch script,
  then ran two converters on it:
  1. The converter of `59d8832` reproduces the Downloads file's `@graph` exactly (257 items). The
     rebuilt input is therefore a faithful stand-in.
  2. The final converter on the same input gives an identical `@graph` (257 items). It gives the
     same `@context` but for one added term (`drawn`), and the same top keys but for
     `prov:generatedAtTime`.

  A code check agrees. The diff of the converter removes 2 lines, both in the argument loop. The new
  path is an early exit before Experiment 1's code, which is otherwise unchanged.
- **Importer regression.** The importer of `59d8832` and the final importer, each run with `--out`
  to scratch:

  | Graph | Result | Size |
  |---|---|---|
  | LIVES (`data/lives.jsonld`) | identical but for `generatedAt` | 913 nodes, 2,759 relations, 9 tasks |
  | Experiment 1 | identical but for `generatedAt` | 72 nodes, 154 relations, 7 tasks |

  The final converter followed by the final importer equals the old importer on the Downloads file,
  apart from the source file's name and the times.
- **The data can be made again.** Converting and importing again gives the committed
  `data/waist1.jsonld` exactly (`@graph`, `@context`, `view`). It also gives the committed store
  apart from the source file's name and the times. The store holds 16 kinds, 22 relation types,
  612 nodes, 1,747 ties (1,277 stated, 470 drawn) and 13 groups.
- **Existing presets on this graph**, with no console errors:

  | Preset | Cards | Arrows | Frames |
  |---|---|---|---|
  | Inquiry Map | 74 | 100 | 5 |
  | Disputes | 40 | 70 | 5 |
  | Execution spine | 23 | 5 | 2 |
  | Atlas | 76 | 102 | 6 |
  | SMACOF | 74 | 100 | 0 |
- **Behaviour.**
  - Overview D's "Open in lanes →" goes to `/c/waist1--lanes-d?preset=lanes&task=D`, which shows D
    (190 cards). Switching the picker to A shows 43 cards.
  - Re-layout keeps the group (G: 97 cards, 5 arcs). Overview to Lanes gives A (43 cards).
  - Lanes A to Inquiry Map keeps task A: 102 cards, 145 arrows. A fresh Inquiry Map room takes the
    task the canvas recommends (I): 74 cards, 100 arrows.
  - Lanes S works (5 statements in the Lean column, no law rows). Labels on D shows 21 labelled arcs.
    All links on A shows 56 arrows.
- **Zoom of lanes D by screen width,** with the side panel open:

  | Screen width | Zoom | On screen |
  |---|---|---|
  | 1920 px | 83% | other cards' labels about 14 px, status lines about 11 px |
  | 1600 px | 62% | status lines about 8 px |
  | 1440 px | 52% | |

  At 1600 px and narrower, a row needs a zoom in to be read.

## What the canvas cannot yet show

1. **Ties to laws of other sections, in the lanes.**
   - The lanes place a section's own nodes only, and 99 of the 139 law-to-law ties cross sections.
     Law 21 pulls against law 30 (F) and needs law 58 (J), and its text names laws 32 (F) and 58.
     None of these is an arrow or a spotlight pill in lanes D. They show only in the side panel's
     linked nodes, where "+ canvas" puts one on the canvas by hand (see
     `lanes-D-law21-linked.png`).
   - This is the gap that matters most for "what it supports and what it pulls against".
   - A next step: show a row's outside ties as small labelled stubs at the frame's edge, or let the
     spotlight bring the other law in as a ghost card.
2. **Many pills crowd in the spotlight.** When one law has many ties into one lane, the pills stack
   on each other and over the cards of that lane. Law 21 has 15 ties to its statements, each a pill
   "its comment opens with this law" (see `lanes-D-law21-spotlight.png`). The side panel reads
   clearly; the canvas at that spot does not.
3. **Folding lanes to counts.** Ontology §5 suggests folding the why and Lean lanes to counts until
   a law is picked. This is not built: the brief's sub-columns are used instead. D stays 190 cards
   and is read row by row.
4. **Lenses.** The three lenses (Why, Proof, Product) as one-click filters are not built. Explore's
   Type filter comes close.
5. **A finding's `on`** shows in the side panel's tie notes and in the finding's own status line
   (which the input writes). It does not show on the arrow or the pill.
6. **Whose wording.** `creator`, `his_line` and `his_words` show only in the side panel's metadata.
   A card says "Sid's word" only because the input makes that a kind.
7. **The commit** shows in the overview frame's title and the legend's heading (both are
   `view.title`). The lanes frames do not show it, and `made_from` is not shown at all.
8. **Nodes in no group** are placed by no view layout: 58 nodes, in lanes that are shown (see
   below). Explore and the side panel's linked nodes reach them.

## What the input lacks

For the orchestrating session; most are changes to `make/view.py`, one to part 1's maker.

1. **No mark that S, T and U are the three theorems.** `view.groups` gives `id`, `label` and
   `question` only. The canvas sets apart, by a rule that holds for any graph, the groups that have
   no unit node, and heads the band "Groups with no law". A role on the group (say
   `"role": "theorem"`) and a label for the band would let it read "The three theorems".
2. **The S, T and U section cards have no chips.** Their status lines carry the counts: T and U are
   proved false. A chip per statement would make that visible at the top, as the law chips do for
   A to J.
3. **27 statement titles have a one-letter word glued to the next.** Some examples:
   - "Only aperson is an owner"
   - "A chain of lends has amaximum"
   - "An act that takes tpasses in one way"
   - "An iam here is taken while she owns"
   - "Only an owner sets arule alimit or asetting"

   They come from part 1: `part-1/make/build.py`, `humanize` (line 822), which splits a Lean name
   only where a lowercase letter meets a capital. Also splitting before a capital followed by a
   lowercase letter when a capital precedes it (`(?<=[A-Z])(?=[A-Z][a-z])`) fixes these. "the
   policys" and "by t" need the statement's own words.
4. **94 nodes are in no group,** and 58 of them are in lanes that are shown: 41 Wants, 7 Findings,
   5 Words, 3 open points, 1 Statement and 1 Build. Only one ties to a law:
   `st-aWellMadeStateStaysWellMade`, to laws 22, 24 and 60. In all, 41 of the 81 Wants belong to no
   section, so no lanes view shows them.
5. **Which sort key.** `view.unit.order` is `"number"`, the name of an attribute. The canvas sorts
   by each node's `view.order` instead. The two agree for all 59 laws here. The view should keep one
   of the two.

## Screenshots (`shots/`)

The canvas shots are 1920 × 1080 and the home and LIVES shots 1600 × 1000. Each is in a fresh room,
and none had a console error.

| File | What it shows |
|---|---|
| `home-waist1.png` | The home page at `/?graph=waist1`: Overview and Lanes listed first, in the view's words. |
| `overview.png` | Room `waist1--shot-overview-1`. The 13 section cards in one frame titled with the commit, 4 columns. A to J in order; S, T, U set apart. Each card has its status line, tone and one chip per law. |
| `lanes-D.png` | Room `waist1--shot-lanes-d-1`. Section D in lanes: 190 cards, 11 law rows, why → law → Lean → code → product, 21 arcs between laws, zoom 83%. |
| `lanes-A.png` | Room `waist1--shot-lanes-a-1`. Section A in lanes: 43 cards. |
| `lanes-D-law21-spotlight.png` | Room `waist1--shot-lanes-d-law21-1`. Law 21 clicked: 42 linked cards lit. Pills give the tie's sense ("stands behind", "stops it", "makes it possible", "its comment opens with this law"); drawn ties are dashed. |
| `lanes-D-law21-panel.png` | Room `waist1--shot-lanes-d-panel-1`. Law 21 in the Node tab, top of the panel: kind, status line with its tone, chips, the law's text. |
| `lanes-D-law21-linked.png` | Room `waist1--shot-lanes-d-linked-1`. The same panel scrolled to Linked nodes, grouped by sense ("makes it possible →", "is an exception to it →", "pulls against it →", "stops it →", "answers it →") with the relation beside each group. Drawn ties are badged, and each tie has its note with file:line. Law 30 (section F) has "+ canvas", not "on canvas". |
| `legend.png` | Room `waist1--shot-legend-1`. The legend open with a law selected: kinds and counts, tones with their meaning for a law, tie styles, relations. |
| `lives-home-before.png`, `lives-home-after.png` | The LIVES home page: the same three presets and counts. The second shows the graph switcher, since `index.json` now lists a second graph. |
| `lives-room-before.png`, `lives-room-after.png` | A fresh LIVES room: 27 cards, 13 arrows, 3 frames in both. The only difference is the new Legend button. |

## Round 2

16 December 2026, the same session, on the coordinator's round 2 message: ties to laws of other
sections in the lanes, quieter spotlight pills, overview bands and tone order from the view. The
data is the sixth pass, imported before the checks and the shots.

- **Where:** 4 commits on `c6ad4e0`, last `24660b8`, same worktree and branch. Nothing pushed, no
  pull request, the tree is clean.

  | Commit | What, and why |
  |---|---|
  | `2deed6c` | Spotlight: one pill per sense, way and lane, with a count, never on a card. |
  | `78b1952` | Lanes and overview: ties that leave a group; bands and tone order from the view. |
  | `816fce6` | Docs: `schema/README.md` for `band`, the tone order, ties that leave a group, the pills. |
  | `24660b8` | Data: the sixth pass (`9926fde6`), converted and imported with `--graph waist1`. |

- **Data:** `waist1.canvas.mira.jsonld` with sha256 `895d1505…`. The store holds 654 nodes (part
  1's 653 and the view's card for the group outside the sections), 1,903 ties (1,361 stated, 542
  drawn) and 14 groups. Its title is "Laws of Waist 1 · sixth pass · 9926fde6".

### What changed, and why

1. **Ties to laws of other sections, in the lanes.**
   - A law's card lists its ties to laws of other sections under "In other groups", one entry per
     law. An entry shows each tie's sense with its direction (`sense →` when the tie is the law's
     own, `← sense` when it is the other's). The pill is dashed when drawn and solid when stated,
     and its tooltip says which. Then come the other law's section and its number and short name.
     50 of the 59 laws have such a list, 158 entries in all. Law 21 lists 30 (F, "pulls against
     it →"), 32 (F, "its text names →") and 58 (J, "its text names →" and "← is needed by it").
   - A click on an entry opens that law in the side panel and does not select the card. The panel
     now has an "Open … in lanes →" link for each group the node is in, so law 30 offers "Open F ·
     Identity in lanes →" (`r2-lanes-D-law21-to-law30.png`).
   - **A group with no law of its own** (S, T, U, outside) takes as rows the laws its nodes are tied
     to: 3 for S, 12 for T, 14 for U, 3 for outside.
     - Each row's card is marked "Law · from D" (its section, linked to that section's lanes) and
       lists, under "Tied to this group", the group's nodes it is tied to.
     - A node of such a group tied to no law joins the row of a node it is tied to. That puts T's two
       findings beside its statement, in law 17's row.
     - Ties between two of these laws are drawn only with All links or in the spotlight. Before
       this rule, lanes T drew 24 arcs among them (on the earlier data, `4e46799f`); now it draws
       none at rest.
   - **Width.** Rows are sized from the group's own laws, as before, so lanes D at 1920 px is still
     at 83% (212 cards now).
   - **Once per frame.** The list is part of the law's card, and a law brought in from another
     group is one card in one row.
   - **Where.** `unitTieRefs`, `tieWords` and `tieListHeight` in `web/lib/view.ts`;
     `selectLanesNodes`, `borrowedUnits` and `computeLanesPlan` in `web/lib/viewLayouts.ts`; the
     list and the "from" link in `ViewNodeCard.tsx`; the links in `NodePane.tsx`; the rule for
     arcs between two borrowed laws in `syncRelationArrows` (`web/lib/epiflowLayout.ts`).
   - **Generic.** No law, section or lane is named: the unit kind, the groups and the overview kind
     come from the view, and the words "In other groups" and "Tied to this group" are the canvas's own.
2. **Spotlight pills** (`web/lib/spotlightPills.ts`, used by `FocusEdgeOverlay` in
   `CustomTldrawUtils.tsx`).
   - **Grouping.** The focused card's ties share a pill when they have the same sense, the same way
     and the same stated or drawn, and reach the same lane. The lane is the view's lane of the card
     at the other end, else its frame, else its kind. A pill shows a count when it stands for more
     than one tie.
   - **Placement.** Each pill takes the free place nearest a point just outside the focused card,
     on the side its ties leave from. The place must be clear of every card, every heading and every
     pill placed before it; the largest groups are placed first. A pill with no free place within
     reach is named in the status chip ("· also …").
   - **Law 21** has 42 linked cards and now 15 pills, such as "← its comment opens with this law ×15",
     "← stands behind ×9" and "makes it possible → ×2" (dashed). No pill is on a card. Round 1 put a
     pill on each tie.
   - **Any graph.** The rule is the same on every graph. On LIVES, CLM-057 now shows one "← supports
     ×2" where it showed a pill per arrow (`r2-lives-spotlight.png`).
   - **No cache.** A first cut kept the last placement in a module-level cache. I removed it. The
     overlay's reactive value now reads the zoom, not the whole camera, and the camera is read apart
     for the transform alone. tldraw therefore works the pills out again only when the spotlight, a
     card's bounds or the zoom change, not on a pan. The relation lookup for native arrows moved
     into the graph index (`relationsById`).
3. **Overview bands** (`computeOverviewPlan`).
   - **Bands.** Groups that name the same `band` share one, under its heading. Bands come in the
     order of their first group, so A to J, then S, T, U, then outside.
   - **Shelves.** Bands shorter than a row share it side by side, so S, T and U sit beside outside.
   - **No band.** A group with no `band` keeps round 1's rule.
   - **Size.** The number of columns (1 to 6) is the one that makes the grid largest on a laptop
     screen: 4 columns, 60% at 1920 × 1080. Round 1 had 67%; the two headings cost some, and D's
     card grew with its "changed in the sixth pass" chip.
4. **Tone order.**
   - A cell sorts by the tone's place in `view.tones`; a card with no tone, or one not listed, comes
     last. `TONE_SORT` is gone.
   - `unit.order` is gone from the view's type, and the rows sort by each node's `order`, then label.
5. **Docs.** `schema/README.md` covers:
   - `groups[].band`;
   - the tone order;
   - a unit's list and the rows a group with no unit takes;
   - the pill rule.

   It no longer mentions `unit.order`.
6. **Data.** The sixth pass, as above.

### Checks

- **Build.** `npm run typecheck`, `npm run lint` and `npm run build` each exit 0 on the tree of
  `24660b8`. They ran after the import, with no error in their logs. The dev server on 3017 kept
  running.
- **LIVES and Experiment 1, by round 1's regression.** The converter and importer of `59d8832` were
  run against the final ones; the tools did not change in this round. The results are round 1's:

  | Run | Result |
  |---|---|
  | Converter on Experiment 1 | the same `@graph` (257 items), equal to the Downloads file; the context adds only `drawn` |
  | Importer on LIVES | identical but for `generatedAt` (913 nodes, 2,759 relations, 9 tasks) |
  | Importer on Experiment 1 | identical but for `generatedAt` (72 nodes, 154 relations, 7 tasks) |

  A fresh LIVES room (`?preset=argument-force`, as in round 1) has 27 cards, 13 arrows and 3
  frames, and looks as round 1's `lives-room-after.png`.
- **Console.** None of the shots, nor the checks below, logged a console error or a page error.
- **Behaviour.**
  - With law 21 spotlighted, a pan moves the rays and pills with the cards.
  - A click on "Law 30" in law 21's list opens law 30 in the Node tab and leaves law 21 unselected.
  - Lanes T shows 16 cards and lanes outside 46, with no arcs at rest.

### What is still not shown

1. **A pill sits near the focused card, not in its lane.** Law 21's 15 pills stack in the free
   space above its card, about 240 px of screen at 83%. Only a pill's ray says which lane it goes to.
2. **The overview is at 60%,** down from 67%.
3. **Only laws list their outside ties.** A statement, a want or a finding tied to a law of another
   section still shows that tie only in the side panel.
4. **A law placed by hand.** A law of another section added with "+ canvas" takes a "from" row only
   on Re-layout. Until then it is drawn where it was put, and the list on its neighbour still names
   it.
5. **The status chip names the anchor by id** ("law-21"), as before this round.
6. **"In other groups" and "Tied to this group"** say "group" because the view has no singular word
   for one (see below).

All five points of round 1's "What the input lacks" are settled by the view now:
- the bands name the three theorems;
- S, T and U have chips;
- the glued titles are fixed;
- the nodes in no section have the `outside` group;
- `unit.order` is gone.

### What the canvas could use from the view

- **A word for one group,** such as `view.group: { label: "section" }`. With it the lists could say
  "In other sections" and "Tied to this section" instead of "group". Nothing else is needed for
  this round.

### Screenshots, round 2 (`shots/r2-*`)

1920 × 1080 for the canvas and 1600 × 1000 for LIVES. Each is in a fresh room, and none had a
console error.

| File | What it shows |
|---|---|
| `r2-overview.png` | Room `waist1--r2s6-overview`. The 14 section cards in three bands under their headings: A to J; then S, T, U beside "Outside the sections". 4 columns, 60%. |
| `r2-lanes-D-law21.png` | Room `waist1--r2s6-lanes-d`. Lanes D at 83%, 212 cards, 22 arcs. Law 21's card lists laws 30 and 32 (F) and 58 (J) with each tie's sense and direction, drawn ones dashed. |
| `r2-lanes-D-law21-spotlight.png` | Room `waist1--r2s6-law21-spotlight-2`. Law 21 clicked: 42 linked cards, 15 pills with counts, none on a card. |
| `r2-lanes-D-law21-to-law30.png` | Room `waist1--r2s6-law30-click-2`. "Law 30" clicked in law 21's list: law 30 in the Node tab with "Open F · Identity in lanes →". |
| `r2-lanes-T.png` | Room `waist1--r2s6-lanes-t`. Lanes T at 96%. The header says "1 statement: 0 proved, 1 false" and lists the 12 laws it states as chips. Law 17, marked as from D, holds the statement and its two findings; laws 21 and on follow, each marked with its section. |
| `r2-lanes-outside.png` | Room `waist1--r2s6-lanes-outside`. Lanes outside: laws 22 (D), 24 (E) and 60 (F) as rows, tied to the one statement, "A well-made state stays well made". The 42 cards with no law tie fill the last row, below the shot. |
| `r2-lives-spotlight.png` | Room `shot-lives-room-r2-4`, LIVES (`?preset=argument-force`), zoomed to 79%. CLM-057 clicked: one pill "← supports ×2" between its two evidence cards and the claim. |

## After round 2: the word for a group

By the session that wrote the brief, 16 December.

- **What.** The canvas read "In other groups", "Tied to this group" and "Groups with no law". It now
  takes its word for a group from the view: `view.group` gives `label` and `plural`, and "group" is
  the default. The view gives `{"label": "section", "plural": "sections"}`, so a law's list reads "In
  other sections".
- **Commits** on `feat/waist1-laws-graph`:
  - `6d139d0`: the code, in `view.ts` (`groupWords`), `viewLayouts.ts`, `ViewNodeCard.tsx` and
    `NodePane.tsx`; the type in `shared/src/graph.ts`; a row and the example in `schema/README.md`.
  - `198610f`: the data made again. Its diff is the `group` key and the times only.
- **Checks.** `npm run typecheck`, `npm run lint` and `npm run build` each exit 0. One shot,
  `shots/r3-lanes-D-law21-sections.png`, from a fresh room, has no console error: 212 cards, 22 arcs,
  83%.

## The data taken off the branch

16 December, on Sid's word: the laws are not to go into the oasis repository, but he looks at them
locally.

- **The branch holds the canvas code only.** The three data commits (`1f1103d`, `24660b8`,
  `198610f`) were dropped by rebase, and no commit of the branch touches `data/waist1.jsonld` or
  `web/public/graphs/`. The tree differs from the old head only by those three files. The branch has
  16 commits on `4c27c59`.
- **The commits after the first data commit have new ids:**

  | Old | New |
  |---|---|
  | `6ae675e` | `1431d3f` |
  | `c6ad4e0` | `3e3a2b1` |
  | `2deed6c` | `30edcfc` |
  | `78b1952` | `b9024b5` |
  | `816fce6` | `205962b` |
  | `6d139d0` | `091bb2c` |
- **The laws stay on disk only.** They live in the checkout as three files that the clone's own
  ignore list (`.git/info/exclude`) keeps out of git. `make/to-canvas.sh [checkout]` writes them,
  from view.py through the converter and the importer, and adds the three paths to that list.
- **Commit messages.** Five code commits (`f564dbc`, `61e71a7`, `240e23f`, `bc717ad`, `3e3a2b1`)
  name the laws graph in their bodies, as the example behind a change. They hold none of the
  laws' text.
