#!/usr/bin/env node
// Joins src/*.luau (filename order) into OPINTHECHAT_ALLSEAS.luau.
// One file = one HTTP request on mobile. Parts stay separate for editing.
import { readdir, readFile, writeFile } from "node:fs/promises";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const root = dirname(fileURLToPath(import.meta.url));
const srcDir = join(root, "src");
const outFile = join(root, "OPINTHECHAT_ALLSEAS.luau");

const files = (await readdir(srcDir)).filter((f) => f.endsWith(".luau")).sort();
if (files.length === 0) throw new Error("no src/*.luau parts to build");

const chunks = [];
for (const f of files) chunks.push((await readFile(join(srcDir, f), "utf8")).replace(/\s+$/, ""));
const built = chunks.join("\n\n") + "\n";
await writeFile(outFile, built);

let h = 0x811c9dc5;
for (const b of Buffer.from(built, "utf8")) {
  h ^= b;
  h = Math.imul(h, 0x01000193) >>> 0;
}
console.log(`built ${files.length} parts -> OPINTHECHAT_ALLSEAS.luau  ${Buffer.byteLength(built, "utf8")} bytes  fnv1a32 ${h.toString(16).padStart(8, "0")}`);
