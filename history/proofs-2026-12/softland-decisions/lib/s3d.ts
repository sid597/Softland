// A small 3D stage made of CSS transforms: a perspective, an orbit camera, and
// boxes and faces placed in world units. The same maths that places the rig
// also projects a world point to the screen, so flat labels can point at 3D things.
//
// World axes: x to the right, y UP, z toward the viewer.

import { spline } from "./kf";

export type V3 = readonly [number, number, number];
export type Cam = { tx: number; ty: number; tz: number; yaw: number; pitch: number; dist: number };

const RAD = Math.PI / 180;
const fx = (v: number): string => (Math.abs(v) < 1e-4 ? "0" : v.toFixed(3));

export const el = (cls: string, markup = ""): HTMLElement => {
  const node = document.createElement("div");
  node.className = cls;
  if (markup) node.innerHTML = markup;
  return node;
};

export class Stage3D {
  readonly el: HTMLElement;
  readonly rig: HTMLElement;
  cam: Cam = { tx: 0, ty: 0, tz: 0, yaw: 0, pitch: 0, dist: 2000 };
  private readonly blurNode: SVGElement;

  constructor(
    readonly w: number,
    readonly h: number,
    readonly persp = 1700,
  ) {
    this.el = el("s3-stage");
    this.el.style.cssText = `width:${w}px;height:${h}px;perspective:${persp}px;perspective-origin:${w / 2}px ${h / 2}px`;
    this.rig = el("s3-rig");
    this.rig.style.left = `${w / 2}px`;
    this.rig.style.top = `${h / 2}px`;
    this.el.append(this.rig);
    document.body.insertAdjacentHTML(
      "beforeend",
      `<svg width="0" height="0" style="position:absolute" aria-hidden="true"><filter id="s3-blur" x="0" y="0" width="100%" height="100%" color-interpolation-filters="sRGB"><feGaussianBlur id="s3-blur-g" stdDeviation="0 0"/></filter></svg>`,
    );
    this.blurNode = document.getElementById("s3-blur-g") as unknown as SVGElement;
  }

  setCam(c: Cam): void {
    this.cam = c;
    this.rig.style.transform =
      `translate3d(0px,0px,${fx(-(c.dist - this.persp))}px) rotateX(${fx(-c.pitch)}deg) rotateY(${fx(-c.yaw)}deg) ` +
      `translate3d(${fx(-c.tx)}px,${fx(c.ty)}px,${fx(-c.tz)}px)`;
  }

  // Where a world point lands on screen, how big a unit is there, and how far it is.
  project(p: V3): { x: number; y: number; s: number; depth: number } {
    return this.projectWith(this.cam, p);
  }

  projectWith(c: Cam, p: V3): { x: number; y: number; s: number; depth: number } {
    const a = -c.yaw * RAD;
    const b = -c.pitch * RAD;
    const cy = Math.cos(a);
    const sy = Math.sin(a);
    const cp = Math.cos(b);
    const sp = Math.sin(b);
    const qx = p[0] - c.tx;
    const qy = -(p[1] - c.ty);
    const qz = p[2] - c.tz;
    const x1 = qx * cy + qz * sy;
    const z1 = -qx * sy + qz * cy;
    const y2 = qy * cp - z1 * sp;
    const z2 = qy * sp + z1 * cp;
    const depth = c.dist - z2;
    const s = this.persp / Math.max(1, depth);
    return { x: this.w / 2 + x1 * s, y: this.h / 2 + y2 * s, s, depth };
  }

  // Blur along the camera's own motion, as a shutter open for half a frame
  // would smear it. Only speed beyond what 60 fps carries smoothly blurs, so a
  // slow orbit stays sharp and the flight between the two sites reads as motion.
  blurAlong(path: (t: number) => Cam, t: number, fps = 60): void {
    const frame = 1 / fps;
    const h = frame / 2;
    const here = path(t);
    const target: V3 = [here.tx, here.ty, here.tz];
    const before = this.projectWith(path(Math.max(0, t - h)), target);
    const after = this.projectWith(path(t + h), target);
    const vx = Math.abs(after.x - before.x) / (2 * h);
    const vy = Math.abs(after.y - before.y) / (2 * h);
    const vz = (Math.abs(Math.log(after.s / before.s)) / (2 * h)) * (this.w * 0.15);
    const spread = (speed: number): number => {
      const free = this.w * 0.3;
      const over = Math.max(0, speed - free);
      return ((over * over) / (over + free * 0.25 || 1)) * 0.5 * frame * 0.29;
    };
    const sx = spread(vx + vz);
    const sy = spread(vy + vz);
    if (sx < 0.02 && sy < 0.02) {
      this.el.style.filter = "";
      return;
    }
    this.blurNode.setAttribute("stdDeviation", `${sx.toFixed(3)} ${sy.toFixed(3)}`);
    this.el.style.filter = "url(#s3-blur)";
  }

