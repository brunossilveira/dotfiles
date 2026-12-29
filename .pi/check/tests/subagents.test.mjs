import assert from "node:assert/strict";
import { existsSync, readFileSync } from "node:fs";
import { test } from "node:test";
import { getBuiltinModels } from "@earendil-works/pi-ai/providers/all";

const agentDir = new URL("../../agent/", import.meta.url);
const overridesByProvider = JSON.parse(readFileSync(new URL("subagents.json", agentDir), "utf8")).agentOverridesByProvider;

const roleOverrides = Object.entries(overridesByProvider).flatMap(([parentProvider, roles]) =>
	Object.entries(roles).map(([role, override]) => ({ parentProvider, role, ...override })),
);

function catalogHas(qualifiedModel) {
	const [provider, ...id] = qualifiedModel.split("/");
	return getBuiltinModels(provider).some((model) => model.id === id.join("/"));
}

test("every parent provider with role overrides exists in the pinned PI catalog", () => {
	for (const parentProvider of Object.keys(overridesByProvider)) {
		assert.ok(getBuiltinModels(parentProvider).length > 0, parentProvider);
	}
});

test("every role override names a model in the pinned PI catalog", () => {
	for (const { parentProvider, role, model } of roleOverrides) {
		assert.ok(catalogHas(model), `${parentProvider} ${role}: ${model}`);
	}
});

test("every role override belongs to an agent this repo defines", () => {
	for (const { role } of roleOverrides) {
		assert.ok(existsSync(new URL(`agents/${role}.md`, agentDir)), role);
	}
});

test("the reviewer never runs on the provider that wrote the change", () => {
	for (const { parentProvider, role, model } of roleOverrides) {
		if (role === "reviewer") assert.notEqual(model.split("/")[0], parentProvider, parentProvider);
	}
});
