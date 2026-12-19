#!/usr/bin/env node
// Lays the narration out in time. script.json is the one source: parts, beats and
// lines, each line with the pause before it. The length of each spoken line is read
// from the motion engine's clip cache (a wav per voice, speed and wording), so a
// new voice or new words re-time the whole film: run this, then render.
//
//   node tools/layout.mjs            writes narration.json, timeline.json, voice-durations.json
//
// A line with no clip yet gets a guessed length; `voiceover --fit` speaks the
// missing lines (Kokoro), `tools/gemini-tts.mjs` speaks them with a Gemini voice.
import { createHash } from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const film = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const cache =
  process.env.SOFTLAND_CLIP_CACHE ??
  "/mnt/data/projects/dg-demo-videos/output/motion/softland-decisions/voice/fit-cache";
const script = JSON.parse(fs.readFileSync(path.join(film, "script.json"), "utf8"));

export const clipKey = (voice, speed, text) =>
  createHash("sha1").update(`${voice}\n${speed}\n${text}`).digest("hex").slice(0, 16);

const wavSeconds = (file) => {
  let wav;
  try {
    wav = fs.readFileSync(file);
  } catch {
    return null;
  }
  if (wav.length < 12 || wav.toString("ascii", 0, 4) !== "RIFF") return null;
  let rate = 0;
  let align = 0;
  let offset = 12;
  while (offset + 8 <= wav.length) {
    const id = wav.toString("ascii", offset, offset + 4);
    const size = wav.readUInt32LE(offset + 4);
    const body = offset + 8;
    if (id === "fmt ") {
      rate = wav.readUInt32LE(body + 4);
      align = wav.readUInt16LE(body + 12);
    } else if (id === "data") {
      return rate && align ? Math.min(size, wav.length - body) / align / rate : null;
    }
    offset = body + size + (size % 2);
  }
  return null;
};

const main = () => {
  const round = (v) => Math.round(v * 100) / 100;
  const lines = [];
  const beats = [];
  const durations = {};
  const parts = [];
  let guessed = 0;
  for (const part of script.parts) {
    parts.push({ id: part.id, beats: part.beats.map((beat) => beat.id) });
    for (const beat of part.beats) {
      let at = beat.lead ?? 0.8;
      beat.lines.forEach((line, index) => {
        if (index > 0) at += line.gap ?? 0.4;
        let seconds = wavSeconds(path.join(cache, `${clipKey(script.voice, script.speed, line.text)}.wav`));
        if (seconds === null) {
          seconds = 0.4 + line.text.split(/\s+/).length * 0.36;
          guessed += 1;
        }
        durations[line.id] = round(seconds);
        lines.push({ id: line.id, beat: beat.id, at: round(at), text: line.text });
        at += seconds;
      });
      beats.push({ id: beat.id, part: part.id, length: round(at + (beat.tail ?? 0.8)) });
    }
  }

  const write = (name, value) => fs.writeFileSync(path.join(film, name), `${JSON.stringify(value, null, 2)}\n`);
  const narration =
    `{\n  "voice": ${JSON.stringify(script.voice)},\n  "speed": ${script.speed},\n  "lines": [\n` +
    lines.map((line) => `    ${JSON.stringify(line)}`).join(",\n") +
    "\n  ]\n}\n";
  fs.writeFileSync(path.join(film, "narration.json"), narration);
  write("timeline.json", { beats, parts });
  write("voice-durations.json", durations);
  const total = beats.reduce((sum, beat) => sum + beat.length, 0);
  console.log(
    `${lines.length} lines in ${beats.length} beats, ${Math.floor(total / 60)}:${(total % 60).toFixed(1).padStart(4, "0")} in all` +
      (guessed ? `; ${guessed} line(s) have no clip yet and a guessed length` : "; every line has its clip"),
  );
  if (process.argv.includes("--times")) {
    const starts = {};
    let clock = 0;
    for (const beat of beats) {
      starts[beat.id] = clock;
      clock += beat.length;
    }
    for (const line of lines)
      console.log(`  ${line.id.padEnd(6)} ${(starts[line.beat] + line.at).toFixed(2).padStart(7)} → ${(starts[line.beat] + line.at + durations[line.id]).toFixed(2).padStart(7)}  ${line.text.slice(0, 64)}`);
  }
  for (const part of parts) {
    const length = beats.filter((beat) => beat.part === part.id).reduce((sum, beat) => sum + beat.length, 0);
    console.log(`  ${part.id.padEnd(8)} ${length.toFixed(1).padStart(6)} s`);
  }
};

// Only a direct run writes; tools/gemini-tts.mjs imports clipKey and must not re-time the film.
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) main();
