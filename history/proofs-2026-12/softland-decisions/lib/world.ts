// What every part stands on: a ground grid and a field of dust. Both follow the
// camera's target, so the ground never ends and the dust is always around.

import { rng } from "./kf";
import { el, face, node, type Stage3D, type V3 } from "./s3d";

const SPAN_X = 7200;
const SPAN_Z = 3600;
const wrap = (v: number, centre: number, span: number): number =>
  centre + ((((v - centre + span / 2) % span) + span) % span) - span / 2;

export const buildWorld = (stage: Stage3D): ((t: number) => void) => {
  const ground = node();
  ground.append(face(7600, 4400, "rotateX(90deg)", "ground-face"));
  stage.rig.append(ground);

  const rnd = rng(20261213);
  const dust: Array<{ el: HTMLElement; p: V3; a: number; ph: number }> = [];
  for (let i = 0; i < 120; i += 1) {
    const d = el("dust");
    const p: V3 = [-3600 + rnd() * SPAN_X, 40 + rnd() * 1200, -1700 + rnd() * SPAN_Z];
    d.style.width = d.style.height = `${(3 + rnd() * 4).toFixed(1)}px`;
    dust.push({ el: d, p, a: 0.12 + rnd() * 0.3, ph: rnd() * 6.28 });
    stage.rig.append(d);
  }

  return (t: number): void => {
    const c = stage.cam;
    ground.style.transform = stage.at([Math.round(c.tx / 100) * 100, 0, Math.round(c.tz / 100) * 100]);
    for (const d of dust) {
      d.el.style.transform = stage.billboard([
        wrap(d.p[0], c.tx, SPAN_X),
        d.p[1] + 14 * Math.sin(t * 0.3 + d.ph),
        wrap(d.p[2], c.tz, SPAN_Z),
      ]);
      d.el.style.opacity = d.a.toFixed(3);
    }
  };
};
