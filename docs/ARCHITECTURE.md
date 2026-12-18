# Architecture

```
┌─────────────────────────── Flutter app (on-device) ───────────────────────────┐
│ UI (Riverpod) → Repositories → Drift/SQLite (+SQLCipher)                      │
│ Import → hash → classify → OCR/parse → REDACT → review → entries → export     │
│ Local job queue (isolates), resumable, idempotent by content hash             │
└───────────────┬───────────────────────────────────────────────────────────────┘
                │ redacted records only, HTTPS
        ┌───────▼────────┐   entitlement/credits   ┌──────────────────┐
        │ Gateway (thin) │◄───────────────────────►│ Store receipts / │
        │ prompt inject  │                         │ RevenueCat       │
        │ output guard   │──► Anthropic Messages API└──────────────────┘
        └────────────────┘
```

## Data model: graph-shaped, relational underneath
- Core links are FK join tables (`EvidenceLinks`), forward and reverse indexed.
- `Links` is a generic typed edge table for soft relationships (`duplicate_of`, `same_vendor`, `ai_suggested`).
- `Extractions.payloadJson` is versioned JSON (the KV-style part); `AuditEvents` is append-only history.
- Borrowed from Netflix's Graph Abstraction: typed schemas enforced on write, latest-state plus separate history, idempotent writes, edge indexes both ways. Not borrowed: Cassandra, sharding, caching, repair.
- Revisit graph/KV only for a multi-user cloud product with large shared graphs.

## Pipeline stages (each writes to DB, resumable)
ingest → classify → extract (ML Kit / PDF text / CSV) → redact → human review → entries → export (MD/CSV bundle)

## Gateway
Stateless. Verifies entitlement, renders system prompt server-side, calls Claude, runs `checkOutput`, retries once with corrective message, falls back to a safe message. No content logging. Atomic credit debit with refund on upstream failure.

## Monetisation
Free: import, OCR, redaction, tagging, totals, export, knowledge library. **FY Pass** (non-renewing subscription per tax year) bundles N AI reports. **Credit packs** (consumables) with a server-side ledger. Optional Sign in with Apple only for entitlements and credits. Enrol in the stores' small-business fee programs. Work out per-report cost from current API pricing and real token counts, then cap reports per pass.

## ADR log
1. **Flutter** over React Native/native: document-pipeline UI, single codebase, existing spec. Native channels for platform scanners if needed.
2. **SQLite (Drift)** over graph/KV store: workload is aggregation and FTS on one device.
3. **On-device first** with optional E2E-encrypted backup; no TFN ever stored.
4. **Gateway required** for public release; no API key in the app.
5. **PDF text library**: Syncfusion has licence conditions; evaluate `pdfrx` or `pdf_text` against sample bank statements in Phase 1 before committing.
