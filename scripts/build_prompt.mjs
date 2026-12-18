// Generates gateway/src/prompt.generated.mjs from prompts/system_prompt.md (comment header lines stripped).
import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const raw = readFileSync(join(root, "prompts/system_prompt.md"), "utf8");
const body = raw.split("\n").filter((l) => !l.startsWith("# Placeholders") && !l.startsWith("# The user's records") && !l.startsWith("# without re-running")).join("\n");
writeFileSync(join(root, "gateway/src/prompt.generated.mjs"), `export const SYSTEM_PROMPT_TEMPLATE = ${JSON.stringify(body)};\n`);
console.log("prompt.generated.mjs written");
