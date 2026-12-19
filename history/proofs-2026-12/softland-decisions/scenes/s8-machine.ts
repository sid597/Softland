// Part 8 · The machine the seven picks leave. One Rama task per partition:
// the chronicle, a judge that is only formulas, PStates that keep what
// remains. Changes stream to Electric and WebGPU with no cache. Slow or
// outward work runs after commit in outbox workers; erasable things live in a
// vault beside the line. On top, lenses read it.

import { E, clamp01, ramp, win } from "../lib/kf";
import { along, arch, card, pose, setFaces, shots, slab, sprite, tag3, wire, type Ctx, type Part } from "../lib/kit";
import { box, face, node, type V3 } from "../lib/s3d";

export const buildMachine = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const root = node();
  stage.rig.append(root);
  const m1 = L("m1");
  const m2 = L("m2");
  const m3 = L("m3");
  const m4 = L("m4");
  const m5 = L("m5");

  hud.addChapter(from, index, "After the seven", "The whole machine", "What those picks leave you with");

  // The partition.
  const part = slab(1020, 500, `<span class="pl-cap">one Rama task per partition</span>`, "t-teal", 14);
  part.node.style.transform = stage.at([-120, 8, 0]);
  let chron = `<b class="ln-mid" style="top:38px"></b>`;
  for (let k = 0; k < 12; k += 1) chron += `<i class="mc-act" style="left:${150 + k * 44}px;top:39px"></i>`;
  const chronicle = slab(700, 78, chron, "lane-track", 8);
  chronicle.node.style.transform = stage.at([-200, 22, 150]);
  const acts = [...chronicle.top.querySelectorAll<HTMLElement>(".mc-act")];
  const judge = arch("t-amber", 96, 104);
  judge.node.style.transform = stage.at([-460, 24, 150]);
  const judgeSign = card(250, 56, `<div class="cd"><span class="mono">judge · formulas only</span></div>`, "t-amber");
  judgeSign.node.style.transform = stage.at([-460, 196, 150]);
  const chronTag = tag3(`chronicle`, "mono sm c-teal");
  const pstates = [0, 1, 2].map((i) => {
    const p = slab(240, 160, "", "t-teal pstate", 16);
    p.node.style.transform = stage.at([170, 34 + i * 26, -110]);
    return p;
  });
  const psTag = tag3(`PStates<small>exactly what remains</small>`, "sm c-teal");
  root.append(part.node, chronicle.node, judge.node, judgeSign.node, chronTag.el, ...pstates.map((p) => p.node), psTag.el);

  // The stream to the screen.
  const electric = card(270, 124, `<div class="cd"><b>Electric v3</b><small>reactive, no cache</small></div>`, "t-mint");
  electric.node.style.transform = stage.at([690, 210, -70]);
  const gpu = card(300, 190, `<div class="cd"><b>WebGPU</b><i class="screen"></i></div>`, "t-mint");
  gpu.node.style.transform = stage.at([1070, 230, -40]);
  const STREAM: V3[] = [
    [290, 86, -110],
    [470, 210, -90],
    [555, 210, -70],
    [825, 210, -70],
    [920, 230, -40],
  ];
  const streamWires = [wire(STREAM[0], STREAM[1], "", 3), wire(STREAM[1], STREAM[2], "", 3), wire(STREAM[3], STREAM[4], "", 3)];
  const streamDots = Array.from({ length: 8 }, () => {
    const d = sprite("arc-dot", "<i></i>");
    root.append(d);
    return d;
  });
  const diffTag = tag3(`c′·Δv + Δc·v<small>two terms, exact</small>`, "pill c-teal math-pill");
  root.append(electric.node, gpu.node, ...streamWires.map((w) => w.node), diffTag.el);

  // After commit: the outbox.
  const WORK = ["λ_cap", "Wasm", "HTTP", "verifiers"];
  const workers = WORK.map((name, i) => {
    const x = -470 + i * 170;
    const b = box(86, 86, 86, "worker");
    b.front.innerHTML = `<span class="wk">${i === 0 ? "λ" : name === "verifiers" ? "✓" : name.slice(0, 4)}</span>`;
    const tg = tag3(name, "mono sm c-teal");
    const w = wire([x, 16, 260], [x, 64, 400], "", 2);
    root.append(b.node, tg.el, w.node);
    return { b, tg, w, x };
  });
  const outTag = tag3(`outbox · after commit`, "pill c-teal");
  const worldWire = wire([-130, 70, 470], [-130, 70, 700], "w-ink", 3);
  const worldTag = tag3(`the world`, "sm c-muted");
  root.append(outTag.el, worldWire.node, worldTag.el);

  // The vault.
  const vault = box(170, 170, 170, "vault");
  vault.front.innerHTML = `<span>vault</span>`;
  const vaultTag = tag3(`erasable<small>beside the line, not on it</small>`, "sm");
  const vaultWire = wire([-760, 60, 60], [-560, 30, 150], "w-dim", 3);
  root.append(vault.node, vaultTag.el, vaultWire.node);

  // The lenses.
  const LENS = [
    { x: -420, name: "zoom" },
    { x: -120, name: "glue" },
    { x: 180, name: "override" },
  ].map((ln) => {
    const el = sprite("lens3", `<i><b class="g1"></b></i>`);
    const tg = tag3(ln.name, "sm");
    const beam = node();
    const beamFace = face(150, 430, "none", "beam");
    beam.append(beamFace);
    root.append(el, tg.el, beam);
    return { ...ln, el, tg, beam, beamFace };
  });
  const SHOWS = ["known", "missing", "in tension", "three that never fit"].map((name, i) => {
    const tg = tag3(name, `pill ${i === 3 ? "c-amber" : i === 2 ? "c-amber" : i === 1 ? "c-muted" : "c-teal"}`);
    root.append(tg.el);
    return tg;
  });

  hud.tag(`<b>Keepers.lean</b> · keeps_at_least`, m2.start + 3.4, m3.start, 0);
  hud.tag(`<b>Emergence.lean</b> · fundamental_zero_cache_streaming`, m3.start + 0.6, m4.start, 0);
  hud.tag(`<b>Keepers.lean</b> · no_whole`, m5.start + 4.2, to - 0.7, 0);

  f.sound("pop", m2.start + 0.4, { gain: -8 });
  WORK.forEach((_, i) => f.sound("pop", m4.start + 0.5 + i * 0.22, { gain: -9, pitch: i * 2 }));
  LENS.forEach((_, i) => f.sound("pass", m5.start + 0.5 + i * 0.3, { gain: -8, pitch: i * 3 }));

  const cam = shots([
    [from, pose(40, 150, 60, -22, 26, 2700)],
    [m1.end, pose(40, 150, 60, -14, 27, 2550)],
    [m2.start + 2.0, pose(-200, 110, 80, -8, 30, 1800)],
    [m2.end, pose(-80, 110, 40, 0, 30, 1760)],
    [m3.start + 2.0, pose(640, 190, -40, 8, 18, 1700)],
    [m3.end, pose(760, 200, -40, 14, 18, 1660)],
    [m4.start + 1.8, pose(-200, 90, 330, -8, 27, 1750)],
    [m4.start + 5.0, pose(-520, 110, 160, -22, 24, 1900)],
    [m4.end, pose(-560, 110, 140, -26, 24, 1880)],
    [m5.start + 2.0, pose(-100, 360, 0, -8, 13, 2300)],
    [m5.end, pose(-60, 380, 0, -2, 13, 2250)],
    [to, pose(80, 240, 60, -12, 22, 3000)],
  ]);

  const frame = [...part.faces, ...chronicle.faces, ...judge.faces, ...judgeSign.faces, ...pstates.flatMap((p) => p.faces)];

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);
    const inP = ramp(t, from + 0.15, 1.0, E.out5);
    setFaces(frame, inP);
    chronTag.at(stage, [-200, 86, 230], 1, inP);
    psTag.at(stage, [170, 190, -110], 1, inP);
    acts.forEach((a, k) => {
      const s = ramp(t, m2.start + 0.4 + k * 0.28, 0.3, E.back);
      a.style.scale = s.toFixed(3);
      a.style.opacity = clamp01(s * 1.4).toFixed(3);
    });
    judge.membrane.style.opacity = (0.2 + 0.5 * Math.exp(-5 * (((t - m2.start) % 0.28) + 0))).toFixed(3);
    pstates.forEach((p, i) => p.node.style.setProperty("--glow", (0.5 * win(t, m2.start + 4.0 + i * 0.25, m3.start + 0.5, 0.4, 0.6)).toFixed(3)));

    const streamP = Math.max(ramp(t, m3.start - 0.2, 1.0, E.out5), 0.25 * inP);
    setFaces(electric.faces, streamP);
    setFaces(gpu.faces, streamP);
    streamWires.forEach((w, i) => w.draw(ramp(t, m3.start + 0.1 + i * 0.3, 0.6), 0.8));
    const flow = ramp(t, m3.start + 0.3, 0.8);
    streamDots.forEach((d, i) => {
      const u = (t * 0.5 + i / streamDots.length) % 1;
      d.style.transform = stage.billboard(along(STREAM, u));
      (d.firstElementChild as HTMLElement).style.opacity = (flow * Math.sin(Math.PI * u)).toFixed(3);
    });
    diffTag.at(stage, [420, 330, -90], 1, win(t, m3.start + 2.6, m4.start + 0.3, 0.5, 0.5));
    electric.node.style.setProperty("--glow", (0.5 * win(t, m3.start + 1.0, m3.end, 0.5, 0.6)).toFixed(3));
    gpu.node.style.setProperty("--glow", (0.5 * win(t, m3.start + 2.0, m3.end + 0.4, 0.5, 0.6)).toFixed(3));

    workers.forEach(({ b, tg, w, x }, i) => {
      const p = Math.max(ramp(t, m4.start + 0.4 + i * 0.22, 0.6, E.out5), 0.22 * inP);
      b.node.style.transform = stage.at([x, 108 + 5 * Math.sin(t * 1.3 + i * 1.7), 400], `rotateY(${(t * 14 + i * 30).toFixed(1)}deg)`);
      setFaces(b.faces, p);
      tg.at(stage, [x, 40, 470], 1, ramp(t, m4.start + 0.6 + i * 0.22, 0.5));
      w.draw(p, 0.6);
    });
    outTag.at(stage, [-215, 220, 400], 1, win(t, m4.start + 0.8, m5.start, 0.5, 0.5));
    const worldP = ramp(t, m4.start + 1.8, 0.7);
    worldWire.draw(worldP, 0.8);
    worldTag.at(stage, [-130, 110, 720], 1, worldP * (1 - ramp(t, m5.start, 0.5)));

    const vaultP = Math.max(ramp(t, m4.start + 4.2, 0.8, E.out5), 0.22 * inP);
    vault.node.style.transform = stage.at([-860, 100, 40], `rotateY(18deg)`);
    setFaces(vault.faces, vaultP);
    vaultWire.draw(vaultP, 0.7);
    vaultTag.at(stage, [-860, 250, 40], 1, win(t, m4.start + 4.6, m5.start + 0.2, 0.5, 0.5));

    LENS.forEach((ln, i) => {
      const p = ramp(t, m5.start + 0.4 + i * 0.3, 0.7, E.back);
      ln.el.style.transform = stage.billboard([ln.x, 560 + 6 * Math.sin(t * 1.1 + i), 0], 0.6 + 0.4 * clamp01(p));
      (ln.el.firstElementChild as HTMLElement).style.opacity = clamp01(p).toFixed(3);
      ln.el.style.setProperty("--lit", (0.6 * clamp01(p)).toFixed(3));
      ln.tg.at(stage, [ln.x, 664, 0], 1, clamp01(p));
      ln.beam.style.transform = stage.upright([ln.x, 250, 0]);
      ln.beamFace.style.opacity = (0.7 * clamp01(p)).toFixed(3);
    });
    SHOWS.forEach((tg, i) => {
      const at = m5.start + 2.4 + i * 0.75 + (i === 3 ? 1.6 : 0);
      tg.at(stage, [-560 + i * 300 + (i === 3 ? 60 : 0), 780, 0], 1, ramp(t, at, 0.4));
    });
  };

  return { root, update, hide: () => undefined };
};
