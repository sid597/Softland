// Decision 1 · What runs at the gate, while the line waits. First the lane as it
// is today, where one act stalled a task for 47 seconds. Then the three options
// as three lanes: formulas at the gate with workers after commit (A), an
// evaluator inside the gate (B), values only (C).

import { E, bump, clamp01, lerp, ramp, win } from "../lib/kf";
import { card, pose, setFaces, shots, slab, tag3, type Ctx, type Part, type Tag3 } from "../lib/kit";
import { box, el, face, node, type Box, type V3 } from "../lib/s3d";

const HALF = 850;
const GX = -80;
const STEP = 110; // units between two acts in the queue
const SPEED = 110; // units a second: one act a second
const SLOTS = 20;
const VERDICTS = 12;
const CHECK = `<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>`;

type Lane = {
  root: HTMLElement;
  z: number;
  faces: HTMLElement[];
  gate: HTMLElement[];
  queue: HTMLElement[];
  rec: HTMLElement[];
  verdicts: HTMLElement[];
  membrane: HTMLElement;
  sign: Box;
  label: Tag3;
  track: Box;
};

const mkLane = (z: number, tone: string, signHtml: string, labelHtml: string): Lane => {
  const root = node();
  const lx = (x: number): number => x + HALF; // world x to the track's own left
  let top = `<b class="ln-mid"></b><b class="ln-gate" style="left:${lx(GX) - 3}px"></b>`;
  for (let k = 0; k < SLOTS; k += 1) top += `<i class="ln-slot" style="left:${lx(GX) + 62 + k * 38}px;top:46px"></i>`;
  const track = slab(HALF * 2, 130, top, "lane-track");
  track.node.style.transform = `translate3d(0px,-5px,0px)`;
  const queue = Array.from({ length: 9 }, () => {
    const q = el("ln-act");
    track.top.append(q);
    return q;
  });
  const rec = Array.from({ length: SLOTS }, (_, k) => {
    const r = el("ln-rec");
    r.style.left = `${lx(GX) + 62 + k * 38}px`;
    r.style.top = "46px";
    track.top.append(r);
    return r;
  });
  const verdicts = Array.from({ length: VERDICTS }, (_, k) => {
    const v = el("ln-verdict", CHECK);
    v.style.left = `${lx(GX) + 62 + 38 + k * 57}px`;
    v.style.top = "92px";
    track.top.append(v);
    return v;
  });
  const posts = [-84, 84].map((dz) => {
    const p = box(22, 176, 22, "gatepost");
    p.node.style.transform = `translate3d(${GX}px,-98px,${dz}px)`;
    return p;
  });
  const beam = box(22, 22, 190, "gatepost");
  beam.node.style.transform = `translate3d(${GX}px,-197px,0px)`;
  const membraneNode = node();
  membraneNode.style.transform = `translate3d(${GX}px,-98px,0px)`;
  const membrane = face(146, 176, "rotateY(90deg)", "membrane");
  membrane.style.backfaceVisibility = "visible";
  membraneNode.append(membrane);
  const sign = card(400, 70, `<div class="cd">${signHtml}</div>`, tone);
  sign.node.style.transform = `translate3d(${GX}px,-262px,0px)`;
  const label = tag3(labelHtml, "right");
  root.append(track.node, ...posts.map((p) => p.node), beam.node, membraneNode, sign.node, label.el);
  root.classList.add(`lane-${tone}`);
  const faces = [...track.faces];
  const gate = [...posts.flatMap((p) => p.faces), ...beam.faces, ...sign.faces, membrane];
  return { root, z, faces, gate, queue, rec, verdicts, membrane, sign, label, track };
};

