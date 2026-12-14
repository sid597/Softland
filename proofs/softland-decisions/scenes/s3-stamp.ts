// Decision 2 · Who stamps the point an act was judged at. One pipeline, client
// to door to depot to gate to line. Stamp at the door and a rebuild judges again
// from the depots; stamp at the gate and the kept verdict is the truth; seal
// both and each is kept. Then the ratchet: the gate's point only rises.

import { E, clamp01, ramp, win } from "../lib/kf";
import { along, arch, card, pose, setFaces, shots, slab, sprite, steps, tag3, wire, type Ctx, type Part } from "../lib/kit";
import { el, node, type V3 } from "../lib/s3d";

const X = { client: -860, door: -470, depot: -60, gate: 380, line: 560 };
const SLOT = (i: number): number => X.line + i * 58;
const CHECK = `<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>`;

export const buildStamp = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const root = node();
  stage.rig.append(root);
  const k1 = L("k1");
  const k2 = L("k2");
  const k3 = L("k3");
  const k4 = L("k4");
  const k5 = L("k5");
  const k6 = L("k6");
  const k7 = L("k7");

  hud.addChapter(from, index, "Decision 2 of 7", "Who stamps the cut?", "The one that blocks the first kept act");

  // The pipeline.
  const track = slab(2020, 130, `<b class="ln-mid"></b>`, "lane-track");
  track.node.style.transform = stage.at([20, 5, 0]);
  const client = card(210, 150, `<div class="cd"><b>client</b><small>writes an act</small></div>`, "t-mint");
  client.node.style.transform = stage.at([X.client - 150, 110, 0]);
  const door = arch("t-teal");
  door.node.style.transform = stage.at([X.door, 0, 0]);
  const doorSign = card(250, 66, `<div class="cd"><span class="mono">the door</span></div>`, "t-teal");
  doorSign.node.style.transform = stage.at([X.door, 262, 0]);
  const depot = [0, 1, 2, 3].map((i) => {
    const d = slab(210, 150, "", "depot", 18);
    d.node.style.transform = stage.at([X.depot, 30 + i * 26, 0]);
    return d;
  });
  const depotTag = tag3(`depot<small>every act as it arrived</small>`, "sm");
  const gate = arch("t-amber");
  gate.node.style.transform = stage.at([X.gate, 0, 0]);
  const gateSign = card(420, 66, `<div class="cd"><span class="mono gate-ed">the gate · one Rama task</span></div>`, "t-amber");
  gateSign.node.style.transform = stage.at([X.gate, 262, 0]);
  const gateEd = gateSign.front.querySelector(".gate-ed") as HTMLElement;
  const lineTag = tag3(`the line<small>kept for good</small>`, "sm c-teal");
  const table = slab(
    330,
    150,
    `<span class="tb-cap">kept verdicts</span>` +
      [0, 1, 2, 3].map((i) => `<i class="tb-row" style="top:${44 + i * 25}px">${CHECK}<b></b></i>`).join(""),
    "t-amber vtable",
  );
  table.node.style.transform = stage.at([X.line + 150, 6, 215]);
  const tableRows = [...table.top.querySelectorAll<HTMLElement>(".tb-row")];
  root.append(
    track.node,
    client.node,
    door.node,
    doorSign.node,
    ...depot.map((d) => d.node),
    depotTag.el,
    gate.node,
    gateSign.node,
    lineTag.el,
    table.node,
  );

  // The point the gate has seen: it only rises.
  const gauge = card(
    170,
    250,
    `<div class="gauge"><span>the gate has seen</span><i></i><b class="g-mark"></b><em style="bottom:22px">p7</em><em style="bottom:92px">p8</em><em style="bottom:162px">p9</em></div>`,
    "t-amber",
  );
  gauge.node.style.transform = stage.at([X.gate + 650, 140, -210]);
  const gaugeMark = gauge.front.querySelector(".g-mark") as HTMLElement;
  root.append(gauge.node);

  // Two ways back from a rebuild.
  const REPLAY: V3[] = [
    [X.depot, 140, 0],
    [X.depot + 120, 330, 0],
    [X.gate - 120, 330, 0],
    [X.gate - 20, 150, 0],
  ];
  const READ: V3[] = [
    [X.line + 150, 20, 215],
    [X.line + 150, 150, 160],
    [X.line + 150, 150, 60],
    [X.line + 150, 24, 0],
  ];
  const mkArc = (pts: V3[], cls: string) => {
    const wires = pts.slice(1).map((p, i) => wire(pts[i], p, cls, 3));
    const dots = Array.from({ length: 6 }, () => {
      const d = sprite("arc-dot " + cls, "<i></i>");
      root.append(d);
      return d;
    });
    root.append(...wires.map((w) => w.node));
    return { pts, wires, dots };
  };
  const replayArc = mkArc(REPLAY, "w-teal");
  const readArc = mkArc(READ, "w-amber");
  const replayTag = tag3(`rebuild: judge again`, "pill c-teal");
  const readTag = tag3(`rebuild: read the verdict`, "pill c-amber");
  root.append(replayTag.el, readTag.el);

  // The acts. Each is a tile that rides the track, with chips that ride above it.
  type Chip = { tag: ReturnType<typeof tag3>; at: number; row: number; until?: number };
  type Run = { el: HTMLElement; tile: HTMLElement; x: (t: number) => number; y?: (t: number) => number; from: number; chips: Chip[]; refusedAt?: number; landAt: number };
  const mkRun = (keys: Array<[number, number]>, landAt: number): Run => {
    const s = sprite("act-sprite", `<i class="tile3"></i>`);
    root.append(s);
    return { el: s, tile: s.firstElementChild as HTMLElement, x: steps(keys), from: keys[0][0], chips: [], landAt };
  };
  const chip = (run: Run, markup: string, cls: string, at: number, row: number, until?: number): void => {
    const tag = tag3(markup, `pill ${cls}`);
    root.append(tag.el);
    run.chips.push({ tag, at, row, until });
  };

  const a1 = k1.start + 0.5;
  const run1 = mkRun(
    [
      [a1, X.client],
      [a1 + 1.0, X.door],
      [a1 + 1.3, X.door],
      [a1 + 2.3, X.depot],
      [a1 + 2.7, X.depot],
      [a1 + 3.8, X.gate],
      [a1 + 4.5, X.gate],
      [a1 + 5.3, SLOT(0)],
    ],
    a1 + 5.3,
  );
  chip(run1, "which rules?", "c-red", k2.start + 0.6, 0, k3.start);
  chip(run1, "which point of the base?", "c-red", k2.start + 2.6, 1, k3.start);

  const a2 = k3.start + 0.2;
  const rebuild2 = a2 + 3.4;
  const run2 = mkRun(
    [
      [a2, X.client],
      [a2 + 1.0, X.door],
      [a2 + 1.4, X.door],
      [a2 + 2.4, X.depot],
      [rebuild2 + 1.5, X.depot],
      [rebuild2 + 1.5001, X.gate],
      [rebuild2 + 2.0, X.gate],
      [rebuild2 + 2.7, SLOT(1)],
    ],
    rebuild2 + 2.7,
  );
  chip(run2, "point · edition", "c-teal", a2 + 1.1, 0, k4.start + 0.2);

  const a3 = k4.start + 0.1;
  const run3 = mkRun(
    [
      [a3, X.client],
      [a3 + 0.8, X.door],
      [a3 + 1.6, X.depot],
      [a3 + 2.5, X.gate],
      [a3 + 3.1, X.gate],
      [a3 + 3.8, SLOT(2)],
    ],
    a3 + 3.8,
  );
  chip(run3, "verdict · edition · point", "c-amber", a3 + 2.6, 0, k5.start + 0.6);

  const a4 = k6.start + 0.3;
  const run4 = mkRun(
    [
      [a4, X.client],
      [a4 + 1.1, X.door],
      [a4 + 1.7, X.door],
      [a4 + 2.8, X.depot],
      [a4 + 3.1, X.depot],
      [a4 + 4.2, X.gate],
      [a4 + 5.2, X.gate],
      [a4 + 6.1, SLOT(3)],
    ],
    a4 + 6.1,
  );
  chip(run4, "what the writer saw", "c-teal", a4 + 1.3, 0);
  chip(run4, "verdict", "c-amber", a4 + 4.4, 1);
  chip(run4, "rule digest", "c-amber", a4 + 4.8, 2);
  chip(run4, "the point it saw", "c-amber", a4 + 5.2, 3);

  const a5 = k7.start + 0.2;
  const run5 = mkRun(
    [
      [a5, X.client],
      [a5 + 0.8, X.door],
      [a5 + 1.6, X.depot],
      [a5 + 2.5, X.gate],
      [a5 + 3.4, X.gate],
      [a5 + 4.1, SLOT(4)],
    ],
    a5 + 4.1,
  );
  run5.refusedAt = a5 + 2.7;
  chip(run5, "claims an older point", "c-red", a5 + 0.2, 0, a5 + 4.6);
  const runs = [run1, run2, run3, run4, run5];

  // Under one edition both rebuilds agree; under a new one they split.
  const flip = k5.start + (k5.end - k5.start) * 0.58;
  const verdictA = tag3(`judged again: <b class="va">✓</b>`, "pill c-teal");
  const verdictB = tag3(`kept verdict: <b>✓</b>`, "pill c-amber");
  const va = verdictA.el.querySelector(".va") as HTMLElement;
  root.append(verdictA.el, verdictB.el);

  // Flat layer.
  const bar = hud.optionBar(
    [
      { k: "A", label: "Stamp at the door" },
      { k: "B", label: "Stamp at the gate" },
      { k: "C", label: "Seal both" },
    ],
    k3.start - 0.4,
    to - 0.7,
  );
  bar.light(0, k3.start, k3.end + 0.2);
  bar.light(1, k4.start, k4.end + 0.2);
  bar.light(2, k6.start, to);
  bar.lean(2, k6.start + 0.4);
  hud.tag(`<b>Core.lean</b> · replay_gate`, k5.start + 0.2, k6.start, 0);
  hud.tag(`<b>Core.lean</b> · judging_again_under_new_code_differs`, flip, k6.start, 1);
  hud.tag(`<b>Keepers.lean</b> · sealed`, k6.start + 1.0, to - 0.7, 0);
  hud.tag(`<b>Core.lean</b> · ratchet`, k7.start + 0.4, to - 0.7, 1);
  hud.callout({
    title: "Your call of 13 October",
    sub: "run again from the depots,<br>and the store comes out the same",
    tone: "teal",
    x: 150,
    y: 280,
    side: "r",
    anchor: [X.depot - 105, 100, 75],
    from: k3.start + 3.6,
    to: k4.start - 0.1,
  });
  hud.callout({
    title: "It only rises",
    sub: "so a claimed point<br>can't backdate an act",
    tone: "amber",
    x: 1480,
    y: 250,
    side: "l",
    anchor: [X.gate + 735, 220, -210],
    from: k7.start + 0.5,
    to: to - 0.7,
  });

  f.sound("pop", a1 + 1.0, { gain: -9 });
  f.sound("tick", a1 + 3.8, { gain: -4 });
  f.sound("pass", a2 + 1.1, { gain: -8 });
  f.sound("pass", a3 + 2.6, { gain: -8, pitch: 2 });
  f.sound("fail", flip + 0.1, { gain: -7 });
  f.sound("pass", a4 + 1.3, { gain: -8 });
  f.sound("pass", a4 + 4.4, { gain: -7, pitch: 4 });
  f.sound("fail", a5 + 2.7, { gain: -6 });

  const cam = shots([
    [from, pose(-600, 150, 0, -24, 15, 1700)],
    [k1.end, pose(-150, 160, 0, -12, 16, 2050)],
    [k2.start + 2.4, pose(300, 190, 0, -8, 15, 1480)],
    [k3.start + 1.2, pose(-380, 180, 0, -16, 17, 1560)],
    [k3.start + 4.6, pose(150, 210, 0, -10, 18, 1780)],
    [k4.start + 2.6, pose(480, 140, 100, 6, 25, 1560)],
    [k4.end + 0.3, pose(480, 140, 100, 10, 25, 1540)],
    [k5.start + 1.5, pose(300, 260, 0, -6, 13, 1420)],
    [k5.end, pose(300, 260, 0, -2, 13, 1400)],
    [k6.start + 1.6, pose(-230, 170, 0, -14, 20, 2250)],
    [k6.start + 5.0, pose(430, 230, 0, -4, 17, 1480)],
    [k6.end + 0.2, pose(450, 230, 0, 0, 17, 1460)],
    [k7.start + 2.0, pose(470, 190, -60, 9, 19, 1700)],
    [to, pose(470, 190, -60, 14, 19, 1660)],
  ]);

  const stations = [...track.faces, ...client.faces, ...door.faces, ...doorSign.faces, ...gate.faces, ...gateSign.faces, ...depot.flatMap((d) => d.faces)];

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);
    const inP = ramp(t, from + 0.15, 0.9, E.out5);
    setFaces(stations, inP);
    depotTag.at(stage, [X.depot, 190, 0], 1, inP * (1 - 0.7 * win(t, k3.start + 3.2, k4.start, 0.4, 0.4)));
    lineTag.at(stage, [X.line + 150, 96, -110], 1, inP * (1 - ramp(t, k4.start, 0.5)));

    const doorLit = Math.max(win(t, k3.start, k3.end + 0.2, 0.4, 0.5), win(t, k6.start, k6.start + 3.4, 0.4, 0.6));
    const gateLit = Math.max(win(t, k4.start, k4.end + 0.2, 0.4, 0.5), ramp(t, k6.start + 3.4, 0.6));
    doorSign.node.style.setProperty("--glow", doorLit.toFixed(3));
    gateSign.node.style.setProperty("--glow", gateLit.toFixed(3));
    door.membrane.style.opacity = (0.16 + 0.5 * doorLit).toFixed(3);
    gate.membrane.style.opacity = (0.16 + 0.5 * gateLit).toFixed(3);

    // The kept-verdict table belongs to the gate's side.
    const tableP = Math.max(win(t, k4.start + 0.4, k5.end + 0.3, 0.6, 0.5), ramp(t, k6.start + 3.6, 0.7));
    setFaces(table.faces, tableP);
    table.node.style.display = tableP > 0.001 ? "" : "none";
    const kept = [run3.landAt - 1.0, run4.landAt - 1.2, run5.landAt - 1.2, 1e9];
    tableRows.forEach((row, i) => {
      row.style.opacity = ramp(t, i === 0 ? k4.start + 1.2 : kept[i - 1], 0.4).toFixed(3);
    });
    const edition2 = t >= flip && t < k6.start - 0.2;
    const edText = edition2 ? "the gate · rules, edition 2" : t >= k5.start ? "the gate · rules, edition 1" : "the gate · one Rama task";
    if (gateEd.textContent !== edText) gateEd.textContent = edText;

    // Rebuild arcs.
    const replayP = Math.max(win(t, k3.start + 3.0, k4.start + 0.4, 0.6, 0.6), win(t, k5.start, k5.end + 0.3, 0.5, 0.5), ramp(t, k6.start + 5.6, 0.8) * 0.8);
    const readP = Math.max(win(t, k4.start + 3.0, k5.end + 0.3, 0.6, 0.5), ramp(t, k6.start + 5.6, 0.8));
    const drawArc = (arc: ReturnType<typeof mkArc>, p: number, grow: number): void => {
      arc.wires.forEach((w, i) => w.draw(clamp01(grow * arc.wires.length - i), p * 0.75));
      arc.dots.forEach((d, i) => {
        const u = (t * 0.45 + i / arc.dots.length) % 1;
        d.style.transform = stage.billboard(along(arc.pts, u));
        (d.firstElementChild as HTMLElement).style.opacity = (p * grow * Math.sin(Math.PI * u)).toFixed(3);
      });
    };
    drawArc(replayArc, replayP, ramp(t, k3.start + 3.0, 0.9));
    drawArc(readArc, readP, ramp(t, k4.start + 3.0, 0.9));
    replayTag.at(stage, [(X.depot + X.gate) / 2, 376, 0], 1, replayP);
    readTag.at(stage, [X.line + 150, 196, 150], 0.9, readP * (1 - ramp(t, k6.start, 0.5)));

    // One edition: the same. A new edition: they split.
    const showV = win(t, k5.start + 0.4, k6.start - 0.2, 0.4, 0.4);
    verdictA.at(stage, [X.gate - 150, 420, 0], 1, showV);
    verdictB.at(stage, [X.gate + 190, 420, 0], 1, showV);
    const vaText = t >= flip ? "✕" : "✓";
    if (va.textContent !== vaText) va.textContent = vaText;
    verdictA.el.classList.toggle("split", t >= flip);
    gateSign.node.classList.toggle("ed2", edition2);

    // The gauge.
    const gaugeP = ramp(t, k6.end - 0.6, 0.8, E.out5);
    setFaces(gauge.faces, gaugeP);
    gauge.node.style.display = gaugeP > 0.001 ? "" : "none";
    gaugeMark.style.bottom = `${(22 + 140 * ramp(t, k6.end, 1.8, E.io)).toFixed(1)}px`;

    for (const run of runs) {
      const x = run.x(t);
      const live = t >= run.from;
      const landed = ramp(t, run.landAt - 0.05, 0.3);
      const inReplay = run === run2 && t > rebuild2 && t < rebuild2 + 1.5;
      const pos: V3 = inReplay ? along(REPLAY, clamp01((t - rebuild2) / 1.5)) : [x, 16, 0];
      run.el.style.transform = inReplay ? stage.billboard(pos) : stage.flat(pos, 1 - 0.3 * landed);
      run.tile.style.opacity = live ? ramp(t, run.from, 0.3).toFixed(3) : "0";
      const refused = run.refusedAt !== undefined && t >= run.refusedAt;
      run.tile.className = `tile3${refused ? " hollow" : landed > 0.5 ? " kept" : ""}`;
      run.chips.forEach((c) => {
        const p = win(t, c.at, c.until ?? Infinity, 0.3, 0.3) * (live ? 1 : 0);
        c.tag.at(stage, [pos[0], pos[1] + 92 + c.row * 54, pos[2]], 1.15, p);
      });
    }
  };

  return { root, update, hide: () => undefined };
};
