# Synthetic Monzo fixtures

All data is invented. No bank account, identifiers, credentials, network requests or real transaction data. Fixed as-of date 5 December 2026, Europe/London. Use these through the same Monzo adapter as live traffic; never treat fixture mode as proof of live API support.

## Generate realistic and load-test history

From repository root, Node 18+ (no dependencies):

```sh
node fixtures/generate.mjs
# Optional output directory, seed, stress row count:
node fixtures/generate.mjs fixtures/generated 20261205 100000
```

Run `node fixtures/verify.mjs` to verify the fixture snapshots and numerical expectations independently of Flutter.

Generated history: 9,370 transactions, Jan 2024–5 Dec 2026 (partial current period), 36 calendar months. Default 100,000-record separate stress dataset; up to one million configurable. Same seed gives identical data. Generated bulk JSON is not committed: regenerate locally; do not use as app production seed. Checked-in catalog, edge and sync files are generated from the same default seed. No real transaction identifiers. No mock network server implemented yet.

## API contract

The documented Monzo Developer API list response is {"transactions":[...]}; amount signed minor units, currency, created, category, merchant ID or expanded object, metadata, notes, is_load, settled. See https://docs.monzo.com/#list-transactions and https://docs.monzo.com/#transactions. Paginate with at most 100 per response; cursor/date boundaries and same-time rows need testing. The full history and stress files are bulk fixture stores, NOT single real API pages; the future mock transport must slice them into valid response envelopes. No access tokens in files. Standard category values are documented. Income, custom_* and Doesn't count labels in the catalog are explicit HYPOTHETICAL source values for feature development, not verified Monzo API fields. The catalog is local fixture configuration, not an assumed provider endpoint. Missing/unknown categories must not be invented as Income. Live validation is mandatory.

## Test matrix

- Realistic history: varying salary, rent, bills, card purchases, refunds, occasional savings withdrawals, unmapped transfers, quiet week, seasonal density, missing/double/delayed salary periods; deliberately stresses budget targets.
- Edge cases: 14 isolated datasets with exact expected minor-unit totals, fixed ratios and period settings; zero/negative actuals and income, 166+ runover rows, rounding, cross-month refund, leap day start, repeated DST hour, mixed currencies, expanded/null merchants, Unicode, long labels, standard-only/missing categories, empty.
- Sync: 206 unique records across overlapping pages, 205 with identical timestamp, same-ID pending-to-settled correction and category change, duplicate update, empty incremental, expired authorisation, rate limit, service outage, offline, malformed and declined record. Declined semantics remain open; don't count as completed debit by assumption.
- Performance: 100k distinct source IDs across three years. Test indexed SQL query latency on device, large list virtualization, chart bucket aggregation, memory use and sync throughput. Do not expect identical timing on emulator and real device.

Generator verification: all 14 GBP aggregate assertions were independently checked against Europe/London period boundaries; history IDs unique; sync upsert count and corrected amount checked. These are fixture checks, NOT Flutter runtime test results. Ratio rounding, visual edge cases, negative-income policy, malformed/declined treatment, real-device auth and actual provider contract remain implementation acceptance gates.
