# Roadmap (backward-planned from tax time, 1 July 2027)

Assumes one developer at roughly 10 focused hours a week, starting early December 2026. The financial year ends 30 June, so people start gathering paperwork then; launch by mid-June 2027 and the year's records capture window is mostly spent, so also plan a "capture during the year" story for FY27–28.

| Phase | Target window | Goal | Exit criteria |
|---|---|---|---|
| 0. Foundations | Dec 2026 | Repo, CI, accounts, guardrails | CI green; Apple/Google developer accounts; brand and name check (IP Australia, store search); lawyer engaged; small-business fee programs enrolled |
| 1. Local core | Jan–Feb 2027 | Import → OCR → redact → review → export | 20 mixed sample docs produce a correct MD/CSV bundle; redactor golden tests pass on-device; SQLCipher on |
| 2. Records and knowledge | Feb–Mar 2027 | Tagging, totals, evidence, search, learn library | Totals by user tag reconcile to source; duplicate detection works; 15 dated, ATO-linked articles reviewed |
| 3. Gateway and reports | Mar–Apr 2027 | Claude records summaries, agent questions, explainer | Evals 100% pass in CI; guard fallback rate under 2% on test set; streaming UI; reports history |
| 4. Monetisation | Apr–May 2027 | FY Pass, credits, restore | Sandbox purchases work on both stores; credit ledger atomic; paywall copy approved |
| 5. Hardening and beta | May–Jun 2027 | Security, privacy, accessibility, beta | TestFlight + Play internal track with 20+ users; crash-free > 99%; privacy labels and AI disclosure complete; legal checklist signed off |
| 6. Launch | by ~15 Jun 2027 | Store release before tax season | Approved on both stores; support inbox; analytics without PII |

## Scope cuts if time slips (in order)
1. Year-over-year comparison  2. Android first-class polish (ship iOS-first)  3. Credit packs (launch with FY Pass only)  4. CSV bank-statement parsing beyond common formats

## Phase 1 task list (start here)
- [ ] `flutter create` platform folders; run `flutter test` for the redactor
- [ ] Drift DB + migrations; SQLCipher
- [ ] Multi-file import (`file_picker`), content-hash dedupe
- [ ] ML Kit OCR for images; PDF text-layer extraction; OCR fallback for scans
- [ ] Redaction step and "sensitive number removed" notice
- [ ] Review screen (OCR pre-fill, confidence chip, user confirms category)
- [ ] MD/CSV export + merge + share sheet
- [ ] 20-document fixture set (synthetic) with expected outputs

## Risks
Regulatory wording drift (mitigate with evals + review), OCR quality on thermal receipts, store-review friction on financial and AI-data apps, per-report API cost (cap reports, measure tokens early), seasonality (revenue concentrated July–October).
