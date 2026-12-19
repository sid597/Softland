#!/usr/bin/env node
// Speaks the film with a Gemini voice, one request per part, and cuts each recording
// into its lines at the pauses. A whole part in one breath reads more evenly than
// sixty separate clips, and nine requests fit a key's free daily limit (ten a day
// for each speech model, as measured on 13 December 2026).
//
//   export GEMINI_API_KEY=...       (in ~/.zshenv; never in a file of this repo)
//   node tools/gemini-parts.mjs --model gemini-3.8-flash-tts --voice Charon
//   node tools/gemini-parts.mjs --model … --voice … --check     # transcribe the cut clips back
//
// The recordings are kept (voice/gemini-parts/<name>/<part>.wav), so a second run
// spends no request on a part it already has. The line clips go where the motion
// engine looks for them, under the voice name <name> (default gemini-<Voice>), and
// that name is written into script.json unless --no-switch is given. Then:
// node tools/layout.mjs, render, voiceover.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { clipKey } from "./layout.mjs";

const film = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const cache =
  process.env.SOFTLAND_CLIP_CACHE ??
  "/mnt/data/projects/dg-demo-videos/output/motion/softland-decisions/voice/fit-cache";
const key = process.env.GEMINI_API_KEY;
if (!key) {
  console.error("GEMINI_API_KEY is not set.");
  process.exit(1);
}
const arg = (name, fallback) => {
  const i = process.argv.indexOf(`--${name}`);
  return i >= 0 && process.argv[i + 1] && !process.argv[i + 1].startsWith("--") ? process.argv[i + 1] : fallback;
};
const has = (name) => process.argv.includes(`--${name}`);
const model = arg("model", "gemini-3.8-flash-tts");
const voice = arg("voice", "Charon");
const name = arg("name", `gemini-${voice}`);
const only = arg("only", "");
const RATE = 24000;
const API = "https://generativelanguage.googleapis.com/v1beta";
const scriptPath = path.join(film, "script.json");
const script = JSON.parse(fs.readFileSync(scriptPath, "utf8"));
const partsDir = path.join(cache, "..", "gemini-parts", name);
fs.mkdirSync(partsDir, { recursive: true });
fs.mkdirSync(cache, { recursive: true });

const call = async (useModel, body) => {
  const res = await fetch(`${API}/models/${useModel}:generateContent`, {
    method: "POST",
    headers: { "x-goog-api-key": key, "content-type": "application/json" },
    body: JSON.stringify(body),
  });
  const out = await res.json();
  if (!res.ok) {
    const quota = (out.error?.details ?? [])
      .flatMap((detail) => detail.violations ?? [])
      .map((v) => `${v.quotaId} = ${v.quotaValue}`)
      .join(", ");
    throw new Error(`${res.status} ${quota || String(out.error?.message).slice(0, 300)}`);
  }
  return out;
};

// 16-bit mono samples out of a wav file, or out of bare samples.
const samplesOf = (bytes) => {
  let body = bytes;
  if (bytes.subarray(0, 4).toString("latin1") === "RIFF") {
    let offset = 12;
    while (offset + 8 <= bytes.length) {
      const id = bytes.toString("latin1", offset, offset + 4);
      const size = bytes.readUInt32LE(offset + 4);
      if (id === "data") {
        body = bytes.subarray(offset + 8, Math.min(bytes.length, offset + 8 + size));
        break;
      }
      offset += 8 + size + (size % 2);
    }
  }
  const samples = new Int16Array(Math.floor(body.length / 2));
  for (let i = 0; i < samples.length; i += 1) samples[i] = body.readInt16LE(i * 2);
  return samples;
};
const wavOf = (samples) => {
  const head = Buffer.alloc(44);
  head.write("RIFF", 0);
  head.writeUInt32LE(36 + samples.length * 2, 4);
  head.write("WAVEfmt ", 8);
  head.writeUInt32LE(16, 16);
  head.writeUInt16LE(1, 20);
  head.writeUInt16LE(1, 22);
  head.writeUInt32LE(RATE, 24);
  head.writeUInt32LE(RATE * 2, 28);
  head.writeUInt16LE(2, 32);
  head.writeUInt16LE(16, 34);
  head.write("data", 36);
  head.writeUInt32LE(samples.length * 2, 40);
  const body = Buffer.alloc(samples.length * 2);
  for (let i = 0; i < samples.length; i += 1) body.writeInt16LE(samples[i], i * 2);
  return Buffer.concat([head, body]);
};

