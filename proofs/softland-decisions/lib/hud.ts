// Everything flat on top of the 3D picture: the chapter mark, the rail, theorem
// tags, option bars, subtitles, and callouts whose leader lines follow a point
// in the 3D world.

import { E, clamp01, ramp, win } from "./kf";
import { el, type Stage3D, type V3 } from "./s3d";

export type Tone = "teal" | "amber" | "red" | "violet" | "ink";

export type CalloutOpts = {
  title: string;
  sub?: string;
  tone: Tone;
  // Where the label's box sits on screen (its top-left corner).
  x: number;
  y: number;
  // Which side of the box the leader leaves from.
  side: "l" | "r" | "t" | "b";
  anchor: V3 | ((t: number) => V3);
  from: number;
  to?: number;
  width?: number;
};

type Callout = { opts: CalloutOpts; box: HTMLElement; path: SVGPathElement; ring: SVGCircleElement; w: number; h: number };

export type SubLine = { start: number; end: number; text: string };

export type OptionBar = {
  // Light option i while it is being talked about.
  light: (i: number, from: number, to: number) => void;
  // Mark option i as the lean from `at` on.
  lean: (i: number, at: number) => void;
};

type Bar = {
  el: HTMLElement;
  items: HTMLElement[];
  from: number;
  to: number;
  lights: Array<{ i: number; from: number; to: number }>;
  leans: Array<{ i: number; at: number }>;
};

type Chapter = { at: number; index: number; eyebrow: string; title: string; sub: string };

const SVG = "http://www.w3.org/2000/svg";

export class Hud {
  readonly root: HTMLElement;
  private readonly svg: SVGSVGElement;
  private readonly callouts: Callout[] = [];
  private readonly sub: HTMLElement;
  private readonly subText: HTMLElement;
  private subs: SubLine[] = [];
  private lastSub = -2;
  private readonly veil: HTMLElement;
  private readonly chapter: HTMLElement;
  private chapters: Chapter[] = [];
  private lastChapter = -1;
  private readonly rail: HTMLElement;
  private cuts: number[] = [];
  private readonly tags: Array<{ el: HTMLElement; from: number; to: number }> = [];
  private readonly bars: Bar[] = [];

  constructor(
    overlay: HTMLElement,
    private readonly stage: Stage3D,
    private readonly end: number,
    sections: number,
  ) {
    this.root = el("hud");
    this.svg = document.createElementNS(SVG, "svg");
    this.svg.setAttribute("class", "hud-lines");
    this.svg.setAttribute("viewBox", `0 0 ${stage.w} ${stage.h}`);
    this.svg.setAttribute("width", String(stage.w));
    this.svg.setAttribute("height", String(stage.h));
    this.chapter = el(
      "hud-chapter",
      `<div class="hc-eyebrow"></div><div class="hc-title"></div><div class="hc-sub"></div>`,
    );
    this.rail = el("hud-rail", Array.from({ length: sections }, () => "<i></i>").join(""));
    this.sub = el("hud-sub", `<span class="hud-sub-text"></span>`);
    this.subText = this.sub.firstElementChild as HTMLElement;
    this.veil = el("hud-veil");
    this.root.append(el("hud-vignette"), this.svg, this.chapter, this.rail, this.sub, this.veil);
    overlay.append(this.root);
  }

  setSubs(lines: SubLine[]): void {
    this.subs = [...lines].sort((a, b) => a.start - b.start);
  }

  addChapter(at: number, index: number, eyebrow: string, title: string, sub: string): void {
    this.chapters.push({ at, index, eyebrow, title, sub });
    this.chapters.sort((a, b) => a.at - b.at);
  }

  // A cut between parts: the picture dips to black around `at`.
  cut(at: number): void {
    this.cuts.push(at);
  }

  // Anything a scene wants in screen space (a plate, a headline).
  add(node: HTMLElement): HTMLElement {
    this.root.insertBefore(node, this.sub);
    return node;
  }

  // A theorem tag in the column under the rail: where the claim on screen is proved.
  tag(markup: string, from: number, to: number, slot = 0): void {
    const node = el("ttag", markup);
    node.style.top = `${96 + slot * 44}px`;
    this.root.insertBefore(node, this.sub);
    this.tags.push({ el: node, from, to });
  }

  // The options of a decision, above the subtitles.
  optionBar(items: Array<{ k: string; label: string }>, from: number, to: number): OptionBar {
    const bar = el(
      "obar",
      items
        .map((item) => `<div class="obar-item"><b>${item.k}</b><span>${item.label}</span><i>lean</i></div>`)
        .join(""),
    );
    this.root.insertBefore(bar, this.sub);
    const entry: Bar = { el: bar, items: [...bar.children] as HTMLElement[], from, to, lights: [], leans: [] };
    this.bars.push(entry);
    return {
      light: (i, a, b) => void entry.lights.push({ i, from: a, to: b }),
      lean: (i, at) => void entry.leans.push({ i, at }),
    };
  }

  callout(opts: CalloutOpts): void {
    const box = el(
      `co co-${opts.tone} co-${opts.side}`,
      `<div class="co-title">${opts.title}</div>${opts.sub ? `<div class="co-sub">${opts.sub}</div>` : ""}`,
    );
    box.style.left = `${opts.x}px`;
    box.style.top = `${opts.y}px`;
    if (opts.width) box.style.width = `${opts.width}px`;
    this.root.insertBefore(box, this.sub);
    const path = document.createElementNS(SVG, "path");
    path.setAttribute("class", `co-line co-line-${opts.tone}`);
    path.setAttribute("pathLength", "1");
    const ring = document.createElementNS(SVG, "circle");
    ring.setAttribute("class", `co-ring co-ring-${opts.tone}`);
    this.svg.append(path, ring);
    const rect = box.getBoundingClientRect();
    this.callouts.push({ opts, box, path, ring, w: rect.width, h: rect.height });
  }

