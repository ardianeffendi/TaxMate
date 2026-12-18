# TaxMate AU

A Flutter app that helps Australian individuals **keep tidy records of receipts and expenses**, learn **general** tax concepts, and export Claude-ready Markdown/CSV bundles for AI-assisted summaries.

**What it is not:** TaxMate AU is not the ATO, not a tax agent, and does not prepare, check or lodge returns. It never collects a TFN. It summarises records and gives general information only. See `docs/GUARDRAILS.md`.

## Repo map
| Path | What |
|---|---|
| `docs/ROADMAP.md` | Phased plan, backward-planned from 1 July 2027 (tax time) |
| `docs/ARCHITECTURE.md` | Stack, data model, pipeline, gateway, IAP, ADR log |
| `docs/GUARDRAILS.md` | Scope rules, banned/approved wording, TFN rules, legal-review checklist |
| `prompts/system_prompt.md` | The Claude system prompt (summarise-don't-advise) |
| `prompts/evals/cases.jsonl` | Red-team and happy-path eval cases (run in CI) |
| `gateway/` | Thin pass-through LLM gateway + output guard (Node, tests included) |
| `lib/core/redaction/` | On-device redaction (TFN, card, BSB/account, Medicare, user ABN) |
| `lib/data/db/schema.dart` | Drift schema (graph-shaped, relational) |
| `scripts/` | Prompt build + live eval runner |

## Quick start
```bash
flutter create . --platforms=ios,android --project-name taxmate_au   # generates platform folders once
flutter pub get && flutter pub upgrade --major-versions
dart run build_runner build --delete-conflicting-outputs
flutter test

cd gateway && npm run build:prompt && npm test      # guard tests
ANTHROPIC_API_KEY=... node scripts/run_evals.mjs      # live prompt evals
```

## Status
Scaffold only: gateway guard and prompt evals are runnable; the Dart redactor has golden tests (logic mirror-checked; run `flutter test` to confirm in your environment). UI screens are placeholders.
