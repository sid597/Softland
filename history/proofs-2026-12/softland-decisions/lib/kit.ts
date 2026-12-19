// Parts the decision scenes share: cards and slabs with content, wires between
// two points, labels that face the camera, dots that run along a path, and the
// bookkeeping every part needs (its window in the film, its root, its camera).

import type { Film } from "/mnt/data/projects/dg-demo-videos/motion/engine/runtime";
import type { Hud } from "./hud";
import { clamp01 } from "./kf";
import { box, camPath, el, node, type Box, type Cam, type CamKey, type Stage3D, type V3 } from "./s3d";

export type LineTime = { start: number; end: number; text: string };

export type Ctx = {
  f: Film;
  stage: Stage3D;
  hud: Hud;
  L: (id: string) => LineTime;
  // The part's window in the film and its place on the rail.
  from: number;
  to: number;
  index: number;
  END: number;
};

export type Part = {
  root: HTMLElement;
  update: (t: number) => void;
  // Called while the part is off screen: anything it put in the flat layer goes dark.
  hide: () => void;
};

const RAD = Math.PI / 180;
const fx = (v: number): string => (Math.abs(v) < 1e-4 ? "0" : v.toFixed(3));

// An upright panel facing +z, with content on its front.
export const card = (w: number, h: number, markup: string, cls = "", depth = 12): Box => {
  const b = box(w, h, depth, "card");
  if (cls) b.node.classList.add(...cls.split(" "));
  b.front.innerHTML = markup;
  return b;
};

// A slab lying flat, with content on its top.
export const slab = (w: number, d: number, markup: string, cls = "", h = 10): Box => {
  const b = box(w, h, d, "slab");
  if (cls) b.node.classList.add(...cls.split(" "));
  b.top.innerHTML = markup;
  return b;
};

export const place = (stage: Stage3D, b: Box | HTMLElement, p: V3, extra = ""): void => {
  const target = b instanceof HTMLElement ? b : b.node;
  target.style.transform = stage.at(p, extra);
};

export type Wire = { node: HTMLElement; draw: (p: number, opacity?: number) => void; a: V3; b: V3 };

// A straight wire from a to b: two crossed ribbons, so it shows from any side.
export const wire = (a: V3, b: V3, cls = "", thick = 3): Wire => {
  const dx = b[0] - a[0];
  const dy = b[1] - a[1];
  const dz = b[2] - a[2];
  const flat = Math.hypot(dx, dz);
  const length = Math.hypot(flat, dy);
  const yaw = Math.atan2(-dz, dx) / RAD;
  const tilt = Math.atan2(-dy, flat) / RAD;
  const n = node();
  n.style.transform = `translate3d(${fx(a[0])}px,${fx(-a[1])}px,${fx(a[2])}px) rotateY(${fx(yaw)}deg) rotateZ(${fx(tilt)}deg)`;
  const ribbons = [0, 90].map((turn) => {
    const r = el(`wire ${cls}`.trim());
    r.style.cssText = `position:absolute;left:0;top:${-thick / 2}px;width:${length.toFixed(2)}px;height:${thick}px;transform-origin:0 50%;backface-visibility:visible`;
    r.dataset.turn = String(turn);
    n.append(r);
    return r;
  });
  const draw = (p: number, opacity = 1): void => {
    for (const r of ribbons) {
      r.style.transform = `rotateX(${r.dataset.turn}deg) scaleX(${fx(clamp01(p))})`;
      r.style.opacity = (opacity * (p > 0.001 ? 1 : 0)).toFixed(3);
    }
  };
  draw(1);
  return { node: n, draw, a, b };
};

export type Tag3 = { el: HTMLElement; at: (stage: Stage3D, p: V3, scale?: number, opacity?: number) => void };

// A label that lives in the world and always faces the camera.
export const tag3 = (markup: string, cls = ""): Tag3 => {
  const outer = el("tag3");
  const inner = el(`tag3-in ${cls}`.trim(), markup);
  outer.append(inner);
  return {
    el: outer,
    at: (stage, p, scale = 1, opacity = 1) => {
      outer.style.transform = stage.billboard(p, scale);
      inner.style.opacity = opacity.toFixed(3);
    },
  };
};

