# Build Backlog

Stable ticket IDs retained where practical. Revised 5 December 2026. Superseded features are retired, not silently reinterpreted. See MONEY_MODEL, DATA_MODEL, AGENTS and ACCEPTANCE_SCENARIOS for normative rules.

## A — Foundation
- BL-001 Money primitive: signed integer minor units, explicit currency; deterministic ratio rounding.
- BL-002 Lightweight domain: period boundary rules, ratio validation/scope, target edge cases and testable invariants. No event-type enum engine.
- BL-003 Encrypted local schema/migrations: SQLCipher, replaceable adapter, unique source ID, query indexes, native key access.
- BL-004 Synthetic fixture importer: idempotent; no real transaction data.

## B — Category mapping
- BL-005 Source category mapping: Income reserved; Living/Fun/Saving or Unassigned; mapping joins retrospectively.
- BL-006 Category settings: shared wrapping pills, drag/tap alternatives; generate two-colour fade on assignment, regenerate when moved, neutral unassigned. No manual colours.
- BL-007 Retired — merchant rules.
- BL-008 Retired — split transactions.
- BL-009 Retired — per-transaction Needs Review; use Unassigned category pool.

## C — Budget and query engine
- BL-010 SQL income-derived budget; no manual value or forecast. Confirm negative-income target edge.
- BL-011 Ratio schedule: historical single/range edits and current-forward overwrite; latest wins; global recurring start day and short months; confirm start-month key.
- BL-012 SQL Living/Fun net expenditure, parameterised scope and date queries.
- BL-013 SQL Saving net expenditure, same signed rule; no gross-progress metric.
- BL-014 Signed credits naturally offset category expenditure, no refund linkage; source Income credits increase budget.

## D — Home
- BL-015 Inherited allocation editor, handles and accessible numeric alternative; current/past scope rules; income-derived £ labels.
- BL-016 Target/actual/remaining, signed percentage, zero target infinity handling.
- BL-017 Runover rows and virtualisation; negative fill empty; finite zero-target visuals.
- BL-018 Net Living/Fun heatmap, exact-day drill-down, actual period duration.
 
## E — Breakdown
- BL-019 Read-only shell, category/transaction lists, summaries.
- BL-020 Filter contract: date, budget period, supercategory, category, merchant, amount, currency.
- BL-021 Read-only transaction details; former transaction editor retired.
- BL-022 Structured filters; no type/split/scope override.
- BL-023 Deterministic search parser; visible filters, no LLM.

## F — Trends
- BL-024 Supercategory stacked series; no target overlay.
- BL-025 Overview signed stacked Living/Fun/Saving.
- BL-026 Single category, date range and interval selection.
- BL-027 In-place drill-down, inline bar inspection, rotation and scope preservation; chart/list/total reconciliation.

## G — Deferred subscription features
- BL-028–032 Deferred: subscription records, arbitrary interval equivalent, recurrence suggestions, renewal intent and reserve calculator; not initial release.

## H — Monzo
- BL-033 Read-only source adapter; verify category availability, preserve raw signed data.
- BL-034 Strict-local OAuth spike before committing to live integration; no broker, no embedded confidential secret. Verify history access and reauthorisation.
- BL-035 Immediate initial history, pagination and honest completeness.
- BL-036 Incremental idempotent reconciliation; last success and error state; offline.
- BL-037 Optional source pot metadata only if exposed and useful; no inferred event types.

## I — Deferred
- BL-038 Money Map deferred.

## J — Quality and security
- BL-039 Acceptance suite: SQL fixtures plus lightweight domain tests, all normative scenarios.
- BL-040 Local export (warning for plaintext/share), delete history, reset key/data/tokens, disconnect retains history.
- BL-041 Offline analytics and sync failure.
- BL-042 Real-device accessibility, contrast, gestures, text scaling.
- BL-043 Modular encryption and native authentication: AES-256, unique random key, Keychain/Keystore, biometrics or native PIN/passcode; mandatory auth gates key; lock on background; obscure app-switcher. Verify actual platform capabilities.
- BL-044 No backups, sensitive logging or telemetry; tested encryption migration and recovery; no custom cryptography.
- BL-045 Design system: shared Figma components, tokens, dynamic lighting and Matte, navigation, responsive shell.
- BL-046 Settings implementation: account, appearance, categories, historical ratios and global start, accessibility, privacy with no security toggle. Remove obsolete Figma privacy toggle.
- BL-047 Performance/query plan profiling, cross-page regression, deterministic financial insight rules only where data supports them.

## Build order
BL-034 feasibility spike early, parallel with BL-001–004, 043–044 and query contracts. Then BL-005–006, 010–014, 039, 045; fixture-driven Home, Breakdown, Trends and Settings; live Monzo BL-033,035–037; release gates BL-040–044,047. No Flutter implementation claimed by these documentation changes.
