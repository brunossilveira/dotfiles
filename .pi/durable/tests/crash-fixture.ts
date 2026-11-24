import { context, openAgent, start } from "../agent.ts";
import { scriptedModel } from "./scripted-model.ts";

const [sessionFile, cwd, command] = process.argv.slice(2);
const agent = await openAgent({ sessionFile, cwd, ...scriptedModel(command) });
await start(agent, "run the command");
await agent.root.waitForIdle(context);
