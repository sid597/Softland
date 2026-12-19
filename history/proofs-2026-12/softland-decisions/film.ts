// Softland: the seven decisions. A narrated 3D walkthrough, rendered frame by
// frame by the motion engine in /mnt/data/projects/dg-demo-videos/motion (this
// folder is data for it; the engine is not changed).
//
//   cd /mnt/data/projects/discourse-graph/apps/roam
//   M=/mnt/data/projects/dg-demo-videos/motion/engine/cli.ts
//   F=/mnt/data/projects/Softland/proofs/softland-decisions
//   node $F/tools/layout.mjs               # lay the lines out from the voice clips
//   npx tsx $M voiceover $F --fit          # speak any line that has no clip yet (then layout again)
//   npx tsx $M still $F --at 5,20 --sheet --dsf 1
//   npx tsx $M render $F --dsf 2           # 4K and 1080p, 60 fps
//   npx tsx $M voiceover $F                # voice and sounds onto the 1080p
//
// script.json is the one source for words and pauses. A part is a file under
// scenes/, given its window in the film.
import { addCss, defineFilm } from "/mnt/data/projects/dg-demo-videos/motion/engine/runtime";
import css from "./film.css";
import { Hud } from "./lib/hud";
import type { Ctx, Part } from "./lib/kit";
import { Stage3D } from "./lib/s3d";
import { buildWorld } from "./lib/world";
import narration from "./narration.json";
import partsCss from "./parts.css";
import { buildMap } from "./scenes/s1-map";
import { buildGate } from "./scenes/s2-gate";
import { buildStamp } from "./scenes/s3-stamp";
import { buildOwners } from "./scenes/s4-owners";
import { buildTree } from "./scenes/s5-tree";
import { buildKeys } from "./scenes/s6-keys";
import { buildReplaces } from "./scenes/s7-replaces";
import { buildMachine } from "./scenes/s8-machine";
import { buildPlan } from "./scenes/s9-plan";
import script from "./script.json";
import timeline from "./timeline.json";
import { END, PARTS, T } from "./timeline";
import spoken from "./voice-durations.json";

addCss(css);
addCss(partsCss);

type Line = { id: string; beat: string; at: number; text: string };
const lines = narration.lines as Line[];
const durations = spoken as Record<string, number>;
const shown: Record<string, string> = {};
for (const part of script.parts)
  for (const beat of part.beats)
    for (const line of beat.lines as Array<{ id: string; text: string; show?: string }>)
      shown[line.id] = line.show ?? line.text;

// When a narration line starts and ends in the film.
const lineTime = (id: string): { start: number; end: number; text: string } => {
  const line = lines.find((candidate) => candidate.id === id);
  if (!line) throw new Error(`No narration line "${id}"`);
  const start = T[line.beat] + line.at;
  return { start, end: start + (durations[id] ?? 3), text: shown[id] ?? line.text };
};

const BUILDERS: Record<string, (ctx: Ctx) => Part> = {
  map: buildMap,
  d1: buildGate,
  d2: buildStamp,
  d3: buildOwners,
  d45: buildTree,
  d6: buildKeys,
  d7: buildReplaces,
  machine: buildMachine,
  plan: buildPlan,
};

defineFilm({ title: "Softland: the seven decisions", width: 1920, height: 1080, fps: 60, duration: END }, (f) => {
  const stage = new Stage3D(1920, 1080, 1700);
  f.world.append(stage.el);
  const world = buildWorld(stage);
  const hud = new Hud(f.overlay, stage, END, timeline.parts.length);
  hud.setSubs(lines.map((line) => lineTime(line.id)));
  for (const row of timeline.beats) f.beat(row.id, T[row.id], { title: row.id, shows: `Part ${row.part}.` });

  const parts: Array<{ from: number; to: number; part: Part }> = [];
  for (const { id } of timeline.parts) {
    const build = BUILDERS[id];
    if (!build) continue;
    const { from, to, index } = PARTS[id];
    if (index > 0) hud.cut(from);
    parts.push({ from, to, part: build({ f, stage, hud, L: lineTime, from, to, index, END }) });
  }

  f.fn({ at: 0, dur: END }, (_p, t) => {
    for (const { from, to, part } of parts) {
      const on = t >= from && (t < to || to >= END);
      part.root.style.display = on ? "" : "none";
      if (on) part.update(t);
      else part.hide();
    }
    world(t);
    hud.update(t);
  });
});
