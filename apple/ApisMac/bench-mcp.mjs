// Apis 작업대 도구(MCP, stdio). 에이전트가 작업대에 남기는 것을 파일에 한 줄씩 적고, 앱이 그 파일을 읽어 캔버스에 놓는다.
// 실행: node bench-mcp.mjs  (환경 변수 APIS_BENCH_FILE: 적을 파일)
// 의존 패키지 없이 MCP의 initialize, tools/list, tools/call, ping만 받는다.
import { appendFileSync, mkdirSync } from "node:fs";
import { dirname } from "node:path";
import { createInterface } from "node:readline";

const file = process.env.APIS_BENCH_FILE;

const tools = [
  {
    name: "bench_check",
    description:
      "사람이 작업대에 적어 둔 할 일(요청에 「[글 id]」로 함께 온 것)을 마쳤을 때 체크한다. 마친 일에만 쓴다.",
    inputSchema: {
      type: "object",
      properties: { id: { type: "string", description: "글의 id(예: i5)" } },
      required: ["id"],
    },
  },
  {
    name: "bench_reply",
    description:
      "사람이 작업대에 단 댓글(요청에 「[댓글 id]」로 함께 온 것)에 답한다. 댓글이 물은 것에 한두 문장으로 답한다.",
    inputSchema: {
      type: "object",
      properties: {
        id: { type: "string", description: "댓글의 id(예: i3)" },
        text: { type: "string", description: "답" },
      },
      required: ["id", "text"],
    },
  },
  {
    name: "bench_note",
    description:
      "작업대에 짧은 메모를 올려 사람에게 보여 줄 곳을 가리킨다(고친 줄, 확인할 곳). 파일과 줄을 주면 그 줄을 가리킨다.",
    inputSchema: {
      type: "object",
      properties: {
        text: { type: "string", description: "메모(한두 문장)" },
        path: { type: "string", description: "가리킬 파일(작업 폴더 기준 경로)" },
        line: { type: "number", description: "가리킬 줄 번호" },
      },
      required: ["text"],
    },
  },
];

function record(event) {
  if (!file) return;
  mkdirSync(dirname(file), { recursive: true });
  appendFileSync(file, JSON.stringify({ ...event, at: new Date().toISOString() }) + "\n");
}

function reply(id, result) {
  process.stdout.write(JSON.stringify({ jsonrpc: "2.0", id, result }) + "\n");
}

function fail(id, code, message) {
  process.stdout.write(JSON.stringify({ jsonrpc: "2.0", id, error: { code, message } }) + "\n");
}

function call(name, args) {
  switch (name) {
    case "bench_check":
      record({ type: "check", id: String(args.id ?? "") });
      return "체크했습니다.";
    case "bench_reply":
      record({ type: "reply", id: String(args.id ?? ""), text: String(args.text ?? "") });
      return "답을 달았습니다.";
    case "bench_note":
      record({
        type: "note",
        text: String(args.text ?? ""),
        path: args.path ? String(args.path) : undefined,
        line: typeof args.line === "number" ? args.line : undefined,
      });
      return "작업대에 올렸습니다.";
    default:
      return null;
  }
}

const rl = createInterface({ input: process.stdin });
rl.on("line", (line) => {
  let msg;
  try {
    msg = JSON.parse(line);
  } catch {
    return;
  }
  const { id, method, params } = msg;
  if (id === undefined || id === null) return; // 알림
  switch (method) {
    case "initialize":
      reply(id, {
        protocolVersion: params?.protocolVersion ?? "2025-06-18",
        capabilities: { tools: {} },
        serverInfo: { name: "apis-bench", version: "0.1.0" },
      });
      return;
    case "ping":
      reply(id, {});
      return;
    case "tools/list":
      reply(id, { tools });
      return;
    case "tools/call": {
      const text = call(params?.name, params?.arguments ?? {});
      if (text === null) fail(id, -32602, `모르는 도구: ${params?.name}`);
      else reply(id, { content: [{ type: "text", text }] });
      return;
    }
    default:
      fail(id, -32601, `모르는 요청: ${method}`);
  }
});
