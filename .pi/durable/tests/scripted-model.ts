import { createModels } from "@earendil-works/pi-ai/models";
import { fauxAssistantMessage, fauxProvider, fauxText, fauxToolCall } from "@earendil-works/pi-ai/providers/faux";
import type { AgentOptions } from "../agent.ts";

export const FINAL_ANSWER = "FINAL";

/** A model that runs `command` once, then answers FINAL_ANSWER after it sees any tool result. */
export function scriptedModel(command: string): Pick<AgentOptions, "models" | "model"> {
	const faux = fauxProvider();
	faux.setResponses(
		Array.from({ length: 10 }, () => (transcript) =>
			transcript.messages.some((message) => message.role === "toolResult")
				? fauxAssistantMessage([fauxText(FINAL_ANSWER)])
				: fauxAssistantMessage([fauxToolCall("bash", { command }, { id: "call-1" })], { stopReason: "toolUse" }),
		),
	);
	const models = createModels();
	models.setProvider(faux.provider);
	return { models, model: { provider: "faux", modelId: "faux-1" } };
}