// Pauses of 0.14 s or more below -40 dBFS, as [start, end] in seconds.
const pausesOf = (samples) => {
  const step = RATE / 100;
  const quiet = [];
  for (let at = 0; at + step <= samples.length; at += step) {
    let sum = 0;
    for (let i = at; i < at + step; i += 1) sum += samples[i] * samples[i];
    quiet.push(Math.sqrt(sum / step) / 32768 < 0.01);
  }
  const pauses = [];
  let from = -1;
  quiet.push(false);
  quiet.forEach((isQuiet, index) => {
    if (isQuiet && from < 0) from = index;
    if (!isQuiet && from >= 0) {
      if (index - from >= 14) pauses.push([from / 100, index / 100]);
      from = -1;
    }
  });
  return pauses;
};

// Which pauses end a line: the choice that best fits each line's share of the
// spoken time (by its letters), leaning to the longer pause.
const cut = (samples, lines) => {
  const total = samples.length / RATE;
  let pauses = pausesOf(samples);
  let first = 0;
  let last = total;
  if (pauses.length && pauses[0][0] < 0.02) first = pauses.shift()[1];
  if (pauses.length && pauses[pauses.length - 1][1] > total - 0.02) last = pauses.pop()[0];
  // spoken[j]: seconds of speech before pause j.
  const spoken = [];
  let clock = 0;
  let cursor = first;
  for (const [start, end] of pauses) {
    clock += start - cursor;
    spoken.push(clock);
    cursor = end;
  }
  const spokenTotal = clock + (last - cursor);
  const weight = lines.map((line) => line.text.replace(/[^A-Za-z0-9]/g, "").length);
  const weightTotal = weight.reduce((a, b) => a + b, 0);
  const expected = weight.map((w) => (w / weightTotal) * spokenTotal);
  const N = lines.length;
  const M = pauses.length;
  if (M < N - 1) throw new Error(`only ${M} pauses for ${N} lines`);
  // best[k][j]: lines 0..k end at pause j.
  const cost = (k, from, to) => {
    const length = (to === M ? spokenTotal : spoken[to]) - (from < 0 ? 0 : spoken[from]);
    const miss = (length - expected[k]) ** 2 / expected[k];
    if (to === M) return miss;
    // A line ends on a paragraph break, which is read as a long pause: a short one is unlikely to be it.
    const pause = pauses[to][1] - pauses[to][0];
    return miss - 0.6 * Math.min(1, pause) + (pause < 0.35 ? 0.5 : 0);
  };
  const best = Array.from({ length: N }, () => new Array(M + 1).fill(Infinity));
  const back = Array.from({ length: N }, () => new Array(M + 1).fill(-1));
  for (let j = 0; j <= M; j += 1) best[0][j] = cost(0, -1, j);
  for (let k = 1; k < N; k += 1)
    for (let j = k; j <= M; j += 1)
      for (let i = k - 1; i < j; i += 1) {
        const value = best[k - 1][i] + cost(k, i, j);
        if (value < best[k][j]) {
          best[k][j] = value;
          back[k][j] = i;
        }
      }
  const ends = new Array(N);
  ends[N - 1] = M;
  for (let k = N - 1; k > 0; k -= 1) ends[k - 1] = back[k][ends[k]];
  return lines.map((line, k) => {
    const from = k === 0 ? first : pauses[ends[k - 1]][1];
    const to = k === N - 1 ? last : pauses[ends[k]][0];
    const length = (ends[k] === M ? spokenTotal : spoken[ends[k]]) - (k === 0 ? 0 : spoken[ends[k - 1]]);
    return {
      line,
      from: Math.max(0, from - 0.05),
      to: Math.min(total, to + 0.1),
      pause: k === N - 1 ? null : pauses[ends[k]][1] - pauses[ends[k]][0],
      fit: length / expected[k],
    };
  });
};