// A point along a polyline, u in 0..1 by length.
export const along = (points: readonly V3[], u: number): V3 => {
  const lengths: number[] = [];
  let total = 0;
  for (let i = 1; i < points.length; i += 1) {
    const d = Math.hypot(
      points[i][0] - points[i - 1][0],
      points[i][1] - points[i - 1][1],
      points[i][2] - points[i - 1][2],
    );
    lengths.push(d);
    total += d;
  }
  let want = clamp01(u) * total;
  for (let i = 0; i < lengths.length; i += 1) {
    if (want <= lengths[i] || i === lengths.length - 1) {
      const p = lengths[i] ? want / lengths[i] : 0;
      const a = points[i];
      const b = points[i + 1];
      return [a[0] + (b[0] - a[0]) * p, a[1] + (b[1] - a[1]) * p, a[2] + (b[2] - a[2]) * p];
    }
    want -= lengths[i];
  }
  return points[points.length - 1];
};

// Small things that face the camera (dots, tiles in flight).
export const sprite = (cls: string, markup = ""): HTMLElement => el(`sprite ${cls}`, markup);

export const pose = (tx: number, ty: number, tz: number, yaw: number, pitch: number, dist: number): Cam => ({
  tx,
  ty,
  tz,
  yaw,
  pitch,
  dist,
});

// A camera path from [time, pose] pairs.
export const shots = (keys: Array<[number, Cam]>, drift?: (t: number) => number): ((t: number) => Cam) =>
  camPath(
    keys.map(([t, c]): CamKey => ({ t, ...c })),
    drift,
  );

export const setFaces = (faces: HTMLElement[], opacity: number, blur = 0): void => {
  for (const fc of faces) {
    fc.style.opacity = opacity.toFixed(3);
    fc.style.filter = blur > 0.05 ? `blur(${blur.toFixed(2)}px)` : "";
  }
};

export type Arch = { node: HTMLElement; faces: HTMLElement[]; membrane: HTMLElement };

// A gate an act passes through: two posts, a beam and a thin membrane, standing
// across a lane that runs along x.
export const arch = (tone = "", span = 168, height = 176): Arch => {
  const n = node(tone ? `lane-${tone}` : "");
  const posts = [-span / 2, span / 2].map((dz) => {
    const p = box(22, height, 22, "gatepost");
    p.node.style.transform = `translate3d(0px,${-height / 2 - 10}px,${dz}px)`;
    return p;
  });
  const beam = box(22, 22, span + 22, "gatepost");
  beam.node.style.transform = `translate3d(0px,${-height - 21}px,0px)`;
  const membraneNode = node();
  membraneNode.style.transform = `translate3d(0px,${-height / 2 - 10}px,0px)`;
  const membrane = el("s3-face membrane");
  membrane.style.cssText = `width:${span - 22}px;height:${height}px;left:${-(span - 22) / 2}px;top:${-height / 2}px;transform:rotateY(90deg);backface-visibility:visible`;
  membraneNode.append(membrane);
  n.append(...posts.map((p) => p.node), beam.node, membraneNode);
  return { node: n, faces: [...posts.flatMap((p) => p.faces), ...beam.faces], membrane };
};

// A value that moves through [time, value] keys, easing in and out of each.
export const steps = (keys: ReadonlyArray<readonly [number, number]>): ((t: number) => number) => (t: number) => {
  if (t <= keys[0][0]) return keys[0][1];
  for (let i = 1; i < keys.length; i += 1) {
    if (t <= keys[i][0]) {
      const u = clamp01((t - keys[i - 1][0]) / Math.max(1e-6, keys[i][0] - keys[i - 1][0]));
      const e = u * u * (3 - 2 * u);
      return keys[i - 1][1] + (keys[i][1] - keys[i - 1][1]) * e;
    }
  }
  return keys[keys.length - 1][1];
};
