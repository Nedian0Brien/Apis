// Zod 정의에서 Swift가 쓰는 메시지만 JSON Schema로 뽑는다.
// 실행: node apple/Tools/protocol-gen/export.mjs <repo>/packages/protocol/dist/messages.js > schema.json
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";
import { readFileSync } from "node:fs";
import path from "node:path";

const distPath = path.resolve(process.argv[2]);
const require = createRequire(distPath);
const { z } = require("zod");
const M = await import(pathToFileURL(distPath).href);
const names = readFileSync(new URL("./messages.txt", import.meta.url), "utf8")
  .split("\n").map((l) => l.trim()).filter((l) => l && !l.startsWith("#"));

const out = {};
for (const name of names) {
  const schema = M[name];
  if (!schema) throw new Error(`no export ${name}`);
  out[name] = z.toJSONSchema(schema, { io: "input", unrepresentable: "any", cycles: "ref", reused: "inline" });
}
process.stdout.write(JSON.stringify(out, null, 1));
