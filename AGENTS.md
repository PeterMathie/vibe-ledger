# AGENTS.md

## Mission and source of truth

Build the approved Vibe Ledger design. Do not add conventional finance features without agreement. Requirements: MONEY_MODEL.md (financial semantics), ACCEPTANCE_SCENARIOS.md (tests), PRODUCT_SPEC.md (scope), UX_SPEC.md and DESIGN_HANDOFF.md (visuals), DATA_MODEL.md (schema), MONZO_INTEGRATION.md (provider constraints), ROADMAP.md/BACKLOG.md (sequence). This 5 December 2026 reconciliation supersedes old classification/override/broker proposals.

## Architecture — modular monolith, four lightweight layers

- Presentation: Flutter screens, component library, charts, rendering, gestures, animations, environmental lighting/night backlighting, accessibility. No financial rules in widgets.
- Application: state, filters, orchestration, commands, chart interval selection, sync coordination.
- Domain: small provider/persistence-independent Dart rules, period definitions, ratio validation and scope, target/edge semantics, deterministic financial insights when supported. Natural extension point for future analytical processing; no separate heavy engine.
- Data: parameterised SQLite/SQLCipher queries, joins, filtering, grouped totals, period/bucket aggregation, derived targets, migrations and Monzo adapter. SQL is primary financial calculation engine; do not load full transaction history or duplicate SQL math in Dart. Verify SQL results against domain invariants with fixtures. Money in integer minor units, explicit currency, basis points for ratios.

Keep interfaces narrow and dependency direction intentional; domain must not import Flutter, SQL implementation or Monzo response types. No microservices, generative AI or speculative abstraction.

## Mandatory security

100% local financial storage/processing, no Vibe Ledger accounts, remote DB, sync broker, financial telemetry or cloud backups. Read-only Monzo access; no payments, bank category changes or metadata writes. Initial database engine SQLCipher AES-256; use maintained libraries, not custom cryptography. Random 256-bit per-install keys; device-protected key storage (Keychain/Keystore), secure OAuth storage, native authentication gates key access. Biometrics (secure face recognition or fingerprint according to OS/device/user preferences) interchangeable; native device PIN/passcode fallback. Never allow disabling authentication. Lock on background and obscure app-switcher view. Validate OS/key store capabilities, including no device passcode; require secure device setup rather than weaken security. Release sensitive state on lock where feasible. No secrets or transaction data in logs, analytics, crash reports, source or backups. Version encryption adapter and support tested future migration, avoid plaintext copies. No promise of protection against compromised unlocked OS or unknown future attacks. Use supported modern TLS; post-quantum transport only where negotiated/supported, not custom algorithms. No server-side workaround without explicit product change. Export only via explicit user action; warn if plaintext/share leaves device.

## First milestone and implementation order

1. Resolve strict-local Monzo auth/category access feasibility early with a narrow spike; no client secret in app. In parallel, encrypted local schema and fixture import, pure rules and query tests.
2. Implement theme/material tokens, shared Figma components, application shell.
3. Home, Breakdown (read-only), Trends, Settings using fixtures.
4. Connect live read-only Monzo, validate reconciliation and offline/error behaviour.
5. Real-device security/accessibility/performance and regression tests.

Do not claim successful authentication, encryption, migration or accessibility without runtime verification. Test numerical reconciliation, negative/zero income/actual, historical mapping/ratios, DST and short months, auth and key access, interrupted migration, offline, sync failure, duplicates. Use synthetic test data and no real transaction fixtures.

## PR expectations

Name changed rule, update acceptance scenarios, include tests, preserve raw bank data, avoid unexplained historic changes. No classification engine, per-transaction editing/splits/merchant rules, manual budget override, gross savings target or backend. Subscriptions, savings balances, forecasting and Money Map deferred beyond initial four pages.
