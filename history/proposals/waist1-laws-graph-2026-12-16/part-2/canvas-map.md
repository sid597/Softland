# The canvas's code, as it takes a graph in and shows it

Facts gathered read-only on 16 December 2026 from `dg-tldraw-web-view` at `4c27c59` (Sid's PR 23,
branch `feat/swimlane-initial-views`), by an Opus gatherer; condensed here for the build. Line
numbers are of that commit. Commit `59d8832` on `feat/waist1-laws-graph` has since changed
`GraphProvider.tsx`, `Canvas.tsx`, `web/app/page.tsx` and `tools/import-jsonld.mjs` (a graph beside
the default one), so lines there have moved.

## Data in

- `tools/import-jsonld.mjs` reads nodeSchema (`label`, `subClassOf[0]` → baseType, `prefix`, `color`,
  `content` → description), relationDef (`label`, `inverseOf`, `domain`, `range`, `subPropertyOf[0]`;
  the web reads only `label` and `inverseOf`), relationInstance (only `predicate`, `source`,
  `destination`, `@id`: **every other key is dropped**), node instances (type = first `@type` that is a
  known nodeSchema; known keys @id, @type, title, label, aliases, grounding, content, created,
  modified, creator, tags, extras, status; every other top-level key goes into `extras`). Ids are the
  last IRI segment when unique. Tasks come from `task/<slug>` tags; a task's label from
  `extras.taskType` on a node with exactly one task.
- Store types: `shared/src/graph.ts` (GraphNode 42-61; GraphRelation `{id,type,source,destination}`
  63-68).
- `tools/mira-to-dg-jsonld.mjs`: kind → prefix fixed (94-104), node schemas (183-244) and 12 relation
  defs (247-260) hardcoded, Experiment 1's six step tasks fixed (77-85), claim standing counted from
  supports/opposes (136-145), extras miraId, miraType, taskType, locator, citekey, stepNumber,
  studyRole (321-343), RelationInstance warrants folded into markdown (44-57, 309-319). Reads only a
  node's first type.

## Cards (`web/components/DiscourseNodeShapeUtil.tsx`)

- Stored props (`shared/src/discourseNodeShape.ts:12-32`); a new prop needs a migration and a worker
  redeploy, `shape.meta` is free-form (the layout writes dgTier, dgIsSynthesis, … into it,
  `epiflowLayout.ts:687-707`).
- Body text is `node.label` (157, 589). Eyebrow (490-498). Node id (541-543), Open button (544-568).
- Colour (259-274) is overridden for contested claims, Questions, apex, synthesis, action cards;
  schema colour shows for claim, evidence, process and artifact tiers. Tier from `meta.dgTier`, else
  type id QUE/EVD/CLM/REQ/SRC or a baseType ending, else "process" (117-141).
- `status` is never shown on the card (only tested with `/^contested/i`, 211, 262). Tags not shown.
- Micro-pills row (411-488, rendered 593-623, hidden below 0.42 zoom). Places a status line could go:
  the pill row, the eyebrow, beside the id, or a footer strip like the Evidence strip (639-712).

## Relations and arrows

- Only `syncRelationArrows` (`web/lib/epiflowLayout.ts:2881-3049`) makes arrows; called by
  `applyLayoutPreset` (3293), `relayoutCurrentCards` (3497), the All links / Labels toggles
  (`LayoutControls.tsx:184, 198`). Start = source card, end = destination card.
- A relation is drawn only if in the preset's main set (2945) from `getPresetRelationPolicy`
  (604-652): `ARGUMENT_RELS` (73), `SPINE_RELS` (74), `ALL_VISUAL_RELS` (75-88); secondary links
  625-641. **Any other relation name is never drawn as an arrow.**
- `styleForRelation` (2679-2850): colour, dash, width, label per name; default grey #64748B with the
  relationDef label (2831-2843). Labels only when the Labels toggle is on (2994).