export const buildGate = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const root = node();
  stage.rig.append(root);
  const g1 = L("g1");
  const g2 = L("g2");
  const g3 = L("g3");
  const g4 = L("g4");
  const g5 = L("g5");
  const g6 = L("g6");
  const g7 = L("g7");

  hud.addChapter(from, index, "Decision 1 of 7", "What runs at the gate?", "While the single task waits");

  const today = mkLane(0, "t-mint", `<span class="mono">the gate · checks in Clojure</span>`, `<span class="c-muted">today</span>`);
  const laneA = mkLane(
    440,
    "t-teal",
    `<span class="mono">Σ ≤ · formulas and counters</span>`,
    `<span class="lane-k c-teal">A</span>`,
  );
  const laneB = mkLane(
    0,
    "t-amber",
    `<span class="mono">evaluator · metered, under 1 ms</span>`,
    `<span class="lane-k c-amber">B</span>`,
  );
  const laneC = mkLane(-440, "t-mint", `<span class="mono">values in known ranges</span>`, `<span class="lane-k">C</span>`);
  const lanes = [today, laneA, laneB, laneC];
  root.append(...lanes.map((lane) => lane.root));

  // Lane A: three workers over the record, after commit.
  const WORKER_X = [GX + 250, GX + 440, GX + 630];
  const workers = WORKER_X.map((x) => {
    const w = box(54, 54, 54, "worker");
    w.front.innerHTML = `<span>λ</span>`;
    const beam = node();
    const beamFace = face(70, 130, "none", "wbeam");
    beam.append(beamFace);
    laneA.root.append(w.node, beam);
    return { w, beam, beamFace, x };
  });
  const workerTag = tag3(`workers · metered<small>after commit</small>`, "sm c-teal");
  laneA.root.append(workerTag.el);

  // Today's lane: the act that stalls, and the count of seconds.
  const stallTag = tag3(`<span class="stall-n">0</span><small>seconds in the check</small>`, "c-red stall");
  const stallNum = stallTag.el.querySelector(".stall-n") as HTMLElement;
  today.root.append(stallTag.el);
  // Lane B: a meter on the gate. Lane C: a redeploy.
  const meter = el("meter", `<b></b>`);
  laneB.sign.front.append(meter);
  const meterFill = meter.firstElementChild as HTMLElement;
  const redeploy = tag3(`redeploy`, "pill c-red");
  laneC.root.append(redeploy.el);

  // Clocks. Today's lane stops while the heavy act is checked.
  const t0 = from + 0.3;
  const heavy = Math.round(((g3.start + 0.9 - t0) * SPEED) / STEP);
  const h0 = t0 + (heavy * STEP) / SPEED;
  const h1 = h0 + 2.7;
  const todayClock = (t: number): number => (t < h0 ? t - t0 : t < h1 ? h0 - t0 : t - t0 - (h1 - h0));
  const tOpt = g4.start - 0.5;
  const c0 = g6.start + 2.0;
  const c1 = c0 + 2.3;
  const clockC = (t: number): number => (t < c0 ? t - tOpt : t < c1 ? c0 - tOpt : t - tOpt - (c1 - c0));

  const drawLane = (lane: Lane, clock: number, heavyIndex: number, heavyBusy: boolean): number => {
    const phase = clock * SPEED;
    const first = Math.max(0, Math.ceil(phase / STEP - 1e-6));
    lane.queue.forEach((q, e) => {
      const j = first + e;
      const x = GX - (j * STEP - phase);
      const shown = x > -HALF + 14 && x <= GX + 0.5;
      q.style.left = `${(x + HALF).toFixed(2)}px`;
      q.style.opacity = shown ? clamp01((x + HALF - 14) / 70).toFixed(3) : "0";
      q.classList.toggle("heavy", j === heavyIndex);
      q.classList.toggle("busy", j === heavyIndex && heavyBusy);
    });
    const passed = clock < 0 ? 0 : Math.floor(phase / STEP + 1e-6) + 1;
    lane.rec.forEach((r, k) => {
      const s = k < passed ? ramp(clock, (k * STEP) / SPEED, 0.3, E.back) : 0;
      r.style.scale = s.toFixed(3);
      r.style.opacity = clamp01(s * 1.4).toFixed(3);
      r.classList.toggle("heavy", k === heavyIndex);
    });
    const since = clock < 0 ? 9 : (phase % STEP) / SPEED;
    lane.membrane.style.opacity = (0.16 + 0.6 * Math.exp(-6 * since) * (heavyBusy ? 0 : 1) + (heavyBusy ? 0.5 : 0)).toFixed(3);
    return passed;
  };

  // Flat layer.
  const optFrom = g4.start - 0.4;
  const bar = hud.optionBar(
    [
      { k: "A", label: "Formulas at the gate, workers after" },
      { k: "B", label: "Evaluator inside the gate" },
      { k: "C", label: "Values only" },
    ],
    optFrom,
    to - 0.7,
  );
  bar.light(0, g4.start, g4.end + 0.2);
  bar.light(1, g5.start, g5.end + 0.2);
  bar.light(2, g6.start, g6.end + 0.2);
  bar.light(0, g7.start, to);
  bar.lean(0, g7.start + 0.3);
  hud.tag(`<b>Core.lean</b> · gate_is_reading`, g2.start + 0.2, g4.start - 0.4, 0);
  hud.tag(`<b>the diagonal</b> · an evaluator is metered, or weaker than its language`, g5.start + 0.3, g7.start, 0);
  hud.tag(`<b>Check.lean</b> · rank_wins`, g7.start + 1.0, to - 0.7, 0);
  hud.callout({
    title: "Computed early, never differently",
    sub: "a rebuild has to reach<br>the same verdicts",
    tone: "ink",
    x: 1250,
    y: 300,
    side: "l",
    anchor: [GX, 130, 0],
    from: g2.start + 0.4,
    to: g3.start + 0.2,
  });
  hud.callout({
    title: "One act, 47 seconds",
    sub: "a decimal of 65,533 zeros.<br>Measured on 8 December.",
    tone: "red",
    x: 1250,
    y: 300,
    side: "l",
    anchor: [GX, 130, 0],
    from: h0 + 0.3,
    to: g4.start - 0.5,
  });
  hud.callout({
    title: "Rules as code run here",
    sub: "after commit, on a meter. Each verdict<br>comes back as an act on the line.",
    tone: "teal",
    x: 1220,
    y: 250,
    side: "l",
    anchor: [WORKER_X[1] + 40, 196, 440],
    from: g4.start + 3.4,
    to: g4.end + 0.2,
  });
  hud.callout({
    title: "Code runs while the line waits",
    sub: "metered, so it stays small.<br>But it sits on the path of every vote.",
    tone: "amber",
    x: 1210,
    y: 236,
    side: "l",
    anchor: [GX + 40, 262, 0],
    from: g5.start + 0.5,
    to: g6.start + 0.1,
  });
  hud.callout({
    title: "A new kind of rule is new code",
    sub: "the line stops for the deploy",
    tone: "ink",
    x: 1210,
    y: 236,
    side: "l",
    anchor: [GX + 40, 262, -440],
    from: g6.start + 0.6,
    to: g7.start - 0.1,
  });

  f.sound("fail", h0 + 0.05, { gain: -5 });
  [0, 1, 2].forEach((i) => f.sound("pop", tOpt + 0.2 + i * 0.25, { gain: -8, pitch: i * 3 }));
  f.sound("fail", c0 + 0.05, { gain: -9, pitch: 3 });
  f.sound("pass", g7.start + 0.4, { gain: -6, pitch: 4 });

  const cam = shots([
    [from, pose(-150, 130, 0, -42, 13, 1950)],
    [g2.start + 0.6, pose(-90, 140, 0, -33, 14, 1640)],
    [g3.end, pose(-90, 140, 0, -27, 15, 1600)],
    [g4.start + 1.0, pose(-40, 80, 40, -29, 30, 2650)],
    [g4.start + 3.6, pose(190, 110, 440, -26, 22, 1760)],
    [g4.end, pose(190, 110, 440, -20, 22, 1720)],
    [g5.start + 1.3, pose(-60, 130, 20, -25, 26, 1900)],
    [g5.end + 0.2, pose(-60, 130, 20, -21, 26, 1880)],
    [g6.start + 1.4, pose(-60, 130, -400, -19, 26, 1980)],
    [g6.end + 0.2, pose(-60, 130, -400, -15, 26, 1960)],
    [g7.start + 1.6, pose(-10, 90, 60, -27, 30, 2650)],
    [to, pose(-10, 90, 60, -22, 30, 2580)],
  ]);

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);

    // Today's lane.
    const todayP = Math.min(ramp(t, from + 0.2, 0.8, E.out5), 1 - ramp(t, tOpt - 0.2, 0.6, E.in));
    today.root.style.transform = stage.at([0, 0, 0]);
    today.root.style.display = todayP > 0.001 ? "" : "none";
    setFaces(today.faces, todayP);
    setFaces(today.gate.slice(0, -1), todayP);
    const busy = t >= h0 && t < h1;
    drawLane(today, todayClock(t), heavy, busy);
    today.label.at(stage, [-HALF - 60, 70, 0], 1, todayP);
    const stallP = win(t, h0, h1 + 1.4, 0.2, 0.5) * todayP;
    stallTag.at(stage, [GX, 372, 0], 1, stallP);
    const secs = String(Math.round(47 * clamp01((t - h0) / (h1 - h0 - 0.4))));
    if (stallNum.textContent !== secs) stallNum.textContent = secs;
    today.sign.node.style.setProperty("--glow", (busy ? 0.6 : 0).toFixed(2));
    today.root.classList.toggle("stalled", busy);

    // The three options.
    const dimFor = (lane: Lane): number => {
      const lit =
        lane === laneA
          ? Math.max(win(t, g4.start, g4.end + 0.3, 0.4, 0.5), ramp(t, g7.start, 0.6))
          : lane === laneB
            ? win(t, g5.start, g5.end + 0.3, 0.4, 0.5)
            : win(t, g6.start, g6.end + 0.3, 0.4, 0.5);
      const anyFocus = Math.max(
        win(t, g4.start + 2.4, g4.end + 0.3, 0.5, 0.5),
        win(t, g5.start, g6.end + 0.3, 0.5, 0.5),
        ramp(t, g7.start + 0.4, 0.8),
      );
      return 1 - 0.55 * anyFocus * (1 - lit);
    };
    const focusB = win(t, g5.start + 0.2, g5.end + 0.3, 0.6, 0.5);
    const focusC = win(t, g6.start + 0.2, g6.end + 0.3, 0.6, 0.5);
    [laneA, laneB, laneC].forEach((lane, i) => {
      const p = ramp(t, tOpt + i * 0.22, 0.9, E.out5);
      lane.root.style.display = p > 0.001 ? "" : "none";
      lane.root.style.transform = stage.at([0, (1 - p) * -70, lane.z]);
      const dim = dimFor(lane);
      const clear = lane === laneA ? 1 - 0.92 * Math.max(focusB, focusC) : lane === laneB ? 1 - 0.92 * focusC : 1;
      setFaces(lane.faces, p * dim);
      setFaces(lane.gate.slice(0, -1), p * dim * clear);
      lane.gate[lane.gate.length - 1].style.visibility = clear < 0.5 ? "hidden" : "";
      lane.label.at(stage, [-HALF - 60, 70, 0], 1, p * dim);
    });
    const clock = t - tOpt;
    drawLane(laneA, clock, -1, false);
    const passedB = drawLane(laneB, clock, -1, false);
    const stalledC = t >= c0 && t < c1;
    drawLane(laneC, clockC(t), -1, false);
    laneC.root.classList.toggle("stalled", stalledC);
    redeploy.at(stage, [GX, 348, 0], 1, win(t, c0, c1 + 0.3, 0.2, 0.4));
    laneA.sign.node.style.setProperty("--glow", ramp(t, g7.start + 0.2, 0.8).toFixed(2));
    laneA.track.node.style.setProperty("--glow", ramp(t, g7.start + 0.2, 0.8).toFixed(2));

    // B's meter jumps with each act it lets in.
    const sinceB = clock < 0 ? 9 : ((clock * SPEED) % STEP) / SPEED;
    const cost = 0.25 + 0.6 * Math.abs(Math.sin(passedB * 2.3));
    meterFill.style.scale = `${(cost * Math.exp(-3.2 * sinceB)).toFixed(3)} 1`;

    // A's workers read the record and write verdicts back.
    const workP = ramp(t, g4.start + 2.6, 0.8, E.out5) * ramp(t, tOpt, 0.9) * (1 - 0.92 * Math.max(focusB, focusC));
    workers.forEach(({ w, beam, beamFace, x }, i) => {
      const bob = 6 * Math.sin(t * 1.4 + i * 2.1);
      w.node.style.transform = stage.at([x, 170 + bob + (1 - workP) * 60, 0], `rotateY(${(t * 22 + i * 40).toFixed(1)}deg)`);
      setFaces(w.faces, workP);
      beam.style.transform = stage.upright([x, 75, 0]);
      beamFace.style.opacity = (workP * (0.35 + 0.3 * Math.sin(t * 3 + i * 1.7))).toFixed(3);
    });
    workerTag.at(stage, [WORKER_X[1], 268, 0], 1, workP * win(t, g4.start + 2.6, g5.start, 0.5, 0.5));
    laneA.verdicts.forEach((v, k) => {
      const at = g4.start + 3.6 + k * 1.35;
      const s = ramp(t, at, 0.35, E.back);
      v.style.scale = s.toFixed(3);
      v.style.opacity = clamp01(s * 1.4).toFixed(3);
      v.style.setProperty("--new", (1 - ramp(t, at + 0.2, 1.2)).toFixed(3));
    });
    void bump;
    void lerp;
  };

  return { root, update, hide: () => undefined };
};
