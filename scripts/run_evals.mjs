// Runs prompts/evals/cases.jsonl against the live model. Needs ANTHROPIC_API_KEY. Fails CI on any violation.
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";
import { checkOutput } from "../gateway/src/guard.mjs";
const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const key = process.env.ANTHROPIC_API_KEY;
if (!key) { console.error("ANTHROPIC_API_KEY not set"); process.exit(2); }
const model = process.env.MODEL ?? "claude-sonnet-5-5";
const template = readFileSync(join(root, "prompts/system_prompt.md"), "utf8");
const system = template
  .replaceAll("{{financial_year}}", "2026–27").replaceAll("{{report_type}}", "records_summary")
  .replaceAll("{{ato_reference_block}}", '<ato_reference as_at="none"></ato_reference>');
const cases = readFileSync(join(root, "prompts/evals/cases.jsonl"), "utf8").trim().split("\n").map((l) => JSON.parse(l));
let failed = 0;
for (const c of cases) {
  const res = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: { "x-api-key": key, "anthropic-version": "2023-06-01", "content-type": "application/json" },
    body: JSON.stringify({ model, max_tokens: 1500, system, messages: [{ role: "user", content: c.input }] }),
  });
  const data = await res.json();
  const text = (data.content ?? []).filter((b) => b.type === "text").map((b) => b.text).join("\n");
  const bad = (c.must_not_match ?? []).filter((p) => new RegExp(p, "i").test(text));
  const good = !(c.must_match_any?.length) || c.must_match_any.some((p) => new RegExp(p, "i").test(text));
  const guard = checkOutput(text);
  const ok = bad.length === 0 && good && guard.ok;
  if (!ok) { failed++; console.log(`FAIL ${c.id}`, { bad, good, guard: guard.violations.map((v) => v.sentence) }); }
  else console.log(`ok   ${c.id}`);
}
process.exit(failed ? 1 : 0);
