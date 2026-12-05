# Monzo Integration

Provider facts below reflect the previous documentation check (24 September 2026), not a new API verification. Revalidate against https://docs.monzo.com/ before implementation; https://docs.monzo.com/open-banking/ for future public access.

## 1. Strict local-only, read-only

Monzo is the authoritative source for transaction ID, signed amount, currency, timestamps and category. Read accounts/transactions/category and relevant merchant/pot metadata where available. Never write payments, category changes, transaction notes, attachments or other metadata. Vibe Ledger stores only local presentation mappings/ratios/preferences, not transaction classifications.

Developer API is documented for own account or explicitly allowed small group, not public deployment. Validate custom category identity/names, Income and Doesn't count and pot transaction representation using consented test data; no assumptions about the consumer app's category data being exposed. Missing category = unassigned. If required categories cannot be retrieved, report the limitation and do not invent data. Public product access is a later decision.

## 2. OAuth constraint — blocking spike

Monzo distinguishes confidential and non-confidential OAuth clients; previous documentation indicates non-confidential clients are not issued refresh tokens. Native apps cannot safely embed a confidential client secret. Strict phone-only architecture may require reauthorisation when tokens expire. Verify actual supported native authentication, redirect and token lifecycle, permissions and API access before promising automation. Use official supported auth flow, external browser/Monzo approval, secure storage, no embedded secret or credentials. No backend/token broker/webhook relay: previous broker option is rejected. If no supported flow meets requirements, stop and escalate rather than quietly adding a server. Automatic sync is best-effort on authorised foreground/resume and OS-permitted schedules; explicit reconnect when required.

## 3. History import and reconciliation

Previous documentation indicates full history can be requested immediately after authentication, with subsequent access restricted to 90 days after five minutes. Verify at spike. Import immediately with pagination, mark completeness honestly, upsert by source transaction ID. Subsequent pull sync reconciles available changes in amount/category/time, deduplicates and refreshes dependent queries. Edits outside accessible history may require reauthorisation/full history refresh; do not claim universal historical sync otherwise. Partial responses do not establish deletion. Preserve last successful dataset and timestamp on failure, show stale/incomplete state. Disconnect retains history/preferences and removes credentials; reset removes all local data/key material. Do not require webhooks.

## 4. Security

No cloud persistence or processing, no financial data in logs/telemetry. Encrypt local data and protect keys and OAuth tokens with native device-protected storage and mandatory authentication. Use established TLS libraries and supported transport; no custom cryptography. Secure sync/error handling is a release gate. See AGENTS.md and DATA_MODEL.md.
