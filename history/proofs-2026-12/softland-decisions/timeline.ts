// When each beat and each part starts. tools/layout.mjs writes timeline.json from
// script.json and the length of every spoken line, so nothing here is set by hand.
import data from "./timeline.json";

type BeatRow = { id: string; part: string; length: number };
const rows = data.beats as BeatRow[];

export const LENGTHS: Record<string, number> = Object.fromEntries(rows.map((row) => [row.id, row.length]));

export const T: Record<string, number> = {};
let clock = 0;
for (const row of rows) {
  T[row.id] = clock;
  clock += row.length;
}
export const END = clock;

// Each part's window in the film.
export const PARTS: Record<string, { from: number; to: number; index: number }> = {};
(data.parts as Array<{ id: string; beats: string[] }>).forEach((part, index) => {
  const from = T[part.beats[0]];
  const to = part.beats.reduce((end, id) => Math.max(end, T[id] + LENGTHS[id]), from);
  PARTS[part.id] = { from, to, index };
});
