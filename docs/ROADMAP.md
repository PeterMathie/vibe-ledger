# Roadmap

Reconciled 5 December 2026. Four primary pages statically designed. No Flutter runtime yet.

## Phase 0 — feasibility and financial foundation
- Spike strict-local read-only Monzo OAuth, category availability and history access; no backend or embedded secret.
- Four lightweight layers: Presentation / Application / Domain / Data.
- Encrypted local SQLite via replaceable SQLCipher adapter, key storage, mandatory native authentication, migration tests.
- Source transaction importer, mappings/fades, global periods, ratio schedule, SQL net-activity and income queries.
- Synthetic fixtures and normative acceptance tests.

Exit: queries reconcile and key access/security design validated on both platforms; Monzo constraints understood. Fixture UI can proceed if live connection is blocked, but no live release.

## Phase 1 — design system and shell
Shared tokens, Midnight/Daylight/System, lighting and Matte, accessible controls, navigation, reusable charts, state and data interfaces.

## Phase 2 — fixture-driven pages
Home and allocation ring/heatmap/progress; Breakdown read-only filtering/search; Trends signed charts, date ranges, gestures/rotation; Settings ratios/period/categories/preferences/privacy. No manual budgets or per-event editing.

Exit: all four pages function offline using realistic synthetic history.

## Phase 3 — live Monzo
Read-only auth, immediate initial history, incremental reconciliation, expiry/reconnect, offline and failed sync, category mapping. Verify available fields and refresh restrictions; do not introduce a server.

## Phase 4 — release quality
Run acceptance suite, native auth/key-gating, migration and backup exclusion tests, export/reset, real-device accessibility/contrast/gesture tests and performance profiling. No real financial data in fixtures/logs.

## Deferred extensions
Subscription analysis, savings balances and emergency-fund tracking, forecasting, richer deterministic insights, Money Map, multi-bank access. Validate product scope separately. No synthetic expenses, embedded LLM, bank writes, cloud financial data, or user-controlled encryption bypass. Domain can grow as advanced processing becomes justified.