  // Transform strings.
  at(p: V3, extra = ""): string {
    return `translate3d(${fx(p[0])}px,${fx(-p[1])}px,${fx(p[2])}px) ${extra}`;
  }

  // Faces the camera whatever the orbit.
  billboard(p: V3, scale = 1): string {
    return this.at(p, `rotateY(${fx(this.cam.yaw)}deg) rotateX(${fx(this.cam.pitch)}deg) scale(${fx(scale)})`);
  }

  // Stays vertical, turns to the camera.
  upright(p: V3): string {
    return this.at(p, `rotateY(${fx(this.cam.yaw)}deg)`);
  }

  // Lies flat, face up.
  flat(p: V3, scale = 1): string {
    return this.at(p, `rotateX(90deg) scale(${fx(scale)})`);
  }
}

export const node = (cls = ""): HTMLElement => el(`s3-node ${cls}`.trim());

// One flat face, centred on its node's origin before `transform`.
export const face = (w: number, h: number, transform: string, cls: string, markup = ""): HTMLElement => {
  const f = el(`s3-face ${cls}`, markup);
  f.style.cssText = `width:${w}px;height:${h}px;left:${-w / 2}px;top:${-h / 2}px;transform:${transform}`;
  return f;
};

export type Box = {
  node: HTMLElement;
  top: HTMLElement;
  front: HTMLElement;
  back: HTMLElement;
  left: HTMLElement;
  right: HTMLElement;
  faces: HTMLElement[];
};

// A box w (x) by h (y) by d (z), centred on its node's origin.
export const box = (w: number, h: number, d: number, cls: string): Box => {
  const n = node(cls);
  const top = face(w, d, `translateY(${-h / 2}px) rotateX(90deg)`, `${cls}-top`);
  const front = face(w, h, `translateZ(${d / 2}px)`, `${cls}-side ${cls}-front`);
  const back = face(w, h, `translateZ(${-d / 2}px) rotateY(180deg)`, `${cls}-side ${cls}-back`);
  const right = face(d, h, `translateX(${w / 2}px) rotateY(90deg)`, `${cls}-side ${cls}-right`);
  const left = face(d, h, `translateX(${-w / 2}px) rotateY(-90deg)`, `${cls}-side ${cls}-left`);
  const faces = [top, front, back, right, left];
  n.append(...faces);
  return { node: n, top, front, back, left, right, faces };
};

export type CamKey = { t: number } & Cam;

// The camera as a curve through poses. It never stops at a key unless the next
// key repeats it. `drift` keeps it breathing so a held shot is never a still.
export const camPath = (keys: readonly CamKey[], drift: (t: number) => number = () => 1): ((t: number) => Cam) => {
  const curve = (pick: (k: CamKey) => number): ((t: number) => number) => spline(keys.map((k) => [k.t, pick(k)]));
  const tx = curve((k) => k.tx);
  const ty = curve((k) => k.ty);
  const tz = curve((k) => k.tz);
  const yaw = curve((k) => k.yaw);
  const pitch = curve((k) => k.pitch);
  const dist = curve((k) => Math.log(k.dist));
  return (t: number): Cam => {
    const d = drift(t);
    return {
      tx: tx(t),
      ty: ty(t),
      tz: tz(t),
      yaw: yaw(t) + d * 0.9 * Math.sin(t * 0.41 + 0.6),
      pitch: pitch(t) + d * 0.4 * Math.sin(t * 0.31 + 1.9),
      dist: Math.exp(dist(t)) * (1 + d * 0.012 * Math.sin(t * 0.23 + 2.4)),
    };
  };
};
