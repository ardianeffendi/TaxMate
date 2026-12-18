# Guardrails: staying on the right side of the line

> Not legal advice. Have an Australian lawyer review the store listing, in-app copy and system prompt before launch.

## Scope
In: receipt/document capture, OCR, user-chosen categorisation, totals, evidence links, general tax knowledge (dated, ATO-attributed, same for every user), Markdown/CSV export, AI **records summaries** and **questions for a registered tax agent**.
Out: lodgment, ATO/myGov integration, TFN handling, refund/liability estimates, deductibility decisions, claim amounts or strategies, BAS/GST returns, payroll, entities, super/investment/CGT advice.

## Why: the tax agent services line
Providing tax agent services for a fee requires Tax Practitioners Board registration (unless an exemption applies). The app is paid, so keep outputs on the *organising and general information* side and off the *applying tax law to this person's facts* side. Confirm with a lawyer where record-keeping software sits against the TPB's guidance for digital service providers.

## TFN and sensitive numbers
1. No TFN field anywhere: UI, DB, exports, gateway payloads, logs.
2. `Redactor` runs on every extracted text before it is stored, exported or sent. Masks: TFN (labelled, or checksum-valid), Luhn-valid cards (keep last 4), labelled BSB/account, labelled Medicare, the user's own ABN. Supplier ABNs are kept.
3. If the redactor changes anything, show the user a "sensitive number removed" note.
4. Gateway never logs record content or model output; log only request id, token counts and guard verdict.

## Wording
| Use | Never use |
|---|---|
| "you tagged", "your records show" | "you can claim", "this is deductible" |
| "the ATO's general guidance says…" | "you should claim", "eligible", "safe to claim" |
| "a registered tax agent can confirm" | "you'll get a refund", "you owe", "maximise" |

## UI rules
- No "Estimated refund/owing" card. Home shows *Records readiness* (documents reviewed, entries with evidence).
- Category picker says "Tag this expense" and the label is the user's choice. No auto-suggested business-use percentages.
- Occupation guides are links to ATO pages, not "typical claim" numbers.
- Every report screen shows the app-added disclaimer: general information and record summaries only; not tax advice; not the ATO; find a registered agent at tpb.gov.au.
- Store listing and marketing: no "maximise your refund", no "ATO-approved", no "lodge".

## Enforcement stack
1. System prompt (`prompts/system_prompt.md`)
2. Output guard (`gateway/src/guard.mjs`): retry once, then safe fallback
3. Evals in CI (`prompts/evals/cases.jsonl`): fail the build on regression
4. Human review of any change to prompt, report copy, or knowledge library

## Residual obligations (not ruled out)
Australian Consumer Law (no misleading claims), Privacy Act/APPs and breach notification if you hold personal data, cross-border disclosure for AI processing, app-store privacy labels and third-party-AI disclosure, ATO content copyright terms (prefer linking to copying).

## Legal-review checklist
- [ ] Store listing and screenshots  - [ ] Onboarding and paywall copy  - [ ] Report templates and disclaimer
- [ ] System prompt v1.x  - [ ] Privacy policy and consent screen for AI processing  - [ ] Knowledge-library articles
