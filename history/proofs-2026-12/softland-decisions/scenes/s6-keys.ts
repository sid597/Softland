// Decision 6 · Keys come back. Today the gate checks no sender, so any program
// that can send can name anyone. With a key on every act the gate checks a
// signature, and which key speaks for a person is itself a grant: lent by a
// sign-in, or held on her own device. An edit of the base cannot act as her.

import { E, clamp01, ramp, win } from "../lib/kf";
import { arch, card, pose, setFaces, shots, slab, sprite, steps, tag3, wire, type Ctx, type Part } from "../lib/kit";
import { box, node, type V3 } from "../lib/s3d";

const GX = 380;
const SLOT = (i: number): number => 560 + i * 60;
const KEY = `<svg class="keyico" viewBox="0 0 24 24"><circle cx="8" cy="12" r="4"/><path d="M12 12h9M17 12v3.5M20 12v2.5"/></svg>`;

export const buildKeys = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const root = node();
  stage.rig.append(root);
  const y1 = L("y1");
  const y2 = L("y2");
  const y3 = L("y3");
  const y4 = L("y4");
  const y5 = L("y5");

  hud.addChapter(from, index, "Decision 6 of 7", "Keys and identity", "Reversing 19 November, keeping sign-in easy");

  const track = slab(1900, 130, `<b class="ln-mid"></b>`, "lane-track");
  track.node.style.transform = stage.at([40, 5, 0]);
  const gate = arch("t-amber");
  gate.node.style.transform = stage.at([GX, 0, 0]);
  const sign = card(440, 66, `<div class="cd"><span class="mono gate-ed">the gate · checks no sender</span></div>`, "t-amber");
  sign.node.style.transform = stage.at([GX, 262, 0]);
  const signText = sign.front.querySelector(".gate-ed") as HTMLElement;
  const person = sprite("owner", `<i><b>p</b></i>`);
  const personTag = tag3(`a person`, "sm c-muted");
  const signin = card(330, 130, `<div class="cd"><b>sign-in</b><small>Google · email · passkey</small></div>`, "t-mint");
  signin.node.style.transform = stage.at([-470, 330, -190]);
  const device = card(330, 130, `<div class="cd"><b>her own device</b><small>a key she holds</small></div>`, "t-mint");
  device.node.style.transform = stage.at([-470, 120, 210]);
  const rogue = box(92, 92, 92, "rogue");
  rogue.front.innerHTML = `<span>any program</span>`;
  const magic = box(92, 92, 92, "sys");
  magic.front.innerHTML = `<span>:base</span>`;
  const magicTag = tag3(`an edit of the base`, "sm c-violet");
  const rogueTag = tag3(`any program that can send`, "sm c-muted");
  const grant = tag3(`${KEY} this key speaks for <b>p</b><small>a grant, on the record</small>`, "pill c-teal grant-pill");
  root.append(track.node, gate.node, sign.node, person, personTag.el, signin.node, device.node, rogue.node, magic.node, magicTag.el, rogueTag.el, grant.el);

  const P: V3 = [-860, 150, 0];
  const lendWire = wire([-305, 330, -190], [-130, 120, -20], "", 3);
  const holdWire = wire([-305, 120, 210], [-130, 60, 30], "", 3);
  const pIn = wire([P[0] + 60, 190, -20], [-640, 330, -190], "w-ink", 3);
  const pDev = wire([P[0] + 60, 120, 20], [-640, 120, 210], "w-ink", 3);
  root.append(lendWire.node, holdWire.node, pIn.node, pDev.node);
  const lentTag = tag3(`lends her a key`, "mono sm c-teal");
  const heldTag = tag3(`holds her own`, "mono sm c-teal");
  root.append(lentTag.el, heldTag.el);

  type Run = { el: HTMLElement; tile: HTMLElement; pos: (t: number) => V3; from: number; landAt: number; refusedAt?: number; bad?: boolean; chips: Array<{ tag: ReturnType<typeof tag3>; at: number; row: number; until?: number }> };
  const runs: Run[] = [];
  const mkRun = (start: V3, t0: number, travel: number, slot: number, opts: { refused?: boolean; bad?: boolean } = {}): Run => {
    const s = sprite("act-sprite", `<i class="tile3"></i>`);
    root.append(s);
    const u = steps([
      [t0, 0],
      [t0 + travel, 1],
    ]);
    const x2 = steps([
      [t0 + travel + 0.5, GX],
      [t0 + travel + 1.2, SLOT(slot)],
    ]);
    const pos = (t: number): V3 => {
      if (t <= t0 + travel) {
        const p = u(t);
        return [start[0] + (GX - start[0]) * p, start[1] + (16 - start[1]) * p * p, start[2] + (0 - start[2]) * p];
      }
      return [x2(t), 16, 0];
    };
    const run: Run = { el: s, tile: s.firstElementChild as HTMLElement, pos, from: t0, landAt: t0 + travel + 1.2, bad: opts.bad, chips: [] };
    if (opts.refused) run.refusedAt = t0 + travel + 0.15;
    runs.push(run);
    return run;
  };
  const chip = (run: Run, markup: string, cls: string, at: number, row: number, until?: number): void => {
    const tag = tag3(markup, `pill ${cls}`);
    root.append(tag.el);
    run.chips.push({ tag, at, row, until });
  };

  // Today: her act, then anyone's act in her name. Both get in.
  const r1 = mkRun([P[0] + 70, 150, 0], y1.start + 1.0, 2.2, 0);
  chip(r1, "from: p", "c-muted", y1.start + 1.0, 0, y2.start);
  const ROGUE: V3 = [-330, 470, -330];
  const r2 = mkRun([ROGUE[0] + 60, ROGUE[1], ROGUE[2]], y2.start + 2.6, 2.0, 1, { bad: true });
  chip(r2, "from: p", "c-red", y2.start + 2.6, 0, y3.start);
  // With keys: her signed act gets in, by either path.
  const r3 = mkRun([-130, 120, -20], y3.start + 0.8, 1.9, 2);
  chip(r3, `${KEY} signed`, "c-teal", y3.start + 0.8, 0, y4.start + 0.4);
  const r4 = mkRun([-130, 120, -20], y4.start + 2.3, 1.7, 3);
  chip(r4, `${KEY} signed`, "c-teal", y4.start + 2.3, 0, y5.start);
  const r5 = mkRun([-130, 60, 30], y4.start + 5.2, 1.6, 4);
  chip(r5, `${KEY} signed`, "c-teal", y4.start + 5.2, 0, y5.start);
  // An edit of the base tries to act as her.
  const BASE: V3 = [-120, 520, -330];
  const r6 = mkRun([BASE[0] + 60, BASE[1], BASE[2]], y5.start + 1.0, 1.9, 5, { refused: true, bad: true });
  chip(r6, "from: p", "c-red", y5.start + 1.0, 0, y5.start + 3.0);
  chip(r6, "no key speaks for p", "c-red", y5.start + 3.0, 0);

  const keyed = y3.start + 0.3;

  const bar = hud.optionBar(
    [
      { k: "A", label: "A key on every act" },
      { k: "B", label: "The door's word, as today" },
    ],
    y2.start + 0.4,
    to - 0.7,
  );
  bar.light(1, y2.start + 0.6, y2.end + 0.2);
  bar.light(0, y3.start, to);
  bar.lean(0, y3.start + 0.6);
  hud.tag(`<b>no theorem</b> · every model assumes the sender is who the act says`, y2.start + 0.4, to - 0.7, 0);
  hud.callout({
    title: "Your question of 19 November",
    sub: "“why does anyone need a key when<br>Google already says who they are”",
    tone: "ink",
    x: 1090,
    y: 250,
    side: "l",
    anchor: [-470 + 165, 330, -190],
    from: y1.start + 3.6,
    to: y2.start - 0.1,
  });
  hud.callout({
    title: "It gets in",
    sub: "nothing at the gate asks<br>who really sent it",
    tone: "red",
    x: 1330,
    y: 420,
    side: "l",
    anchor: [SLOT(1), 30, 0],
    from: y2.start + 5.4,
    to: y3.start - 0.1,
  });

  f.sound("pass", y1.start + 3.3, { gain: -9 });
  f.sound("fail", y2.start + 4.8, { gain: -6 });
  f.sound("pop", keyed, { gain: -7, pitch: 3 });
  f.sound("pass", y3.start + 2.9, { gain: -7, pitch: 2 });
  f.sound("pass", y4.start + 4.2, { gain: -8, pitch: 4 });
  f.sound("pass", y4.start + 7.0, { gain: -8, pitch: 5 });
  f.sound("fail", y5.start + 3.0, { gain: -5 });

  const cam = shots([
    [from, pose(-420, 210, 0, -18, 14, 2300)],
    [y1.end, pose(-300, 210, 0, -10, 15, 2200)],
    [y2.start + 3.4, pose(120, 240, -60, -4, 16, 1900)],
    [y2.end + 0.2, pose(300, 200, 0, 2, 17, 1650)],
    [y3.start + 2.0, pose(60, 220, 0, -8, 15, 1850)],
    [y3.end, pose(-60, 230, 0, -12, 15, 1900)],
    [y4.start + 2.0, pose(-420, 230, -40, -16, 14, 1650)],
    [y4.start + 5.6, pose(-380, 170, 90, -6, 20, 1650)],
    [y4.end + 0.2, pose(-100, 200, 40, -4, 18, 2100)],
    [y5.start + 2.4, pose(200, 260, -80, 6, 14, 1800)],
    [to, pose(240, 240, -60, 10, 15, 1760)],
  ]);

  const always = [...track.faces, ...gate.faces, ...sign.faces];

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);
    const inP = ramp(t, from + 0.15, 0.9, E.out5);
    setFaces(always, inP);
    person.style.transform = stage.billboard([P[0], P[1] + 4 * Math.sin(t * 1.2), P[2]]);
    (person.firstElementChild as HTMLElement).style.opacity = inP.toFixed(3);
    personTag.at(stage, [P[0], 62, 40], 1, inP);

    const inSign = ramp(t, y1.start + 2.6, 0.8, E.out5);
    setFaces(signin.faces, inSign);
    pIn.draw(inSign, 0.6);
    const devP = ramp(t, y4.start + 3.6, 0.8, E.out5);
    setFaces(device.faces, devP);
    device.node.style.display = devP > 0.001 ? "" : "none";
    pDev.draw(devP, 0.6);
    const lendP = ramp(t, y4.start + 1.4, 0.7);
    lendWire.draw(lendP, 0.85);
    lentTag.at(stage, [-200, 270, -110], 1, lendP);
    const holdP = ramp(t, y4.start + 4.4, 0.7);
    holdWire.draw(holdP, 0.85);
    heldTag.at(stage, [-170, 140, 150], 1, holdP);
    signin.node.style.setProperty("--glow", win(t, y4.start + 0.4, y4.start + 3.4, 0.4, 0.5).toFixed(3));
    device.node.style.setProperty("--glow", win(t, y4.start + 3.6, y4.end, 0.4, 0.5).toFixed(3));

    const rogueP = win(t, y2.start + 1.6, y3.start + 0.4, 0.6, 0.6);
    rogue.node.style.display = rogueP > 0.001 ? "" : "none";
    rogue.node.style.transform = stage.at([ROGUE[0], ROGUE[1] + 6 * Math.sin(t * 1.4), ROGUE[2]], `rotateY(${(t * 20).toFixed(1)}deg)`);
    setFaces(rogue.faces, rogueP);
    rogueTag.at(stage, [ROGUE[0], ROGUE[1] + 96, ROGUE[2]], 1, rogueP);
    const baseP = ramp(t, y5.start + 0.2, 0.7, E.out5);
    magic.node.style.display = baseP > 0.001 ? "" : "none";
    magic.node.style.transform = stage.at([BASE[0], BASE[1] + 6 * Math.sin(t * 1.3), BASE[2]], `rotateY(${(t * 16).toFixed(1)}deg)`);
    magic.node.style.setProperty("--g", (0.85 * baseP).toFixed(3));
    setFaces(magic.faces, baseP);
    magicTag.at(stage, [BASE[0], BASE[1] + 96, BASE[2]], 1, baseP);

    const isKeyed = t >= keyed;
    const text = isKeyed ? "the gate · checks a signature" : "the gate · checks no sender";
    if (signText.textContent !== text) signText.textContent = text;
    sign.node.style.setProperty("--glow", (isKeyed ? 0.5 * ramp(t, keyed, 0.6) : 0).toFixed(3));
    grant.at(stage, [-520, 520, -60], 1, ramp(t, y3.start + (y3.end - y3.start) * 0.55, 0.6, E.out));

    for (const run of runs) {
      const live = t >= run.from;
      const pos = run.pos(t);
      const landed = ramp(t, run.landAt - 0.05, 0.3);
      const flying = t < run.from + (run.landAt - run.from - 1.2);
      run.el.style.transform = flying ? stage.billboard(pos) : stage.flat(pos, 1 - 0.3 * landed);
      run.tile.style.opacity = live ? ramp(t, run.from, 0.3).toFixed(3) : "0";
      const refused = run.refusedAt !== undefined && t >= run.refusedAt;
      run.tile.className = `tile3${refused ? " hollow" : run.bad ? " bad" : landed > 0.5 ? " kept" : ""}`;
      run.chips.forEach((c) => {
        const p = win(t, c.at, c.until ?? Infinity, 0.3, 0.3) * (live ? 1 : 0);
        c.tag.at(stage, [pos[0], pos[1] + 92 + c.row * 54, pos[2]], 1.1, p);
      });
    }
    void clamp01;
  };

  return { root, update, hide: () => undefined };
};
