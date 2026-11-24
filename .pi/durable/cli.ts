import { mkdirSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { parseArgs } from "node:util";
import type { Message } from "@earendil-works/pi-ai";
import { builtinModels } from "@earendil-works/pi-ai/providers/all";
import type { EntryRecord } from "@earendil-works/pi-durable";
import { context, openAgent, runFailure, start } from "./agent.ts";

const DEFAULT_MODEL = "amazon-bedrock/us.anthropic.claude-opus-5-5";
const SESSION_DIR = join(homedir(), ".pi", "agent", "durable-sessions");
const MAX_RESULT_CHARS = 2000;

const USAGE = `Usage: pi-durable [--session NAME] [--model PROVIDER/ID] [PROMPT...]

With a prompt: send it to the session and wait for the answer.
Without one: resume work a crash or Ctrl-C left unfinished.
The session defaults to one per working directory, stored in ${SESSION_DIR}.`;

function fail(message: string): never {
	console.error(message);
	process.exit(2);
}

function textOf(content: Message["content"]): string {
	if (typeof content === "string") return content;
	return content.map((part) => (part.type === "text" ? part.text : `[${part.type}]`)).join("");
}

function render(entry: EntryRecord): string | undefined {
	const message = entry.model?.[0];
	if (message === undefined || message.role === "system") return undefined;
	if (message.role === "user") return `> ${textOf(message.content)}`;
	if (message.role === "toolResult") {
		const text = textOf(message.content);
		return text.length > MAX_RESULT_CHARS ? `${text.slice(0, MAX_RESULT_CHARS)}\n[... truncated]` : text;
	}
	return message.content
		.flatMap((part) => {
			if (part.type === "text") return part.text === "" ? [] : [part.text];
			if (part.type === "toolCall") return [`[${part.name}] ${JSON.stringify(part.arguments)}`];
			return [];
		})
		.join("\n");
}

const { values, positionals } = parseArgs({
	allowPositionals: true,
	options: {
		session: { type: "string" },
		model: { type: "string", default: DEFAULT_MODEL },
		help: { type: "boolean", short: "h" },
	},
});
if (values.help) {
	console.log(USAGE);
	process.exit(0);
}

const slash = values.model.indexOf("/");
if (slash <= 0) fail(`--model must be PROVIDER/ID, got ${values.model}`);
const model = { provider: values.model.slice(0, slash), modelId: values.model.slice(slash + 1) };
const models = builtinModels();
if (models.getModel(model.provider, model.modelId) === undefined) fail(`Unknown model ${values.model}`);
if ((await models.checkAuth(model.provider)) === undefined) fail(`No credentials for provider ${model.provider}`);

const cwd = process.cwd();
const session = values.session ?? cwd.replace(/[^A-Za-z0-9]+/g, "-");
mkdirSync(SESSION_DIR, { recursive: true });

const agent = await openAgent({
	sessionFile: join(SESSION_DIR, `${session}.sqlite`),
	cwd,
	models,
	model,
	instructionsFile: join(homedir(), ".pi", "agent", "AGENTS.md"),
	onReport: (report) => console.error(`[${report.kind}]`, report.error),
});

const watch = await agent.root.watch(context);
let printed = watch.value.entries.at(-1)?.id ?? 0;
watch.start(async (call) => {
	if (call.kind !== "value") return;
	for (const entry of call.value.entries) {
		if (entry.id <= printed) continue;
		printed = entry.id;
		const text = render(entry);
		if (text) console.log(`${text}\n`);
	}
});

let interrupted = false;
process.on("SIGINT", () => {
	if (interrupted) process.exit(130);
	interrupted = true;
	console.error("\nStopping. Run pi-durable again in this directory to continue.");
	void agent.root.abort(context);
});

const started = await start(agent, positionals.length > 0 ? positionals.join(" ") : undefined);
if (started === "idle") console.error(`Nothing to resume in session ${session}.`);
await agent.root.waitForIdle(context);
await watch.stop();

const failure = await runFailure(agent);
await agent.harness.close(context);
if (failure !== undefined && failure.reason !== "aborted") {
	console.error(`Run ended without an answer: ${failure.reason}${failure.detail ? ` (${failure.detail})` : ""}`);
	process.exitCode = 1;
}
if (interrupted) process.exitCode = 130;
