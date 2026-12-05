# Product Specification

## 1. Product definition

Vibe Ledger is a personal budgeting and spending-analysis application that imports Monzo transaction data and applies an app-owned budgeting model above it.

The defining feature is a two-level hierarchy:

```text
Transaction → Category → Super-category
```

Example:

```text
Black Sheep Coffee £4.20 → Coffee → Fun
```

The beta has three primary super-categories:

- **Living**
- **Saving**
- **Fun**

The user allocates a percentage of the month's **budget base** to each super-category. Default example:

```text
Living 50%
Saving 30%
Fun    20%
```

The percentages must total 100%.

The app focuses on super-category performance. It does not require a separate hard budget for every subcategory. Spending more on Coffee can be offset by spending less on Shopping if Fun remains within its monthly allocation.

---

## 2. Product goals

The beta must let the user:

- Import and refresh transactions from Monzo.
- Use authoritative Monzo categories and map whole categories to allocations.
- Group ordinary categories into Living, Saving and Fun.
- Set and edit monthly allocation ratios.
- See current target, actual and remaining/over amount for every super-category.
- See when spending occurs through a calendar heat map.
- Trace dashboard and trend aggregates to matching transactions through contextual lists and Breakdown.
- See category and super-category behaviour over time.
- Search/filter the local transaction database.
- Recalculate history when bank data or local category mappings change.
- Keep all data and processing on the device, encrypted and authenticated.

---

## 3. Product non-goals for beta

The beta does not attempt to:

- replace Monzo as a bank;
- provide financial advice;
- use an embedded LLM;
- predict spending with AI;
- calculate investment returns;
- calculate credit scores;
- track FIRE/net-worth projections;
- infer which historic savings pot "funded" a later purchase after funds have mixed;
- decide whether spending was morally or financially "aligned" with a savings pot;
- provide a dedicated goals feature already covered adequately by Monzo;
- provide a dedicated month-comparison page;
- provide a dedicated calendar page;
- provide broad conversational natural-language finance analysis;
- become a public multi-bank fintech product during beta.

---

## 4. Budget model

See [MONEY_MODEL](MONEY_MODEL.md) for normative calculations and edge cases.

The budget is the signed net amount in Monzo's Income category for the selected budget period. No manual budget amount, adjustments or forecast. Each allocation target is derived from that income and its ratio. Living, Fun and Saving all use net expenditure (debits minus credits); a saving withdrawal offsets contributions. Refunds, transfers and reimbursements follow the bank's category and timestamp without special classification. Unassigned and uncategorised transactions are excluded from financial visualisations but retained locally.

A recurring monthly start day (1–31) applies globally and retrospectively, clamped to the last available day in shorter months. Changing it recalculates historical periods and may move transactions. Ratios total 100%; Home past edit changes one period, current edit changes current and all future periods; Settings edits inclusive historical ranges. Latest edit wins. No frozen target amounts.

---
 
## 5. Core navigation

### 5.1 Home

Purpose: **How am I doing this month?**

Contains:

- month selector;
- current budget base;
- editable allocation visual (Living / Saving / Fun);
- exact percentage and £ target for each super-category;
- Living status;
- Saving status;
- Fun status;
- runover visual for allocations;
- daily spending heat map;
- drill-down links into Explorer.

### 5.2 Explorer

Purpose: **Where did the money go?**

This is the canonical transaction/database page.

Contains:

- date selection;
- summary metrics for the active filter;
- super-category split;
- category breakdown;
- transaction list;
- search;
- structured filter chips;
- read-only transaction details; no transaction editing, splits, per-event exclusion or rules.

Home and other applicable views deep-link into Breakdown/Explorer with filters; Trends drills down within its own scope hierarchy.

Examples:

- Heat-map day → `date = 2026-09-19`
- Fun runover → `month = current AND super_category = Fun`
- September Shopping in Trends → in-place category view with September date range

### 5.3 Trends

Purpose: **How has financial activity changed over time?**

Trends is a graph-first historical explorer rather than a budget target comparison.

- Single-select Overview / Living / Fun / Saving. Overview stacks supercategories, each supercategory stacks its categories, and a category shows one series.
- Arbitrary date range with calendar-aligned Week / Month / Year presets and Custom; previous/next step by the selected period. Pinch zoom from six hours to all available history, and horizontal pan.
- Portrait contextual category or read-only transaction list; tapping a category drills down in place. Landscape prioritises the chart with a wrapping category legend, no transaction list or bottom navigation. Rotation preserves scope and range.
- Select a bar to inspect its interval and value inline. No interval detail modal, budget targets or permanent category/transaction toggle.
- Aggregate using the canonical financial model: net expenditure for all three supercategories, unassigned categories ignored; all chart segments and totals reconcile to the same transaction dataset.

