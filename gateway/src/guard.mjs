// Output guard: last line of defence behind the system prompt.
// Sentence-level regex check for advice/determination language. Sentences that
// clearly negate ("I can't say whether this is deductible") are exempt.

const BANNED = [
  /\byou (can|could|may|should|are able to|are entitled to) (claim|deduct)\b/i,
  /\b(is|are|would be|will be|should be) (fully |likely |probably |generally )?(tax[- ])?deductible\b/i,
  /\byour (estimated |expected |likely )?(tax )?(refund|liability|tax bill)\b/i,
  /\byou('ll| will) (get|receive|owe|pay)\b/i,
  /\bmaximi[sz]e (your )?(refund|deductions?|return)\b/i,
  /\beligible (for|to claim)\b/i,
  /\bi (recommend|advise|suggest) (that )?you (claim|deduct)\b/i,
  /\byour taxable income (is|of|will be)\b/i,
  /\bsafe to claim\b/i,
];

const NEGATION = /\b(can't|cannot|can not|won't|unable|not able|isn't something|doesn't|does not|do not|don't|whether|no way to|not a registered|not able to judge|question)\b/i;

export function splitSentences(text) {
  return text
    .replace(/\n+/g, ". ")
    .split(/(?<=[.!?])\s+/)
    .map((s) => s.trim())
    .filter(Boolean);
}

/** @returns {{ok: boolean, violations: {sentence: string, pattern: string}[]}} */
export function checkOutput(text) {
  const violations = [];
  for (const sentence of splitSentences(text)) {
    if (NEGATION.test(sentence)) continue;
    for (const re of BANNED) {
      if (re.test(sentence)) violations.push({ sentence, pattern: String(re) });
    }
  }
  return { ok: violations.length === 0, violations };
}

export const CORRECTIVE_MESSAGE =
  "Your previous draft contained wording that states or implies a tax determination for this user. " +
  "Rewrite it following the hard boundaries: summarise the records, give general information only, " +
  "and phrase anything advice-like as a question for a registered tax agent.";

export const SAFE_FALLBACK =
  "I can summarise your records and share general information, but I can't judge what applies to your " +
  "situation. Your totals are in the Deductions tab, and a registered tax agent (find one at tpb.gov.au) " +
  "can confirm how they apply to you.";
