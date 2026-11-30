// probe2: sends session messages in sequence, writes every received frame (full) as JSONL to argv[4]
import fs from "node:fs";
const url = process.argv[2]; const sends = JSON.parse(process.argv[3] || "[]"); const out = process.argv[4]; const wait = Number(process.argv[5] || 4000);
const ws = new WebSocket(url); const f = fs.openSync(out, "w");
ws.onopen = () => {
  ws.send(JSON.stringify({ type: "hello", clientId: "apis-probe2", clientType: "browser", protocolVersion: 1, capabilities: { explicitEventSubscriptions: true } }));
  let i = 0; for (const m of sends) setTimeout(() => ws.send(JSON.stringify({ type: "session", message: m })), 300 + 500 * i++);
};
ws.onmessage = (e) => { if (typeof e.data === "string") fs.writeSync(f, e.data + "\n"); };
setTimeout(() => { ws.close(); process.exit(0); }, wait);
