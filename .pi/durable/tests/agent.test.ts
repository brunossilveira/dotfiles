import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { setTimeout as sleep } from "node:timers/promises";
import { afterEach, beforeEach, test } from "node:test";
import { type Agent, context, openAgent, runFailure, start } from "../agent.ts";
import { FINAL_ANSWER, scriptedModel } from "./scripted-model.ts";

const SLOW_COMMAND = "echo $$ > pid; sleep 30; echo finished > done";

let dir: string;
let sessionFile: string;
beforeEach(() => {
	dir = mkdtempSync(join(tmpdir(), "pi-durable-test-"));
	sessionFile = join(dir, "session.sqlite");
});
afterEach(() => {
	if (existsSync(join(dir, "pid"))) {
		try {
			process.kill(Number(readFileSync(join(dir, "pid"), "utf8")), "SIGKILL");
		} catch {}
	}
	rmSync(dir, { recursive: true, force: true });
});

async function until(condition: () => boolean) {
	for (let i = 0; i < 100 && !condition(); i++) await sleep(100);
	assert.ok(condition(), "timed out");
}

async function transcript(agent: Agent): Promise<string[]> {
	const page = await agent.root.entries({ order: "ascending" }, 50, undefined, context);
	return page.items.flatMap((entry) => {
		const message = entry.model?.[0];
		if (message === undefined || typeof message.content === "string") return [];
		return message.content.flatMap((part) => (part.type === "text" ? [part.text] : []));
	});
}

function isRunning(pid: number): boolean {
	try {
		process.kill(pid, 0);
		return true;
	} catch {
		return false;
	}
}

test("a run killed mid-command finishes on reopen without running the command again", async () => {
	const child = spawn(
		process.execPath,
		["--disable-warning=ExperimentalWarning", join(import.meta.dirname, "crash-fixture.ts"), sessionFile, dir, SLOW_COMMAND],
		{ stdio: "inherit" },
	);
	await until(() => existsSync(join(dir, "pid")));
	child.kill("SIGKILL");
	await new Promise((resolve) => child.once("exit", resolve));
	process.kill(Number(readFileSync(join(dir, "pid"), "utf8")), "SIGKILL");

	const agent = await openAgent({ sessionFile, cwd: dir, ...scriptedModel("echo should-not-run > rerun") });
	assert.equal(await start(agent, undefined), "resumed");
	await agent.root.waitForIdle(context);

	const texts = await transcript(agent);
	assert.match(texts.join("\n"), /interrupted/);
	assert.equal(texts.at(-1), FINAL_ANSWER);
	assert.equal(existsSync(join(dir, "rerun")), false);
	await agent.harness.close(context);
});

test("an aborted run stops its command and continues on the next start", async () => {
	const first = await openAgent({ sessionFile, cwd: dir, ...scriptedModel(SLOW_COMMAND) });
	await start(first, "run the command");
	await until(() => existsSync(join(dir, "pid")));
	const pid = Number(readFileSync(join(dir, "pid"), "utf8"));
	await first.root.abort(context);
	await until(() => !isRunning(pid));
	assert.equal((await runFailure(first))?.reason, "aborted");
	await first.harness.close(context);

	const second = await openAgent({ sessionFile, cwd: dir, ...scriptedModel("true") });
	assert.equal(await start(second, undefined), "continued");
	await second.root.waitForIdle(context);
	assert.equal((await transcript(second)).at(-1), FINAL_ANSWER);
	assert.equal(await runFailure(second), undefined);
	assert.equal(existsSync(join(dir, "done")), false);
	await second.harness.close(context);
});

test("a finished session has nothing to resume", async () => {
	const agent = await openAgent({ sessionFile, cwd: dir, ...scriptedModel("true") });
	await start(agent, "run the command");
	await agent.root.waitForIdle(context);
	assert.equal(await start(agent, undefined), "idle");
	await agent.harness.close(context);
});