  update(t: number): void {
    for (const c of this.callouts) {
      const o = c.opts;
      const show = win(t, o.from, o.to ?? Infinity, 0.55, 0.35);
      if (show <= 0.001) {
        c.box.style.opacity = "0";
        c.path.style.opacity = "0";
        c.ring.style.opacity = "0";
        continue;
      }
      const p = this.stage.project(typeof o.anchor === "function" ? o.anchor(t) : o.anchor);
      const ax = o.side === "l" ? o.x : o.side === "r" ? o.x + c.w : o.x + c.w / 2;
      const ay = o.side === "t" ? o.y : o.side === "b" ? o.y + c.h : o.y + Math.min(c.h / 2, 20);
      const knee = o.side === "l" ? ax - 26 : o.side === "r" ? ax + 26 : ax;
      const kneeY = o.side === "t" ? ay - 22 : o.side === "b" ? ay + 22 : ay;
      c.path.setAttribute(
        "d",
        `M${ax.toFixed(1)} ${ay.toFixed(1)} L${knee.toFixed(1)} ${kneeY.toFixed(1)} L${p.x.toFixed(1)} ${p.y.toFixed(1)}`,
      );
      const draw = ramp(t, o.from + 0.1, 0.55, E.io);
      c.path.style.strokeDasharray = "1 1";
      c.path.style.strokeDashoffset = String(1 - draw);
      c.path.style.opacity = String(show * 0.9);
      c.ring.setAttribute("cx", p.x.toFixed(1));
      c.ring.setAttribute("cy", p.y.toFixed(1));
      c.ring.setAttribute("r", (3 + 4 * ramp(t, o.from + 0.45, 0.4, E.back)).toFixed(2));
      c.ring.style.opacity = String(show * ramp(t, o.from + 0.45, 0.25));
      const slide = (1 - ramp(t, o.from, 0.55, E.out)) * (o.side === "l" ? 14 : o.side === "r" ? -14 : 0);
      c.box.style.opacity = String(show);
      c.box.style.translate = `${slide.toFixed(2)}px 0px`;
    }

    for (const tag of this.tags) {
      const p = win(t, tag.from, tag.to, 0.45, 0.3);
      tag.el.style.opacity = p.toFixed(3);
      tag.el.style.translate = `${((1 - ramp(t, tag.from, 0.45, E.out)) * 16).toFixed(2)}px 0px`;
    }

    for (const bar of this.bars) {
      const show = win(t, bar.from, bar.to, 0.5, 0.35);
      bar.el.style.opacity = show.toFixed(3);
      if (show <= 0.001) continue;
      bar.el.style.translate = `-50% ${((1 - ramp(t, bar.from, 0.5, E.out)) * 14).toFixed(2)}px`;
      bar.items.forEach((item, i) => {
        let lit = 0;
        for (const light of bar.lights) if (light.i === i) lit = Math.max(lit, win(t, light.from, light.to, 0.25, 0.3));
        let lean = 0;
        for (const mark of bar.leans) if (mark.i === i) lean = Math.max(lean, ramp(t, mark.at, 0.5, E.out));
        item.style.setProperty("--lit", lit.toFixed(3));
        item.style.setProperty("--lean", lean.toFixed(3));
      });
    }

    let index = -1;
    for (let i = 0; i < this.subs.length; i += 1) if (t >= this.subs[i].start - 0.12 && t <= this.subs[i].end + 0.3) index = i;
    if (index !== this.lastSub) {
      this.lastSub = index;
      this.subText.textContent = index < 0 ? "" : this.subs[index].text;
    }
    if (index >= 0) {
      const line = this.subs[index];
      this.sub.style.opacity = String(win(t, line.start - 0.12, line.end + 0.12, 0.18, 0.18));
    } else {
      this.sub.style.opacity = "0";
    }

    let chapter = -1;
    for (let i = 0; i < this.chapters.length; i += 1) if (t >= this.chapters[i].at) chapter = i;
    if (chapter !== this.lastChapter && chapter >= 0) {
      this.lastChapter = chapter;
      const ch = this.chapters[chapter];
      (this.chapter.querySelector(".hc-eyebrow") as HTMLElement).textContent = ch.eyebrow;
      (this.chapter.querySelector(".hc-title") as HTMLElement).textContent = ch.title;
      (this.chapter.querySelector(".hc-sub") as HTMLElement).textContent = ch.sub;
      [...this.rail.children].forEach((pip, i) => {
        pip.classList.toggle("on", i === ch.index);
        pip.classList.toggle("done", i < ch.index);
      });
    }
    if (chapter >= 0) {
      const at = this.chapters[chapter].at;
      const inP = ramp(t, at + 0.35, 0.7, E.out);
      this.chapter.style.opacity = String(inP);
      this.chapter.style.translate = `${((1 - inP) * -18).toFixed(2)}px 0px`;
      this.rail.style.opacity = String(chapter === 0 ? inP * 0.9 : 0.9);
    }

    let veil = Math.max(1 - ramp(t, 0.1, 1.0, E.io2), ramp(t, this.end - 0.8, 0.7, E.io2));
    for (const cut of this.cuts) veil = Math.max(veil, 1 - E.io2(clamp01((Math.abs(t - cut) - 0.06) / 0.42)));
    this.veil.style.opacity = veil.toFixed(3);
  }
}
