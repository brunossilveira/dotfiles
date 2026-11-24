import { readFileSync } from "node:fs";
import { BACKGROUND_CONTEXT } from "@earendil-works/chord/context";
import type { Models } from "@earendil-works/pi-ai/models";
import {
	type Conversation,
	createRegistry,
	defineExtension,
	Harness,
	LiveDoc,
	type ModelRef,
	type Report,
	section,
} from "@earendil-works/pi-durable";
import { NodeExecutionEnv } from "@earendil-works/pi-durable/env/node";
import { openNodeSqliteStorage } from "@earendil-works/pi-durable/storage/sqlite/node";
import { CodingTools } from "@earendil-works/pi-durable/tools";

export const context = BACKGROUND_CONTEXT;

export type AgentOptions = {
	readonly sessionFile: string;
	readonly cwd: string;
	readonly models: Models;
	readonly model: ModelRef;
	readonly instructionsFile?: string;
	readonly onReport?: (report: Report) => void;
};

export type Agent = { readonly harness: Harness; readonly root: Conversation };

export type Start = "submitted" | "resumed" | "continued" | "idle";

function readIfPresent(file: string | undefined): string | undefined {
	if (file === undefined) return undefined;
	try {
		return readFileSync(file, "utf8");
	} catch {
		return undefined;
	}
}

export async function openAgent(options: AgentOptions): Promise<Agent> {
	const registry = createRegistry();
	registry.install(CodingTools);
	registry.install(
		defineExtension({
			name: "dotfiles",
			sections: [
				section("preamble", () => "You are a coding agent. Use the tools to inspect and change the project.", { tag: false }),
				section("cwd", (input) => input.env?.cwd),
				section("agents-md", () => readIfPresent(options.instructionsFile)),
			],
		}),
	);
	const storage = await openNodeSqliteStorage(options.sessionFile);
	const harness = await Harness.open(
		storage,
		{
			models: options.models,
			registry,
			env: ({ cwd }) => new NodeExecutionEnv({ cwd: cwd ?? options.cwd }),
			onReport: options.onReport,
		},
		context,
	);
	const root = await harness.root(context, { agent: { cwd: options.cwd } });
	await root.configure({ model: options.model }, context);
	return { harness, root };
}

/**
 * A prompt queues behind any interrupted work. Without one, work a crash left pending resumes, and a run that ended
 * without an answer (aborted, model error) continues from where it stopped.
 */
export async function start({ harness, root }: Agent, prompt: string | undefined): Promise<Start> {
	if (prompt !== undefined) {
		await root.submit({ type: "input", content: prompt }, context);
		return "submitted";
	}
	if ((await harness.inspect(context)).tasks.length > 0) {
		harness.resume();
		return "resumed";
	}
	if ((await harness.snapshot(LiveDoc, root.id, context))?.runFailure !== undefined) {
		await root.submit({ type: "continue" }, context);
		return "continued";
	}
	return "idle";
}

export async function runFailure({ harness, root }: Agent) {
	return (await harness.snapshot(LiveDoc, root.id, context))?.runFailure;
}
