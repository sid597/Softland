// Decision 3 · Two owners, and one is gone. No rule for two is clean
// (Math.lean, two_owners), so without a clock you choose a failure. A clock
// breaks the tie, and it is a port: each layer sets its own wait.

import { E, clamp01, lerp, ramp, win } from "../lib/kf";
import { card, pose, setFaces, shots, slab, sprite, steps, tag3, wire, type Ctx, type Part } from "../lib/kit";
import { el, node, type V3 } from "../lib/s3d";

const P: V3 = [-430, 10, -170];
const TL_Z = 340;
const X0 = -600;
const XC = -250;
const XI = 520;

export const buildOwners = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const root = node();
  stage.rig.append(root);
  const o1 = L("o1");
  const o2 = L("o2");
  const o3 = L("o3");
  const o4 = L("o4");
  const o5 = L("o5");

  hud.addChapter(from, index, "Decision 3 of 7", "The vanished second owner", "Two owners, and one is gone");

  // The layer and its two owners.
  const layer = slab(580, 380, `<span class="pl-cap">a layer</span>`, "t-mint");
  layer.node.style.transform = stage.at(P);
  const owner = (letter: string) => sprite("owner", `<i><b>${letter}</b></i>`);
  const ownA = owner("A");
  const ownB = owner("B");
  const postA = wire([P[0] - 130, 16, P[2]], [P[0] - 130, 118, P[2]], "w-ink", 4);
  const postB = wire([P[0] + 130, 16, P[2]], [P[0] + 130, 118, P[2]], "w-ink", 4);
  const goneTag = tag3(`gone`, "pill c-red");
  root.append(layer.node, postA.node, postB.node, ownA, ownB, goneTag.el);

  // No rule for two keeps all three.
  const V: V3[] = [
    [P[0], 520, P[2]],
    [P[0] - 400, 250, P[2]],
    [P[0] + 400, 250, P[2]],
  ];
  const tri = [wire(V[1], V[0], "w-amber", 3), wire(V[0], V[2], "w-amber", 3), wire(V[2], V[1], "w-amber", 3)];
  const triTags = [
    tag3(`nobody decides alone`, "pill c-amber"),
    tag3(`never splits`, "pill c-amber"),
    tag3(`never sticks`, "pill c-amber"),
  ];
  root.append(...tri.map((w) => w.node), ...triTags.map((tg) => tg.el));

  // Without a clock: two ways to fail.
  const outA = slab(320, 240, "", "t-red");
  outA.node.style.transform = stage.at([330, 10, -250]);
  const outB = slab(320, 240, "", "t-mint");
  outB.node.style.transform = stage.at([760, 10, -250]);
  const takeTok = owner("A");
  takeTok.classList.add("take");
  const stuckTok = owner("A");
  stuckTok.classList.add("stuck");
  const outATag = tag3(`one owner takes the layer`, "c-red");
  const outBTag = tag3(`locked for good`, "c-muted");
  const lock = tag3(`<svg class="lock" viewBox="0 0 24 24"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/></svg>`, "");
  root.append(outA.node, outB.node, takeTok, stuckTok, outATag.el, outBTag.el, lock.el);

  // The clock.
  const rail = slab(
    1560,
    110,
    `<b class="tl-line"></b>` +
      [
        [X0, "challenge"],
        [XC, "cool-off"],
        [XI, "inactive"],
      ]
        .map(([x, name]) => `<i class="tl-tick" style="left:${(x as number) + 780 - 60}px"></i><em class="tl-name" style="left:${(x as number) + 780 - 60}px">${name}</em>`)
        .join("") +
      `<b class="tl-fill"></b>`,
    "t-amber rail",
  );
  rail.node.style.transform = stage.at([60, 6, TL_Z]);
  const fill = rail.top.querySelector(".tl-fill") as HTMLElement;
  const marker = sprite("act-sprite", `<i class="tile3 heavy"></i>`);
  const beat = sprite("beat", `<i></i>`);
  const liveTok = owner("B");
  liveTok.classList.add("live");
  const resultTag = tag3(`<span class="res"></span>`, "pill");
  const resEl = resultTag.el.querySelector(".res") as HTMLElement;
  const tickTags = [
    { tg: tag3(`challenge`, "mono sm c-amber"), x: X0 },
    { tg: tag3(`cool-off`, "mono sm c-amber"), x: XC },
    { tg: tag3(`inactive`, "mono sm c-amber"), x: XI },
  ];
  root.append(rail.node, marker, beat, liveTok, resultTag.el, ...tickTags.map((k) => k.tg.el));

  // The port: each layer sets its own wait.
  const dial = card(
    470,
    150,
    `<div class="dial"><span>the wait, set by each layer</span><i></i><b class="knob"></b><em style="left:36px">0</em><em style="left:50%">Δ</em><em style="right:36px;left:auto">∞</em></div>`,
    "t-amber",
  );
  dial.node.style.transform = stage.at([540, 250, TL_Z - 40]);
  const knob = dial.front.querySelector(".knob") as HTMLElement;
  root.append(dial.node);

  // Times.
  const goneAt = o1.start + (o1.end - o1.start) * 0.62;
  const run1 = o4.start + 0.9; // silence: the challenge matures
  const run1End = run1 + 2.6;
  const run2 = o4.start + (o4.end - o4.start) * 0.56; // a heartbeat cancels it
  const beatAt = run2 + 1.0;
  const markerX = (t: number): number => {
    if (t < run2) return steps([[run1, X0], [run1End, XI]])(t);
    return steps([
      [run2, X0],
      [beatAt, lerp(X0, XC, 0.7)],
      [beatAt + 0.5, X0],
    ])(t);
  };
  const knobAt = steps([
    [o5.start + 0.2, 0.5],
    [o5.start + 1.4, 0.22],
    [o5.start + 2.6, 0.62],
    [o5.start + (o5.end - o5.start) * 0.72, 0.62],
    [o5.end - 0.2, 1],
  ]);

  // Flat layer.
  const bar = hud.optionBar(
    [
      { k: "A", label: "One owner decides alone" },
      { k: "B", label: "Neither can" },
      { k: "C", label: "A clock, as a port" },
    ],
    o3.start - 0.3,
    to - 0.7,
  );
  bar.light(0, o3.start + 2.6, o3.start + 4.6);
  bar.light(1, o3.start + 4.6, o3.end + 0.2);
  bar.light(2, o4.start, to);
  bar.lean(2, o5.start + 0.3);
  hud.tag(`<b>Math.lean</b> · two_owners`, o2.start + 0.3, o4.start - 0.2, 0);
  hud.tag(`<b>Math.lean</b> · even_equal_owners`, o3.start + 0.3, o4.start - 0.2, 1);
  hud.tag(`<b>Emergence.lean</b> · saddle_point_safety_and_liveness`, o4.start + 0.4, to - 0.7, 0);
  hud.callout({
    title: "Pick two",
    sub: "any rule that keeps the other two<br>lets one owner decide alone",
    tone: "amber",
    x: 1180,
    y: 300,
    side: "l",
    anchor: [P[0] + 210, 380, P[2]],
    from: o2.start + 2.4,
    to: o3.start + 0.1,
  });
  hud.callout({
    title: "No clock, no rescue",
    sub: "a slow owner and a gone owner<br>look the same",
    tone: "ink",
    x: 1330,
    y: 250,
    side: "l",
    anchor: [900, 60, -250],
    from: o3.start + 4.8,
    to: o4.start - 0.2,
  });

  f.sound("fail", goneAt, { gain: -8 });
  f.sound("pop", o2.start + 0.6, { gain: -8 });
  f.sound("fail", o3.start + 2.8, { gain: -7, pitch: 2 });
  f.sound("pass", run1End, { gain: -6, pitch: 3 });
  f.sound("tick", beatAt, { gain: -2 });
  f.sound("pass", o5.start + 0.5, { gain: -7, pitch: 5 });

  const cam = shots([
    [from, pose(P[0] + 40, 190, P[2], -14, 15, 1500)],
    [o1.end, pose(P[0] + 40, 200, P[2], -8, 15, 1460)],
    [o2.start + 1.6, pose(P[0] + 120, 300, P[2], 2, 12, 1900)],
    [o2.end, pose(P[0] + 120, 300, P[2], 6, 12, 1860)],
    [o3.start + 2.4, pose(360, 150, -230, 8, 22, 1750)],
    [o3.end, pose(480, 150, -230, 12, 22, 1700)],
    [o4.start + 1.4, pose(-60, 100, 320, -8, 27, 1620)],
    [o4.end, pose(-20, 100, 320, -3, 27, 1580)],
    [o5.start + 1.4, pose(420, 190, 300, 4, 17, 1500)],
    [o5.end - 0.3, pose(420, 190, 300, 8, 17, 1470)],
    [to, pose(120, 190, 120, -6, 24, 2900)],
  ]);

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);
    const inP = ramp(t, from + 0.15, 0.9, E.out5);
    setFaces(layer.faces, inP);
    const gone = ramp(t, goneAt, 0.7);
    ownA.style.transform = stage.billboard([P[0] - 130, 166 + 4 * Math.sin(t * 1.2), P[2]]);
    ownB.style.transform = stage.billboard([P[0] + 130, 166 + 4 * Math.sin(t * 1.2 + 1.4), P[2]]);
    (ownA.firstElementChild as HTMLElement).style.opacity = inP.toFixed(3);
    (ownB.firstElementChild as HTMLElement).style.opacity = inP.toFixed(3);
    ownB.classList.toggle("ghost", gone > 0.5);
    postA.draw(inP, 0.5);
    postB.draw(inP, 0.5 - 0.3 * gone);
    goneTag.at(stage, [P[0] + 130, 268, P[2]], 1, gone * (1 - ramp(t, o2.start + 0.2, 0.4)));

    // The triangle.
    const triOut = 1 - ramp(t, o3.start + 1.8, 0.7);
    tri.forEach((w, i) => w.draw(ramp(t, o2.start + 0.5 + i * 0.35, 0.6), 0.85 * triOut));
    const broken = ramp(t, o2.start + (o2.end - o2.start) * 0.62, 0.5);
    triTags.forEach((tg, i) => {
      const p = ramp(t, o2.start + 0.5 + i * 0.35, 0.5) * triOut;
      const lift = i === 0 ? 44 : -44;
      tg.at(stage, [V[i][0], V[i][1] + lift, V[i][2]], 1, p * (i === 0 ? 1 - 0.55 * broken : 1));
      if (i === 0) tg.el.classList.toggle("struck", broken > 0.5);
    });

    // The two failures.
    const aP = ramp(t, o3.start + 2.4, 0.8, E.out5);
    const bP = ramp(t, o3.start + 4.4, 0.8, E.out5);
    const clockDim = 1 - 0.6 * ramp(t, o4.start, 0.8);
    setFaces(outA.faces, aP * clockDim);
    setFaces(outB.faces, bP * clockDim);
    outA.node.style.display = aP > 0.001 ? "" : "none";
    outB.node.style.display = bP > 0.001 ? "" : "none";
    takeTok.style.transform = stage.billboard([330, 150, -250]);
    (takeTok.firstElementChild as HTMLElement).style.opacity = (aP * clockDim).toFixed(3);
    stuckTok.style.transform = stage.billboard([700, 150, -250]);
    (stuckTok.firstElementChild as HTMLElement).style.opacity = (bP * clockDim).toFixed(3);
    lock.at(stage, [830, 150, -250], 1, bP * clockDim);
    outATag.at(stage, [330, 268, -250], 1, aP * clockDim);
    outBTag.at(stage, [760, 268, -250], 1, bP * clockDim);

    // The clock.
    const railP = ramp(t, o4.start - 0.1, 0.9, E.out5);
    setFaces(rail.faces, railP);
    rail.node.style.display = railP > 0.001 ? "" : "none";
    const clockless = ramp(t, o5.end - 0.5, 0.6);
    for (const k of tickTags) k.tg.at(stage, [k.x, 86, TL_Z - 70], 1, railP * (1 - 0.7 * clockless));
    const x = markerX(t);
    const running = t >= run1 && t < o5.start + 0.3;
    marker.style.transform = stage.flat([60 - 60 + x, 22, TL_Z]);
    (marker.firstElementChild as HTMLElement).style.opacity = (running ? railP : 0).toFixed(3);
    fill.style.width = `${Math.max(0, x - X0).toFixed(1)}px`;
    fill.style.left = `${X0 + 780 - 60}px`;
    fill.style.opacity = running ? "1" : "0";
    const matured = t >= run1End && t < run2 - 0.1;
    const cancelled = t >= beatAt + 0.1 && t < o5.start + 0.3;
    const resText = matured ? "silence: the layer is rescued" : cancelled ? "a heartbeat: challenge cancelled" : "";
    if (resEl.textContent !== resText) resEl.textContent = resText;
    resultTag.el.classList.toggle("c-teal", matured);
    resultTag.el.classList.toggle("c-amber", cancelled);
    resultTag.at(stage, [matured ? XI - 160 : X0 + 330, 200, TL_Z], 1.15, matured || cancelled ? railP : 0);
    // The live owner whose heartbeat cancels a challenge.
    const liveP = win(t, run2 - 0.2, o5.start + 0.3, 0.4, 0.4);
    liveTok.style.transform = stage.billboard([X0 + 170, 170, TL_Z + 90]);
    (liveTok.firstElementChild as HTMLElement).style.opacity = liveP.toFixed(3);
    const pulse = clamp01((t - (beatAt - 0.45)) / 0.45);
    beat.style.transform = stage.billboard([lerp(X0 + 170, x, pulse), lerp(150, 40, pulse), lerp(TL_Z + 90, TL_Z, pulse)], 0.6 + 2.2 * clamp01((t - beatAt) / 0.5));
    (beat.firstElementChild as HTMLElement).style.opacity = (t > beatAt - 0.45 && t < beatAt + 0.5 ? 1 - clamp01((t - beatAt) / 0.5) : 0).toFixed(3);
    rail.node.style.setProperty("--off", clockless.toFixed(3));

    // The port.
    const dialP = ramp(t, o5.start - 0.1, 0.8, E.out5);
    setFaces(dial.faces, dialP);
    dial.node.style.display = dialP > 0.001 ? "" : "none";
    knob.style.left = `${(36 + knobAt(t) * (470 - 72)).toFixed(1)}px`;
    dial.node.style.setProperty("--glow", (0.4 * dialP).toFixed(3));
  };

  return { root, update, hide: () => undefined };
};
