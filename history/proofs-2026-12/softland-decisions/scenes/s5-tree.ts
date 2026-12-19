// Decisions 4 and 5 · One tree of standing (Ground.lean). Four: what its nodes
// are. Parties end too much or too little; grants end exactly what stood on
// them (fall). Five: where it starts. Not one base the code knows, but binding
// as lending, so no base is special and two deployments can merge.

import { E, clamp01, ramp, win } from "../lib/kf";
import { pose, setFaces, shots, sprite, tag3, wire, type Ctx, type Part, type Wire } from "../lib/kit";
import { box, node, type V3 } from "../lib/s3d";

type N = { id: string; p: V3; parent?: string; cls: string; label: string; el: HTMLElement; wire?: Wire };

export const buildTree = ({ f, stage, hud, L, from, to, index }: Ctx): Part => {
  const root = node();
  stage.rig.append(root);
  const a1 = L("a1");
  const a2 = L("a2");
  const a3 = L("a3");
  const a4 = L("a4");
  const a5 = L("a5");
  const a6 = L("a6");

  hud.addChapter(from, index, "Decisions 4 and 5 of 7", "One tree of standing", "What its nodes are, and where it starts");

  const mk = (id: string, x: number, y: number, cls: string, label: string, parent?: string): N => {
    const el = sprite(`nd ${cls}`, `<i><b>${label}</b></i>`);
    root.append(el);
    return { id, p: [x, y, Math.round((330 - y) * 0.55)], parent, cls, label, el };
  };
  // Left: the tree of standings.
  const LX = -560;
  const tree: N[] = [
    mk("own", LX, 560, "nd-owner", "owner"),
    mk("g1", LX - 230, 400, "nd-grant", "grant", "own"),
    mk("g2", LX + 230, 400, "nd-grant", "grant", "own"),
    mk("g3", LX - 350, 240, "nd-grant nd-p", "p", "g1"),
    mk("g4", LX - 110, 240, "nd-grant", "grant", "g1"),
    mk("g5", LX + 230, 240, "nd-grant nd-p", "p", "g2"),
    mk("ag", LX - 110, 90, "nd-agent", "agent", "g4"),
  ];
  const byId = (list: N[], id: string): N => list.find((n) => n.id === id) as N;
  const link = (list: N[]): void => {
    for (const n of list) {
      if (!n.parent) continue;
      const par = byId(list, n.parent);
      n.wire = wire([par.p[0], par.p[1] - 44, par.p[2]], [n.p[0], n.p[1] + 44, n.p[2]], "", 3);
      root.append(n.wire.node);
    }
  };
  link(tree);
  const personTag = tag3(`one person, two roles`, "pill c-violet");
  const endTag = tag3(`ended`, "pill c-red");
  const stillTag = tag3(`still in`, "pill c-red");
  root.append(personTag.el, endTag.el, stillTag.el);

  // Right: where the tree starts.
  const RX = 470;
  const magic = box(96, 96, 96, "sys");
  magic.front.innerHTML = `<span>:base</span>`;
  const magicTag = tag3(`one base, known to the code<small>owned by <code>:system</code></small>`, "c-violet");
  root.append(magic.node, magicTag.el);
  const chainA: N[] = [
    mk("b", RX, 560, "nd-owner", "base"),
    mk("o", RX, 410, "nd-grant", "org", "b"),
    mk("t", RX, 260, "nd-grant", "team", "o"),
    mk("u", RX, 110, "nd-agent", "person", "t"),
  ];
  const chainB: N[] = [
    mk("b", RX + 400, 560, "nd-owner", "base"),
    mk("o", RX + 400, 410, "nd-grant", "org", "b"),
    mk("t", RX + 400, 260, "nd-grant", "team", "o"),
    mk("u", RX + 400, 110, "nd-agent", "person", "t"),
  ];
  link(chainA);
  link(chainB);
  const lends = [485, 335, 185].map((y) => {
    const tg = tag3(`lends`, "mono sm c-teal");
    root.append(tg.el);
    return { tg, y };
  });
  const merge = wire([RX + 62, 560, -126], [RX + 338, 560, -126], "w-ink", 5);
  const mergeTag = tag3(`merge`, "pill");
  root.append(merge.node, mergeTag.el);

  // Times.
  const tooMuch = a2.start + (a2.end - a2.start) * 0.5;
  const tooLittle = a2.start + (a2.end - a2.start) * 0.78;
  const fallAt = a3.start + 1.6;
  const chainAt = [a5.start + 1.2, a5.start + 2.4, a5.start + 3.5, a5.start + 4.6];

  // Flat layer.
  const bar4 = hud.optionBar(
    [
      { k: "A", label: "Nodes are parties" },
      { k: "B", label: "Nodes are grants" },
    ],
    a2.start - 0.2,
    a4.start - 0.3,
  );
  bar4.light(0, a2.start + 1.6, a2.end + 0.2);
  bar4.light(1, a3.start, a4.start);
  bar4.lean(1, a3.start + 3.2);
  const bar5 = hud.optionBar(
    [
      { k: "A", label: "One base in the code" },
      { k: "B", label: "Binding is lending" },
    ],
    a4.start + 0.2,
    to - 0.7,
  );
  bar5.light(0, a4.start + 0.4, a4.end + 0.2);
  bar5.light(1, a5.start, to);
  bar5.lean(1, a5.start + 0.5);
  hud.tag(`<b>Ground.lean</b> · rooted`, a1.start + 2.4, a3.start, 0);
  hud.tag(`<b>Ground.lean</b> · fall`, a3.start + 0.6, a4.start - 0.3, 0);
  hud.tag(`<b>Ground.lean</b> · narrow`, a5.start + 1.0, to - 0.7, 0);
  hud.callout({
    title: "Exactly what stood on it",
    sub: "her other grant still stands",
    tone: "teal",
    x: 300,
    y: 560,
    side: "r",
    anchor: [LX + 230 - 60, 240, 50],
    from: fallAt + 0.8,
    to: a4.start - 0.3,
  });

  f.sound("fail", tooMuch, { gain: -8 });
  f.sound("fail", tooLittle, { gain: -8, pitch: 3 });
  f.sound("pass", fallAt, { gain: -6 });
  chainAt.forEach((at, i) => f.sound("pop", at, { gain: -8, pitch: i * 2 }));
  f.sound("pass", a6.start + 1.6, { gain: -6, pitch: 5 });

  const cam = shots([
    [from, pose(LX, 330, 0, -26, 9, 1900)],
    [a1.end, pose(LX, 330, 0, -16, 10, 1840)],
    [a2.start + 2.0, pose(LX - 40, 300, 0, -8, 10, 1560)],
    [a2.end, pose(LX - 40, 300, 0, 2, 10, 1540)],
    [a3.start + 1.6, pose(LX - 60, 290, 0, 12, 11, 1620)],
    [a3.end + 0.2, pose(LX - 60, 290, 0, 20, 11, 1600)],
    [a4.start + 1.4, pose(RX + 60, 400, 0, -18, 9, 1500)],
    [a4.end + 0.1, pose(RX + 60, 400, 0, -10, 9, 1480)],
    [a5.start + 2.0, pose(RX + 80, 330, 0, -4, 9, 1750)],
    [a5.end, pose(RX + 110, 330, 0, 8, 9, 1720)],
    [a6.start + 1.2, pose(RX + 200, 330, 0, 16, 9, 1850)],
    [to, pose(RX + 200, 330, 0, 10, 9, 1820)],
  ]);

  const show = (n: N, p: number, dy = 0, scale = 1): void => {
    n.el.style.transform = stage.billboard([n.p[0], n.p[1] + dy, n.p[2]], scale);
    (n.el.firstElementChild as HTMLElement).style.opacity = clamp01(p).toFixed(3);
  };

  const update = (t: number): void => {
    stage.setCam(cam(t));
    stage.blurAlong(cam, t);
    const leftOn = 1 - ramp(t, a4.start + 0.2, 0.9);

    // The tree grows from the owner down.
    const partyBoth = win(t, tooMuch, tooLittle - 0.25, 0.25, 0.3);
    const partyOne = win(t, tooLittle, a2.end + 0.5, 0.25, 0.4);
    const fell = ramp(t, fallAt, 0.9, E.in);
    const ended = ramp(t, fallAt - 0.5, 0.4);
    tree.forEach((n, i) => {
      const grow = ramp(t, a1.start + 0.6 + i * 0.34, 0.5, E.back);
      const falls = n.id === "g3" || n.id === "g4" || n.id === "ag";
      let p = grow * leftOn;
      let dy = 0;
      const dim =
        n.id === "g3" ? Math.max(partyBoth, partyOne) : n.id === "g5" ? partyBoth : 0;
      p *= 1 - 0.8 * dim;
      if (falls) {
        p *= 1 - fell;
        dy = -150 * fell;
      }
      if (n.id === "g1") p *= 1 - 0.75 * ended;
      show(n, p, dy, 0.6 + 0.4 * clamp01(grow));
      n.el.classList.toggle("nd-bad", (n.id === "g5" && partyOne > 0.4) || (n.id === "g1" && ended > 0.5));
      n.el.classList.toggle("nd-lit", (n.id === "g3" || n.id === "g5") && t > a2.start + 1.2 && t < a3.start);
      if (n.wire) n.wire.draw(grow, 0.7 * leftOn * (falls ? 1 - fell : 1) * (1 - 0.8 * dim) * (n.id === "g1" ? 1 - 0.75 * ended : 1));
    });
    personTag.at(stage, [LX - 60, 160, 0], 1, win(t, a2.start + 1.4, tooLittle + 0.1, 0.4, 0.3) * leftOn);
    endTag.at(stage, [LX - 230, 480, 0], 1, ended * leftOn);
    stillTag.at(stage, [LX + 230, 160, 0], 1, partyOne * leftOn);

    // The magic base, then the chain that replaces it.
    const magicP = win(t, a4.start + 0.3, a5.start + 0.8, 0.7, 0.6);
    magic.node.style.display = magicP > 0.001 ? "" : "none";
    magic.node.style.transform = stage.at([RX, 420 + 6 * Math.sin(t * 1.3), 0], `rotateY(${(t * 16).toFixed(1)}deg) scale(${(0.6 + 0.4 * magicP).toFixed(3)})`);
    magic.node.style.setProperty("--g", (0.9 * magicP).toFixed(3));
    setFaces(magic.faces, magicP);
    magicTag.at(stage, [RX, 560, 0], 1, magicP);
    chainA.forEach((n, i) => {
      const grow = ramp(t, chainAt[i], 0.5, E.back);
      show(n, grow, 0, 0.6 + 0.4 * clamp01(grow));
      if (n.wire) n.wire.draw(grow, 0.75);
    });
    lends.forEach(({ tg, y }, i) => tg.at(stage, [RX + 74, y, 0], 1, ramp(t, chainAt[i + 1] - 0.1, 0.4)));
    chainB.forEach((n, i) => {
      const grow = ramp(t, a6.start + 0.2 + i * 0.16, 0.5, E.back);
      show(n, grow, 0, 0.6 + 0.4 * clamp01(grow));
      if (n.wire) n.wire.draw(grow, 0.75);
    });
    const mergeP = ramp(t, a6.start + 1.6, 0.7, E.out);
    merge.draw(mergeP, 0.95);
    mergeTag.at(stage, [RX + 200, 612, -126], 1, mergeP);
  };

  return { root, update, hide: () => undefined };
};
