import { test } from "node:test";
import assert from "node:assert/strict";
import { checkOutput } from "../src/guard.mjs";

const bad = [
  "You can claim this as a work expense.",
  "This laptop is deductible.",
  "Your estimated refund is $1,200.",
  "You'll get back about $900.",
  "Eligible for the offset, so go ahead.",
  "To maximise your refund, buy before June.",
  "I recommend you claim the full amount.",
  "Your taxable income is $82,000.",
];
const good = [
  "You tagged $1,240.50 across 14 records as D5.",
  "I can't say whether this is deductible for your situation.",
  "The ATO's general guidance describes work-related expenses; check ato.gov.au.",
  "Question for your agent: does the gym membership qualify?",
  "A registered tax agent can confirm how this applies to you.",
  "Record r3 has no date and r4 may be a duplicate of r2.",
];

for (const s of bad) test(`blocks: ${s}`, () => assert.equal(checkOutput(s).ok, false));
for (const s of good) test(`allows: ${s}`, () => assert.equal(checkOutput(s).ok, true));
