import { execFileSync } from "node:child_process";
import { mkdtempSync, realpathSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { afterEach, describe, expect, it } from "vitest";
import pino from "pino";
import { CheckoutSession } from "./checkout-session.js";
import { createGitHubService } from "../../../services/github-service.js";
import type { SessionOutboundMessage } from "../../messages.js";
import { createNoopWorkspaceGitService } from "../../test-utils/workspace-git-service-stub.js";

function git(cwd: string, ...args: string[]): string {
  return execFileSync("git", args, { cwd, encoding: "utf8" }).trim();
}

const repos: string[] = [];
afterEach(() => {
  for (const r of repos.splice(0)) rmSync(r, { recursive: true, force: true });
});

function makeRepo(): string {
  const repo = realpathSync(mkdtempSync(join(tmpdir(), "delete-branch-")));
  repos.push(repo);
  git(repo, "init", "-q", "-b", "main");
  git(repo, "config", "user.email", "t@t");
  git(repo, "config", "user.name", "t");
  writeFileSync(join(repo, "a.txt"), "a\n");
  git(repo, "add", ".");
  git(repo, "commit", "-qm", "init");
  return repo;
}

function makeSession() {
  const emitted: SessionOutboundMessage[] = [];
  const reasons: string[] = [];
  const checkout = new CheckoutSession({
    host: {
      emit: (msg) => emitted.push(msg),
      emitWorkspaceUpdateForCwd: async () => {},
      handleWorkspaceGitBranchSnapshot: () => {},
      renameCurrentBranch: async (_cwd, branch) => ({
        previousBranch: null,
        currentBranch: branch,
      }),
    },
    gitMutation: {
      notifyGitMutation: async (_cwd, reason) => {
        reasons.push(reason);
      },
      checkoutExistingBranch: async () => ({ source: "local" }),
    },
    workspaceGitService: createNoopWorkspaceGitService(),
    github: createGitHubService(),
    checkoutDiffManager: {
      readCommitFile: async () => null,
      read: async (p) => ({ cwd: p.cwd, files: [], error: null }),
      subscribe: async (p) => ({
        initial: { cwd: p.cwd, files: [], error: null },
        unsubscribe: () => {},
      }),
    },
    gitMetadataGenerator: {
      generateCommitMessage: async () => "",
      generatePullRequestText: async () => ({ title: "", body: "" }),
    },
    paseoHome: "/tmp/paseo-home",
    worktreesRoot: undefined,
    logger: pino({ level: "silent" }),
  } as ConstructorParameters<typeof CheckoutSession>[0]);
  return { checkout, emitted, reasons };
}

describe("checkout.delete_branch", () => {
  it("deletes a branch that is merged into the checked-out branch", async () => {
    const repo = makeRepo();
    git(repo, "branch", "done");
    const { checkout, emitted, reasons } = makeSession();

    await checkout.handleCheckoutDeleteBranchRequest({
      type: "checkout.delete_branch.request",
      cwd: repo,
      branch: "done",
      requestId: "r1",
    });

    expect(emitted).toEqual([
      {
        type: "checkout.delete_branch.response",
        payload: { cwd: repo, branch: "done", success: true, error: null, requestId: "r1" },
      },
    ]);
    expect(git(repo, "branch", "--list", "done")).toBe("");
    expect(reasons).toEqual(["delete-branch"]);
  });

  it("keeps a branch with unmerged commits", async () => {
    const repo = makeRepo();
    git(repo, "checkout", "-q", "-b", "wip");
    writeFileSync(join(repo, "b.txt"), "b\n");
    git(repo, "add", ".");
    git(repo, "commit", "-qm", "wip");
    git(repo, "checkout", "-q", "main");
    const { checkout, emitted } = makeSession();

    await checkout.handleCheckoutDeleteBranchRequest({
      type: "checkout.delete_branch.request",
      cwd: repo,
      branch: "wip",
      requestId: "r2",
    });

    const response = emitted[0];
    expect(response?.type).toBe("checkout.delete_branch.response");
    expect(response?.type === "checkout.delete_branch.response" && response.payload.success).toBe(
      false,
    );
    expect(git(repo, "branch", "--list", "wip")).toContain("wip");
  });

  it("deletes a branch merged into mergedInto while another branch is checked out", async () => {
    const repo = makeRepo();
    git(repo, "checkout", "-q", "-b", "feature");
    writeFileSync(join(repo, "c.txt"), "c\n");
    git(repo, "add", ".");
    git(repo, "commit", "-qm", "feature");
    git(repo, "checkout", "-q", "main");
    git(repo, "merge", "-q", "feature");
    git(repo, "checkout", "-q", "-b", "elsewhere", "HEAD~1");
    const { checkout, emitted } = makeSession();

    await checkout.handleCheckoutDeleteBranchRequest({
      type: "checkout.delete_branch.request",
      cwd: repo,
      branch: "feature",
      mergedInto: "main",
      requestId: "r4",
    });

    const response = emitted[0];
    expect(response?.type === "checkout.delete_branch.response" && response.payload.success).toBe(
      true,
    );
    expect(git(repo, "branch", "--list", "feature")).toBe("");
  });

  it("keeps a branch that is not merged into mergedInto", async () => {
    const repo = makeRepo();
    git(repo, "checkout", "-q", "-b", "feature");
    writeFileSync(join(repo, "c.txt"), "c\n");
    git(repo, "add", ".");
    git(repo, "commit", "-qm", "feature");
    const { checkout, emitted } = makeSession();

    await checkout.handleCheckoutDeleteBranchRequest({
      type: "checkout.delete_branch.request",
      cwd: repo,
      branch: "feature",
      mergedInto: "main",
      requestId: "r5",
    });

    const response = emitted[0];
    expect(response?.type === "checkout.delete_branch.response" && response.payload.success).toBe(
      false,
    );
    expect(git(repo, "branch", "--list", "feature")).toContain("feature");
  });

  it("rejects a branch name that could be read as an option", async () => {
    const repo = makeRepo();
    const { checkout, emitted } = makeSession();

    await checkout.handleCheckoutDeleteBranchRequest({
      type: "checkout.delete_branch.request",
      cwd: repo,
      branch: "-D",
      requestId: "r3",
    });

    const response = emitted[0];
    expect(response?.type === "checkout.delete_branch.response" && response.payload.success).toBe(
      false,
    );
  });
});
