import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { lstatSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, symlinkSync } from "node:fs";
import { homedir, tmpdir } from "node:os";
import path from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

const extensionsDir = fileURLToPath(new URL("../../agent/extensions/", import.meta.url));

const pinnedVersion = JSON.parse(readFileSync(new URL("../package.json", import.meta.url), "utf8")).devDependencies[
	"@earendil-works/pi-coding-agent"
];

function repoOwnedExtensions() {
	return readdirSync(extensionsDir).filter((name) => !lstatSync(path.join(extensionsDir, name)).isSymbolicLink());
}

function isolatedAgentDir(t) {
	const agentDir = mkdtempSync(path.join(tmpdir(), "pi-load-check-"));
	t.after(() => rmSync(agentDir, { recursive: true, force: true }));
	mkdirSync(path.join(agentDir, "extensions"));
	for (const name of repoOwnedExtensions()) {
		symlinkSync(path.join(extensionsDir, name), path.join(agentDir, "extensions", name));
	}
	return agentDir;
}

function piWithoutCredentials(args, agentDir) {
	const env = { PATH: process.env.PATH, HOME: homedir(), PI_OFFLINE: "1" };
	if (agentDir) env.PI_CODING_AGENT_DIR = agentDir;
	const result = spawnSync("pi", args, { env, cwd: agentDir ?? tmpdir(), encoding: "utf8", timeout: 60_000 });
	assert.equal(result.error, undefined);
	assert.equal(result.status, 0, result.stderr);
	return result.stdout + result.stderr;
}

test("the installed PI is the version the extensions are typechecked against", () => {
	assert.equal(piWithoutCredentials(["--version"]).trim(), pinnedVersion);
});

test("every repo extension loads in the installed PI", (t) => {
	const output = piWithoutCredentials(["--offline", "--no-session", "--list-models"], isolatedAgentDir(t));
	assert.doesNotMatch(output, /Failed to load extension/);
});
