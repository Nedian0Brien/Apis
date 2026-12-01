// Apis 릴레이: 데몬과 기기(iPhone·iPad)가 서로 직접 닿지 못할 때 둘 사이의 WebSocket 프레임을 넘긴다.
// packages/relay/src/cloudflare-adapter.ts(Paseo의 릴레이 프로토콜 v1·v2)를 Node와 ws로 옮긴 것이다.
// 릴레이는 믿지 않는 중계자다. 내용은 데몬과 기기가 Noise NK로 끝에서 끝까지 암호화한다(docs/relay-endpoint-security.md).
//
// 실행: node apis-relay.mjs   (APIS_RELAY_LISTEN=127.0.0.1:7781)
// 주소: ws://<host>:<port>/ws?serverId=…&role=server|client&v=1|2[&connectionId=…]
import http from "node:http";
import { randomUUID } from "node:crypto";
import { WebSocketServer } from "ws";

const [host, port] = (process.env.APIS_RELAY_LISTEN ?? "127.0.0.1:7781").split(":");
const MAX_PENDING = 200;

/** serverId마다 한 세션: 붙은 소켓과 데몬 데이터 소켓이 아직 없을 때 쌓아 둔 프레임 */
const sessions = new Map();

function session(serverId) {
  let s = sessions.get(serverId);
  if (!s) {
    s = { sockets: new Set(), pending: new Map() };
    sessions.set(serverId, s);
  }
  return s;
}

function tagged(s, tag) {
  return [...s.sockets].filter((ws) => ws.tags.includes(tag) && ws.readyState === 1);
}

function log(...args) {
  console.log(new Date().toISOString(), ...args);
}

function connectedIds(s) {
  const out = new Set();
  for (const ws of s.sockets) if (ws.meta.role === "client" && ws.meta.connectionId) out.add(ws.meta.connectionId);
  return [...out];
}

function notifyControls(s, message) {
  const text = JSON.stringify(message);
  for (const ws of tagged(s, "server-control")) {
    try {
      ws.send(text);
    } catch {
      ws.close(1011, "Control send failed");
    }
  }
}

function buffer(s, connectionId, data, isBinary) {
  const list = s.pending.get(connectionId) ?? [];
  list.push({ data, isBinary });
  if (list.length > MAX_PENDING) list.splice(0, list.length - MAX_PENDING);
  s.pending.set(connectionId, list);
}

function flush(s, connectionId, ws) {
  const list = s.pending.get(connectionId);
  if (!list) return;
  s.pending.delete(connectionId);
  for (const f of list) ws.send(f.data, { binary: f.isBinary });
}

function nudge(s, connectionId) {
  // 기기가 붙었는데 데몬의 데이터 소켓이 오지 않으면 동기화를 다시 알리고, 그래도 없으면 데몬 제어 소켓을 닫아 다시 붙게 한다
  setTimeout(() => {
    if (!tagged(s, `client:${connectionId}`).length || tagged(s, `server:${connectionId}`).length) return;
    notifyControls(s, { type: "sync", connectionIds: connectedIds(s) });
    setTimeout(() => {
      if (!tagged(s, `client:${connectionId}`).length || tagged(s, `server:${connectionId}`).length) return;
      for (const ws of tagged(s, "server-control")) ws.close(1011, "Control unresponsive");
    }, 5_000);
  }, 10_000);
}

const server = http.createServer((req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "content-type": "text/plain" });
    res.end("ok");
    return;
  }
  res.writeHead(426, { "content-type": "text/plain" });
  res.end("Expected WebSocket upgrade");
});

const wss = new WebSocketServer({ noServer: true, maxPayload: 64 * 1024 * 1024 });

server.on("upgrade", (req, socket, head) => {
  const url = new URL(req.url ?? "/", "http://relay");
  const role = url.searchParams.get("role");
  const serverId = url.searchParams.get("serverId");
  const v = (url.searchParams.get("v") ?? "1").trim() || "1";
  const connectionId = (url.searchParams.get("connectionId") ?? "").trim();
  if (url.pathname !== "/ws" || (role !== "server" && role !== "client") || !serverId || (v !== "1" && v !== "2")) {
    socket.write("HTTP/1.1 400 Bad Request\r\n\r\n");
    socket.destroy();
    return;
  }
  wss.handleUpgrade(req, socket, head, (ws) => attach(ws, { role, serverId, v, connectionId }));
});

