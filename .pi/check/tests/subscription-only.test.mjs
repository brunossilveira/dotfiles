import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { mkdirSync, mkdtempSync, rmSync, symlinkSync, writeFileSync } from "node:fs";
import http from "node:http";
import { homedir, tmpdir } from "node:os";
import path from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import { blockPayPerUseRequest, payPerUseProviders } from "../../agent/extensions/subscription-only.ts";

const extension = fileURLToPath(new URL("../../agent/extensions/subscription-only.ts", import.meta.url));

const reply = [
	{ choices: [{ index: 0, delta: { role: "assistant", content: "OK" }, finish_reason: null }] },
	{ choices: [{ index: 0, delta: {}, finish_reason: "stop" }] },
]
	.map((chunk) => `data: ${JSON.stringify({ id: "mock", object: "chat.completion.chunk", model: "mock", ...chunk })}\n\n`)
	.join("")
	.concat("data: [DONE]\n\n");

async function apiKeyProvider(t) {
	const requests = [];
	const server = http.createServer((request, response) => {
		requests.push(request.url);
		request.resume();
		response.writeHead(200, { "content-type": "text/event-stream" });
		response.end(reply);
	});
	server.listen(0, "127.0.0.1");
	await once(server, "listening");
	t.after(() => server.close());
	return { requests, baseUrl: `http://127.0.0.1:${server.address().port}/v1` };
}

function agentDirWithApiKeyProvider(t, baseUrl, extensions) {
	const agentDir = mkdtempSync(path.join(tmpdir(), "pi-subscription-only-"));
	t.after(() => rmSync(agentDir, { recursive: true, force: true }));
	mkdirSync(path.join(agentDir, "extensions"));
	for (const file of extensions) symlinkSync(file, path.join(agentDir, "extensions", path.basename(file)));
	writeFileSync(
		path.join(agentDir, "models.json"),
		JSON.stringify({
			providers: {
				local: {
					baseUrl,
					apiKey: "not-a-real-key",
					api: "openai-completions",
					models: [{ id: "mock", contextWindow: 8192, maxTokens: 1024 }],
				},
			},
		}),
	);
	return agentDir;
}

async function promptApiKeyModel(agentDir) {
	const child = spawn(
		"pi",
		["-p", "hi", "--model", "local/mock", "--offline", "--no-session", "--no-tools", "--no-context-files", "--no-skills"],
		{
			cwd: agentDir,
			env: { PATH: process.env.PATH, HOME: homedir(), PI_CODING_AGENT_DIR: agentDir, PI_OFFLINE: "1" },
			stdio: ["ignore", "pipe", "pipe"],
			timeout: 60_000,
		},
	);
	let output = "";
	child.stdout.on("data", (chunk) => (output += chunk));
	child.stderr.on("data", (chunk) => (output += chunk));
	await once(child, "close");
	return output;
}

test("an API-key provider answers when the extension is not loaded", async (t) => {
	const provider = await apiKeyProvider(t);
	const output = await promptApiKeyModel(agentDirWithApiKeyProvider(t, provider.baseUrl, []));
	assert.equal(provider.requests.length, 1, output);
	assert.match(output, /OK/);
});

test("no request reaches an API-key provider when the extension is loaded", async (t) => {
	const provider = await apiKeyProvider(t);
	const output = await promptApiKeyModel(agentDirWithApiKeyProvider(t, provider.baseUrl, [extension]));
	assert.deepEqual(provider.requests, [], output);
});

test("only providers signed in with an account are kept", () => {
	const models = [
		{ provider: "plan", id: "a" },
		{ provider: "plan", id: "b" },
		{ provider: "api-key", id: "c" },
		{ provider: "cloud-credentials", id: "d" },
	];
	const registry = { getAll: () => models, isUsingOAuth: (model) => model.provider === "plan" };
	assert.deepEqual(payPerUseProviders(registry), ["api-key", "cloud-credentials"]);
});

function requestContext({ isUsingOAuth, notify = () => {} }) {
	const ctx = {
		aborted: false,
		hasUI: true,
		model: { provider: "some-provider", id: "some-model" },
		modelRegistry: { isUsingOAuth },
		ui: { notify },
		abort: () => (ctx.aborted = true),
	};
	return ctx;
}

test("a request on a signed-in plan goes through untouched", () => {
	const ctx = requestContext({ isUsingOAuth: () => true });
	assert.equal(blockPayPerUseRequest(ctx), undefined);
	assert.equal(ctx.aborted, false);
});

test("a request is aborted when the credential cannot be classified", () => {
	const ctx = requestContext({
		isUsingOAuth: () => {
			throw new Error("registry unavailable");
		},
	});
	assert.equal(blockPayPerUseRequest(ctx), null);
	assert.equal(ctx.aborted, true);
});

test("a request is already aborted when reporting the block fails", () => {
	const ctx = requestContext({
		isUsingOAuth: () => false,
		notify: () => {
			throw new Error("no UI");
		},
	});
	assert.throws(() => blockPayPerUseRequest(ctx), /no UI/);
	assert.equal(ctx.aborted, true);
});
