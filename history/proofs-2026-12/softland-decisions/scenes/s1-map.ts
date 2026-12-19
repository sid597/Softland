// Part 1 · The map. Left: the store as it stands since 9 December. Right: the
// core the proofs converge on, as three planes. Then the 57 choices cross over:
// most settle into the record as defaults, seven stay as decisions.

import { E, bump, clamp01, lerp, ramp, rng, win } from "../lib/kf";
import type { Ctx, Part } from "../lib/kit";
import { box, camPath, el, face, node, type Cam, type V3 } from "../lib/s3d";

const SX = -1150;
const CX = 1150;

// The store: a plinth, a monolith on it, the magic owner above.
const PL = { w: 1040, h: 24, d: 560 };
const MO = { w: 800, h: 440, d: 110 };
const MOY = PL.h + 14 + MO.h / 2;
const MOZ = -70;
const CUBE = 88;
const CUBE_Y = MOY + MO.h / 2 + 22 + CUBE / 2;
const CUBE_X = SX + 262;

// The core: three planes.
const PW = 1150;
const PD = 560;
const Y_REC = 110;
const Y_FLO = 410;
const Y_REA = 710;
const REC_TOP = Y_REC + 7;
const FLO_TOP = Y_FLO + 3;
const REA_TOP = Y_REA + 5;

// A point on a plane's surface, from the surface's own left/top in units.
const onPlane = (lx: number, ly: number, y: number): V3 => [CX - PW / 2 + lx, y, -PD / 2 + ly];

const LINE_Y = [90, 180, 270, 360, 450];
const GATE_Y = LINE_Y[2];
const ACT_X = (k: number): number => 90 + 46 * k;
const DEF_X = (k: number): number => 640 + 46 * k;
const ACTS_ON_LINE = [10, 8, 6, 9, 7];

const CHECK = `<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>`;
const CROSS = `<svg viewBox="0 0 24 24"><path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/></svg>`;

const DECISIONS = [
  "Gate execution",
  "Who stamps the cut",
  "The vanished owner",
  "Grant or party",
  "No magic :base",
  "Keys and identity",
  ":replaces and refusals",
];

const bezier = (a: V3, c: V3, b: V3, u: number): V3 => {
  const v = 1 - u;
  return [
    v * v * a[0] + 2 * v * u * c[0] + u * u * b[0],
    v * v * a[1] + 2 * v * u * c[1] + u * u * b[1],
    v * v * a[2] + 2 * v * u * c[2] + u * u * b[2],
  ];
};

const mix3 = (a: V3, b: V3, p: number): V3 => [lerp(a[0], b[0], p), lerp(a[1], b[1], p), lerp(a[2], b[2], p)];