function attach(ws, { role, serverId, v, connectionId }) {
  // 판(v1·v2)마다 따로 둔다(Cloudflare 구현의 relay-v<판>:<serverId>)
  const s = session(`${v}:${serverId}`);
  ws.alive = true;
  ws.on("pong", () => (ws.alive = true));
  if (v === "1") {
    for (const old of tagged(s, role)) old.close(1008, "Replaced by new connection");
    ws.tags = [role];
    ws.meta = { role, version: "1", connectionId: null };
  } else {
    const resolved = role === "client" && !connectionId ? `conn_${randomUUID().replace(/-/g, "").slice(0, 16)}` : connectionId;
    const isControl = role === "server" && !resolved;
    const isData = role === "server" && !!resolved;
    if (isControl) for (const old of tagged(s, "server-control")) old.close(1008, "Replaced by new connection");
    if (isData) for (const old of tagged(s, `server:${resolved}`)) old.close(1008, "Replaced by new connection");
    ws.tags = role === "client" ? ["client", `client:${resolved}`] : isControl ? ["server-control"] : ["server", `server:${resolved}`];
    ws.meta = { role, version: "2", connectionId: resolved || null };
    log(`v2:${role}${isControl ? "(control)" : `(${resolved})`} ${serverId.slice(0, 8)}`);
    if (role === "client") {
      notifyControls(s, { type: "connected", connectionId: resolved });
      nudge(s, resolved);
    }
    if (isControl) ws.send(JSON.stringify({ type: "sync", connectionIds: connectedIds(s) }));
    if (isData) setImmediate(() => flush(s, resolved, ws));
  }
  s.sockets.add(ws);

  ws.on("message", (data, isBinary) => {
    const m = ws.meta;
    if (m.version === "1") {
      for (const t of tagged(s, m.role === "server" ? "client" : "server")) t.send(data, { binary: isBinary });
      return;
    }
    if (!m.connectionId) {
      // 제어 소켓의 옛 JSON ping
      if (!isBinary) {
        try {
          if (JSON.parse(data.toString()).type === "ping") ws.send(JSON.stringify({ type: "pong", ts: Date.now() }));
        } catch {}
      }
      return;
    }
    if (m.role === "client") {
      const servers = tagged(s, `server:${m.connectionId}`);
      if (!servers.length) return buffer(s, m.connectionId, data, isBinary);
      for (const t of servers) t.send(data, { binary: isBinary });
      return;
    }
    for (const t of tagged(s, `client:${m.connectionId}`)) t.send(data, { binary: isBinary });
  });

  ws.on("close", (code, reason) => {
    s.sockets.delete(ws);
    const m = ws.meta;
    if (m.version === "2" && m.connectionId) {
      if (m.role === "client") {
        // 그 연결의 기기가 모두 떠나면 데몬의 데이터 소켓도 닫는다
        if (!tagged(s, `client:${m.connectionId}`).length) {
          s.pending.delete(m.connectionId);
          notifyControls(s, { type: "disconnected", connectionId: m.connectionId });
          for (const t of tagged(s, `server:${m.connectionId}`)) t.close(1001, "Client disconnected");
        }
      } else {
        for (const t of tagged(s, `client:${m.connectionId}`)) t.close(1012, "Server disconnected");
      }
    }
    if (!s.sockets.size) sessions.delete(`${m.version}:${serverId}`);
    log(`close ${m.role}${m.connectionId ? `(${m.connectionId})` : ""} ${code} ${reason}`);
  });
  ws.on("error", () => {});
}

// 끊긴 소켓을 걸러 낸다
setInterval(() => {
  for (const s of sessions.values())
    for (const ws of s.sockets) {
      if (ws.alive === false) {
        ws.terminate();
        continue;
      }
      ws.alive = false;
      ws.ping();
    }
}, 30_000);

server.listen(Number(port), host, () => log(`apis-relay listening on ${host}:${port}`));
