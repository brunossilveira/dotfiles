import { registerHooks } from "node:module";

const checkPackage = new URL("./package.json", import.meta.url).href;

function isBarePackage(specifier) {
	return !/^(\.|\/|node:|file:)/.test(specifier);
}

registerHooks({
	resolve(specifier, context, nextResolve) {
		try {
			return nextResolve(specifier, context);
		} catch (error) {
			if (error.code !== "ERR_MODULE_NOT_FOUND" || !isBarePackage(specifier)) throw error;
			return nextResolve(specifier, { ...context, parentURL: checkPackage });
		}
	},
});
