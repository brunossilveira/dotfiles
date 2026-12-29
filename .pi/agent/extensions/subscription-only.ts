/**
 * Subscription Only Extension
 *
 * Keeps PI on plans that are signed in with an account (`/login`, or
 * `pi auth login <provider>`). A provider reached through an API key or cloud
 * credentials found in the environment is pay-per-use: its models are removed
 * from the registry at session start, and a request to it is aborted.
 *
 * A plan signed into during a session shows its models after a restart.
 */

import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

type ModelRegistry = ExtensionContext["modelRegistry"];

export function payPerUseProviders(registry: ModelRegistry): string[] {
	const sampleModelByProvider = new Map(registry.getAll().map((model) => [model.provider, model]));
	return [...sampleModelByProvider.values()]
		.filter((model) => !registry.isUsingOAuth(model))
		.map((model) => model.provider);
}

function onSubscription(ctx: ExtensionContext): boolean {
	try {
		return ctx.model !== undefined && ctx.modelRegistry.isUsingOAuth(ctx.model);
	} catch {
		return false;
	}
}

// PI still sends the request when this handler throws, so abort before reporting.
export function blockPayPerUseRequest(ctx: ExtensionContext): null | undefined {
	if (onSubscription(ctx)) return undefined;

	ctx.abort();
	const blocked = `Blocked ${ctx.model?.provider ?? "an unknown provider"}: it is not signed in with a subscription plan. Run /login.`;
	if (ctx.hasUI) ctx.ui.notify(blocked, "error");
	else console.error(blocked);
	return null;
}

export default function (pi: ExtensionAPI) {
	pi.on("session_start", (_event, ctx) => {
		for (const provider of payPerUseProviders(ctx.modelRegistry)) {
			pi.registerProvider(provider, { models: [] });
		}
	});

	pi.on("before_provider_request", (_event, ctx) => blockPayPerUseRequest(ctx));
}