export const buildMap = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const END = to;
  const rig = node();
  stage.rig.append(rig);
  const s1a = L("s1a");
  const s1b = L("s1b");
  const s2a = L("s2a");
  const s2b = L("s2b");
  const s3 = L("s3");
  const c1a = L("c1a");
  const c1b = L("c1b");
  const c1c = L("c1c");
  const c2 = L("c2");
  const lawA = L("lawA");
  const lawB = L("lawB");
  const sevA = L("sevA");
  const sevB = L("sevB");
  const sevC = L("sevC");
  const sevD = L("sevD");

  hud.addChapter(from, index, "Softland · the seven decisions", "The map", "The store today · the converged core");

  const shadeS = node();
  shadeS.style.transform = stage.at([SX, 1, 0]);
  shadeS.append(face(1700, 1000, "rotateX(90deg)", "shade"));
  const shadeC = node();
  shadeC.style.transform = stage.at([CX, 1, 0]);
  shadeC.append(face(1900, 1150, "rotateX(90deg)", "shade"));
  rig.append(shadeS, shadeC);

  // ---------------------------------------------------------------- the store
  const plinth = box(PL.w, PL.h, PL.d, "plinth");
  plinth.node.style.transform = stage.at([SX, PL.h / 2, 0]);
  const mono = box(MO.w, MO.h, MO.d, "mono");
  mono.node.style.transform = stage.at([SX, MOY, MOZ]);

  const TILE = 32;
  const GAPX = (728 - 19 * TILE) / 18;
  const states: string[] = [
    ...Array(42).fill("broken"),
    ...Array(17).fill("stands"),
    ...Array(14).fill("vacuous"),
    ...Array(3).fill("unchecked"),
  ];
  const shuffle = rng(77);
  for (let i = states.length - 1; i > 0; i -= 1) {
    const j = Math.floor(shuffle() * (i + 1));
    [states[i], states[j]] = [states[j], states[i]];
  }
  mono.front.innerHTML =
    `<div class="mf-name">src-store</div><div class="mf-chip">unchanged since 9 Dec</div>` +
    `<div class="mf-cap">76 sentences · from your statements</div>` +
    `<div class="mf-grid">${states
      .map((_, i) => {
        const col = i % 19;
        const row = Math.floor(i / 19);
        return `<i class="tile" style="left:${(col * (TILE + GAPX)).toFixed(2)}px;top:${(row * (TILE + GAPX)).toFixed(2)}px"></i>`;
      })
      .join("")}<b class="mf-scan"></b></div>` +
    `<div class="mf-read"><span class="mf-num">0</span><span class="mf-of">/ 76</span><span class="mf-lab">broken, each replayed on the gate's own code</span></div>`;
  const tiles = [...mono.front.querySelectorAll<HTMLElement>(".tile")];
  const scan = mono.front.querySelector(".mf-scan") as HTMLElement;
  const num = mono.front.querySelector(".mf-num") as HTMLElement;
  const chip = mono.front.querySelector(".mf-chip") as HTMLElement;
  const scan0 = s1b.start + 0.1;
  const scanDur = Math.max(1.6, s1b.end - s1b.start - 0.2);
  const tileAt = tiles.map((_, i) => scan0 + (((i % 19) + 0.5) / 19) * scanDur + Math.floor(i / 19) * 0.035);

  const sys = box(CUBE, CUBE, CUBE, "sys");
  sys.front.innerHTML = `<span>:system</span>`;
  const tether = node();
  const tetherFace = face(4, 22, "none", "tether");
  tether.append(tetherFace);

  const lane = node();
  lane.style.transform = stage.at([SX, PL.h + 0.6, 186]);
  const laneFace = face(
    780,
    64,
    "rotateX(90deg)",
    "lane",
    `<span class="lane-lab">acts kept for good</span><span class="lane-zero">0</span><b class="lane-cur"></b>`,
  );
  lane.append(laneFace);
  const laneCur = laneFace.querySelector(".lane-cur") as HTMLElement;
  rig.append(plinth.node, mono.node, sys.node, tether, lane);

  // ---------------------------------------------------------------- the core
  const plane = (y: number, h: number, cls: string): ReturnType<typeof box> => {
    const b = box(PW, h, PD, "plane");
    b.node.classList.add(cls);
    b.node.style.transform = stage.at([CX, y, 0]);
    rig.append(b.node);
    return b;
  };
  const rec = plane(Y_REC, 14, "rec");
  const flo = plane(Y_FLO, 6, "flo");
  const rea = plane(Y_REA, 10, "rea");

  // The record: five lines of acts; later, fifty defaults on the same lines.
  const actEls: Array<{ el: HTMLElement; at: number }> = [];
  const defEls: HTMLElement[] = [];
  let recHtml = "";
  LINE_Y.forEach((ly) => {
    recHtml += `<b class="rl" style="top:${ly - 1}px"></b>`;
  });
  rec.top.innerHTML = recHtml;
  const recLines = [...rec.top.querySelectorAll<HTMLElement>(".rl")];
  LINE_Y.forEach((ly, r) => {
    for (let k = 0; k < ACTS_ON_LINE[r]; k += 1) {
      const a = el("act");
      a.style.left = `${ACT_X(k)}px`;
      a.style.top = `${ly}px`;
      rec.top.append(a);
      actEls.push({ el: a, at: c1b.start + 0.05 + (k * 5 + r) * 0.045 });
    }
    for (let k = 0; k < 10; k += 1) {
      const d = el("def");
      d.style.left = `${DEF_X(k)}px`;
      d.style.top = `${ly}px`;
      rec.top.append(d);
      defEls.push(d);
    }
  });

  // The floor: one line where order is fixed, and the stamps of three acts.
  const STAMP_K = [6, 7, 8];
  flo.top.innerHTML =
    `<b class="gate"></b><b class="gate-ticks"></b>` +
    STAMP_K.map((k, j) => `<i class="stamp" style="left:${ACT_X(k)}px;top:${GATE_Y + 64}px">${j + 1}</i>`).join("") +
    STAMP_K.map((k) => `<i class="ring" style="left:${ACT_X(k)}px;top:${GATE_Y}px"></i>`).join("");
  const stamps = [...flo.top.querySelectorAll<HTMLElement>(".stamp")];
  const rings = [...flo.top.querySelectorAll<HTMLElement>(".ring")];
  // The three acts the floor lets in land on the record's third line.
  const landed = STAMP_K.map((k) => {
    const a = el("act act-new");
    a.style.left = `${ACT_X(k)}px`;
    a.style.top = `${LINE_Y[2]}px`;
    rec.top.append(a);
    return a;
  });
  const flyers = STAMP_K.map(() => {
    const n = node();
    n.append(face(38, 38, "none", "fly"));
    rig.append(n);
    return n;
  });

  // The readings: three lenses over the record, and the verdicts that were kept.
  const LENS: Array<[number, number]> = [
    [290, 200],
    [600, 285],
    [905, 190],
  ];
  rea.top.innerHTML =
    LENS.map(
      ([lx, ly]) =>
        `<i class="lens" style="left:${lx}px;top:${ly}px"><b class="lens-bad"></b><b class="lens-arc"></b></i>`,
    ).join("") +
    [1, 1, 0, 1, 1, 1, 0, 1]
      .map(
        (ok, i) => `<i class="kv ${ok ? "" : "no"}" style="left:${640 + i * 58}px;top:488px">${ok ? CHECK : CROSS}</i>`,
      )
      .join("");
  const lenses = [...rea.top.querySelectorAll<HTMLElement>(".lens")];
  const lensBad = lenses[1].querySelector(".lens-bad") as HTMLElement;
  const lensArc = lenses[1].querySelector(".lens-arc") as HTMLElement;
  const kvs = [...rea.top.querySelectorAll<HTMLElement>(".kv")];
  const beams = LENS.map(([lx, ly]) => {
    const n = node();
    const b = face(150, REA_TOP - REC_TOP, "none", "beam");
    n.append(b);
    rig.append(n);
    return { n, b, p: onPlane(lx, ly, (REA_TOP + REC_TOP) / 2) };
  });

  // The law: a spine beside the stack, through all three planes.
  const SPINE: V3 = [CX - PW / 2 - 70, 0, PD / 2 + 60];
  const SPINE_H = 820;
  const spine = node();
  const spineFace = face(6, SPINE_H, "none", "spine");
  spine.append(spineFace);
  const knots = [REC_TOP, FLO_TOP, REA_TOP].map((y) => {
    const n = node();
    n.append(face(26, 26, "rotate(45deg)", "knot"));
    rig.append(n);
    return { n, y };
  });
  rig.append(spine);

  // ---------------------------------------------------------------- the 57 choices
  type Dot = {
    el: HTMLElement;
    ghosts: HTMLElement[];
    cloud: V3;
    ph: number;
    sp: number;
    pop: number;
    seven: number;
    launch: number;
    dur: number;
    ctrl: V3;
    target: V3;
    slot: HTMLElement | null;
  };
  const CLOUD: V3 = [SX - 150, 735, MOZ + 30];
  const SEVEN_AT = [4, 12, 20, 28, 36, 44, 52];
  const dots: Dot[] = [];
  const dr = rng(5711);
  const order = Array.from({ length: 57 }, (_, i) => i);
  for (let i = order.length - 1; i > 0; i -= 1) {
    const j = Math.floor(dr() * (i + 1));
    [order[i], order[j]] = [order[j], order[i]];
  }
  let slot = 0;
  for (let i = 0; i < 57; i += 1) {
    const theta = dr() * Math.PI * 2;
    const phi = Math.acos(2 * dr() - 1);
    const r = Math.cbrt(dr());
    const cloud: V3 = [
      CLOUD[0] + 470 * r * Math.sin(phi) * Math.cos(theta),
      CLOUD[1] + 120 * r * Math.cos(phi),
      CLOUD[2] + 190 * r * Math.sin(phi) * Math.sin(theta),
    ];
    const seven = SEVEN_AT.indexOf(i);
    const d = el(`dot${seven >= 0 ? " is-seven" : ""}`);
    const ghosts = [0, 1, 2].map(() => el("ghost"));
    rig.append(...ghosts, d);
    let target: V3;
    let slotEl: HTMLElement | null = null;
    if (seven >= 0) {
      target = [CX - 390 + seven * 130, FLO_TOP + 120 + (seven % 2) * 50, 130 - (seven % 3) * 70];
    } else {
      const line = slot % 5;
      const k = Math.floor(slot / 5);
      target = onPlane(DEF_X(k), LINE_Y[line], REC_TOP + 4);
      slotEl = defEls[line * 10 + k];
      slot += 1;
    }
    const launch = sevA.start + 0.65 + (order[i] / 57) * 1.4;
    dots.push({
      el: d,
      ghosts,
      cloud,
      ph: dr() * 6.28,
      sp: 0.6 + dr() * 0.6,
      pop: s2b.start + 0.05 + (order[i] / 57) * 1.5,
      seven,
      launch,
      dur: 2.0 + dr() * 0.5,
      ctrl: [lerp(cloud[0], target[0], 0.5) + (dr() - 0.5) * 300, 1180 + dr() * 380, -260 + dr() * 620],
      target,
      slot: slotEl,
    });
  }
  const cloudAt = (d: Dot, t: number): V3 => [
    d.cloud[0] + 7 * Math.sin(t * d.sp * 0.7 + d.ph * 1.7),
    d.cloud[1] + 10 * Math.sin(t * d.sp + d.ph),
    d.cloud[2] + 6 * Math.cos(t * d.sp * 0.8 + d.ph),
  ];
  const dotAt = (d: Dot, t: number): { p: V3; u: number } => {
    if (t <= d.launch) return { p: cloudAt(d, t), u: 0 };
    const u = E.io2(clamp01((t - d.launch) / d.dur));
    const hover: V3 =
      d.seven >= 0 ? [d.target[0], d.target[1] + 8 * Math.sin(t * 1.1 + d.ph), d.target[2]] : d.target;
    return { p: bezier(cloudAt(d, d.launch), d.ctrl, hover, u), u };
  };

  // The seven that stay become numbered tokens in a row in front of the stack.
  const ROW_Y = 262;
  const ROW_Z = PD / 2 + 1400;
  const rowAt = (k: number): V3 => [CX + (k - 3) * 182, ROW_Y, ROW_Z];
  const tokens = DECISIONS.map((label, k) => {
    const tok = el("tok", `<div class="tok-disc">${k + 1}</div><div class="tok-lab">${label}</div>`);
    rig.append(tok);
    return {
      el: tok,
      disc: tok.firstElementChild as HTMLElement,
      lab: tok.lastElementChild as HTMLElement,
      at: sevC.start + 0.05 + k * 0.13,
    };
  });

  // ---------------------------------------------------------------- flat things
  const law = hud.add(
    el(
      "law",
      `<div class="law-tag">Algebra.lean · <b>adj</b> · one law for acts, warrants, amounts and readers</div>` +
        `<div class="law-row">` +
        `<span class="law-side law-l"><i class="w-past">past</i><i class="law-op">·</i><i class="w-act">act</i><i class="law-op">≤</i><i class="w-law">law</i></span>` +
        `<span class="law-iff">⟺</span>` +
        `<span class="law-side law-r"><i class="w-act">act</i><i class="law-op">≤</i><i class="w-past">past</i><i class="law-op">\\</i><i class="w-law">law</i></span>` +
        `</div>` +
        `<div class="law-q"><span class="law-ql">may this act follow?</span><span class="law-qr">what does the past still allow?</span></div>`,
    ),
  );
  const lawL = law.querySelector(".law-l") as HTMLElement;
  const lawR = law.querySelector(".law-r") as HTMLElement;
  const lawQL = law.querySelector(".law-ql") as HTMLElement;
  const lawQR = law.querySelector(".law-qr") as HTMLElement;

  const headline = hud.add(
    el("headline", `<b>7</b> decisions need your call<small>50+ of the 57 choices become defaults, stored as data</small>`),
  );

  // Callouts. The store.
  hud.callout({
    title: `<code>:system</code>`,
    sub: "the base's only owner.<br>Nobody inside can replace it.",
    tone: "violet",
    x: 1380,
    y: 236,
    side: "l",
    anchor: (t) => [CUBE_X + CUBE / 2, CUBE_Y + 5 * Math.sin(t * 1.3), MOZ],
    from: s2a.start + 0.2,
    to: s3.start + 0.3,
  });
  hud.callout({
    title: "57 choices",
    sub: "made between your statements<br>and the Lean. None judged yet.",
    tone: "amber",
    x: 108,
    y: 300,
    side: "r",
    anchor: [CLOUD[0] - 400, CLOUD[1] - 10, CLOUD[2]],
    from: s2b.start + 0.5,
    to: s3.start + 0.3,
  });
  hud.callout({
    title: "0 acts kept for good",
    sub: "so every stored shape<br>is still free to set",
    tone: "amber",
    x: 1380,
    y: 690,
    side: "l",
    anchor: [SX + 352, PL.h + 1, 186],
    from: s3.start + 0.9,
    to: s3.end + 0.1,
  });
  // The core.
  const coreOut = lawA.start + 0.2;
  hud.callout({
    title: "Acts · the record",
    sub: "append-only. Everything<br>else is read from it.",
    tone: "teal",
    x: 100,
    y: 742,
    side: "r",
    anchor: onPlane(0, PD - 30, REC_TOP),
    from: c1b.start + 0.1,
    to: coreOut,
  });
  hud.callout({
    title: "Readings · lenses",
    sub: "a fold of the record.<br>A wrong one is recomputed.",
    tone: "ink",
    x: 100,
    y: 262,
    side: "r",
    anchor: onPlane(0, PD - 30, REA_TOP),
    from: c1c.start + 0.1,
    to: coreOut,
  });
  hud.callout({
    title: "The floor",
    sub: "irreversible. The one place<br>where “when” matters.",
    tone: "amber",
    x: 100,
    y: 502,
    side: "r",
    anchor: onPlane(0, PD - 30, FLO_TOP),
    from: c2.start + 0.2,
    to: coreOut,
  });
  hud.callout({
    title: "Defaults, stored as data",
    sub: "an act changes one.<br>No redeploy.",
    tone: "teal",
    x: 1480,
    y: 470,
    side: "l",
    anchor: onPlane(DEF_X(9) + 26, LINE_Y[1], REC_TOP),
    from: sevB.start + 0.7,
    to: sevC.start - 0.1,
  });

  // The two sites, named while both are in view.
  const tags = [
    { el: hud.add(el("site-tag", `<b>Before</b>the store, 9 Dec`)), p: [SX, 0, 330] as V3 },
    { el: hud.add(el("site-tag", `<b>After</b>the converged core`)), p: [CX, 0, 330] as V3 },
  ];

  // ---------------------------------------------------------------- sound
  f.sound("fail", scan0 + scanDur * 0.55, { gain: -6, pan: -0.1 });
  f.sound("pop", s2a.start + 0.25, { gain: -6, pan: 0.2, pitch: -4 });
  [0, 1, 2].forEach((i) => f.sound("pop", c1a.start + 0.1 + i * 0.32, { gain: -8, pitch: i * 3 }));
  STAMP_K.forEach((_, j) => f.sound("tick", c2.start + 0.5 + j * 1.15 + 0.7, { gain: -2, pitch: j * 2 }));
  tokens.forEach((tok, k) => f.sound("pass", tok.at + 0.15, { gain: -7, pitch: k * 2, pan: -0.3 + k * 0.1 }));
  f.sound("chime", sevD.start + 1.6, { gain: -9 });

  // ---------------------------------------------------------------- camera
  const pose = (tx: number, ty: number, tz: number, yaw: number, pitch: number, dist: number): Cam => ({
    tx,
    ty,
    tz,
    yaw,
    pitch,
    dist,
  });
  const A0 = pose(SX + 30, 300, 0, -27, 7, 1480);
  const A1 = pose(SX + 30, 305, 0, -18, 8, 1540);
  const A2 = pose(CUBE_X - 200, 392, 0, -9, 5, 1270);
  const A3 = pose(CUBE_X - 200, 395, 0, -4, 5, 1250);
  const B = pose(SX - 60, 575, 0, -3, 7, 2300);
  const B1 = pose(SX - 60, 580, 0, 3, 8, 2340);
  const C0 = pose(SX + 60, 205, 110, 15, 25, 1640);
  const C1 = pose(SX + 60, 205, 110, 19, 26, 1600);
  const D0 = pose(CX - 270, 400, 0, -21, 23, 2380);
  const D1 = pose(CX - 270, 405, 0, -13, 24, 2300);
  const E0 = pose(CX - 210, 380, 30, -7, 25, 2100);
  const E1 = pose(CX - 210, 380, 30, -2, 25, 2060);
  const F0 = pose(CX - 30, 258, 0, -5, 24, 3050);
  const F1 = pose(CX - 30, 258, 0, -9, 24, 2980);
  const G0 = pose(0, 430, 0, 0, 13, 3750);
  const G1 = pose(40, 430, 0, 0, 13, 3690);
  const G2 = pose(CX - 60, 300, 40, -7, 30, 2300);
  const G3 = pose(CX - 60, 300, 40, -10, 30, 2260);
  const H0 = pose(CX, 372, 1200, 0, 4, 1720);
  const H1 = pose(CX, 372, 1200, 0, 4, 1690);
  const cam = camPath(
    [
      { t: 0, ...A0 },
      { t: s2a.start - 0.3, ...A1 },
      { t: s2a.start + 1.5, ...A2 },
      { t: s2b.start - 0.3, ...A3 },
      { t: s2b.start + 1.5, ...B },
      { t: s3.start - 0.1, ...B1 },
      { t: s3.start + 1.7, ...C0 },
      { t: s3.end - 0.2, ...C1 },
      { t: c1a.start + 0.9, ...D0 },
      { t: c2.start - 0.2, ...D1 },
      { t: c2.start + 1.5, ...E0 },
      { t: c2.end + 0.1, ...E1 },
      { t: lawA.start + 1.7, ...F0 },
      { t: lawB.end + 0.1, ...F1 },
      { t: sevA.start + 1.2, ...G0 },
      { t: sevA.end + 0.3, ...G1 },
      { t: sevB.start + 0.8, ...G2 },
      { t: sevC.start - 0.1, ...G3 },
      { t: sevC.start + 1.5, ...H0 },
      { t: END, ...H1 },
    ],
    (t) => 1 - 0.85 * ramp(t, sevC.start, 1.5),
  );

  const coreIn = c1a.start - 0.25;
  const setFaces = (faces: HTMLElement[], opacity: number, blur: number): void => {
    for (const fc of faces) {
      fc.style.opacity = opacity.toFixed(3);
      fc.style.filter = blur > 0.05 ? `blur(${blur.toFixed(2)}px)` : "";
    }
  };

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);

    // The store: the scan, the count, the owner, the empty lane.
    let broken = 0;
    tiles.forEach((tile, i) => {
      const on = t >= tileAt[i];
      const state = states[i];
      if (on && state === "broken") broken += 1;
      tile.className = on ? `tile is-${state}` : "tile";
      const pop = state === "broken" ? bump(t, tileAt[i], 0.07, 0.4) : 0;
      tile.style.scale = (1 + 0.45 * pop).toFixed(3);
    });
    const scanP = clamp01((t - scan0) / scanDur);
    scan.style.left = `${(scanP * 728).toFixed(1)}px`;
    scan.style.opacity = win(t, scan0, scan0 + scanDur, 0.15, 0.25).toFixed(3);
    const shown = String(broken);
    if (num.textContent !== shown) num.textContent = shown;
    num.classList.toggle("hot", broken > 0);
    mono.front.style.setProperty("--hurt", (broken / 42).toFixed(3));
    chip.style.setProperty("--lit", bump(t, s1a.start + 0.9, 0.3, 1.6).toFixed(3));

    const g = 0.3 + 0.7 * ramp(t, s2a.start - 0.1, 0.7) + 0.25 * Math.sin(t * 2.4) * ramp(t, s2a.start, 0.7);
    const cubeY = CUBE_Y + 5 * Math.sin(t * 1.3);
    sys.node.style.transform = stage.at([CUBE_X, cubeY, MOZ], `rotateY(${(8 * Math.sin(t * 0.5)).toFixed(2)}deg)`);
    sys.node.style.setProperty("--g", clamp01(g).toFixed(3));
    const gap = cubeY - CUBE / 2 - (MOY + MO.h / 2);
    tetherFace.style.height = `${gap.toFixed(2)}px`;
    tetherFace.style.top = `${(-gap / 2).toFixed(2)}px`;
    tether.style.transform = stage.upright([CUBE_X, MOY + MO.h / 2 + gap / 2, MOZ]);

    const laneOn = ramp(t, s3.start + 0.2, 0.7);
    laneFace.style.setProperty("--on", laneOn.toFixed(3));
    laneCur.style.opacity = (0.35 + 0.65 * (0.5 + 0.5 * Math.sin(t * 5.2))).toFixed(3);

    // The core arrives plane by plane, from the record up.
    const floorFocus = win(t, c2.start + 0.1, c2.end + 0.2, 0.6, 0.6);
    const endBlur = ramp(t, sevC.start + 0.2, 1.2);
    const planes: Array<[ReturnType<typeof box>, number, number, number]> = [
      [rec, Y_REC, coreIn, 1 - 0.45 * floorFocus],
      [rea, Y_REA, coreIn + 0.32, 1 - 0.5 * floorFocus],
      [flo, Y_FLO, coreIn + 0.64, 1],
    ];
    for (const [b, y, at, dim] of planes) {
      const p = ramp(t, at, 0.8, E.out5);
      b.node.style.transform = stage.at([CX, y + (1 - p) * 110, 0]);
      setFaces(b.faces, p * dim * (1 - 0.5 * endBlur), endBlur * 3.5);
    }

    recLines.forEach((line, r) => {
      line.style.scale = `${ramp(t, c1b.start - 0.25 + r * 0.06, 0.9, E.out).toFixed(3)} 1`;
    });
    for (const a of actEls) {
      const p = ramp(t, a.at, 0.3, E.back);
      a.el.style.scale = p.toFixed(3);
      a.el.style.opacity = clamp01(p * 1.4).toFixed(3);
    }

    // Readings: beams rise, lenses light; one reads wrong and is recomputed.
    const beamP = ramp(t, c1c.start + 0.05, 0.9, E.out);
    const wrongAt = c1c.start + (c1c.end - c1c.start) * 0.42;
    const bad = win(t, wrongAt, wrongAt + 0.9, 0.18, 0.35);
    const redo = ramp(t, wrongAt + 0.85, 0.9, E.io2);
    beams.forEach(({ n, b, p }, i) => {
      n.style.transform = stage.upright(p);
      const lit = beamP * (1 - 0.6 * floorFocus) * (1 - 0.5 * endBlur);
      b.style.opacity = (lit * (i === 1 ? 1 - 0.7 * bad : 1)).toFixed(3);
      b.style.clipPath = `inset(${((1 - beamP) * 100).toFixed(1)}% 0 0 0)`;
    });
    lenses.forEach((lens, i) => {
      const p = ramp(t, c1c.start + 0.2 + i * 0.14, 0.6, E.back);
      lens.style.scale = p.toFixed(3);
      lens.style.opacity = clamp01(p).toFixed(3);
    });
    lensBad.style.opacity = bad.toFixed(3);
    lensArc.style.opacity = win(t, wrongAt + 0.85, wrongAt + 1.75, 0.1, 0.25).toFixed(3);
    lensArc.style.rotate = `${(redo * 540).toFixed(1)}deg`;
    kvs.forEach((kv, i) => {
      const p = ramp(t, c2.start + 2.4 + i * 0.09, 0.4, E.back);
      kv.style.scale = p.toFixed(3);
      kv.style.opacity = clamp01(p).toFixed(3);
    });

    // The floor: three acts arrive in order, are stamped, and drop to the record.
    STAMP_K.forEach((k, j) => {
      const a0 = c2.start + 0.5 + j * 1.15;
      const slide = ramp(t, a0, 0.7, E.out);
      const drop = ramp(t, a0 + 0.78, 0.42, E.in);
      const x = lerp(CX - PW / 2 - 360, CX - PW / 2 + ACT_X(k), slide);
      const y = lerp(FLO_TOP + 18, REC_TOP + 3, drop);
      const fl = flyers[j];
      fl.style.transform = stage.flat([x, y, -PD / 2 + GATE_Y]);
      (fl.firstElementChild as HTMLElement).style.opacity = (win(t, a0, a0 + 1.2, 0.12, 0.08) * (1 - 0.5 * drop)).toFixed(3);
      const hit = a0 + 0.7;
      stamps[j].style.opacity = ramp(t, hit, 0.25).toFixed(3);
      stamps[j].style.scale = (0.5 + 0.5 * ramp(t, hit, 0.35, E.back)).toFixed(3);
      const ringP = clamp01((t - hit) / 0.7);
      rings[j].style.opacity = (t >= hit ? (1 - ringP) * 0.9 : 0).toFixed(3);
      rings[j].style.scale = (0.4 + 3.2 * E.out(ringP)).toFixed(3);
      const land = ramp(t, a0 + 1.2, 0.3, E.back);
      landed[j].style.scale = land.toFixed(3);
      landed[j].style.opacity = clamp01(land * 1.4).toFixed(3);
      landed[j].style.setProperty("--new", (1 - ramp(t, a0 + 1.3, 1.4)).toFixed(3));
    });

    // The law.
    const spineP = ramp(t, lawA.start + 0.05, 1.5, E.io2);
    spine.style.transform = stage.upright([SPINE[0], SPINE_H / 2 + 20, SPINE[2]]);
    spineFace.style.clipPath = `inset(${((1 - spineP) * 100).toFixed(1)}% 0 0 0)`;
    spineFace.style.opacity = (win(t, lawA.start, sevA.start + 0.6, 0.3, 0.8) * (1 - 0.4 * endBlur)).toFixed(3);
    knots.forEach(({ n, y }, i) => {
      const p = ramp(t, lawA.start + 0.3 + i * 0.38, 0.4, E.back) * (1 - ramp(t, sevA.start + 0.2, 0.8));
      n.style.transform = stage.billboard([SPINE[0], y, SPINE[2]], p);
      (n.firstElementChild as HTMLElement).style.opacity = clamp01(p).toFixed(3);
    });
    const lawP = win(t, lawB.start - 0.25, lawB.end + 0.35, 0.6, 0.45);
    law.style.opacity = lawP.toFixed(3);
    law.style.translate = `0px ${((1 - ramp(t, lawB.start - 0.25, 0.6, E.out)) * 26).toFixed(2)}px`;
    const mid = lawB.start + (lawB.end - lawB.start) * 0.5;
    const left = win(t, lawB.start, mid, 0.3, 0.3);
    const right = win(t, mid, lawB.end + 0.5, 0.3, 0.3);
    lawL.style.setProperty("--lit", left.toFixed(3));
    lawR.style.setProperty("--lit", right.toFixed(3));
    lawQL.style.opacity = (0.45 + 0.55 * left).toFixed(3);
    lawQR.style.opacity = (0.45 + 0.55 * right).toFixed(3);

    // The 57 cross over.
    const tokenIn = (k: number): number => ramp(t, tokens[k].at, 0.9, E.io);
    for (const d of dots) {
      const pop = ramp(t, d.pop, 0.4, E.back);
      const { p, u } = dotAt(d, t);
      const landedP = d.seven < 0 ? ramp(t, d.launch + d.dur - 0.12, 0.3) : 0;
      const tokenP = d.seven >= 0 ? tokenIn(d.seven) : 0;
      const flying = u > 0 && u < 1;
      const pos = d.seven >= 0 ? mix3(p, rowAt(d.seven), tokenP) : p;
      d.el.style.transform = stage.billboard(pos, pop * (1 + 1.2 * Math.sin(Math.PI * u)));
      d.el.style.opacity = (clamp01(pop) * (1 - landedP) * (1 - ramp(t, tokens[Math.max(0, d.seven)].at, 0.35) * (d.seven >= 0 ? 1 : 0))).toFixed(3);
      d.el.classList.toggle("is-default", d.seven < 0 && u > 0.55);
      d.ghosts.forEach((ghost, gi) => {
        if (!flying) {
          ghost.style.opacity = "0";
          return;
        }
        const back = dotAt(d, t - 0.045 * (gi + 1));
        ghost.style.transform = stage.billboard(back.p, (1 + 1.2 * Math.sin(Math.PI * back.u)) * (1 - 0.2 * (gi + 1)));
        ghost.style.opacity = ((0.34 - gi * 0.1) * (1 - landedP)).toFixed(3);
        ghost.classList.toggle("is-default", d.seven < 0 && u > 0.55);
      });
      if (d.slot) {
        const s = ramp(t, d.launch + d.dur - 0.1, 0.4, E.back);
        d.slot.style.scale = s.toFixed(3);
        d.slot.style.opacity = clamp01(s * 1.3).toFixed(3);
      }
    }
    // An act changes a default: three flip, one after another.
    [7, 23, 38].forEach((index, i) => {
      const at = sevB.start + 0.55 + i * 0.42;
      defEls[index].classList.toggle("changed", t >= at);
      defEls[index].style.setProperty("--flip", bump(t, at, 0.1, 0.7).toFixed(3));
    });

    tokens.forEach((tok, k) => {
      const p = tokenIn(k);
      const hover = dotAt(dots[SEVEN_AT[k]], t).p;
      tok.el.style.transform = stage.billboard(mix3(hover, rowAt(k), p), 0.24 + 0.76 * E.back(clamp01(p)));
      tok.disc.style.opacity = ramp(t, tok.at, 0.3).toFixed(3);
      tok.lab.style.opacity = ramp(t, sevD.start + 0.1 + k * 0.12, 0.5).toFixed(3);
    });
    for (const tag of tags) {
      const q = stage.project(tag.p);
      tag.el.style.left = `${q.x.toFixed(1)}px`;
      tag.el.style.top = `${(q.y + 26).toFixed(1)}px`;
      tag.el.style.opacity = win(t, sevA.start + 0.9, sevA.end + 0.5, 0.5, 0.4).toFixed(3);
    }
    const head = ramp(t, sevD.start + 0.5, 0.8, E.out);
    headline.style.opacity = head.toFixed(3);
    headline.style.translate = `0px ${((1 - head) * 22).toFixed(2)}px`;
  };

  const hide = (): void => {
    for (const flat of [law, headline, ...tags.map((tag) => tag.el)]) flat.style.opacity = "0";
  };
  return { root: rig, update, hide };
};
