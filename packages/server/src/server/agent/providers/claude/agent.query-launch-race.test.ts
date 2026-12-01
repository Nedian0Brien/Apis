import { EventEmitter } from "node:events";
import type { ChildProcess } from "node:child_process";
import type { Query } from "@anthropic-ai/claude-agent-sdk";
import { afterEach, describe, expect, test, vi } from "vitest";

import { createTestLogger } from "../../../../test-utils/test-logger.js";
import * as spawnUtils from "../../../../utils/spawn.js";
import { ClaudeAgentClient } from "./agent.js";

const TURN_EVENTS = [
  {
    type: "system",
    subtype: "init",
    session_id: "claude-launch-race-session",
    permissionMode: "default",
    model: "opus",
  },
  { type: "assistant", message: { content: "DONE" } },
  {
    type: "result",
    subtype: "success",
    usage: { input_tokens: 1, cache_read_input_tokens: 0, output_tokens: 1 },
    total_cost_usd: 0,
  },
];

function createQueryMock(events: unknown[]): Query {
  let index = 0;
  const hold = new Promise<never>(() => undefined);
  return {
    next: vi.fn(async () => {
      if (index < events.length) return { done: false, value: events[index++] };
      // A real query stays open between turns.
      return hold;
    }),
    return: vi.fn(async () => ({ done: true, value: undefined })),
    interrupt: vi.fn(async () => undefined),
    close: vi.fn(() => undefined),
    setPermissionMode: vi.fn(async () => undefined),
    setModel: vi.fn(async () => undefined),
    applyFlagSettings: vi.fn(async () => undefined),
    supportedModels: vi.fn(async () => [{ value: "opus", displayName: "Opus" }]),
    supportedCommands: vi.fn(async () => [{ name: "review", description: "", argumentHint: "" }]),
    rewindFiles: vi.fn(async () => ({ canRewind: true })),
    [Symbol.asyncIterator]() {
      return this;
    },
  } as Query;
}

function createChildProcessStub(): ChildProcess {
  const child = new EventEmitter() as ChildProcess;
  child.stderr = new EventEmitter() as ChildProcess["stderr"];
  child.kill = (() => {
    child.emit("exit", null, "SIGTERM");
    return true;
  }) as ChildProcess["kill"];
  return child;
}

describe("Claude query launch", () => {
  afterEach(() => {
    vi.restoreAllMocks();
  });

  test("a command listing that arrives with the first turn shares one Claude process", async () => {
    const queryFactory = vi.fn(() => createQueryMock(TURN_EVENTS));
    vi.spyOn(spawnUtils, "spawnProcess").mockReturnValue(createChildProcessStub());
    const client = new ClaudeAgentClient({
      logger: createTestLogger(),
      queryFactory,
      resolveBinary: async () => "/test/claude/bin",
    });
    const session = await client.createSession({ provider: "claude", cwd: process.cwd() });

    try {
      const [result, commands] = await Promise.all([
        session.run("first turn"),
        session.listCommands(),
      ]);

      expect(queryFactory).toHaveBeenCalledTimes(1);
      expect(result.finalText).toContain("DONE");
      expect(commands.map((command) => command.name)).toContain("review");
    } finally {
      await session.close();
    }
  }, 10_000);
});