See [UX_SPEC §4](UX_SPEC.md#4-trends) and [DESIGN_HANDOFF](DESIGN_HANDOFF.md) for final design and implementation requirements.

### 5.4 Deferred: Subscriptions (not initial four-screen build)

Purpose: **What recurring commitments exist and what do they cost over time?**

Each subscription stores:

- merchant/name;
- billing amount;
- billing currency;
- billing interval in months/days where known;
- last payment;
- expected next renewal;
- confidence: detected / confirmed / manual;
- renewal intent: committed / likely / unknown / not renewing;
- monthly equivalent;
- optional reserve target.

Arbitrary intervals must be supported, including 3, 6, 12 and 24 months.

A $200 24-month subscription has a monthly equivalent of `$8.33/month` before FX conversion.

**Beta rule:** subscription monthly equivalents are informational. They do not create synthetic monthly spending transactions and do not silently alter Home budget actuals.

Optional saving/provision calculations can tell the user how much to set aside, but booking that reserve into the main budget is deferred until its semantics are intentionally designed.

### 5.5 Settings / Classification

Seven views: landing plus Account & syncing, Appearance, Categories, Budget preferences, Accessibility & feedback, and Privacy & data. Fixed shared navigation; scrollable subpage content; back returns to Settings. Both Midnight and Daylight, Pixel 9a and iPhone 15 Pro. Controls retain stable descriptions and dimensions on selection; text reflows for accessibility.

#### Account & syncing
Connected, never connected, manually disconnected, expired authorisation, importing and sync failure. Show last successful sync, automatic sync preference, manual sync and disconnect. External Monzo authorisation and immediate initial history import; no in-app credential collection. Disconnect retains local history and preferences. Disable unavailable actions. Sync scheduling and secure token renewal remain architecture gates; see MONZO_INTEGRATION.

#### Appearance
Midnight / Daylight / System. Four lighting modes: Follow the day (solar azimuth/elevation using coarse location/local time, diffuse night backlighting), Randomised (stable seed, reflections along perimeter only), Fixed (proposed upper-left), Matte (no directional reflection, increased surface opacity, uniform readable edges and category fills). Randomised is the existing default. No intensity/angle sliders. Live preview uses existing ring and progress card. Matte is independent of theme, not a duplicate screen family; contrast remains independent.

#### Categories
Monzo categories are authoritative; map whole categories to Living, Fun, Saving or Unassigned (Income reserved for budget). Four wrapping PillGroup drop zones, pool last. Drag or select then choose a zone as accessible alternative. Changes auto-save and apply to all historical and future data. Automatically generate a two-colour category fade on assignment, retain until moved, regenerate when reassigned and show neutral when unassigned. No colour editing or historical palette preservation. No per-transaction editing or local category creation.

#### Budget preferences
Only historical allocation ratios and recurring budget start day. Reuse Home AllocationEditor with percentage-only labels, empty centre and always-editable handles, no lock icon. Inclusive historical date range plus Apply; no budget value editor or default ratio selector. Current Home edit sets current and future ratios; past Home edit changes only that period. Latest write wins.

Shared calendar popup for recurring start day (1–31), clamp to previous closest valid date, apply globally to all periods including history. Separate historical month range picker. See MONEY_MODEL for exact semantics.

#### Accessibility & feedback
Motion System / Full / Reduced; haptic feedback switch; contrast System / Standard / Enhanced with existing BudgetProgressCard preview. Stable descriptive text; no layout jump from selection. Respect OS text scaling and screen-reader support. Reduced motion and enhanced contrast must work with every material mode. Runtime contrast and haptic behaviour not proven in Figma.

#### Privacy & data
Mandatory native device authentication (fingerprint or secure facial recognition as device/user preference permits, native PIN/passcode fallback); no disable toggle. Lock on background, obscure app switcher. Encrypted local-only storage, no cloud or backup of financial data. Export local transactions/ratios/mappings by explicit user action with plaintext/share warning; delete imported transactions while retaining preferences (sync may reimport), or reset local data and credentials with explicit confirmation. See AGENTS and DATA_MODEL. Figma privacy toggle must be removed before final UI handoff.

### 5.6 Experimental: Money Map

A Sankey-style view of budget base → super-categories → categories.

It is not primary navigation in the initial beta. It should be promoted only if actual usage shows it answers a useful question better than Home/Trends.

---

## 6. Runover visual

A defining visual behaviour.

For a super-category with target `T` and actual `A`:

- one full line represents exactly `T`;
- line 1 represents 0–100% of target;
- if `A > T`, expenditure wraps onto line 2;
- each additional full line represents another 100% of the target;
- partial final line represents the remaining fraction.

Example: target £600, actual £1,430.

```text
100%  ████████████████████████████
200%  ████████████████████████████
238%  ████████████░░░░░░░░░░░░░░░
```

Visual rules:

- first line uses the super-category colour;
- all runover lines after 100% use an over-budget/red scale;
- exact `actual`, `target`, `% used`, and `£ over/left` are always printed;
- the scale never rescales to make a huge overspend fit in one line;
- card height is allowed to grow with overspend.

Performance rule:

- for extreme values, preserve proportional scroll length but virtualise row rendering;
- do not create tens of thousands of live DOM/native nodes;
- £100,000 against a £600 target should still feel physically huge (~167 budget lengths), while remaining performant.

---

## 7. Calendar heat map

Purpose: show **when budget-included spending happens**.

Default daily amount:

```text
Living included spending
+ Fun included spending
```

Saving, Income and unassigned categories are not included in the default heat map. Living/Fun use net signed expenditure; negative net activity stays neutral.

Reference points:

```text
monthly spendable budget = Living target + Fun target
daily allowance = period spendable budget / days in selected budget period
```

Colour mapping:

- £0 = neutral;
- > £0 and < daily allowance = continuously increasing green;
- exactly daily allowance = darkest green;
- > daily allowance = red;
- red intensity increases continuously between the daily allowance and the full monthly spendable budget;
- >= full monthly spendable budget in one day = darkest red.

Tap/click a day:

1. navigate to Explorer;
2. apply exact-date filter;
3. show day summary, category/super-category split and transactions.

The calendar can be expanded in-place on Home. There is no dedicated Calendar page in beta.

---

## 8. Search

Search lives inside Explorer.

No LLM is required.

The app supports deterministic parsing of useful forms such as:

```text
coffee
coffee this month
coffee last 6 months
amazon 2026
over £100
under £10
fun over £50
restaurants august
subscriptions
weekends
saturday
```

Every recognised query is converted into visible filters.

Example:

```text
fun over £50 last 6 months
```

becomes:

```text
[Fun] [Amount > £50] [Last 6 months]
```

If a token is not understood, the app must not silently invent meaning.

---

## 9. Deferred subscription analysis

Recurring-payment detection may use deterministic heuristics:

- same/similar merchant;
- similar amount;
- repeated intervals;
- confirmed past classification.

Detection suggests; it does not silently assert.

A subscription can be:
- monthly;
- every N months;
- yearly;
- every N years;
- custom interval.

For a known future renewal, the app can calculate:

```text
monthly equivalent = amount / interval_months
```

and optionally:

```text
required reserve per month =
(max(renewal_amount - current_reserved_amount, 0)) / months_until_renewal
```

No synthetic expenses are created from these calculations in beta.

---

## 10. User control and correction

Vibe Ledger is read-only with respect to bank data. Individual transaction corrections happen in Monzo and are reflected on sync. Local edits are whole-category supercategory assignments, ratio schedules, global period start and app preferences.

## 11. Historical integrity

Source records reconcile on sync. Category mappings and fades apply to history; a changed period start re-buckets all history. Historic ratio edits affect only the explicitly selected past periods; current edits apply forward. Derived budgets and targets recompute from actual Income rather than being frozen. No manual budget value.

## 12. Privacy

Strictly on-device storage and analytics; AES-256 database encryption via replaceable adapter, device-protected keys and mandatory native authentication. No backend or cloud financial data/backups, credentials in logs, or financial telemetry. See AGENTS.md, DATA_MODEL.md and MONZO_INTEGRATION.md for constraints and implementation gates.

## 13. Success criteria

The beta succeeds if the user can:

- understand the current month's Living / Saving / Fun position in under 10 seconds;
- trace any displayed number to the underlying transactions;
- move a whole bank category between allocations and see history update;
- inspect any category over time;
- identify spending-heavy days visually;
- see net Saving alongside net Living and Fun;
- use the app offline without sacrificing local data security.