- Relation names are hardcoded across `epiflowLayout.ts` (73-88, 185, 237, 240, 313-327, 386-575,
  618-638, 887, 902, 1026-1656, 1804, 1852-1859, 2038-2053, 2210-2229, 2472-2504, 2685-2830, 2967),
  `focusState.ts` (85-121, 164, 170, 264) and the card (200-228). Type prefixes are compared in
  `epiflowLayout.ts` 151-158, the card, `focusState.ts`, `NodePane.tsx` 33-36, 75, `ExplorePane.tsx`
  218, `graph.ts` 113.

## Layout and presets (`web/lib/epiflowLayout.ts`)

- Roles: `roleOfNode` (145-169): type id, then baseType, then link counts for unknown types.
- `discoverGlobalStructure` (367-598); presets `LAYOUT_PRESETS` (98-131), type `LayoutPresetId` (32);
  dispatch `buildPlanForNodes` (3098-3115) → a `LayoutPlan` (846-852); `FramePlan.kind` (818-828) and
  `FRAME_KIND_PALETTE` (`CustomTldrawUtils.tsx:56-99`).
- Offered presets: `getAvailablePresets` (184-227), used by the toolbar (`LayoutControls.tsx:42,
  243-247`) and the home page. The URL's `?preset=` is checked against all presets
  (`LayoutControls.tsx:46-48`); `?algo=smacof`, `?task=`, `preset=blank`. Seeding only when the page
  has no shapes, 180 ms after load.
- Node selection `selectNodesForPreset` (271-336): task closure, then a cap of 160 by link count.
- Task scoping: the dropdown shows only above 90 nodes (`LayoutControls.tsx:43, 219-234`); tasks are
  the importer's `task/*`; `getTaskScopes` (248-258) keeps tasks whose closure has ≥4 nodes, the
  closure adds one hop over hardcoded relation names (230-245); `getRecommendedTaskScope` (261-269).
- To add a preset: `LayoutPresetId` (32), `LAYOUT_PRESETS` (98-131), `getAvailablePresets` (184-227),
  `selectNodesForPreset` (271-336), `getPresetRelationPolicy` (604-652), `buildPlanForNodes`
  (3098-3115), roles/tiers (`roleOfNode` 145-169, `tierOfNode`/`sizeForTier` 658-685, the card's
  `inferTier` 117-141), `styleForRelation` and `relationOverlayStyle` (`focusState.ts:81-133`),
  `FramePlan.kind` and the frame palette, `collectTaskClosureIds` (230-245).

## Focus spotlight (`web/lib/focusState.ts`)

- Client-local atom (31), not synced, no undo. Selection over hover. `resolveSpotlight` (176-308)
  adds one hop both ways over every "visual" relation (233-241; visual excludes `part_of`, names
  ending in `-inverse`, defs with `inverseOf`, 163-168), both ends on the canvas (226). Links with no
  arrow are drawn as SVG curves with labelled pills (`CustomTldrawUtils.tsx:392-478`).

## Side panel

- `NodePane.tsx`: type pill, id, "· status" (69-73), label, short title; buttons (79-108); markdown
  content (`markdown.ts`, links `#<id>`, `/nodes/<id>` open that node); linked nodes grouped by
  relation label (114-152; `graph.ts:38-54`), incoming by the inverse def's label; Metadata fold shows
  every non-empty extras key (159-186).
- `ExplorePane.tsx`: search, Type / Trust signals / Task / Canvas on-off filters.

## Running

- `npm run dev` (next dev in `web/`); Next 16.4.6, React 19.3.0, tldraw 5.6.2. Node here is v20.20.2;
  npm warns on the engines field and runs. No sync worker: canvases persist in IndexedDB under
  `dg-canvas-<roomId>`; a room is seeded only when empty, so a fresh room name gives a fresh layout.
- Headless browser: `shot-scraper` (`/home/sid/.local/bin/shot-scraper`, Python Playwright 1.61.0,
  browsers in `/home/sid/.cache/ms-playwright`); Google Chrome at `/usr/bin/google-chrome`. No
  Playwright in the repo's `node_modules`.