const clipOf = (samples, from, to) => {
  const clip = samples.slice(Math.round(from * RATE), Math.round(to * RATE));
  const rise = Math.min(clip.length, Math.round(0.006 * RATE));
  const fall = Math.min(clip.length, Math.round(0.02 * RATE));
  for (let i = 0; i < rise; i += 1) clip[i] = Math.round((clip[i] * i) / rise);
  for (let i = 0; i < fall; i += 1) clip[clip.length - 1 - i] = Math.round((clip[clip.length - 1 - i] * i) / fall);
  return clip;
};
const clipFile = (line) => path.join(cache, `${clipKey(name, script.speed, line.text)}.wav`);
const words = (text) => text.toLowerCase().replace(/[^a-z0-9 ]+/g, " ").split(/\s+/).filter(Boolean).join(" ");

let doubtful = 0;
for (const part of script.parts) {
  if (only && !only.split(",").includes(part.id)) continue;
  const lines = part.beats.flatMap((beat) => beat.lines);
  if (has("check")) {
    const out = await call(arg("ear", "gemini-3.8-flash"), {
      contents: [
        {
          parts: [
            { text: `${lines.length} audio clips follow. Answer with a JSON array of ${lines.length} strings: for each clip, in order, exactly the words spoken in it.` },
            ...lines.map((line) => ({ inlineData: { mimeType: "audio/wav", data: fs.readFileSync(clipFile(line)).toString("base64") } })),
          ],
        },
      ],
      generationConfig: { responseMimeType: "application/json" },
    });
    // The answer can carry the model's own notes before the array: keep the array.
    const said = (out.candidates?.[0]?.content?.parts ?? []).filter((p) => !p.thought).map((p) => p.text ?? "").join("");
    if (!said.includes("[")) throw new Error(`${part.id}: no list in the answer (${out.candidates?.[0]?.finishReason}): ${said.slice(0, 200)}`);
    const heard = JSON.parse(said.slice(said.indexOf("["), said.lastIndexOf("]") + 1));
    lines.forEach((line, index) => {
      if (words(String(heard[index] ?? "")) === words(line.text)) return;
      doubtful += 1;
      console.log(`${line.id}\n  wrote: ${line.text}\n  heard: ${heard[index]}`);
    });
    console.log(`${part.id}: ${lines.length} clips heard`);
    continue;
  }
  const file = path.join(partsDir, `${part.id}.wav`);
  if (!fs.existsSync(file)) {
    const out = await call(model, {
      contents: [{ parts: [{ text: lines.map((line) => line.text).join("\n\n") }] }],
      generationConfig: {
        responseModalities: ["AUDIO"],
        speechConfig: { voiceConfig: { prebuiltVoiceConfig: { voiceName: voice } } },
      },
    });
    const data = out.candidates?.[0]?.content?.parts?.find((p) => p.inlineData)?.inlineData?.data;
    if (!data) throw new Error(`${part.id}: no audio in the answer (${out.candidates?.[0]?.finishReason})`);
    fs.writeFileSync(file, wavOf(samplesOf(Buffer.from(data, "base64"))));
  }
  const samples = samplesOf(fs.readFileSync(file));
  const pieces = cut(samples, lines);
  console.log(`${part.id}: ${(samples.length / RATE).toFixed(1)} s, ${lines.length} lines`);
  for (const piece of pieces) {
    fs.writeFileSync(clipFile(piece.line), wavOf(clipOf(samples, piece.from, piece.to)));
    const odd = Math.abs(piece.fit - 1) > 0.22 || (piece.pause !== null && piece.pause < 0.3);
    if (odd) doubtful += 1;
    console.log(
      `  ${piece.line.id.padEnd(6)} ${piece.from.toFixed(2).padStart(6)} → ${piece.to.toFixed(2).padStart(6)}  fit ${piece.fit.toFixed(2)}` +
        (piece.pause === null ? "" : `  pause ${piece.pause.toFixed(2)}`) +
        (odd ? "   <- look" : ""),
    );
  }
}
if (has("check")) {
  console.log(doubtful ? `${doubtful} clip(s) differ from the script.` : "Every clip was heard word for word.");
} else {
  if (!has("no-switch")) {
    fs.writeFileSync(scriptPath, fs.readFileSync(scriptPath, "utf8").replace(/"voice": "[^"]*"/, `"voice": "${name}"`));
  }
  console.log(`${name} with ${model}: clips in ${cache}` + (doubtful ? `; ${doubtful} cut(s) marked to look at` : ""));
}
