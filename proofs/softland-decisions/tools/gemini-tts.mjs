#!/usr/bin/env node
// Speaks every line of script.json with a Gemini voice and puts the clips where
// the motion engine looks for them, so the engine needs no change.
//
//   export GEMINI_API_KEY=...            (in ~/.zshenv; never in a file of this repo)
//   node tools/gemini-tts.mjs --voice Charon            # speak all lines that have no clip yet
//   node tools/gemini-tts.mjs --voice Charon --sample   # only the first three lines, to hear the voice
//   node tools/gemini-tts.mjs --list                    # which speech models the key can use
//
//   node tools/gemini-tts.mjs --voice Charon --check    # transcribe every clip back and show the ones that differ
//
// It writes "voice": "gemini-<Voice>" into script.json. Then: node tools/layout.mjs,
// render, voiceover. The model is GEMINI_TTS_MODEL, or the first one the key lists
// with "tts" in its name.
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
const API = "https://generativelanguage.googleapis.com/v1beta";
const call = async (url, body) => {
  const res = await fetch(url, {
    method: body ? "POST" : "GET",
    headers: { "x-goog-api-key": key, "content-type": "application/json" },
    body: body ? JSON.stringify(body) : undefined,
  });
  if (!res.ok) throw new Error(`${res.status} ${(await res.text()).slice(0, 400)}`);
  return res.json();
};
const models = (await call(`${API}/models?pageSize=200`)).models
  .map((m) => m.name.replace("models/", ""))
  .filter((name) => name.includes("tts"));
if (process.argv.includes("--list")) {
  console.log(models.join("\n") || "no speech model listed for this key");
  process.exit(0);
}
const model = process.env.GEMINI_TTS_MODEL ?? models[0];
if (!model) throw new Error("This key lists no speech model. Set GEMINI_TTS_MODEL.");
const voice = arg("voice", "Charon");
// No style by default: gemini-3.8-flash-tts speaks a style prefix aloud (checked by transcribing it back).
const style = arg("style", "");
const scriptPath = path.join(film, "script.json");
const script = JSON.parse(fs.readFileSync(scriptPath, "utf8"));
const name = `gemini-${voice}`;
let lines = script.parts.flatMap((part) => part.beats.flatMap((beat) => beat.lines));
if (process.argv.includes("--sample")) lines = lines.slice(0, 3);

const wav = (pcm, rate = 24000) => {
  const head = Buffer.alloc(44);
  head.write("RIFF", 0);
  head.writeUInt32LE(36 + pcm.length, 4);
  head.write("WAVEfmt ", 8);
  head.writeUInt32LE(16, 16);
  head.writeUInt16LE(1, 20);
  head.writeUInt16LE(1, 22);
  head.writeUInt32LE(rate, 24);
  head.writeUInt32LE(rate * 2, 28);
  head.writeUInt16LE(2, 32);
  head.writeUInt16LE(16, 34);
  head.write("data", 36);
  head.writeUInt32LE(pcm.length, 40);
  return Buffer.concat([head, pcm]);
};

if (process.argv.includes("--check")) {
  const words = (text) => text.toLowerCase().replace(/[^a-z0-9 ]+/g, " ").split(/\s+/).filter(Boolean).join(" ");
  const queue = [...lines];
  let differ = 0;
  await Promise.all(
    Array.from({ length: Number(arg("jobs", "4")) }, async () => {
      for (let line = queue.shift(); line; line = queue.shift()) {
        const file = path.join(cache, `${clipKey(name, script.speed, line.text)}.wav`);
        if (!fs.existsSync(file)) {
          console.log(`${line.id}: no clip`);
          differ += 1;
          continue;
        }
        const out = await call(`${API}/models/${process.env.GEMINI_EAR_MODEL ?? "gemini-3.8-flash"}:generateContent`, {
          contents: [{ parts: [{ text: "Write down exactly the words spoken in this audio, nothing else." }, { inlineData: { mimeType: "audio/wav", data: fs.readFileSync(file).toString("base64") } }] }],
        });
        const heard = (out.candidates?.[0]?.content?.parts ?? []).map((part) => part.text ?? "").join("").trim();
        if (words(heard) !== words(line.text)) {
          differ += 1;
          console.log(`${line.id}\n  wrote: ${line.text}\n  heard: ${heard}`);
        }
      }
    }),
  );
  console.log(`${lines.length - differ} of ${lines.length} clips heard word for word.`);
  process.exit(0);
}
fs.mkdirSync(cache, { recursive: true });
let spoken = 0;
const speak = async (line) => {
  const file = path.join(cache, `${clipKey(name, script.speed, line.text)}.wav`);
  if (fs.existsSync(file)) return;
  for (let attempt = 1; ; attempt += 1) {
    try {
      const out = await call(`${API}/models/${model}:generateContent`, {
        contents: [{ parts: [{ text: style ? `${style} ${line.text}` : line.text }] }],
        generationConfig: {
          responseModalities: ["AUDIO"],
          speechConfig: { voiceConfig: { prebuiltVoiceConfig: { voiceName: voice } } },
        },
      });
      const data = out.candidates?.[0]?.content?.parts?.find((part) => part.inlineData)?.inlineData?.data;
      if (!data) throw new Error("no audio in the answer");
      const bytes = Buffer.from(data, "base64");
      // Newer models answer with a whole wav file, older ones with bare 24 kHz samples.
      fs.writeFileSync(file, bytes.subarray(0, 4).toString("latin1") === "RIFF" ? bytes : wav(bytes));
      spoken += 1;
      console.log(`${line.id.padEnd(6)} ${line.text.slice(0, 70)}`);
      return;
    } catch (error) {
      if (attempt >= 6) throw error;
      console.error(`${line.id}: ${String(error.message).slice(0, 160)}; trying again`);
      await new Promise((done) => setTimeout(done, 6000 * attempt));
    }
  }
};
// A few lines at a time (--jobs N, default 4).
const queue = [...lines];
await Promise.all(
  Array.from({ length: Number(arg("jobs", "4")) }, async () => {
    for (let line = queue.shift(); line; line = queue.shift()) await speak(line);
  }),
);
// --no-switch leaves script.json alone (a render in progress reads it).
if (!process.argv.includes("--sample") && !process.argv.includes("--no-switch")) {
  fs.writeFileSync(scriptPath, fs.readFileSync(scriptPath, "utf8").replace(/"voice": "[^"]*"/, `"voice": "${name}"`));
}
console.log(`${spoken} line(s) spoken as ${voice} with ${model}. Clips: ${cache}`);
