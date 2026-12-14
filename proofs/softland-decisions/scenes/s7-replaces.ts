// Decision 7 · Three small shapes on the act. Today the gate checks :replaces
// before permission (decision.clj:721), so a writer who cannot see a lane can
// learn what is in it by guessing. The mend: :replaces is a cite, two edits
// that never saw each other both stand, and which wins is a reading. A refusal
// tells the sender only "not yet", and the refused act stays whole on the line.

import { E, clamp01, lerp, ramp, win } from "../lib/kf";
import { arch, card, pose, setFaces, shots, slab, sprite, steps, tag3, wire, type Ctx, type Part } from "../lib/kit";
import { node, type V3 } from "../lib/s3d";

const GX = -80;
const W: V3 = [-820, 150, 0];

export const buildReplaces = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const root = node();
  stage.rig.append(root);
  const r1 = L("r1");
  const r2 = L("r2");
  const r3 = L("r3");
  const r4 = L("r4");
  const r5 = L("r5");

  hud.addChapter(from, index, "Decision 7 of 7", ":replaces, and what a refusal says", "Three small shapes on the act");

  const track = slab(1960, 150, `<b class="ln-mid" style="top:74px"></b>`, "lane-track");
  track.node.style.transform = stage.at([40, 5, 0]);
  const gate = arch("t-amber", 190);
  gate.node.style.transform = stage.at([GX, 0, 0]);
  const sign = card(
    470,
    112,
    `<div class="cd cd-l"><span class="mono row1"></span><span class="mono row2"></span></div>`,
    "t-amber",
  );
  sign.node.style.transform = stage.at([GX, 290, 0]);
  const row1 = sign.front.querySelector(".row1") as HTMLElement;
  const row2 = sign.front.querySelector(".row2") as HTMLElement;
  const writer = card(300, 150, `<div class="cd"><b>a writer</b><small>who can't see this lane</small></div>`, "t-mint");
  writer.node.style.transform = stage.at([W[0], W[1] - 30, W[2]]);
  const lid = slab(760, 190, `<span class="pl-cap">a private lane</span>`, "t-mint lid", 6);
  lid.node.style.transform = stage.at([470, 96, 0]);
  root.append(track.node, gate.node, sign.node, writer.node, lid.node);

  // Guesses in, answers out.
  const guesses = [0, 1, 2].map((i) => {
    const el = sprite("act-sprite", `<i class="tile3"></i>`);
    const chipIn = tag3(`replaces x${i + 1}?`, "pill c-muted");
    const reply = tag3(i === 2 ? "current" : "stale", `pill ${i === 2 ? "c-red" : "c-amber"}`);
    const learned = tag3(i === 2 ? "it holds x3" : `not x${i + 1}`, `pill ${i === 2 ? "c-red" : "c-muted"}`);
    root.append(el, chipIn.el, reply.el, learned.el);
    return { el, chipIn, reply, learned, at: r2.start + 3.4 + i * 1.5 };
  });

  // After the mend: a fact, two edits that cite it, and three readings.
  const X0 = 240;
  const X1 = 480;
  const facts = [
    { p: [X0, 16, 0] as V3, label: "e0" },
    { p: [X1, 16, -52] as V3, label: "e1" },
    { p: [X1, 16, 52] as V3, label: "e2" },
  ].map((fct) => {
    const el = sprite("act-sprite", `<i class="tile3 kept"></i>`);
    const tg = tag3(fct.label, "mono sm");
    root.append(el, tg.el);
    return { ...fct, el, tg };
  });
  const cites = [wire([X1 - 26, 30, -52], [X0 + 26, 30, -6], "", 3), wire([X1 - 26, 30, 52], [X0 + 26, 30, 6], "", 3)];
  const citeTag = tag3(`based on`, "mono sm c-teal");
  const sibTag = tag3(`both stand, as siblings`, "pill c-teal");
  root.append(...cites.map((c) => c.node), citeTag.el, sibTag.el);
  const lenses = [
    { x: 300, name: "last write", glyph: `<b class="g1"></b>` },
    { x: 540, name: "show both", glyph: `<b class="g1"></b><b class="g1"></b>` },
    { x: 780, name: "flag the tension", glyph: `<b class="g1"></b><em>≠</em><b class="g1"></b>` },
  ].map((ln) => {
    const el = sprite("lens3", `<i>${ln.glyph}</i>`);
    const tg = tag3(ln.name, "sm");
    const beam = wire([ln.x, 250, 0], [X1, 60, 0], "w-ink", 2);
    root.append(el, tg.el, beam.node);
    return { ...ln, el, tg, beam };
  });

  // A refusal.
  const refused = sprite("act-sprite", `<i class="tile3"></i>`);
  const notYet = tag3(`not yet`, "pill lg-pill");
  const keptTag = tag3(`refused, and kept whole`, "pill c-red");
  root.append(refused, notYet.el, keptTag.el);
  const rf = r5.start + 0.4;
  const refusedX = steps([
    [rf, W[0] + 170],
    [rf + 1.5, GX],
    [rf + 2.2, GX],
    [rf + 3.0, 700],
  ]);

  const mend = r3.start + 0.5;

  const bar = hud.optionBar(
    [
      { k: "A", label: ":replaces checked at the gate" },
      { k: "B", label: "A cite: siblings stand" },
    ],
    r2.start + 0.4,
    to - 0.7,
  );
  bar.light(0, r2.start + 0.6, r2.end + 0.2);
  bar.light(1, r3.start, to);
  bar.lean(1, r3.start + 0.8);
  hud.tag(`<b>decision.clj:721</b> · the :replaces fault is returned first`, r2.start + 0.5, r3.start, 0);
  hud.tag(`<b>Check.lean</b> · square`, r4.start + 0.3, r5.start, 0);
  hud.tag(`<b>Check.lean</b> · glue_assoc`, r4.start + 1.6, r5.start, 1);
  hud.tag(`<b>Core.lean</b> · the gate keeps every arrival`, r5.start + 3.0, to - 0.7, 0);
  hud.callout({
    title: "A lane she can't see",
    sub: "and three answers about it",
    tone: "red",
    x: 1300,
    y: 190,
    side: "l",
    anchor: [330, 100, 0],
    from: r2.start + 5.6,
    to: r3.start - 0.1,
  });

  guesses.forEach((g, i) => f.sound(i === 2 ? "fail" : "tick", g.at + 1.25, { gain: i === 2 ? -6 : -3, pitch: i }));
  f.sound("pop", mend, { gain: -7, pitch: 3 });
  f.sound("pass", r3.start + 4.6, { gain: -7, pitch: 3 });
  lenses.forEach((_, i) => f.sound("pop", r4.start + 2.0 + i * 1.3, { gain: -8, pitch: i * 2 }));
  f.sound("tick", rf + 1.6, { gain: -3 });

  const cam = shots([
    [from, pose(-340, 190, 0, -22, 14, 2300)],
    [r1.end, pose(-300, 190, 0, -14, 15, 2200)],
    [r2.start + 3.0, pose(-380, 220, 0, -8, 15, 1900)],
    [r2.end, pose(-300, 220, 0, -2, 15, 1850)],
    [r3.start + 2.0, pose(330, 110, 0, 8, 30, 1350)],
    [r3.end, pose(350, 110, 0, 13, 30, 1320)],
    [r4.start + 1.6, pose(500, 190, 0, 4, 15, 1650)],
    [r4.end, pose(520, 190, 0, 9, 15, 1620)],
    [r5.start + 1.6, pose(-330, 210, 0, -12, 15, 1750)],
    [r5.start + 4.4, pose(360, 170, 0, -2, 20, 1500)],
    [to, pose(380, 170, 0, 3, 20, 1480)],
  ]);

  const base = [...track.faces, ...gate.faces, ...sign.faces, ...writer.faces];

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);
    const inP = ramp(t, from + 0.15, 0.9, E.out5);
    setFaces(base, inP);
    const mended = t >= mend;
    const t1 = mended ? "1 · permitted?" : "1 · :replaces current?";
    const t2 = mended ? "2 · cites are data, not a check" : "2 · permitted?";
    if (row1.textContent !== t1) row1.textContent = t1;
    if (row2.textContent !== t2) row2.textContent = t2;
    row1.classList.toggle("warn", !mended && t > r2.start);
    sign.node.style.setProperty("--glow", (0.5 * win(t, mend, mend + 1.6, 0.2, 0.8)).toFixed(3));

    const lidP = inP * (1 - ramp(t, r3.start - 0.2, 0.7));
    setFaces(lid.faces, lidP);
    lid.node.style.display = lidP > 0.001 ? "" : "none";

    // Three guesses, three answers.
    guesses.forEach((g, i) => {
      const out = clamp01((t - g.at) / 1.2);
      const back = clamp01((t - g.at - 1.35) / 1.1);
      const x = lerp(W[0] + 170, GX - 40, E.io2(out));
      g.el.style.transform = stage.flat([x, 16, 0]);
      (g.el.firstElementChild as HTMLElement).style.opacity = (t >= g.at && back < 0.05 ? 1 : 0).toFixed(3);
      g.chipIn.at(stage, [x, 108, 0], 1, t >= g.at && out < 1 ? 1 : 0);
      const rx = lerp(GX - 40, W[0] + 40, E.io2(back));
      g.reply.at(stage, [rx, 150, 0], 1.1, back > 0 && back < 1 ? 1 : 0);
      g.learned.at(stage, [W[0], 300 + i * 56, 0], 1.05, ramp(t, g.at + 2.45, 0.3) * (1 - ramp(t, r3.start - 0.2, 0.5)));
    });

    // The cite and the siblings.
    facts.forEach((fct, i) => {
      const at = i === 0 ? r3.start + 1.0 : r3.start + 3.9 + (i - 1) * 0.5;
      const p = ramp(t, at, 0.4, E.back);
      fct.el.style.transform = stage.flat(fct.p, p);
      (fct.el.firstElementChild as HTMLElement).style.opacity = clamp01(p).toFixed(3);
      fct.tg.at(stage, [fct.p[0], 76, fct.p[2]], 1, clamp01(p));
    });
    cites.forEach((c, i) => c.draw(ramp(t, r3.start + 4.2 + i * 0.5, 0.5), 0.9));
    citeTag.at(stage, [(X0 + X1) / 2, 112, 0], 1, win(t, r3.start + 1.6, r4.start + 0.2, 0.4, 0.4));
    sibTag.at(stage, [X1 + 40, 176, 0], 1, win(t, r3.start + 5.0, r4.start + 0.2, 0.4, 0.4));

    // Three readings of the same two edits.
    lenses.forEach((ln, i) => {
      const p = ramp(t, r4.start + 0.5 + i * 0.25, 0.6, E.back) * (1 - 0.7 * ramp(t, r5.start, 0.6));
      const third = (r4.end - r4.start - 2.0) / 3;
      const lit = win(t, r4.start + 2.0 + i * third, r4.start + 2.0 + (i + 1) * third + 0.2, 0.25, 0.3);
      ln.el.style.transform = stage.billboard([ln.x, 310, 0], (0.6 + 0.4 * clamp01(p)) * (1 + 0.12 * lit));
      (ln.el.firstElementChild as HTMLElement).style.opacity = clamp01(p).toFixed(3);
      ln.el.style.setProperty("--lit", lit.toFixed(3));
      ln.tg.at(stage, [ln.x, 412, 0], 1, clamp01(p) * (0.55 + 0.45 * lit));
      ln.beam.draw(clamp01(p), 0.18 + 0.5 * lit);
    });

    // The refusal.
    const x = refusedX(t);
    const judged = t >= rf + 1.6;
    refused.style.transform = stage.flat([x, 16, 0]);
    (refused.firstElementChild as HTMLElement).style.opacity = ramp(t, rf, 0.3).toFixed(3);
    (refused.firstElementChild as HTMLElement).className = `tile3${judged ? " hollow" : ""}`;
    const back = clamp01((t - rf - 1.7) / 1.2);
    notYet.at(stage, [lerp(GX - 40, W[0] + 40, E.io2(back)), lerp(170, 270, E.io2(back)), 0], 1.2, back > 0 ? 1 : 0);
    keptTag.at(stage, [700, 110, 0], 1.05, ramp(t, rf + 3.1, 0.4));
  };

  return { root, update, hide: () => undefined };
};
