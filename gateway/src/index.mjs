// Minimal gateway scaffold (Cloudflare-Workers-style fetch handler; adapt to Firebase/Supabase as needed).
// Responsibilities: verify entitlement, inject server-side system prompt, call Claude,
// guard the output, debit credits, never log record content.
import { checkOutput, CORRECTIVE_MESSAGE, SAFE_FALLBACK } from "./guard.mjs";
import { SYSTEM_PROMPT_TEMPLATE } from "./prompt.generated.mjs";

const REPORT_TYPES = new Set(["records_summary", "explainer", "agent_questions"]);
const MAX_RECORD_CHARS = 400_000; // hard cap on input size

export function renderSystemPrompt({ financialYear, reportType, atoReferenceBlock }) {
  return SYSTEM_PROMPT_TEMPLATE
    .replaceAll("{{financial_year}}", financialYear)
    .replaceAll("{{report_type}}", reportType)
    .replaceAll("{{ato_reference_block}}", atoReferenceBlock);
}

async function callClaude({ apiKey, model, system, messages }) {
  const res = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "x-api-key": apiKey,
      "anthropic-version": "2023-06-01",
      "content-type": "application/json",
    },
    body: JSON.stringify({ model, max_tokens: 4096, system, messages }),
  });
  if (!res.ok) throw new Error(`upstream_${res.status}`);
  const data = await res.json();
  return data.content.filter((b) => b.type === "text").map((b) => b.text).join("\n");
}

export default {
  async fetch(request, env) {
    if (request.method !== "POST") return new Response("Method not allowed", { status: 405 });

    // TODO(phase-3): verify App Store / Play entitlement or anonymous-account token here.
    // TODO(phase-4): atomically debit one credit; refund on upstream failure.

    const body = await request.json().catch(() => null);
    if (!body || !REPORT_TYPES.has(body.reportType) || typeof body.records !== "string")
      return new Response("Bad request", { status: 400 });
    if (body.records.length > MAX_RECORD_CHARS) return new Response("Too large", { status: 413 });

    const system = renderSystemPrompt({
      financialYear: body.financialYear ?? "unknown",
      reportType: body.reportType,
      atoReferenceBlock: env.ATO_REFERENCE_BLOCK ?? "<ato_reference as_at=\"none\"></ato_reference>",
    });
    const userTurn = `<records>\n${body.records}\n</records>\n${body.question ?? ""}`;
    const messages = [{ role: "user", content: userTurn }];
    const args = { apiKey: env.ANTHROPIC_API_KEY, model: env.MODEL ?? "claude-sonnet-5-5", system };

    let text = await callClaude({ ...args, messages });
    let verdict = checkOutput(text);
    if (!verdict.ok) {
      text = await callClaude({
        ...args,
        messages: [...messages, { role: "assistant", content: text }, { role: "user", content: CORRECTIVE_MESSAGE }],
      });
      verdict = checkOutput(text);
      if (!verdict.ok) text = SAFE_FALLBACK; // log only the pattern ids, never the content
    }
    return Response.json({ report: text, guardPassed: verdict.ok });
  },
};
