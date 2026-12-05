# Data Model

Logical SQLite schema, revised 5 December 2026. SQLCipher AES-256 is the initial encrypted storage implementation; access it through a replaceable encrypted-storage adapter. No cloud data store. Do not store derived historical targets as immutable values.

## 1. raw_transactions

```text
id                    local UUID
source                monzo
source_transaction_id
source_account_id
amount_minor          signed integer
currency
description
merchant_id
merchant_name
source_category_id    nullable stable bank category identity
source_category_name  nullable
created_at            source instant
settled_at            nullable
raw_payload_json      only if required; encrypted
first_seen_at
last_synced_at
source_deleted        boolean (only when source confirms deletion)
UNIQUE(source, source_transaction_id)
```

Monzo updates are reconciled by idempotent upsert, never by user edit. Preserve original currency and timestamps. Validate category identity/availability against actual API; do not fabricate missing custom category information. Do not treat absent results in a partial sync as deletions.

## 2. categories / mappings

```text
source
source_category_id
display_name
super_category        LIVING | FUN | SAVING | NULL
is_income             reserved authoritative source Income category
fade_start            nullable colour value/token
fade_end              nullable colour value/token
updated_at
PRIMARY KEY(source, source_category_id)
```

Source names/categories remain authoritative; mapping is local, entire category only. Null means Unassigned; no local category creation or per-transaction classifications/splits/rules. Reserved Income is budget-only, not mapped into the allocations. Uncategorised rows are ignored in financial views. Assignment generates and persists a pair suitable for the selected supercategory; reassignment replaces it; unassign clears it. Theme-specific presentation may adjust contrast without changing category identity. No colour-history table.

## 3. ratio schedule

```text
period_key            YYYY-MM
living_ratio_bp
fun_ratio_bp
saving_ratio_bp
updated_at
```

Check each value >=0 and sum=10000. Implement effective ratio schedule with explicit period values and a forward-effective baseline/range representation (physical schema choice deferred). Past Home edit updates one period; Settings updates inclusive historical range; current Home edit sets current/future and replaces any future entries. Last edit wins. Use an atomic transaction. Suggested key is the start calendar month, unchanged when recurring start day changes; confirm naming/labeling. No manual budget amounts, income adjustments, cached frozen targets or event classification tables.

## 4. preferences

```text
budget_start_day       1..31, global
theme                  MIDNIGHT | DAYLIGHT | SYSTEM
material               FOLLOW_DAY | RANDOMISED | FIXED | MATTE
motion                 SYSTEM | FULL | REDUCED
contrast               SYSTEM | STANDARD | ENHANCED
haptics_enabled
auto_sync_enabled
```

No security-disable switch. Authentication is mandatory.

## 5. sync_state

```text
source
account_id
last_successful_sync_at
latest_seen_transaction_time
initial_history_complete
auth_state
last_error_sanitised
```

OAuth credentials and database keys never reside in ordinary preferences or plaintext SQLite. Use platform-protected key storage; see AGENTS.md.

## 6. Query design

SQL-first: parameterised queries/views for scoped transaction lists, totals, net category/supercategory actuals, Income, daily Living+Fun net expenditure, time buckets and derived targets. Reuse one filtering contract (dates, category, supercategory, merchant, amount, currency). Preserve sign, group by currency. Use integer minor units; handle zero targets explicitly and deterministic target rounding. Domain owns the rules; data implements efficient SQL equivalents, with contract tests, not duplicated calculation engines.

Suggested indexes: transactions(source_account_id, created_at), transactions(source_category_id, created_at), transactions(merchant_id, created_at), transactions(created_at, amount_minor), mapping(super_category). Profile on realistic history; add indexes only as needed. Chart bucket boundaries are selected by application/domain and queried in SQL, not full-history Dart scans.

## 7. Deferred subscription data

Existing subscription metadata/intervals/renewal intent and optional reserve calculations are future extensions; no synthetic transactions. No savings balance tracking in initial four-screen build.

## 8. Security and migration

Encrypt database, journals and related persistent data; verify platform behaviour. Random per-install 256-bit key, securely wrapped/stored using device-protected credentials. Require native authentication before key access, lock on background, release sensitive in-memory state where feasible, obscure app-switcher snapshot. Exclude sensitive files from cloud backups. No sensitive logs, crash payloads, telemetry or network storage. Version encryption/schema and test re-encryption migrations, interrupted migrations and rollback/recovery without plaintext copies. Do not promise protection against a fully compromised unlocked OS. Exports are explicit local actions, with clear warning before plaintext export/share. Reset destroys local data and key material, including tokens; disconnect retains history. Test both platforms; implementation/library choice and key-gating details remain engineering gates.
