// Part 9 · What can start today, and what waits on which decision. Three
// platforms: five tracks that need no answer, one that waits on decisions 2
// and 6, two that wait on the rest. Then the seven lines to reply with.

import { E, clamp01, ramp, win } from "../lib/kf";
import { card, pose, setFaces, shots, slab, tag3, type Ctx, type Part } from "../lib/kit";
import { el, node } from "../lib/s3d";

type Track = { n: number; name: string; sub: string; col: 0 | 1 | 2; x: number; z: number };

export const buildPlan = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const root = node();
  stage.rig.append(root);
  const p1 = L("p1");
  const p2 = L("p2");
  const p3 = L("p3");
  const p4 = L("p4");
  const p5 = L("p5");

  hud.addChapter(from, index, "Build plan", "What can start today", "And what waits on which decision");

  const COLS = [
    { x: -690, w: 900, tone: "t-teal", head: `Start today`, sub: `no decision needed` },
    { x: 60, w: 400, tone: "t-amber", head: `After 2 and 6`, sub: `the shape of the record` },
    { x: 660, w: 620, tone: "t-violet", head: `After 1, 3, 4, 5, 7`, sub: `rules on top of it` },
  ];
  const floors = COLS.map((c) => {
    const s = slab(c.w, 560, "", c.tone, 14);
    s.node.style.transform = stage.at([c.x, 8, 0]);
    const head = tag3(`${c.head}<small>${c.sub}</small>`, c.tone === "t-teal" ? "c-teal" : c.tone === "t-amber" ? "c-amber" : "c-violet");
    root.append(s.node, head.el);
    return { ...c, s, head };
  });
  const TRACKS: Track[] = [
    { n: 1, name: "Bug sweep", sub: "store and sign-in", col: 0, x: -960, z: 130 },
    { n: 2, name: "No magic owner", sub: "with A3, A4, A5", col: 0, x: -690, z: 130 },
    { n: 3, name: "Live-read fence", sub: "two-term streaming", col: 0, x: -420, z: 130 },
    { n: 4, name: "Metered evaluator", sub: "standing alone", col: 0, x: -825, z: -130 },
    { n: 5, name: "Outbox and vault", sub: "after-commit work", col: 0, x: -555, z: -130 },
    { n: 6, name: "Act and kept verdict", sub: "the stored shape", col: 1, x: 60, z: 40 },
    { n: 7, name: "Quorums, clock port", sub: "decision 3", col: 2, x: 520, z: 60 },
    { n: 8, name: "Gate mode, chartering, siblings", sub: "decisions 1, 4, 5, 7", col: 2, x: 800, z: -80 },
  ];
  const tones = ["t-teal", "t-amber", "t-violet"];
  const cards = TRACKS.map((tr) => {
    const c = card(250, 170, `<div class="cd"><span class="trk-n">${tr.n}</span><b class="trk-name">${tr.name}</b><small>${tr.sub}</small></div>`, tones[tr.col]);
    root.append(c.node);
    return { ...tr, c };
  });

  // The seven lines to reply with.
  const ROWS: Array<[string, string[], number]> = [
    ["Gate", ["A formulas, workers after", "B evaluator inside", "C values only"], 0],
    ["Cut", ["A door", "B gate", "C seal both"], 2],
    ["Second owner", ["A one decides", "B neither can", "C clock port"], 2],
    ["Nodes", ["A parties", "B grants"], 1],
    ["Base", ["A one in the code", "B binding is lending"], 1],
    ["Keys", ["A a key on every act", "B the door's word"], 0],
    [":replaces", ["A at the gate", "B a cite, siblings stand"], 1],
  ];
  const tally = hud.add(
    el(
      "tally",
      `<div class="tl-head">Seven answers<small>the session's lean is marked. Two and six unblock the record.</small></div>` +
        ROWS.map(
          ([name, opts, lean], i) =>
            `<div class="tl-row${i === 1 || i === 5 ? " first" : ""}"><b>${i + 1}</b><span class="tl-nm">${name}</span>${opts
              .map((o, k) => `<i class="${k === lean ? "lean" : ""}">${o}</i>`)
              .join("")}</div>`,
        ).join(""),
    ),
  );
  const tallyRows = [...tally.querySelectorAll<HTMLElement>(".tl-row")];

  hud.tag(`<b>first kept act</b> · needs the shape of track 6`, p3.start + 0.6, p5.end + 0.4, 0);

  const greenAt = [0, 0.19, 0.4, 0.6, 0.82].map((u) => p2.start + (p2.end - p2.start) * u);
  greenAt.forEach((at, i) => f.sound("pop", at + 0.1, { gain: -8, pitch: i * 2 }));
  f.sound("pass", p3.start + 0.6, { gain: -7, pitch: 2 });
  f.sound("pop", p4.start + 0.6, { gain: -8 });
  f.sound("pop", p4.start + 3.0, { gain: -8, pitch: 2 });
  f.sound("chime", p5.end + 0.5, { gain: -9 });

  const cam = shots([
    [from, pose(-40, 150, 0, -16, 29, 2700)],
    [p1.end, pose(-60, 150, 0, -10, 30, 2600)],
    [p2.start + 1.6, pose(-760, 130, 40, -12, 25, 1750)],
    [p2.end, pose(-600, 130, 20, -2, 25, 1720)],
    [p3.start + 1.6, pose(60, 130, 40, 0, 24, 1500)],
    [p3.end, pose(80, 130, 40, 5, 24, 1480)],
    [p4.start + 1.8, pose(650, 130, 20, 8, 25, 1750)],
    [p4.end, pose(680, 130, 20, 13, 25, 1720)],
    [p5.start + 1.6, pose(-40, 150, 0, -6, 30, 2650)],
    [p5.end + 0.6, pose(-40, 200, 0, -2, 34, 3500)],
    [to, pose(-40, 220, 0, 2, 36, 3600)],
  ]);

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);
    const end = ramp(t, p5.end + 0.5, 0.9);
    floors.forEach((fl, i) => {
      const p = ramp(t, from + 0.2 + i * 0.25, 0.9, E.out5);
      setFaces(fl.s.faces, p * (1 - 0.6 * end), end * 3);
      fl.s.node.style.transform = stage.at([fl.x, 8 - (1 - p) * 60, 0]);
      fl.head.at(stage, [fl.x, 330, -250], 1, p * (1 - end));
      fl.s.node.style.setProperty(
        "--glow",
        (0.5 * (i === 0 ? win(t, p1.start + 1.6, p2.end, 0.5, 0.6) : i === 1 ? win(t, p3.start, p3.end + 0.3, 0.5, 0.6) : win(t, p4.start, p4.end + 0.3, 0.5, 0.6))).toFixed(3),
      );
    });
    cards.forEach((cd, i) => {
      const at = cd.col === 0 ? greenAt[i] - 0.15 : cd.col === 1 ? p3.start + 0.3 : p4.start + 0.4 + (i - 6) * 2.4;
      const base = ramp(t, from + 0.9 + i * 0.09, 0.7, E.out5);
      const lit = ramp(t, at, 0.5, E.out);
      cd.c.node.style.transform = stage.at([cd.x, 110 + 26 * Math.sin(Math.PI * clamp01((t - at) / 0.6)) * (t > at ? 1 : 0), cd.z]);
      setFaces(cd.c.faces, base * (0.35 + 0.65 * lit) * (1 - 0.75 * end), end * 3);
      cd.c.node.style.setProperty("--glow", (0.7 * win(t, at, at + 1.6, 0.3, 0.9)).toFixed(3));
    });

    tally.style.opacity = end.toFixed(3);
    tally.style.translate = `-50% ${((1 - end) * 24).toFixed(2)}px`;
    tallyRows.forEach((row, i) => {
      row.style.opacity = ramp(t, p5.end + 0.9 + i * 0.16, 0.45).toFixed(3);
    });
  };

  return {
    root,
    update,
    hide: () => {
      tally.style.opacity = "0";
    },
  };
};
