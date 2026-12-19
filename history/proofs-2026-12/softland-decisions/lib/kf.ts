// Time helpers. Everything on screen is a pure function of the film's time, so
// a frame can be rendered alone and in any order.

export type Ease = (p: number) => number;

export const clamp01 = (v: number): number => Math.min(1, Math.max(0, v));
export const lerp = (a: number, b: number, p: number): number => a + (b - a) * p;

export const E = {
  lin: (p: number): number => p,
  io: (p: number): number => p * p * p * (p * (p * 6 - 15) + 10),
  io2: (p: number): number => (p < 0.5 ? 2 * p * p : 1 - Math.pow(-2 * p + 2, 2) / 2),
  out: (p: number): number => 1 - Math.pow(1 - p, 3),
  out5: (p: number): number => 1 - Math.pow(1 - p, 5),
  in: (p: number): number => p * p * p,
  back: (p: number): number => {
    const c1 = 1.70158;
    const c3 = c1 + 1;
    return 1 + c3 * Math.pow(p - 1, 3) + c1 * Math.pow(p - 1, 2);
  },
};

// 0 before t0, 1 after t0 + dur.
export const ramp = (t: number, t0: number, dur: number, ease: Ease = E.io): number =>
  ease(clamp01((t - t0) / Math.max(1e-6, dur)));

// Rises at t0, falls at t1 (Infinity: never falls).
export const win = (t: number, t0: number, t1 = Infinity, dIn = 0.5, dOut = 0.4): number =>
  Math.min(ramp(t, t0, dIn, E.out), 1 - ramp(t, t1, dOut, E.in));

// A short bump that peaks at t0 + rise and is gone by t0 + rise + fall.
export const bump = (t: number, t0: number, rise = 0.12, fall = 0.6): number =>
  t < t0 ? 0 : t < t0 + rise ? E.out((t - t0) / rise) : 1 - ramp(t, t0 + rise, fall, E.out);

export const rng = (seed: number): (() => number) => {
  let s = seed >>> 0;
  return () => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
    return s / 4294967296;
  };
};

// A curve through keys that never overshoots one (Fritsch-Carlson), at rest at
// both ends. Two keys with the same value in a row are a hold.
export const spline = (keys: ReadonlyArray<readonly [t: number, v: number]>): ((t: number) => number) => {
  const n = keys.length;
  if (n === 1) return () => keys[0][1];
  const h: number[] = [];
  const d: number[] = [];
  for (let i = 0; i < n - 1; i += 1) {
    h.push(keys[i + 1][0] - keys[i][0]);
    d.push((keys[i + 1][1] - keys[i][1]) / Math.max(1e-6, h[i]));
  }
  const m: number[] = new Array(n).fill(0);
  for (let i = 1; i < n - 1; i += 1) m[i] = d[i - 1] * d[i] > 0 ? (d[i - 1] + d[i]) / 2 : 0;
  for (let i = 0; i < n - 1; i += 1) {
    if (d[i] === 0) {
      m[i] = 0;
      m[i + 1] = 0;
      continue;
    }
    const a = m[i] / d[i];
    const b = m[i + 1] / d[i];
    const s = a * a + b * b;
    if (s > 9) {
      const tau = 3 / Math.sqrt(s);
      m[i] = tau * a * d[i];
      m[i + 1] = tau * b * d[i];
    }
  }
  return (t: number): number => {
    if (t <= keys[0][0]) return keys[0][1];
    if (t >= keys[n - 1][0]) return keys[n - 1][1];
    let i = 0;
    while (i < n - 2 && t > keys[i + 1][0]) i += 1;
    const u = (t - keys[i][0]) / h[i];
    const u2 = u * u;
    const u3 = u2 * u;
    return (
      (2 * u3 - 3 * u2 + 1) * keys[i][1] +
      (u3 - 2 * u2 + u) * h[i] * m[i] +
      (-2 * u3 + 3 * u2) * keys[i + 1][1] +
      (u3 - u2) * h[i] * m[i + 1]
    );
  };
};
